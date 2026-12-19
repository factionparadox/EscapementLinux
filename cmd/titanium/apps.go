package main

import (
	"bufio"
	"fmt"
	"log"
	"net"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"sync"
	"time"
)

// The keys that start things: apps (Super+W, T, D, V, E, A, P), a
// screenshot of a region (Super+Shift+S), sleep (Super+Z), and the volume,
// microphone and brightness keys. Anything they need that isn't installed
// says so in a notification, with the package that would add it, rather
// than nothing happening.

// appKey is an app a key opens: the first of its commands that's installed,
// or a note naming the package to add.
type appKey struct {
	name     string   // as the note calls it
	commands []string // tried in turn
	terminal bool     // runs in a Crystal window
	pkg      string   // the package that adds it, for the note
}

var (
	appFirefox = appKey{"Firefox", []string{"firefox"}, false, "firefox"}
	appCrystal = appKey{"Crystal", []string{"crystal"}, false, "escapement"}
	// Discord, or Vesktop (Discord with Vencord), which Escapement packages.
	appDiscord = appKey{"Discord", []string{"discord", "vesktop"}, false, "vesktop-bin"}
	appVLC     = appKey{"VLC", []string{"vlc"}, false, "vlc"}
	// Scrape, Escapement's own file manager (or another, if Scrape's gone).
	appFiles  = appKey{"Scrape", []string{"scrape", "thunar", "pcmanfm", "nemo", "dolphin", "yazi"}, false, "escapement"}
	appAniCLI = appKey{"ani-cli", []string{"ani-cli"}, true, "ani-cli"}
	appProton = appKey{"Proton VPN", []string{"protonvpn-app"}, false, "proton-vpn-gtk-app"}
)

// open starts the app, or says what to install.
func (a appKey) open(t *Titanium) {
	for _, c := range a.commands {
		if _, err := exec.LookPath(c); err == nil {
			if a.terminal || c == "yazi" {
				c = "crystal " + c
			}
			spawn(c)
			return
		}
	}
	t.note(a.name+" isn't installed",
		fmt.Sprintf("Add %q to packages(…) in config.star, then make a generation.", a.pkg), nil)
}

// note shows a notification from Titanium itself. action, if given, runs
// when the card is clicked.
func (t *Titanium) note(summary, body string, action func()) {
	c := t.notes.center
	if c == nil {
		log.Printf("%s: %s", summary, body)
		return
	}
	var actions []string
	if action != nil {
		actions = []string{"default", "Open"}
	}
	id := c.Add("Titanium", 0, summary, body, actions, nil, 8000)
	if action != nil {
		if t.notes.actions == nil {
			t.notes.actions = map[uint32]func(){}
		}
		t.notes.actions[id] = action
	}
}

// later runs f on the main loop, from any goroutine (a finished screenshot
// posting its note, say).
func (t *Titanium) later(f func()) {
	t.laterMu.Lock()
	t.laterQ = append(t.laterQ, f)
	t.laterMu.Unlock()
	t.wake()
}

// runLater runs what later queued (main loop).
func (t *Titanium) runLater() {
	t.laterMu.Lock()
	q := t.laterQ
	t.laterQ = nil
	t.laterMu.Unlock()
	for _, f := range q {
		f()
	}
}

// screenshot is Super+Shift+S: choose a region with the pointer (slurp),
// and it's saved in ~/Pictures/Screenshots, copied to the clipboard, and
// announced. With swappy installed, clicking the note opens it there to
// draw on.
func (t *Titanium) screenshot() {
	for _, need := range []string{"grim", "slurp"} {
		if _, err := exec.LookPath(need); err != nil {
			t.note("Screenshots need "+need, fmt.Sprintf("Add %q to packages(…) in config.star, then make a generation.", need), nil)
			return
		}
	}
	go func() {
		region, err := exec.Command("slurp").Output()
		if err != nil {
			return // Esc: no screenshot
		}
		home, _ := os.UserHomeDir()
		dir := filepath.Join(home, "Pictures", "Screenshots")
		os.MkdirAll(dir, 0o755)
		file := filepath.Join(dir, time.Now().Format("Screenshot 2006-01-02 15.04.05.png"))
		if out, err := exec.Command("grim", "-g", strings.TrimSpace(string(region)), file).CombinedOutput(); err != nil {
			t.later(func() { t.note("The screenshot failed", strings.TrimSpace(string(out)), nil) })
			return
		}
		if _, err := exec.LookPath("wl-copy"); err == nil {
			if f, err := os.Open(file); err == nil {
				cp := exec.Command("wl-copy", "--type", "image/png")
				cp.Stdin = f
				cp.Run()
				f.Close()
			}
		}
		t.later(func() {
			var edit func()
			if _, err := exec.LookPath("swappy"); err == nil {
				edit = func() { spawn("swappy -f " + shellQuote(file)) }
			}
			t.note("Screenshot taken", "Saved in Pictures/Screenshots and copied.", edit)
		})
	}()
}

// shellQuote quotes a string for sh.
func shellQuote(s string) string { return "'" + strings.ReplaceAll(s, "'", `'\''`) + "'" }

// media runs a volume or brightness command, or says what's missing (once
// a session, not at every press).
func (t *Titanium) media(command string) {
	prog := strings.Fields(command)[0]
	if _, err := exec.LookPath(prog); err != nil {
		if !t.saidMissing[prog] {
			if t.saidMissing == nil {
				t.saidMissing = map[string]bool{}
			}
			t.saidMissing[prog] = true
			pkg := map[string]string{"wpctl": "wireplumber", "brightnessctl": "brightnessctl"}[prog]
			t.note("The "+map[string]string{"wpctl": "volume", "brightnessctl": "brightness"}[prog]+" keys need "+pkg,
				fmt.Sprintf("Add %q to packages(…) in config.star, then make a generation.", pkg), nil)
		}
		return
	}
	spawn(command)
}

// The volume, microphone and brightness commands: PipeWire's wpctl (5% a
// press, never past 100%), and brightnessctl.
const (
	volumeUp       = "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"
	volumeDown     = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"
	volumeMute     = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
	micMute        = "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"
	brightnessUp   = "brightnessctl -q set 5%+"
	brightnessDown = "brightnessctl -q set 5%-"
)

// powerSocket is where the init takes sleep requests (internal/initd).
const powerSocket = "/run/escapement/power.sock"

// sleepNow is Super+Z: lock, then ask the init to put the machine to sleep.
func (t *Titanium) sleepNow() {
	lockScreen()
	go func() {
		time.Sleep(time.Second) // the lock screen up first
		reply, err := askPower("sleep")
		if err == nil && strings.HasPrefix(reply, "error") {
			err = fmt.Errorf("%s", strings.TrimPrefix(reply, "error: "))
		}
		if err != nil {
			t.later(func() { t.note("Can't sleep", err.Error(), nil) })
		}
	}()
}

// hibernateNow is Super+Shift+Z, and Hibernate in Controls: lock, then
// ask the init to save everything to swap and turn the machine off. It
// comes back as it was, the lock screen first.
func (t *Titanium) hibernateNow() {
	lockScreen()
	go func() {
		time.Sleep(time.Second) // the lock screen up first
		reply, err := askPower("hibernate")
		if err == nil && strings.HasPrefix(reply, "error") {
			err = fmt.Errorf("%s", strings.TrimPrefix(strings.TrimSpace(reply), "error: "))
		}
		if err != nil {
			t.later(func() { t.note("Can't hibernate", err.Error(), nil) })
		}
	}()
}

// askPower sends one request to the init's power socket.
func askPower(req string) (string, error) {
	c, err := net.DialTimeout("unix", powerSocket, 2*time.Second)
	if err != nil {
		return "", err
	}
	defer c.Close()
	fmt.Fprintln(c, req)
	line, _ := bufio.NewReader(c).ReadString('\n')
	return strings.TrimSpace(line), nil
}

// lockOnLid locks the screen when the lid closes, whatever the lid then
// does (the init sleeps the machine, per power(lid = …), a moment later).
func lockOnLid() {
	files, _ := filepath.Glob("/proc/acpi/button/lid/*/state")
	if len(files) == 0 {
		return
	}
	wasOpen := true
	for range time.Tick(time.Second) {
		b, err := os.ReadFile(files[0])
		open := err != nil || !strings.Contains(string(b), "closed")
		if wasOpen && !open {
			lockScreen()
		}
		wasOpen = open
	}
}

// laterQueue is later's queue (a field of Titanium).
type laterQueue struct {
	laterMu sync.Mutex
	laterQ  []func()
}
