package main

import (
	"fmt"
	"log"
	"time"

	"golang.org/x/sys/unix"

	"github.com/factionparadox/EscapementLinux/internal/titanium/draw"
	"github.com/factionparadox/EscapementLinux/internal/titanium/notify"
	"github.com/factionparadox/EscapementLinux/internal/titanium/river"
)

// notes is the notification stack: the service on the session bus, the
// surface the cards are drawn on, and a pipe the service's goroutines use
// to wake the main loop, which alone may touch Wayland.
type notes struct {
	center  *notify.Center
	surface *surface
	rows    [][2]int // each card's top and bottom on the surface, in points
	shown   []notify.Notification
	dirty   bool
	actions map[uint32]func() // Titanium's own notes' click actions
}

// mostNotes is how many cards show at once; older ones wait their turn.
const mostNotes = 4

// startNotes claims the notification service. Without a session bus (no
// dbus-run-session), Titanium runs without notifications rather than not
// at all.
func (t *Titanium) startNotes() {
	t.notes.center = notify.NewCenter(t.wake)
	if err := t.notes.center.Serve(); err != nil {
		log.Printf("no notifications: %v", err)
		t.notes.center = nil
	}
}

// makeWake makes the pipe other goroutines (the notification service, the
// companion's voice) wake the main loop with: it polls the read end along
// with the Wayland socket.
func (t *Titanium) makeWake() {
	var p [2]int
	if err := unix.Pipe2(p[:], unix.O_NONBLOCK|unix.O_CLOEXEC); err != nil {
		log.Fatal(err)
	}
	t.wakeR, t.wakeW = p[0], p[1]
}

// wake wakes the main loop, from any goroutine.
func (t *Titanium) wake() {
	unix.Write(t.wakeW, []byte{1}) // a full pipe already means "wake"
}

// woken empties the wake pipe after the main loop saw it readable, takes
// in what changed, and asks for a frame to draw it in.
func (t *Titanium) woken() {
	var buf [64]byte
	for {
		if n, _ := unix.Read(t.wakeR, buf[:]); n <= 0 {
			break
		}
	}
	t.notes.dirty = true
	t.takeReply()
	t.runLater()
	t.wm.ManageDirty()
}

// placeNotes draws the stack if it changed and puts it under the bar at
// the screen's right, over everything but the search. Runs in a render step.
func (t *Titanium) placeNotes() {
	n := &t.notes
	if n.center == nil {
		return
	}
	if n.surface == nil {
		n.surface = newSurface(t)
	}
	if n.dirty {
		n.dirty = false
		all := n.center.Showing()
		if len(all) > mostNotes {
			all = all[:mostNotes]
		}
		n.shown = all
		if len(all) == 0 {
			n.surface.clear()
			n.rows = nil
		} else {
			var cards []draw.Note
			for _, x := range all {
				cards = append(cards, draw.Note{App: x.App, When: ago(x.Arrived), Summary: x.Summary,
					Body: x.Body, Urgent: x.Urgency == notify.Critical})
			}
			var c *draw.Canvas
			c, n.rows = draw.Notes(t.scale, t.fonts, cards)
			n.surface.paint(t, c)
		}
	}
	n.surface.node.SetPosition(int32(t.outW-draw.NotesMargin-draw.NotesWidth), notesTop)
	n.surface.node.PlaceTop()
}

// notesTop is where the stack starts: under the bar.
const notesTop = draw.BarTop + draw.BarHeight + 14

// ago says how long ago something arrived, as the cards show it.
func ago(when time.Time) string {
	d := time.Since(when)
	switch {
	case d < time.Minute:
		return "now"
	case d < time.Hour:
		return fmt.Sprintf("%d min", int(d.Minutes()))
	default:
		return when.Format("15:04")
	}
}

// clickNotes handles a click on the stack, at y points down the screen:
// the card there does its default action if it has one, or goes.
func (t *Titanium) clickNotes(y int) {
	n := &t.notes
	for i, r := range n.rows {
		if y-notesTop >= r[0] && y-notesTop < r[1] && i < len(n.shown) {
			x := n.shown[i]
			if f := n.actions[x.ID]; f != nil {
				delete(n.actions, x.ID)
				n.center.Close(x.ID, notify.Dismissed)
				f()
				return
			}
			if x.HasAction("default") {
				n.center.Invoke(x.ID, "default")
			} else {
				n.center.Close(x.ID, notify.Dismissed)
			}
			return
		}
	}
}

// dismissNewest closes the top card (Super+N).
func (t *Titanium) dismissNewest() {
	if t.notes.center == nil {
		return
	}
	if all := t.notes.center.Showing(); len(all) > 0 {
		t.notes.center.Close(all[0].ID, notify.Dismissed)
	}
}

// watchClicks records where the pointer is and sends clicks on the stack
// to it.
func (t *Titanium) watchClicks(s *river.Seat) {
	s.SetPointerPositionHandler(func(e river.SeatPointerPositionEvent) { t.pointerX, t.pointerY = int(e.X), int(e.Y) })
	s.SetShellSurfaceInteractionHandler(func(e river.SeatShellSurfaceInteractionEvent) {
		if t.settings.surface != nil && e.ShellSurface == t.settings.surface.shell {
			t.clickSettings(t.pointerX, t.pointerY)
			return
		}
		if t.overview.surface != nil && e.ShellSurface == t.overview.surface.shell {
			t.clickOverview(t.pointerX, t.pointerY)
			return
		}
		if t.controls.surface != nil && t.controls.open && e.ShellSurface == t.controls.surface.shell {
			t.clickControls(t.pointerX, t.pointerY)
			return
		}
		// The bar's control block opens and shuts the panel.
		if t.shell != nil && e.ShellSurface == t.shell.bar.shell {
			if float64(t.pointerX-draw.BarInset) < t.shell.controlsW {
				t.toggleControls()
				t.wm.ManageDirty()
			}
			return
		}
		if t.notes.surface != nil && e.ShellSurface == t.notes.surface.shell {
			t.clickNotes(t.pointerY)
		}
	})
}
