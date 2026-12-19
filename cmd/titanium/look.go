package main

import (
	"log"

	"github.com/factionparadox/EscapementLinux/internal/titanium/draw"
	"github.com/factionparadox/EscapementLinux/internal/titanium/portal"
)

// The look: config.star's desktop(look = look(mode, accent)). Titanium
// draws in it, and serves it to every other program through the desktop
// portal (internal/titanium/portal), so Crystal, Scrape, the lock screen,
// GTK and Qt programs, and Firefox go light or dark with it, and change
// at once when Settings changes it.

// startLook sets the palette from the config and starts serving it.
func (t *Titanium) startLook() {
	draw.ApplyLook(t.cfg.Look.Mode, t.cfg.Look.Accent)
	keepAppLook(t.cfg.Look.Mode)
	p, err := portal.Serve(t.lookNow())
	if err != nil {
		// Programs then just keep their own default (light).
		log.Printf("can't serve the desktop portal: %v", err)
		return
	}
	t.portal = p
}

// lookNow is the look in use, as the portal serves it.
func (t *Titanium) lookNow() portal.Look {
	mode := "light"
	if draw.Dark {
		mode = "dark"
	}
	return portal.Look{Mode: mode, Accent: t.cfg.Look.Accent}
}

// setLook changes the look now (Settings): the palette, everything of
// Titanium's drawn again, and every program told.
func (t *Titanium) setLook(mode string) {
	t.cfg.Look.Mode = mode
	draw.ApplyLook(mode, t.cfg.Look.Accent)
	keepAppLook(mode)
	if t.portal != nil {
		t.portal.Set(t.lookNow())
	}
	// Everything Titanium draws: the bar, minimap and background, the
	// title bars (their key holds the look), and whatever panel is open.
	t.statusChanged = true
	if t.shell != nil {
		t.shell.bgW = 0
	}
	t.search.dirty, t.settings.dirty, t.panel.dirty, t.notes.dirty = true, true, true, true
	if t.wm != nil {
		t.wm.ManageDirty()
	}
}
