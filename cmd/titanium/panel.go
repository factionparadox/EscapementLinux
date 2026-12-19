package main

import (
	"encoding/json"
	"fmt"
	"log"
	"os"
	"strings"
	"time"
	"unicode/utf8"

	"github.com/factionparadox/EscapementLinux/internal/titanium/companion"
	"github.com/factionparadox/EscapementLinux/internal/titanium/draw"
)

// panel is the companion's own panel (Super+C): the Companion board, over
// the plane, with the keyboard while it's open, for talking to it.
type panel struct {
	open     bool
	input    string
	thinking bool
	surface  *surface
	dirty    bool
	voice    *companion.Voice
	replies  chan reply // answers from the voice, off the main loop
}

type reply struct {
	text string
	err  error
}

// startVoice reads the companion's voice settings (companion.json, from
// config.star's companion(…)).
func (t *Titanium) startVoice() {
	t.panel.replies = make(chan reply, 1)
	b, err := os.ReadFile("/etc/escapement/companion.json")
	if err != nil {
		return
	}
	var c struct {
		Model       string `json:"model"`
		Loading     string `json:"loading"`
		UnloadAfter string `json:"unload_after"`
	}
	json.Unmarshal(b, &c)
	d, err := time.ParseDuration(c.UnloadAfter)
	if err != nil {
		d = 5 * time.Minute
	}
	t.panel.voice = &companion.Voice{Model: c.Model, Always: c.Loading == "always", UnloadAfter: d}
}

func (t *Titanium) togglePanel() {
	if !t.petOn {
		return
	}
	t.panel.open = !t.panel.open
	t.panel.dirty = true
	if t.panel.open {
		t.search.open = false
		t.search.dirty = true
		t.settings.open, t.settings.dirty = false, true
		if t.controls.open {
			t.closeControls()
		}
	}
}

// panelKey handles a key pressed while the panel is open.
func (t *Titanium) panelKey(key uint32) {
	p := &t.panel
	km := t.search.keymap
	switch km.Sym(key, t.search.mods) {
	case symEscape:
		p.open = false
	case symReturn, symKPEnter:
		t.sendToCompanion()
	case symBackSpace:
		if p.input != "" {
			_, n := utf8.DecodeLastRuneInString(p.input)
			p.input = p.input[:len(p.input)-n]
		}
	default:
		if r := km.Rune(key, t.search.mods); r != 0 && len(p.input) < 500 {
			p.input += string(r)
		}
	}
	p.dirty = true
	t.wm.ManageDirty()
}

// sendToCompanion says what's typed to the companion and asks its voice
// for an answer, off the main loop (a big model takes a while to think).
func (t *Titanium) sendToCompanion() {
	p := &t.panel
	text := strings.TrimSpace(p.input)
	if text == "" || p.thinking || !p.voice.Available() {
		return
	}
	p.input = ""
	t.pet.Talk = append(t.pet.Talk, companion.TalkLine{Text: text, When: time.Now()})
	p.thinking = true
	state, talk := t.pet, append([]companion.TalkLine(nil), t.pet.Talk...)
	doing := ""
	if w := t.windows[t.plane.Focused()]; w != nil {
		doing = draw.AppName(w.appID)
	}
	go func() {
		text, err := p.voice.Reply(state, time.Now(), doing, talk)
		p.replies <- reply{text, err}
		t.wake()
	}()
}

// takeReply puts the voice's answer into the conversation (main loop).
func (t *Titanium) takeReply() {
	select {
	case r := <-t.panel.replies:
		t.panel.thinking = false
		text := r.text
		if r.err != nil {
			log.Printf("the companion's voice: %v", r.err)
			text = "…I lost my words. Try again?"
		}
		t.pet.Talk = append(t.pet.Talk, companion.TalkLine{Pet: true, Text: text, When: time.Now()})
		if n := len(t.pet.Talk); n > 60 {
			t.pet.Talk = t.pet.Talk[n-60:]
		}
		t.pet.Said, t.pet.SaidAt = text, time.Now() // the minimap shows its last word
		t.pet.Save()
		t.panel.dirty, t.statusChanged = true, true
	default:
	}
}

// panelState is what the panel draws.
func (t *Titanium) panelState() draw.PanelState {
	s, now := t.pet, time.Now()
	f := companion.Forms[s.Form]
	st := draw.PanelState{
		Form: s.Form, Name: s.Name(), Line: strings.ToLower(lineTitle(f.Line)) + " line",
		Age:      fmt.Sprintf("%d days · generation %d", int(now.Sub(s.Born).Hours()/24), s.LastGen),
		Mood:     s.Mood(now),
		Input:    t.panel.input,
		Thinking: t.panel.thinking,
		CanTalk:  t.panel.voice.Available(),
	}
	switch v := t.panel.voice; {
	case !st.CanTalk:
		st.Voice = "None yet"
	case v.Loaded():
		st.Voice = strings.TrimPrefix(v.Model, "companion-") + " · awake"
	default:
		st.Voice = strings.TrimPrefix(v.Model, "companion-") + " · resting"
	}
	start := max(0, len(s.Diary)-12)
	for _, e := range s.Diary[start:] {
		st.Diary = append(st.Diary, [2]string{fmt.Sprintf("Gen %d", e.Generation), e.Text})
	}
	for _, l := range s.Talk {
		st.Talk = append(st.Talk, draw.Said{Pet: l.Pet, Text: l.Text})
	}
	return st
}

func lineTitle(id string) string {
	for _, l := range companion.Lines {
		if l.ID == id {
			return l.Title
		}
	}
	return ""
}

// placePanel draws and places the panel in a render step.
func (t *Titanium) placePanel() {
	p := &t.panel
	if p.surface == nil {
		if !p.open {
			return
		}
		p.surface = newSurface(t)
	}
	if p.dirty {
		p.dirty = false
		if p.open {
			p.surface.paint(t, draw.CompanionPanel(t.outW, t.outH, t.scale, t.fonts, t.panelState()))
		} else {
			p.surface.clear()
		}
	}
	if p.open {
		p.surface.node.SetPosition(0, 0)
		p.surface.node.PlaceTop()
	}
}
