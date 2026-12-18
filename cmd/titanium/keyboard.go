package main

import (
	"bytes"
	"log"
	"os"
	"os/exec"
	"path/filepath"
	"strings"

	"golang.org/x/sys/unix"

	"github.com/factionparadox/EscapementLinux/internal/titanium/river"
)

// Changing the keyboard layout while running, for every keyboard:
// river's xkb config protocol takes a whole new keymap, which xkbcommon's
// own compiler (xkbcli, from libxkbcommon, which river needs anyway)
// makes from a layout name.
//
// The installer on the live image uses it: as a language is chosen, the
// keyboard follows, so the password typed for the new system is typed on
// the layout it will be typed on afterwards. The installer runs as root
// and writes the layout to KeyboardRequest; Titanium, watching the
// folder, applies it. (It's a file rather than a message on the session
// bus because root, through doas, isn't on the person's session bus.)

// KeyboardRequest is where a layout to switch to is written ("gb", or
// "gb,us" for two, switched between with Alt+Shift).
const KeyboardRequest = "/run/escapement/keyboard-now"

// keyboards is river's xkb config and the keyboards it reports.
type keyboards struct {
	config *river.XkbConfig
	list   []*river.XkbKeyboard
}

// bindKeyboards starts listening for keyboards (registry: river_xkb_config_v1).
func (t *Titanium) bindKeyboards(c *river.XkbConfig) {
	t.kbd.config = c
	c.SetXkbKeyboardHandler(func(e river.XkbConfigXkbKeyboardEvent) {
		k := e.Id
		t.kbd.list = append(t.kbd.list, k)
		k.SetRemovedHandler(func(river.XkbKeyboardRemovedEvent) {
			for i, x := range t.kbd.list {
				if x == k {
					t.kbd.list = append(t.kbd.list[:i], t.kbd.list[i+1:]...)
					break
				}
			}
			k.Destroy()
		})
	})
}

// setLayout gives every keyboard the layout (or layouts, comma-separated).
func (t *Titanium) setLayout(layout string) {
	if t.kbd.config == nil {
		log.Printf("can't change the keyboard: river has no xkb config")
		return
	}
	args := []string{"compile-keymap", "--layout", layout}
	if strings.Contains(layout, ",") {
		args = append(args, "--options", "grp:alt_shift_toggle")
	}
	text, err := exec.Command("xkbcli", args...).Output()
	if err != nil || !bytes.HasPrefix(bytes.TrimSpace(text), []byte("xkb_keymap")) {
		log.Printf("can't make a keymap for %q: %v", layout, err)
		return
	}
	// The keymap goes to river as a file in memory, ending in a NUL.
	fd, err := unix.MemfdCreate("keymap", unix.MFD_CLOEXEC)
	if err != nil {
		log.Print(err)
		return
	}
	defer unix.Close(fd)
	if _, err := unix.Write(fd, append(text, 0)); err != nil {
		log.Print(err)
		return
	}
	km, err := t.kbd.config.CreateKeymap(fd, 1) // 1: text_v1
	if err != nil {
		log.Print(err)
		return
	}
	km.SetSuccessHandler(func(river.XkbKeymapSuccessEvent) {
		for _, k := range t.kbd.list {
			k.SetKeymap(km)
		}
		km.Destroy()
		log.Printf("keyboard: %s", layout)
	})
	km.SetFailureHandler(func(e river.XkbKeymapFailureEvent) {
		log.Printf("river refused the keymap for %q: %s", layout, e.ErrorMsg)
		km.Destroy()
	})
}

// watchKeyboardRequests applies each layout written to KeyboardRequest.
func (t *Titanium) watchKeyboardRequests() {
	dir := filepath.Dir(KeyboardRequest)
	fd, err := unix.InotifyInit1(unix.IN_CLOEXEC)
	if err != nil {
		return
	}
	if _, err := unix.InotifyAddWatch(fd, dir, unix.IN_CLOSE_WRITE|unix.IN_MOVED_TO); err != nil {
		unix.Close(fd)
		return // no /run/escapement: nothing will ask
	}
	go func() {
		buf := make([]byte, 4096)
		for {
			n, err := unix.Read(fd, buf)
			if err != nil || n <= 0 {
				return
			}
			b, err := os.ReadFile(KeyboardRequest)
			if err != nil {
				continue
			}
			layout := strings.TrimSpace(string(b))
			if layout == "" {
				continue
			}
			t.later(func() { t.setLayout(layout) })
		}
	}()
}
