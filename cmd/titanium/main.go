// titanium is Escapement's desktop: the window manager for river, and the
// bar and minimap it draws over the plane.
//
// river is the compositor (it puts pixels on the screen and talks to
// programs), and since river 0.4 it leaves every decision about windows to
// a separate program speaking the river-window-management-v1 protocol.
// titanium is that program. It is started by the session (`river -c
// titanium`, see titanium-session) and keeps the plane (internal/titanium/
// plane): one grid of cells, no workspaces, scrolled to follow focus.
//
// The protocol works in two kinds of step. In a manage step river reports
// what changed (new windows, closed ones, key presses already queued) and
// titanium answers with what should happen (sizes, focus). In a render step
// river reports window sizes and titanium says where everything goes and
// how it's drawn. All of titanium's work happens in those two handlers;
// everything else only records events and asks river for a manage step.
package main

import (
	"fmt"
	"log"
	"os"
	"time"

	"golang.org/x/sys/unix"

	"github.com/factionparadox/EscapementLinux/internal/titanium/draw"
	"github.com/factionparadox/EscapementLinux/internal/titanium/river"
	"github.com/factionparadox/EscapementLinux/internal/titanium/shm"
	"github.com/factionparadox/EscapementLinux/internal/titanium/wl"
	"github.com/factionparadox/EscapementLinux/internal/titanium/wp"
)

func main() {
	log.SetFlags(0)
	log.SetPrefix("titanium: ")

	cfg := readDesktopConfig("/etc/escapement/desktop.json")
	fonts, err := draw.LoadFonts()
	if err != nil {
		log.Fatalf("can't load the system typeface: %v", err)
	}

	display, err := wl.Connect("")
	if err != nil {
		log.Fatalf("can't reach river: %v", err)
	}
	// A protocol error ends the connection; say what river objected to,
	// rather than only that the connection closed.
	display.SetErrorHandler(func(e wl.DisplayErrorEvent) {
		log.Fatalf("river refused a request: object %T#%d, error %d: %s", e.ObjectId, e.ObjectId.ID(), e.Code, e.Message)
	})
	t := newTitanium(display, cfg, fonts)
	if err := t.bindGlobals(); err != nil {
		log.Fatal(err)
	}
	t.makeWake()
	t.startLook()
	t.watchKeyboardRequests()
	t.startNotes()
	t.startCompanion()
	t.startVoice()
	go lockOnLid()
	go t.watchControls() // the battery, Wi-Fi and the rest, for the bar and Controls
	// A new session starts with a terminal open rather than a bare plane;
	// on the live image, with the installer (live.go).
	if t.cfg.Live {
		t.startLive()
	} else {
		spawn("crystal")
	}
	if err := t.run(); err != nil {
		log.Fatal(err)
	}
}

// bindGlobals finds the compositor's interfaces titanium needs and binds
// them, then waits for river to send the outputs and seats it has.
func (t *Titanium) bindGlobals() error {
	reg, err := t.display.GetRegistry()
	if err != nil {
		return err
	}
	ctx := t.display.Context()
	reg.SetGlobalHandler(func(e wl.RegistryGlobalEvent) {
		if debugFocus {
			log.Printf("global %s v%d", e.Interface, e.Version)
		}
		switch e.Interface {
		case "wl_compositor":
			t.compositor = wl.NewCompositor(ctx)
			reg.Bind(e.Name, e.Interface, min(e.Version, 4), t.compositor)
		case "wl_shm":
			t.shm = wl.NewShm(ctx)
			reg.Bind(e.Name, e.Interface, 1, t.shm)
			shm.Watch(t.shm) // which pixel layouts it takes (shm.Show)
		case "river_window_manager_v1":
			t.wm = river.NewWindowManager(ctx)
			reg.Bind(e.Name, e.Interface, min(e.Version, 3), t.wm)
			t.listen()
		case "wl_seat":
			// The keyboard, for typing into the search. (river's seats,
			// below, are for focus and bindings; this is the same seat
			// as programs see it.)
			seat := wl.NewSeat(ctx)
			reg.Bind(e.Name, e.Interface, min(e.Version, 5), seat)
			t.watchSeat(seat)
			t.wlSeat = seat
		case "ext_idle_notifier_v1":
			t.idle = wp.NewIdleNotifier(ctx)
			reg.Bind(e.Name, e.Interface, 1, t.idle)
		case "wp_viewporter":
			t.viewporter = wp.NewViewporter(ctx)
			reg.Bind(e.Name, e.Interface, 1, t.viewporter)
		case "wp_fractional_scale_manager_v1":
			t.fractional = wp.NewFractionalScaleManager(ctx)
			reg.Bind(e.Name, e.Interface, 1, t.fractional)
		case "zwlr_output_manager_v1":
			m := wp.NewOutputManager(ctx)
			reg.Bind(e.Name, e.Interface, min(e.Version, 4), m)
			t.watchOutputs(m)
		case "river_xkb_config_v1":
			c := river.NewXkbConfig(ctx)
			reg.Bind(e.Name, e.Interface, min(e.Version, 3), c)
			t.bindKeyboards(c)
		case "river_xkb_bindings_v1":
			t.xkb = river.NewXkbBindings(ctx)
			reg.Bind(e.Name, e.Interface, min(e.Version, 1), t.xkb)
		}
	})
	if err := t.display.RoundTrip(); err != nil {
		return err
	}
	if t.idle != nil && t.wlSeat != nil {
		t.lockWhenIdle(t.idle, t.wlSeat)
		t.dimWhenIdle()
		t.watchIdle(t.idle, t.wlSeat)
	}
	switch {
	case t.wm == nil:
		return fmt.Errorf("this compositor isn't river 0.4 or later (no river_window_manager_v1)")
	case t.compositor == nil || t.shm == nil:
		return fmt.Errorf("the compositor has no wl_compositor or wl_shm")
	}
	return nil
}

// run is the main loop: dispatch Wayland events, and once a minute (on the
// minute) ask for a new frame so the bar's clock and battery stay current.
func (t *Titanium) run() error {
	ctx := t.display.Context()
	fd := ctx.Fd()
	if fd < 0 {
		return fmt.Errorf("can't get the Wayland socket's descriptor")
	}
	// The minute the bar last showed; when the clock passes into the
	// next, the bar is redrawn, however the loop woke up.
	shown := time.Now().Truncate(time.Minute)
	for !t.quit {
		now := time.Now()
		if m := now.Truncate(time.Minute); m.After(shown) {
			shown = m
			t.companionTick()
			if t.panel.voice != nil {
				t.panel.voice.Rest(false) // asleep again after its quiet spell
			}
			t.statusChanged = true
			t.wm.ManageDirty()
		}
		// Wake for the next minute, or sooner for a notification's time
		// running out (Expire closes any that have, and says when the
		// next one will).
		until := shown.Add(time.Minute)
		if t.notes.center != nil {
			if next := t.notes.center.Expire(); !next.IsZero() && next.Before(until) {
				until = next
			}
		}
		wait := int(time.Until(until).Milliseconds()) + 1
		fds := []unix.PollFd{{Fd: int32(fd), Events: unix.POLLIN}, {Fd: int32(t.wakeR), Events: unix.POLLIN}}
		n, err := unix.Poll(fds, max(wait, 0))
		if err != nil && err != unix.EINTR {
			return err
		}
		if fds[1].Revents&unix.POLLIN != 0 {
			t.woken()
		}
		if n > 0 && fds[0].Revents&unix.POLLIN != 0 {
			if err := ctx.Dispatch(); err != nil {
				return err
			}
		} else if fds[0].Revents != 0 {
			return fmt.Errorf("the connection to river failed (poll: %#x)", fds[0].Revents)
		}
	}
	return nil
}

func init() {
	if len(os.Args) > 1 && (os.Args[1] == "-h" || os.Args[1] == "--help") {
		fmt.Println("titanium: Escapement's desktop. Run by river: river -c titanium")
		os.Exit(0)
	}
}
