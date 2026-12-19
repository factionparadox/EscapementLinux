package main

import (
	"log"
	"os"
	"os/exec"
	"path/filepath"
	"strconv"
	"strings"
	"time"

	"github.com/factionparadox/EscapementLinux/internal/titanium/wp"
)

// Dimming: config.star's power(dim_after = "5m"). Left alone that long,
// the screen's backlight goes down to a third (never below a twentieth,
// so it's never black); the first touch of the keyboard or the pointer
// brings it back as it was. It's a warning before lock_after, and saves
// the battery while you read.
//
// The backlight is read from /sys/class/backlight and set with
// brightnessctl, as the brightness keys set it. A machine with no
// backlight (a desktop's monitor, a VM) doesn't dim.

// dimmer is the state of dimming.
type dimmer struct {
	idle     *wp.IdleNotification // remade when dim_after changes
	dimmed   bool
	away     bool // idle for dim_after (whether or not anything dimmed)
	before   int  // the brightness before dimming, to go back to
	dimmedTo int  // what dimming set, to tell whether someone changed it since
}

// dimWhenIdle asks river to say when the seat has been idle for dim_after,
// and dims then; resuming undims.
func (t *Titanium) dimWhenIdle() {
	if t.idle == nil || t.wlSeat == nil {
		return
	}
	if t.dim.idle != nil {
		t.dim.idle.Destroy()
		t.dim.idle, t.dim.away = nil, false
	}
	d, err := time.ParseDuration(t.cfg.DimAfter)
	if err != nil || d <= 0 {
		return // never dims
	}
	idle, err := t.idle.GetIdleNotification(uint32(d.Milliseconds()), t.wlSeat)
	if err != nil {
		log.Print(err)
		return
	}
	// Away, the wallpaper stops too (even where there's no backlight).
	idle.SetIdledHandler(func(wp.IdleNotificationIdledEvent) {
		t.dim.away = true
		t.dimNow()
		t.paceWallpaper()
	})
	idle.SetResumedHandler(func(wp.IdleNotificationResumedEvent) {
		t.dim.away = false
		t.undim()
		t.paceWallpaper()
	})
	t.dim.idle = idle
}

// dimNow lowers the backlight, remembering where it was.
func (t *Titanium) dimNow() {
	cur, max, ok := backlight()
	if !ok || t.dim.dimmed {
		return
	}
	to, ok := dimTarget(cur, max)
	if !ok {
		return // already that dim
	}
	if setBrightness(to) {
		t.dim.dimmed, t.dim.before, t.dim.dimmedTo = true, cur, to
	}
}

// dimTarget is how far to dim from cur: a third, but never below a
// twentieth of max. ok is false if that isn't dimmer than cur. The
// installer's Go lesson reads and runs this function (internal/tui/
// gorun.go has a copy): keep the two in step.
func dimTarget(cur, max int) (to int, ok bool) {
	to = cur / 3
	if floor := max / 20; to < floor {
		to = floor
	}
	return to, to < cur
}

// undim puts the backlight back, unless it's been changed since dimming
// (someone pressed a brightness key: theirs stands).
func (t *Titanium) undim() {
	if !t.dim.dimmed {
		return
	}
	t.dim.dimmed = false
	if cur, _, ok := backlight(); ok && cur == t.dim.dimmedTo {
		setBrightness(t.dim.before)
	}
}

// backlight reads the first backlight's brightness and its most.
func backlight() (cur, max int, ok bool) {
	dirs, _ := filepath.Glob("/sys/class/backlight/*")
	for _, d := range dirs {
		c, err1 := readInt(filepath.Join(d, "brightness"))
		m, err2 := readInt(filepath.Join(d, "max_brightness"))
		if err1 == nil && err2 == nil && m > 0 {
			return c, m, true
		}
	}
	return 0, 0, false
}

func readInt(path string) (int, error) {
	b, err := os.ReadFile(path)
	if err != nil {
		return 0, err
	}
	return strconv.Atoi(strings.TrimSpace(string(b)))
}

// setBrightness sets the backlight to a raw value with brightnessctl.
func setBrightness(v int) bool {
	if err := exec.Command("brightnessctl", "-q", "set", strconv.Itoa(v)).Run(); err != nil {
		log.Printf("can't dim: %v", err)
		return false
	}
	return true
}
