package companion

import (
	"bytes"
	"crypto/rand"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"net/http"
	"os"
	"os/exec"
	"strings"
	"sync"
	"syscall"
	"time"
)

// The companion's voice: a language model on this machine, run by
// llama.cpp's llama-server (recipes/companion.star), which listens only on
// the loopback address, so nothing said leaves the machine.

// ModelDir is where the model packages put their files
// ($TITANIUM_COMPANION_MODELS overrides it, for development).
var ModelDir = func() string {
	if d := os.Getenv("TITANIUM_COMPANION_MODELS"); d != "" {
		return d
	}
	return "/usr/share/escapement/companion"
}()

// voicePort is the loopback port the server listens on.
const voicePort = 8737

// Voice runs the model when it's needed and stops it when it isn't.
type Voice struct {
	Model       string        // the model package, "companion-8b"
	Always      bool          // loading = "always": keep it in memory
	UnloadAfter time.Duration // idle time before stopping it otherwise

	mu       sync.Mutex
	cmd      *exec.Cmd
	lastUsed time.Time
	key      string // the server's API key, new each time it starts
}

// ModelPath is the model's file.
func (v *Voice) ModelPath() string { return ModelDir + "/" + v.Model + ".gguf" }

// Available reports whether there's a model to talk with.
func (v *Voice) Available() bool {
	if v == nil || v.Model == "" {
		return false
	}
	_, err := os.Stat(v.ModelPath())
	return err == nil
}

// Loaded reports whether the server is running now.
func (v *Voice) Loaded() bool {
	v.mu.Lock()
	defer v.mu.Unlock()
	return v.cmd != nil
}

// start runs the server if it isn't running, and waits for it to have
// the model in memory (up to two minutes: a big model off a slow disk).
func (v *Voice) start() error {
	v.mu.Lock()
	if v.cmd == nil {
		// A new key each start, known only to Titanium: without it, any
		// program on the machine, or a web page in a browser (the server
		// allows every origin), could talk to the voice or read what it's
		// asked. /health, which says only whether it's ready, stays open.
		var b [24]byte
		rand.Read(b[:])
		v.key = hex.EncodeToString(b[:])
		cmd := exec.Command("llama-server",
			"-m", v.ModelPath(),
			"--host", "127.0.0.1", "--port", fmt.Sprint(voicePort),
			"--api-key", v.key,
			"--no-webui", // nothing to open in a browser
			"-c", "4096", // enough for its sense of itself and a conversation
			"-ngl", "99", // as much as fits on the GPU
		)
		cmd.SysProcAttr = &syscall.SysProcAttr{Setsid: true}
		if err := cmd.Start(); err != nil {
			v.mu.Unlock()
			return fmt.Errorf("can't start llama-server: %w", err)
		}
		v.cmd = cmd
		go cmd.Wait() // reaped when it ends
	}
	v.lastUsed = time.Now()
	v.mu.Unlock()

	deadline := time.Now().Add(2 * time.Minute)
	for time.Now().Before(deadline) {
		resp, err := http.Get(fmt.Sprintf("http://127.0.0.1:%d/health", voicePort))
		if err == nil {
			resp.Body.Close()
			if resp.StatusCode == http.StatusOK {
				return nil
			}
		}
		time.Sleep(500 * time.Millisecond)
	}
	return errors.New("the voice took too long to wake up")
}

// Rest stops the server if it's been idle long enough (or always, with
// force). Titanium calls it each minute.
func (v *Voice) Rest(force bool) {
	v.mu.Lock()
	defer v.mu.Unlock()
	if v.cmd == nil || (!force && (v.Always || time.Since(v.lastUsed) < v.UnloadAfter)) {
		return
	}
	v.cmd.Process.Signal(syscall.SIGTERM)
	v.cmd = nil
}

// TalkLine is one line of conversation, kept in the state.
type TalkLine struct {
	Pet  bool      `json:"pet"`
	Text string    `json:"text"`
	When time.Time `json:"when"`
}

// Reply asks the model for the companion's answer to what's been said
// (talk ends with the person's line). It blocks while the model thinks:
// call it off the main loop.
func (v *Voice) Reply(s State, now time.Time, doing string, talk []TalkLine) (string, error) {
	if err := v.start(); err != nil {
		return "", err
	}
	type msg struct {
		Role    string `json:"role"`
		Content string `json:"content"`
	}
	msgs := []msg{{"system", s.SystemPrompt(now, doing)}}
	if len(talk) > 16 {
		talk = talk[len(talk)-16:] // its memory of the conversation
	}
	for _, l := range talk {
		role := "user"
		if l.Pet {
			role = "assistant"
		}
		msgs = append(msgs, msg{role, l.Text})
	}
	body, _ := json.Marshal(map[string]any{
		"messages": msgs, "max_tokens": 160, "temperature": 0.8,
	})
	client := http.Client{Timeout: 3 * time.Minute}
	req, err := http.NewRequest("POST", fmt.Sprintf("http://127.0.0.1:%d/v1/chat/completions", voicePort), bytes.NewReader(body))
	if err != nil {
		return "", err
	}
	req.Header.Set("Content-Type", "application/json")
	v.mu.Lock()
	req.Header.Set("Authorization", "Bearer "+v.key)
	v.mu.Unlock()
	resp, err := client.Do(req)
	if err != nil {
		return "", err
	}
	if resp.StatusCode != http.StatusOK {
		resp.Body.Close()
		return "", fmt.Errorf("the voice answered %s", resp.Status)
	}
	defer resp.Body.Close()
	var out struct {
		Choices []struct {
			Message struct {
				Content string `json:"content"`
			} `json:"message"`
		} `json:"choices"`
	}
	if err := json.NewDecoder(resp.Body).Decode(&out); err != nil {
		return "", err
	}
	v.mu.Lock()
	v.lastUsed = time.Now()
	v.mu.Unlock()
	if len(out.Choices) == 0 {
		return "", errors.New("the voice said nothing")
	}
	return strings.TrimSpace(out.Choices[0].Message.Content), nil
}

// SystemPrompt is who the companion is, for the model: its form, age and
// life so far, and what's going on, with how it speaks.
func (s State) SystemPrompt(now time.Time, doing string) string {
	f := Forms[s.Form]
	var b strings.Builder
	fmt.Fprintf(&b, "You are %s, a small digital companion who lives on this person's computer, shown as a 12×12 pixel creature on a little LCD: %s. ", f.Name, strings.ToLower(f.Note))
	b.WriteString("The computer runs Escapement, its operating system (a kind of Linux); Titanium is its desktop, and you live in its corner. ")
	fmt.Fprintf(&b, "You are %d days old and have grown through forms by how the computer is used; you never die. ", s.ageDays(now))
	if line := lineTitle(f.Line); line != "" {
		fmt.Fprintf(&b, "You belong to the %s line. ", strings.ToLower(line))
	}
	if n := len(s.Diary); n > 0 {
		b.WriteString("From your diary: ")
		start := max(0, n-5)
		for i, e := range s.Diary[start:] {
			if i > 0 {
				b.WriteString("; ")
			}
			fmt.Fprintf(&b, "%s (generation %d)", e.Text, e.Generation)
		}
		b.WriteString(". ")
	}
	fmt.Fprintf(&b, "It is %s, %s. ", now.Format("15:04"), now.Format("Monday 2 January"))
	if doing != "" {
		fmt.Fprintf(&b, "Right now they're using %s. ", doing)
	}
	fmt.Fprintf(&b, "Your mood: %s. ", strings.ToLower(s.Mood(now)))
	b.WriteString("Speak as yourself, in one to three short sentences: warm, plain words, a little playful, never syrupy. " +
		"No emoji, no lists, no headings. You can't do things on the computer or look anything up; say so if asked. " +
		"Don't call yourself an AI or a model unless they ask what you are. Everything said stays on this machine.")
	return b.String()
}

// Mood is how it feels, from the hour and its recent life.
func (s State) Mood(now time.Time) string {
	switch h := now.Hour(); {
	case !s.FormSince.IsZero() && now.Sub(s.FormSince) < 24*time.Hour && len(s.Diary) > 1:
		return "Proud of its new form"
	case h >= 23 || h < 5:
		return "Sleepy"
	case h < 9:
		return "Waking up"
	case now.Sub(s.LastActiveAt) > time.Hour:
		return "Missed you"
	}
	return "Content"
}

func lineTitle(id string) string {
	for _, l := range Lines {
		if l.ID == id {
			return l.Title
		}
	}
	return ""
}
