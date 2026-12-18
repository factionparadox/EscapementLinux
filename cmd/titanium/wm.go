package main

import (
	"fmt"
	"log"

	"github.com/factionparadox/EscapementLinux/internal/titanium/companion"
	"github.com/factionparadox/EscapementLinux/internal/titanium/draw"
	"github.com/factionparadox/EscapementLinux/internal/titanium/plane"
	"github.com/factionparadox/EscapementLinux/internal/titanium/river"
	"github.com/factionparadox/EscapementLinux/internal/titanium/wl"
	"github.com/factionparadox/EscapementLinux/internal/titanium/wp"
)

// Titanium is the window manager's whole state.
type Titanium struct {
	display    *wl.Display
	compositor *wl.Compositor
	shm        *wl.Shm
	wm         *river.WindowManager
	xkb        *river.XkbBindings

	cfg   desktopConfig
	fonts *draw.Fonts

	plane  *plane.Plane
	layout plane.Layout
	view   plane.View

	windows map[uint32]*window // by the river object's ID, which the plane uses too
	output  *river.Output
	outW    int
	outH    int
	seats   []*seat

	// Work queued by events, done in the next manage step.
	actions       []func()
	newWindows    []*window
	focusChanged  bool
	statusChanged bool

	// HiDPI: river's viewporter and fractional scaling, wlr-output-
	// management for setting the screen's scale, the screen as that
	// reports it, and the scale Titanium draws at (river's word on it).
	viewporter *wp.Viewporter
	fractional *wp.FractionalScaleManager
	screen     *screen
	scale      float64

	shell    *shell        // the background, the bar and the minimap
	search   search        // Super+Space
	notes    notes         // the notification stack
	panel    panel         // the companion's panel (Super+C)
	settings settingsPanel // Super+,

	wakeR, wakeW int // a pipe other goroutines wake the main loop with

	pointerX, pointerY int // where the pointer is, in points

	wlSeat  *wl.Seat // the seat as programs see it (keyboard, idle)
	idleNow bool     // nobody's touched anything for two minutes

	pet      companion.State // the companion, if config.star has one
	petOn    bool
	idle     *wp.IdleNotifier     // for locking when idle
	lockIdle *wp.IdleNotification // the one that locks, remade when lock_after changes
	quit     bool
}

// window is one program's window, as river reports it.
type window struct {
	w      *river.Window
	node   *river.Node
	id     uint32
	appID  string
	title  string
	width  int // as the window last said it is
	height int
	closed bool

	// The title bar titanium draws above it (a river decoration), and what
	// it last showed, so it's only redrawn when that changes.
	barSurf *wl.Surface
	barView *wp.Viewport
	bar     *river.Decoration
	barBuf  *wl.Buffer
	barKey  string
}

// seat is a keyboard-and-pointer set (there is normally one).
type seat struct {
	s        *river.Seat
	bindings bool // whether its key bindings are made yet
}

func newTitanium(d *wl.Display, cfg desktopConfig, fonts *draw.Fonts) *Titanium {
	return &Titanium{
		display: d, cfg: cfg, fonts: fonts,
		plane:    plane.New(cfg.Plane.RowWidth),
		settings: newSettings(),
		scale:    1,
		windows:  map[uint32]*window{},
	}
}

// listen sets the window manager's event handlers. Each only records what
// happened; the manage and render handlers act on it.
func (t *Titanium) listen() {
	t.wm.SetUnavailableHandler(func(river.WindowManagerUnavailableEvent) {
		log.Fatal("river already has a window manager")
	})
	t.wm.SetFinishedHandler(func(river.WindowManagerFinishedEvent) { t.quit = true })
	t.wm.SetWindowHandler(func(e river.WindowManagerWindowEvent) { t.addWindow(e.Id) })
	t.wm.SetOutputHandler(func(e river.WindowManagerOutputEvent) { t.addOutput(e.Id) })
	t.wm.SetSeatHandler(func(e river.WindowManagerSeatEvent) {
		s := &seat{s: e.Id}
		t.seats = append(t.seats, s)
		t.watchClicks(e.Id)
		// Clicking a window focuses it, as everywhere.
		e.Id.SetWindowInteractionHandler(func(ev river.SeatWindowInteractionEvent) {
			if ev.Window != nil {
				t.plane.Focus(ev.Window.ID())
				t.focusChanged = true
			}
		})
	})
	t.wm.SetManageStartHandler(func(river.WindowManagerManageStartEvent) { t.manage() })
	t.wm.SetRenderStartHandler(func(river.WindowManagerRenderStartEvent) { t.render() })
}

func (t *Titanium) addWindow(rw *river.Window) {
	w := &window{w: rw, id: rw.ID()}
	t.windows[w.id] = w
	t.newWindows = append(t.newWindows, w)
	rw.SetAppIdHandler(func(e river.WindowAppIdEvent) { w.appID = e.AppId; t.statusChanged = true })
	rw.SetTitleHandler(func(e river.WindowTitleEvent) { w.title = e.Title; t.statusChanged = true })
	rw.SetDimensionsHandler(func(e river.WindowDimensionsEvent) { w.width, w.height = int(e.Width), int(e.Height) })
	rw.SetClosedHandler(func(river.WindowClosedEvent) { w.closed = true })
}

func (t *Titanium) addOutput(o *river.Output) {
	if t.output != nil {
		return // one screen for now: the first one river reports
	}
	t.output = o
	o.SetDimensionsHandler(func(e river.OutputDimensionsEvent) {
		t.outW, t.outH = int(e.Width), int(e.Height)
		t.layout = plane.NewLayout(t.outW, t.outH, t.cfg.Plane.Gap)
		t.statusChanged = true
	})
}

// manage is one manage step: take in what changed, then tell river what
// the windows should do.
func (t *Titanium) manage() {
	// Key bindings are made once per seat, the first time it's seen here
	// (they can only be enabled inside a manage step).
	for _, s := range t.seats {
		if !s.bindings && t.xkb != nil {
			t.bindKeys(s)
			s.bindings = true
		}
	}

	// Closed windows leave the plane.
	for id, w := range t.windows {
		if w.closed {
			t.plane.Remove(id)
			if w.node != nil {
				w.node.Destroy()
			}
			if w.bar != nil {
				w.bar.Destroy()
				w.barSurf.Destroy() // its buffer goes when released
			}
			w.w.Destroy()
			delete(t.windows, id)
			t.focusChanged = true
		}
	}

	// New windows join it, beside the focused one, with Titanium's frame:
	// server-side decorations (the window draws no title bar of its own)
	// and the tiled hint on every edge (no drop shadows), sized to a cell.
	for _, w := range t.newWindows {
		if w.closed {
			continue
		}
		var err error
		if w.node, err = w.w.GetNode(); err != nil {
			log.Print(err)
		}
		w.w.UseSsd()
		if w.barSurf, err = t.compositor.CreateSurface(); err == nil {
			w.bar, err = w.w.GetDecorationAbove(w.barSurf)
			if t.viewporter != nil {
				w.barView, _ = t.viewporter.GetViewport(w.barSurf)
			}
		}
		if err != nil {
			log.Print(err)
		}
		w.w.SetTiled(15) // top | bottom | left | right
		t.plane.Add(w.id)
		t.focusChanged = true
	}
	t.newWindows = nil

	// Key bindings pressed since the last step.
	for _, a := range t.actions {
		a()
	}
	t.actions = nil

	// Every window gets its cell's size less the title bar (a no-op for
	// those already that size), so a change of screen resizes everything.
	if t.layout.CellW > 0 {
		cw, ch := t.layout.CellW, t.layout.CellH-draw.TitleHeight
		for _, w := range t.windows {
			if w.width != cw || w.height != ch {
				w.w.ProposeDimensions(int32(cw), int32(ch))
			}
		}
	}

	// Focus, and the view following it. The search, while open, has the
	// keyboard instead.
	if debugFocus {
		log.Printf("manage: search open %v, column %v, seats %d", t.search.open, t.search.column != nil, len(t.seats))
	}
	if t.search.open && t.search.column != nil {
		for _, s := range t.seats {
			s.s.FocusShellSurface(t.search.column.shell)
		}
	} else if t.settings.open && t.settings.surface != nil {
		for _, s := range t.seats {
			s.s.FocusShellSurface(t.settings.surface.shell)
		}
	} else if t.panel.open && t.panel.surface != nil {
		for _, s := range t.seats {
			s.s.FocusShellSurface(t.panel.surface.shell)
		}
	} else if focused := t.windows[t.plane.Focused()]; focused != nil {
		for _, s := range t.seats {
			s.s.FocusWindow(focused.w)
		}
		if c, ok := t.plane.CellOf(focused.id); ok && t.layout.CellW > 0 {
			t.view = t.layout.Follow(t.view, c, t.cfg.Plane.CentreFocus)
		}
	} else {
		for _, s := range t.seats {
			s.s.ClearFocus()
		}
	}
	if t.focusChanged {
		t.statusChanged = true
		t.focusChanged = false
	}

	t.wm.ManageFinish()
}

// render is one render step: place every window and the shell, and draw
// the focused window's red edge.
func (t *Titanium) render() {
	focused := t.plane.Focused()
	for _, p := range t.plane.Windows() {
		w := t.windows[p.ID]
		if w == nil || w.node == nil {
			continue
		}
		// The cell holds the title bar and, under it, the window.
		x, y := t.layout.OnScreen(t.view, p.Cell)
		w.node.SetPosition(int32(x), int32(y+draw.TitleHeight))
		// A thin grey outline on every window; the focused one is marked by
		// its title bar's red strip, as on the board.
		w.w.SetBorders(15, 1, full(0x9E), full(0xA3), full(0xA8), full(0xFF))
		t.drawTitle(w, p.Cell.Name(), p.ID == focused)
	}
	if t.outW > 0 {
		if t.shell == nil {
			t.shell = newShell(t)
		}
		t.shell.update(t, t.statusChanged)
		t.statusChanged = false
		t.placeNotes()
		t.placePanel()
		t.placeSettings()
		t.placeSearch() // over the notifications and the panel
	}
	t.wm.RenderFinish()
}

// drawTitle redraws a window's title bar if what it shows has changed, and
// places it above the window. It's drawn 1px wider each side than the
// window, so its edges meet the outline river draws around the window.
func (t *Titanium) drawTitle(w *window, cell string, focused bool) {
	if w.bar == nil || w.width <= 0 {
		return
	}
	where := cell
	if app := draw.AppName(w.appID); app != "" {
		where += " · " + app
	}
	key := fmt.Sprintf("%d|%t|%s|%s|%g", w.width, focused, where, w.title, t.scale)
	if key != w.barKey {
		c := draw.TitleBar(w.width+2, t.scale, t.fonts, focused, w.title, where)
		if buf := t.showBuffer(w.barSurf, w.barView, c, func() { w.bar.SyncNextCommit() }); buf != nil {
			w.barBuf, w.barKey = buf, key // the old one goes when released
		}
	}
	w.bar.SetOffset(-1, -draw.TitleHeight)
}

// full widens an 8-bit colour channel to the protocol's 32 bits.
func full(v uint8) uint32 { return uint32(v) * 0x01010101 }
