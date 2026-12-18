package main

import (
	"encoding/json"
	"log"
	"os"
	"time"

	"github.com/factionparadox/EscapementLinux/internal/titanium/companion"
	"github.com/factionparadox/EscapementLinux/internal/titanium/sysinfo"
	"github.com/factionparadox/EscapementLinux/internal/titanium/wl"
	"github.com/factionparadox/EscapementLinux/internal/titanium/wp"
)

// The companion lives in the minimap and at the end of the bar. Each
// minute titanium tells it what was going on, and it grows from that
// (internal/titanium/companion). Its life is saved in the person's state
// folder, so it carries on across logins, and across generations.

// companionOn reports whether config.star's companion(enable = …) is on,
// from the companion.json wind writes.
func companionOn() bool {
	b, err := os.ReadFile("/etc/escapement/companion.json")
	if err != nil {
		return false
	}
	var c struct {
		Enable bool `json:"enable"`
	}
	json.Unmarshal(b, &c)
	return c.Enable
}

// startCompanion loads the companion's life (it hatches at its first
// minute if there's none yet).
func (t *Titanium) startCompanion() {
	if !companionOn() {
		return
	}
	t.petOn = true
	t.pet, _ = companion.Load()
	t.companionTick()
}

// companionTick gives the companion this minute, saves its life, and
// redraws it if its form or its words changed.
func (t *Titanium) companionTick() {
	if !t.petOn {
		return
	}
	a := companion.Activity{Generation: sysinfo.Generation(), Idle: t.idleNow}
	if w := t.windows[t.plane.Focused()]; w != nil {
		a.App, a.Title = w.appID, w.title
	}
	if t.pet.Tick(time.Now(), a) {
		t.statusChanged = true
	}
	if err := t.pet.Save(); err != nil {
		log.Printf("can't save the companion: %v", err)
	}
}

// watchIdle notes whether anyone's at the machine (nothing touched for two
// minutes counts as away), for the companion.
func (t *Titanium) watchIdle(n *wp.IdleNotifier, seat *wl.Seat) {
	idle, err := n.GetIdleNotification(2*60*1000, seat)
	if err != nil {
		return
	}
	idle.SetIdledHandler(func(wp.IdleNotificationIdledEvent) { t.idleNow = true })
	idle.SetResumedHandler(func(wp.IdleNotificationResumedEvent) { t.idleNow = false })
}

// petForm is the companion's form for the bar and minimap to draw: none
// while it's turned off.
func (t *Titanium) petForm() string {
	if !t.petOn {
		return ""
	}
	return t.pet.Form
}
