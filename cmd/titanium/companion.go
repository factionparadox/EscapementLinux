package main

import (
	"encoding/json"

	"github.com/godbus/dbus/v5"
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
	t.serveNotices()
}

// serveNotices answers programs telling the companion about a moment (see
// companion.Notice): Jewel's saves, for now. It's on the session bus; with
// no bus, the companion just doesn't hear about them.
func (t *Titanium) serveNotices() {
	conn, err := dbus.ConnectSessionBus()
	if err != nil {
		return
	}
	if r, err := conn.RequestName(companion.BusName, dbus.NameFlagDoNotQueue); err != nil || r != dbus.RequestNameReplyPrimaryOwner {
		conn.Close()
		return
	}
	notice := func(event, detail string) *dbus.Error {
		// Handled on the main loop, where the companion's state lives.
		t.later(func() {
			if t.pet.Notice(time.Now(), event, detail) {
				t.statusChanged = true
				if err := t.pet.Save(); err != nil {
					log.Printf("can't save the companion: %v", err)
				}
				t.wm.ManageDirty()
			}
		})
		return nil
	}
	if err := conn.ExportMethodTable(map[string]any{"Notice": notice}, companion.BusPath, companion.BusIface); err != nil {
		log.Printf("the companion can't take notices: %v", err)
	}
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
