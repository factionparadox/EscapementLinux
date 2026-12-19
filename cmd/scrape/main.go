// Scrape is Escapement's file manager: a skylark's nest is a scrape in the
// ground, so in Scrape folders are nests, files are eggs, the files picked
// out are a clutch, and the bin is Shells (see internal/scrape).
//
// It's an ordinary Wayland window (xdg-shell), drawn by Titanium's own
// drawing code so it looks like part of the desktop, and read with
// Titanium's keyboard map reader, so it needs no toolkit and no C
// libraries. Titanium draws its title bar.
//
//	scrape [nest]   open Scrape in a nest (the home nest if none given)
package main

import (
	"log"
	"os"
	"path/filepath"
	"strings"
	"time"

	"golang.org/x/sys/unix"

	"github.com/factionparadox/EscapementLinux/internal/scrape"
	"github.com/factionparadox/EscapementLinux/internal/titanium/draw"
	"github.com/factionparadox/EscapementLinux/internal/titanium/portal"
	"github.com/factionparadox/EscapementLinux/internal/titanium/shm"
	"github.com/factionparadox/EscapementLinux/internal/titanium/wl"
	"github.com/factionparadox/EscapementLinux/internal/titanium/wp"
	"github.com/factionparadox/EscapementLinux/internal/titanium/xdg"
	"github.com/factionparadox/EscapementLinux/internal/titanium/xkb"
)

// app is Scrape's window and everything in it.
type app struct {
	// The Wayland side.
	display     *wl.Display
	compositor  *wl.Compositor
	shm         *wl.Shm
	wmBase      *xdg.WmBase
	viewporter  *wp.Viewporter
	fractional  *wp.FractionalScaleManager
	decorations *xdg.DecorationManager

	surf     *wl.Surface
	xsurf    *xdg.Surface
	top      *xdg.Toplevel
	viewport *wp.Viewport
	w, h     int     // the window's size in points
	nextW    int     // the size the next configure settles on
	nextH    int     //
	scale    float64 // from fractional scale (1 without it)
	ready    bool    // configured: drawing may start
	closed   bool    // the window was asked to close
	dirty    bool    // something changed: draw again

	fonts *draw.Fonts

	// The keyboard: its map, the modifiers held, and key repeat (the
	// compositor says how fast; holding a key repeats it).
	keymap      *xkb.Keymap
	mods        uint32
	repeatRate  int // repeats a second (0: none)
	repeatDelay time.Duration
	held        uint32    // the key held down, or 0
	nextRepeat  time.Time // when it repeats next

	// The pointer: where it is, and the last click, for double clicks.
	px, py    float64
	lastClick time.Time
	lastRow   int
	hits      []scrape.Hit

	files // what's shown, and what's being done (state.go)

	// Wakes the loop from other goroutines (a job's progress, its end).
	wakeR, wakeW int
	later        chan func()

	// Watches the nest shown, so changes made elsewhere show at once.
	notify, watch int
	reloadAt      time.Time // a change was seen: reload then (zero: none)
}

func main() {
	log.SetFlags(0)
	log.SetPrefix("scrape: ")

	a := &app{scale: 1, nextW: 1040, nextH: 680, later: make(chan func(), 256), watch: -1}
	var err error
	if a.fonts, err = draw.LoadFonts(); err != nil {
		log.Fatal(err)
	}
	start, _ := os.UserHomeDir()
	if len(os.Args) > 1 {
		if abs, err := filepath.Abs(os.Args[1]); err == nil {
			start = abs
		}
	}
	a.initFiles(start)
	a.makeWake()
	// Titanium's look, light or dark, and following it when Settings
	// changes it: ApplyLook on the loop, then everything drawn again.
	portal.Apply()
	portal.Watch(func(l portal.Look) { a.soon(func() { draw.ApplyLook(l.Mode, l.Accent) }) })
	a.notify, _ = unix.InotifyInit1(unix.IN_NONBLOCK | unix.IN_CLOEXEC)

	if a.display, err = wl.Connect(""); err != nil {
		log.Fatal(err)
	}
	a.display.SetErrorHandler(func(e wl.DisplayErrorEvent) {
		log.Fatalf("the compositor refused a request: %T#%d, error %d: %s", e.ObjectId, e.ObjectId.ID(), e.Code, e.Message)
	})
	a.bind()
	if a.wmBase == nil || a.compositor == nil || a.shm == nil {
		log.Fatal("the compositor has no xdg-shell, so Scrape can't open a window")
	}
	a.makeWindow()
	a.goTo(a.dir, "")
	a.run()
}

// bind finds the compositor's globals.
func (a *app) bind() {
	reg, err := a.display.GetRegistry()
	if err != nil {
		log.Fatal(err)
	}
	ctx := a.display.Context()
	reg.SetGlobalHandler(func(e wl.RegistryGlobalEvent) {
		switch e.Interface {
		case "wl_compositor":
			a.compositor = wl.NewCompositor(ctx)
			reg.Bind(e.Name, e.Interface, min(e.Version, 4), a.compositor)
		case "wl_shm":
			a.shm = wl.NewShm(ctx)
			reg.Bind(e.Name, e.Interface, 1, a.shm)
			shm.Watch(a.shm) // which pixel layouts it takes (shm.Show)
		case "wl_seat":
			seat := wl.NewSeat(ctx)
			reg.Bind(e.Name, e.Interface, min(e.Version, 5), seat)
			a.watchSeat(seat)
		case "xdg_wm_base":
			a.wmBase = xdg.NewWmBase(ctx)
			reg.Bind(e.Name, e.Interface, min(e.Version, 2), a.wmBase)
			a.wmBase.SetPingHandler(func(e xdg.WmBasePingEvent) { a.wmBase.Pong(e.Serial) })
		case "zxdg_decoration_manager_v1":
			a.decorations = xdg.NewDecorationManager(ctx)
			reg.Bind(e.Name, e.Interface, 1, a.decorations)
		case "wp_viewporter":
			a.viewporter = wp.NewViewporter(ctx)
			reg.Bind(e.Name, e.Interface, 1, a.viewporter)
		case "wp_fractional_scale_manager_v1":
			a.fractional = wp.NewFractionalScaleManager(ctx)
			reg.Bind(e.Name, e.Interface, 1, a.fractional)
		}
	})
	if err := a.display.RoundTrip(); err != nil {
		log.Fatal(err)
	}
}

// makeWindow makes the window: a surface, its xdg role, a title, and its
// decorations left to the compositor (Titanium draws a title bar on every
// window itself).
func (a *app) makeWindow() {
	var err error
	if a.surf, err = a.compositor.CreateSurface(); err != nil {
		log.Fatal(err)
	}
	if a.viewporter != nil {
		a.viewport, _ = a.viewporter.GetViewport(a.surf)
	}
	if a.fractional != nil {
		if fs, err := a.fractional.GetFractionalScale(a.surf); err == nil {
			fs.SetPreferredScaleHandler(func(e wp.FractionalScalePreferredScaleEvent) {
				a.scale = float64(e.Scale) / 120
				a.dirty = true
			})
		}
	}
	if a.xsurf, err = a.wmBase.GetXdgSurface(a.surf); err != nil {
		log.Fatal(err)
	}
	if a.top, err = a.xsurf.GetToplevel(); err != nil {
		log.Fatal(err)
	}
	a.top.SetAppId("scrape")
	a.top.SetTitle("Scrape")
	a.top.SetMinSize(560, 400)
	if a.decorations != nil {
		if d, err := a.decorations.GetToplevelDecoration(a.top); err == nil {
			d.SetMode(2) // server side
		}
	}
	a.top.SetConfigureHandler(func(e xdg.ToplevelConfigureEvent) {
		if e.Width > 0 && e.Height > 0 {
			a.nextW, a.nextH = int(e.Width), int(e.Height)
		}
	})
	a.top.SetCloseHandler(func(xdg.ToplevelCloseEvent) { a.closed = true })
	a.xsurf.SetConfigureHandler(func(e xdg.SurfaceConfigureEvent) {
		a.xsurf.AckConfigure(e.Serial)
		a.w, a.h = a.nextW, a.nextH
		a.ready, a.dirty = true, true
	})
	a.surf.Commit() // the first commit, with no buffer, asks for a configure
}

// draw paints the window as it is now.
func (a *app) draw() {
	if !a.ready || a.w == 0 {
		return
	}
	a.dirty = false
	a.keepCursorInView()
	c, hits := scrape.View(a.w, a.h, a.scale, a.fonts, a.viewState())
	a.hits = hits
	shm.Show(a.shm, a.surf, a.viewport, c, func() {})
}

// makeWake makes the pipe other goroutines wake the loop with.
func (a *app) makeWake() {
	var p [2]int
	if err := unix.Pipe2(p[:], unix.O_NONBLOCK|unix.O_CLOEXEC); err != nil {
		log.Fatal(err)
	}
	a.wakeR, a.wakeW = p[0], p[1]
}

// soon runs f on the loop, from any goroutine.
func (a *app) soon(f func()) {
	a.later <- f
	unix.Write(a.wakeW, []byte{1})
}

// run is the loop: Wayland's events, the wake pipe, changes to the nest
// shown, and key repeat, until the window closes.
func (a *app) run() {
	ctx := a.display.Context()
	for !a.closed {
		if a.dirty {
			a.draw()
		}
		fds := []unix.PollFd{
			{Fd: int32(ctx.Fd()), Events: unix.POLLIN},
			{Fd: int32(a.wakeR), Events: unix.POLLIN},
			{Fd: int32(a.notify), Events: unix.POLLIN},
		}
		timeout := -1
		now := time.Now()
		for _, t := range []time.Time{a.nextRepeatAt(), a.reloadAt, a.findEnds()} {
			if !t.IsZero() {
				ms := int(t.Sub(now).Milliseconds()) + 1
				if timeout < 0 || ms < timeout {
					timeout = max(ms, 0)
				}
			}
		}
		if _, err := unix.Poll(fds, timeout); err != nil && err != unix.EINTR {
			log.Fatal(err)
		}
		if fds[0].Revents&unix.POLLIN != 0 {
			if err := ctx.Dispatch(); err != nil {
				log.Fatal(err)
			}
		}
		if fds[1].Revents&unix.POLLIN != 0 {
			var b [64]byte
			for {
				if n, _ := unix.Read(a.wakeR, b[:]); n <= 0 {
					break
				}
			}
		drain:
			for {
				select {
				case f := <-a.later:
					f()
					a.dirty = true
				default:
					break drain
				}
			}
		}
		if fds[2].Revents&unix.POLLIN != 0 {
			a.drainNotify()
		}
		a.repeat()
		if !a.reloadAt.IsZero() && !time.Now().Before(a.reloadAt) {
			a.reloadAt = time.Time{}
			a.reload()
		}
		if t := a.findEnds(); !t.IsZero() && !time.Now().Before(t) {
			a.find = ""
		}
	}
}

// watchNest watches the nest shown for changes (inotify).
func (a *app) watchNest(dir string) {
	if a.notify < 0 {
		return
	}
	if a.watch >= 0 {
		unix.InotifyRmWatch(a.notify, uint32(a.watch))
		a.watch = -1
	}
	wd, err := unix.InotifyAddWatch(a.notify, dir, unix.IN_CREATE|unix.IN_DELETE|unix.IN_MOVED_FROM|
		unix.IN_MOVED_TO|unix.IN_ATTRIB|unix.IN_CLOSE_WRITE|unix.IN_DELETE_SELF|unix.IN_MOVE_SELF)
	if err == nil {
		a.watch = wd
	}
}

// drainNotify reads what inotify saw, and reloads a moment later (a
// change rarely comes alone: a download writes many times).
func (a *app) drainNotify() {
	var buf [4096]byte
	for {
		n, err := unix.Read(a.notify, buf[:])
		if n <= 0 || err != nil {
			break
		}
	}
	if a.reloadAt.IsZero() {
		a.reloadAt = time.Now().Add(150 * time.Millisecond)
	}
}

// title sets the window's title to the nest shown.
func (a *app) title(name string) {
	if a.top != nil {
		a.top.SetTitle(strings.TrimSpace("Scrape · " + name))
	}
}
