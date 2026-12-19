package main

// native.go is Jewel's own window on the desktop: an ordinary Wayland
// window (xdg-shell) drawn by jewel.Paint with Titanium's drawing code, and
// read with Titanium's keyboard-map reader, so it needs no toolkit and no
// C libraries, like Scrape. Titanium draws its title bar.

import (
	"errors"
	"log"
	"os"
	"strconv"
	"strings"
	"time"

	"golang.org/x/sys/unix"

	"github.com/factionparadox/EscapementLinux/internal/jewel"
	"github.com/factionparadox/EscapementLinux/internal/titanium/draw"
	"github.com/factionparadox/EscapementLinux/internal/titanium/portal"
	"github.com/factionparadox/EscapementLinux/internal/titanium/shm"
	"github.com/factionparadox/EscapementLinux/internal/titanium/wl"
	"github.com/factionparadox/EscapementLinux/internal/titanium/wp"
	"github.com/factionparadox/EscapementLinux/internal/titanium/xdg"
	"github.com/factionparadox/EscapementLinux/internal/titanium/xkb"
)

// debug logs keys and keymaps (JEWEL_DEBUG=1), for finding out why a key
// does what it does.
var debug = os.Getenv("JEWEL_DEBUG") != ""

// errNoWindow means no window could be opened: the terminal takes over.
var errNoWindow = errors.New("no window")

// window is Jewel's window and the editor in it.
type window struct {
	e *jewel.Editor

	display     *wl.Display
	compositor  *wl.Compositor
	shm         *wl.Shm
	wmBase      *xdg.WmBase
	viewporter  *wp.Viewporter
	fractional  *wp.FractionalScaleManager
	decorations *xdg.DecorationManager

	surf         *wl.Surface
	xsurf        *xdg.Surface
	top          *xdg.Toplevel
	viewport     *wp.Viewport
	w, h         int // the window's size in points
	nextW, nextH int
	scale        float64
	ready        bool
	closed       bool
	dirty        bool
	title        string

	fonts *draw.Fonts
	mono  *jewel.MonoFonts
	grid  *jewel.Grid
	tabs  []jewel.TabHit

	keymap      *xkb.Keymap
	mods        uint32
	repeatRate  int
	repeatDelay time.Duration
	held        uint32
	nextRepeat  time.Time

	px, py    float64 // the pointer, in points
	down      bool    // the left button is held
	lastClick time.Time
	lastCell  [2]int
	clip      jewel.Clipboard

	wakeR, wakeW int
	later        chan func()
}

// runNative runs Jewel in a window until it's closed. errNoWindow means
// it couldn't open one (no fonts, no compositor), and nothing has run.
func runNative(e *jewel.Editor) error {
	a := &window{e: e, scale: 1, nextW: 1100, nextH: 760, later: make(chan func(), 256)}
	var err error
	if a.fonts, err = draw.LoadFonts(); err != nil {
		return errNoWindow
	}
	if a.mono, err = jewel.LoadMono(); err != nil {
		return errNoWindow
	}
	if a.display, err = wl.Connect(""); err != nil {
		return errNoWindow
	}
	a.display.SetErrorHandler(func(ev wl.DisplayErrorEvent) {
		log.Fatalf("jewel: the compositor refused a request: %T#%d, error %d: %s", ev.ObjectId, ev.ObjectId.ID(), ev.Code, ev.Message)
	})
	a.bind()
	if a.wmBase == nil || a.compositor == nil || a.shm == nil {
		return errNoWindow
	}
	a.makeWake()
	// Titanium's look, light or dark, followed as Settings changes it.
	portal.Apply()
	portal.Watch(func(l portal.Look) { a.soon(func() { draw.ApplyLook(l.Mode, l.Accent) }) })
	a.clip = jewel.NewClipboard()
	e.Clip = a.clip
	e.Post = func(f func(*jewel.Editor)) { a.soon(func() { f(a.e) }) }
	e.Notice = jewel.DBusNotice()
	a.makeWindow()
	e.Start()
	a.run()
	return nil
}

// bind finds the compositor's globals.
func (a *window) bind() {
	reg, err := a.display.GetRegistry()
	if err != nil {
		return
	}
	ctx := a.display.Context()
	reg.SetGlobalHandler(func(ev wl.RegistryGlobalEvent) {
		switch ev.Interface {
		case "wl_compositor":
			a.compositor = wl.NewCompositor(ctx)
			reg.Bind(ev.Name, ev.Interface, min(ev.Version, 4), a.compositor)
		case "wl_shm":
			a.shm = wl.NewShm(ctx)
			reg.Bind(ev.Name, ev.Interface, 1, a.shm)
			shm.Watch(a.shm)
		case "wl_seat":
			seat := wl.NewSeat(ctx)
			reg.Bind(ev.Name, ev.Interface, min(ev.Version, 5), seat)
			a.watchSeat(seat)
		case "xdg_wm_base":
			a.wmBase = xdg.NewWmBase(ctx)
			reg.Bind(ev.Name, ev.Interface, min(ev.Version, 2), a.wmBase)
			a.wmBase.SetPingHandler(func(p xdg.WmBasePingEvent) { a.wmBase.Pong(p.Serial) })
		case "zxdg_decoration_manager_v1":
			a.decorations = xdg.NewDecorationManager(ctx)
			reg.Bind(ev.Name, ev.Interface, 1, a.decorations)
		case "wp_viewporter":
			a.viewporter = wp.NewViewporter(ctx)
			reg.Bind(ev.Name, ev.Interface, 1, a.viewporter)
		case "wp_fractional_scale_manager_v1":
			a.fractional = wp.NewFractionalScaleManager(ctx)
			reg.Bind(ev.Name, ev.Interface, 1, a.fractional)
		}
	})
	a.display.RoundTrip()
}

// makeWindow makes the window; Titanium draws its title bar.
func (a *window) makeWindow() {
	a.surf, _ = a.compositor.CreateSurface()
	if a.viewporter != nil {
		a.viewport, _ = a.viewporter.GetViewport(a.surf)
	}
	if a.fractional != nil {
		if fs, err := a.fractional.GetFractionalScale(a.surf); err == nil {
			fs.SetPreferredScaleHandler(func(ev wp.FractionalScalePreferredScaleEvent) {
				a.scale = float64(ev.Scale) / 120
				a.dirty = true
			})
		}
	}
	a.xsurf, _ = a.wmBase.GetXdgSurface(a.surf)
	a.top, _ = a.xsurf.GetToplevel()
	a.top.SetAppId("jewel")
	a.top.SetTitle("Jewel")
	a.top.SetMinSize(480, 320)
	if a.decorations != nil {
		if d, err := a.decorations.GetToplevelDecoration(a.top); err == nil {
			d.SetMode(2) // server side
		}
	}
	a.top.SetConfigureHandler(func(ev xdg.ToplevelConfigureEvent) {
		if ev.Width > 0 && ev.Height > 0 {
			a.nextW, a.nextH = int(ev.Width), int(ev.Height)
		}
	})
	a.top.SetCloseHandler(func(xdg.ToplevelCloseEvent) {
		a.e.RequestQuit()
		a.dirty = true
	})
	a.xsurf.SetConfigureHandler(func(ev xdg.SurfaceConfigureEvent) {
		a.xsurf.AckConfigure(ev.Serial)
		a.w, a.h = a.nextW, a.nextH
		a.ready, a.dirty = true, true
	})
	a.surf.Commit()
}

// draw paints the window as it is now.
func (a *window) draw() {
	if !a.ready || a.w == 0 {
		return
	}
	a.dirty = false
	if a.grid == nil || a.grid.Scale != a.scale {
		a.grid = jewel.NewGrid(a.mono, a.scale)
	}
	a.grid.Fit(a.w, a.h)
	if a.e.W != a.grid.Cols || a.e.H != a.grid.Rows {
		a.e.Resize(a.grid.Cols, a.grid.Rows)
	}
	c, tabs := jewel.Paint(a.w, a.h, a.grid, a.fonts, a.e.Screen())
	a.tabs = tabs
	shm.Show(a.shm, a.surf, a.viewport, c, func() {})
	if t := a.e.Title(); t != a.title {
		a.title = t
		a.top.SetTitle(t)
	}
}

// makeWake makes the pipe other goroutines wake the loop with.
func (a *window) makeWake() {
	var p [2]int
	if err := unix.Pipe2(p[:], unix.O_NONBLOCK|unix.O_CLOEXEC); err != nil {
		log.Fatal(err)
	}
	a.wakeR, a.wakeW = p[0], p[1]
}

// soon runs f on the loop, from any goroutine.
func (a *window) soon(f func()) {
	a.later <- f
	unix.Write(a.wakeW, []byte{1})
}

// run is the loop: Wayland's events, work from other goroutines, and key
// repeat, until Jewel is left.
func (a *window) run() {
	ctx := a.display.Context()
	for !a.closed {
		if a.e.Quit {
			break
		}
		if a.dirty {
			a.draw()
		}
		fds := []unix.PollFd{
			{Fd: int32(ctx.Fd()), Events: unix.POLLIN},
			{Fd: int32(a.wakeR), Events: unix.POLLIN},
		}
		timeout := -1
		if t := a.nextRepeatAt(); !t.IsZero() {
			timeout = max(0, int(time.Until(t).Milliseconds())+1)
		}
		if _, err := unix.Poll(fds, timeout); err != nil && err != unix.EINTR {
			log.Fatal(err)
		}
		if fds[0].Revents&unix.POLLIN != 0 {
			if err := ctx.Dispatch(); err != nil {
				return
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
		a.repeat()
	}
}

// ── The keyboard ─────────────────────────────────────────────────────────

// watchSeat listens to the keyboard and pointer, once the seat has them.
func (a *window) watchSeat(seat *wl.Seat) {
	var kb, ptr bool
	seat.SetCapabilitiesHandler(func(ev wl.SeatCapabilitiesEvent) {
		if ev.Capabilities&2 != 0 && !kb {
			kb = true
			a.watchKeyboard(seat)
		}
		if ev.Capabilities&1 != 0 && !ptr {
			ptr = true
			a.watchPointer(seat)
		}
	})
}

func (a *window) watchKeyboard(seat *wl.Seat) {
	k, err := seat.GetKeyboard()
	if err != nil {
		return
	}
	k.SetKeymapHandler(func(ev wl.KeyboardKeymapEvent) {
		defer unix.Close(ev.Fd)
		mem, err := unix.Mmap(ev.Fd, 0, int(ev.Size), unix.PROT_READ, unix.MAP_PRIVATE)
		if err != nil {
			return
		}
		if km, err := xkb.Parse(strings.TrimRight(string(mem), "\x00")); err == nil {
			a.keymap = km
		} else if debug {
			log.Printf("keymap: %v", err)
		}
		unix.Munmap(mem)
	})
	k.SetModifiersHandler(func(ev wl.KeyboardModifiersEvent) {
		a.mods = ev.ModsDepressed | ev.ModsLatched | ev.ModsLocked
	})
	k.SetRepeatInfoHandler(func(ev wl.KeyboardRepeatInfoEvent) {
		a.repeatRate, a.repeatDelay = int(ev.Rate), time.Duration(ev.Delay)*time.Millisecond
	})
	k.SetLeaveHandler(func(wl.KeyboardLeaveEvent) { a.held = 0 })
	k.SetKeyHandler(func(ev wl.KeyboardKeyEvent) {
		if a.keymap == nil {
			return
		}
		if ev.State == 0 {
			if ev.Key == a.held {
				a.held = 0
			}
			return
		}
		a.held, a.nextRepeat = ev.Key, time.Now().Add(a.repeatDelay)
		a.key(ev.Key)
	})
}

func (a *window) nextRepeatAt() time.Time {
	if a.held == 0 || a.repeatRate <= 0 {
		return time.Time{}
	}
	return a.nextRepeat
}

func (a *window) repeat() {
	if t := a.nextRepeatAt(); !t.IsZero() && !time.Now().Before(t) {
		a.nextRepeat = time.Now().Add(time.Second / time.Duration(a.repeatRate))
		a.key(a.held)
	}
}

// Keysyms with names of their own in Jewel.
var symNames = map[uint32]string{
	0xff0d: "CR", 0xff8d: "CR", 0xff1b: "Esc", 0xff08: "BS", 0xff09: "Tab", 0xfe20: "S-Tab",
	0xffff: "Del", 0xff63: "Insert", 0xff50: "Home", 0xff51: "Left", 0xff52: "Up", 0xff53: "Right",
	0xff54: "Down", 0xff55: "PageUp", 0xff56: "PageDown", 0xff57: "End",
	0xff95: "Home", 0xff96: "Left", 0xff97: "Up", 0xff98: "Right", 0xff99: "Down", 0xff9c: "End",
}

// key turns a key press into Jewel's name for it, and hands it over.
func (a *window) key(code uint32) {
	sym := a.keymap.Sym(code, a.mods)
	if debug {
		log.Printf("key %d mods %x sym %#x", code, a.mods, sym)
	}
	ctrl, shift, alt := a.mods&xkb.ModCtrl != 0, a.mods&xkb.ModShift != 0, a.mods&xkb.ModAlt != 0
	a.dirty = true
	// The desktop's clipboard keys: Ctrl+Shift+V and Ctrl+Shift+C.
	if ctrl && shift && (sym == 'V' || sym == 'v') {
		if a.clip != nil {
			if t, ok := a.clip.Paste(); ok {
				a.e.Paste(t)
			}
		}
		return
	}
	if ctrl && shift && (sym == 'C' || sym == 'c') {
		a.e.YankSelection()
		return
	}
	name, ok := symNames[sym]
	switch {
	case sym >= 0xffbe && sym <= 0xffc9: // F1 to F12
		a.e.Key("<F" + strconv.Itoa(int(sym-0xffbe+1)) + ">")
		return
	case ok:
		if name == "Tab" && shift {
			name = "S-Tab"
		}
		if ctrl && !strings.HasPrefix(name, "S-") {
			name = "C-" + name
		}
		a.e.Key("<" + name + ">")
		return
	case alt:
		return
	case ctrl:
		r := xkb.KeysymRune(sym)
		switch {
		case r == ' ':
			a.e.Key("<C-Space>")
		case r == '[':
			a.e.Key("<Esc>")
		case r >= 'a' && r <= 'z', r >= 'A' && r <= 'Z':
			a.e.Key("<C-" + strings.ToLower(string(r)) + ">")
		}
		return
	}
	if r := a.keymap.Rune(code, a.mods); r != 0 {
		a.e.Key(string(r))
	}
}

// ── The pointer ──────────────────────────────────────────────────────────

const btnLeft = 0x110

func (a *window) watchPointer(seat *wl.Seat) {
	p, err := seat.GetPointer()
	if err != nil {
		return
	}
	p.SetMotionHandler(func(ev wl.PointerMotionEvent) {
		a.px, a.py = ev.SurfaceX, ev.SurfaceY
		if a.down && a.grid != nil {
			x, y := a.grid.Cell(a.px, a.py)
			a.e.Mouse(jewel.Drag, x, y)
			a.dirty = true
		}
	})
	p.SetEnterHandler(func(ev wl.PointerEnterEvent) { a.px, a.py = ev.SurfaceX, ev.SurfaceY })
	p.SetButtonHandler(func(ev wl.PointerButtonEvent) {
		if ev.Button != btnLeft {
			return
		}
		a.dirty = true
		if ev.State == 0 {
			a.down = false
			return
		}
		// The strip of open files along the top.
		if a.py < 46 {
			for _, t := range a.tabs {
				if a.px >= t.X && a.px < t.X+t.W {
					a.e.ShowDoc(t.I)
				}
			}
			return
		}
		if a.grid == nil {
			return
		}
		x, y := a.grid.Cell(a.px, a.py)
		a.down = true
		now := time.Now()
		kind := jewel.Press
		if now.Sub(a.lastClick) < 400*time.Millisecond && a.lastCell == [2]int{x, y} {
			kind = jewel.DoublePress
		}
		a.lastClick, a.lastCell = now, [2]int{x, y}
		a.e.Mouse(kind, x, y)
	})
	p.SetAxisHandler(func(ev wl.PointerAxisEvent) {
		if ev.Axis != 0 || a.grid == nil {
			return
		}
		x, y := a.grid.Cell(a.px, a.py)
		if ev.Value < 0 {
			a.e.Mouse(jewel.WheelUp, x, y)
		} else {
			a.e.Mouse(jewel.WheelDown, x, y)
		}
		a.dirty = true
	})
}
