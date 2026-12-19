package main

import (
	"fmt"
	"log"

	"github.com/factionparadox/EscapementLinux/internal/titanium/companion"
	"github.com/factionparadox/EscapementLinux/internal/titanium/draw"
	"github.com/factionparadox/EscapementLinux/internal/titanium/plane"
	"github.com/factionparadox/EscapementLinux/internal/titanium/portal"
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
	controls controls      // the bar's top-left: battery, Wi-Fi, power (Super+B)

	wakeR, wakeW int // a pipe other goroutines wake the main loop with

	pointerX, pointerY int // where the pointer is, in points

	wlSeat  *wl.Seat // the seat as programs see it (keyboard, idle)
	idleNow bool     // nobody's touched anything for two minutes

	// Floating windows (float.go): the focused one (0: the plane has the
	// keyboard), their stacking order (last on top), the fullscreen window,
	// the window under the pointer, and a drag in progress.
	floatFocus    uint32
	floatOrder    []uint32
	fullscreen    uint32
	pointerWindow uint32
	op            pointerOp
	overview      overview // Super+Tab

	laterQueue                  // work other goroutines hand the main loop
	saidMissing map[string]bool // programs the media keys need, already noted

	pet      companion.State // the companion, if config.star has one
	petOn    bool
	idle     *wp.IdleNotifier     // for locking when idle
	portal   *portal.Service      // light or dark, for every program (look.go)
	lockIdle *wp.IdleNotification // the one that locks, remade when lock_after changes
	dim      dimmer               // dimming when idle (dim.go)
	wall     wallpaper            // under the windows (wallpaper.go)
	kbd      keyboards            // river's keyboards, for changing layout (keyboard.go)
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

	// Floating over the plane rather than in a cell (see float.go): its
	// title bar's top-left corner on screen, once placed.
	floating   bool
	placed     bool
	fx, fy     int
	parent     uint32 // the window it's a dialog of, if any
	fullscreen bool
}

// seat is a keyboard-and-pointer set (there is normally one).
type seat struct {
	s        *river.Seat
	bindings bool // whether its key bindings are made yet
}

func newTitanium(d *wl.Display, cfg desktopConfig, fonts *draw.Fonts) *Titanium {
	return &Titanium{
		display: d, cfg: cfg, fonts: fonts,
		plane:    newPlane(cfg),
		controls: controls{asking: -1},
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
		// The pointer river draws itself (over Titanium's own surfaces,
		// and for programs that ask for a cursor by name) in Titanium's
		// cursors; programs drawing their own read XCURSOR_THEME, which
		// titanium-session sets to the same.
		if err := e.Id.SetXcursorTheme("Titanium", 24); err != nil {
			log.Print(err)
		}
		t.watchClicks(e.Id)
		t.watchPointer(e.Id)
		// Clicking a window focuses it (and raises it, if it floats).
		e.Id.SetWindowInteractionHandler(func(ev river.SeatWindowInteractionEvent) {
			if ev.Window != nil {
				if w := t.windows[ev.Window.ID()]; w != nil {
					t.focusWindow(w)
				}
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
	// A window with a parent is a dialog of it, and floats over it.
	rw.SetParentHandler(func(e river.WindowParentEvent) {
		w.parent = 0
		if e.Parent != nil {
			w.parent = e.Parent.ID()
		}
	})
	// Programs ask for fullscreen themselves (a video, a game), and to
	// leave it, and to be dragged by their own title bar.
	rw.SetFullscreenRequestedHandler(func(river.WindowFullscreenRequestedEvent) {
		t.actions = append(t.actions, func() { t.setFullscreen(w, true) })
	})
	rw.SetExitFullscreenRequestedHandler(func(river.WindowExitFullscreenRequestedEvent) {
		t.actions = append(t.actions, func() { t.setFullscreen(w, false) })
	})
	rw.SetPointerMoveRequestedHandler(func(e river.WindowPointerMoveRequestedEvent) {
		t.actions = append(t.actions, func() {
			if w.floating {
				t.pointerWindow = w.id
				t.startDrag(e.Seat, false)
			}
		})
	})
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
			t.bindPointer(s)
			s.bindings = true
		}
	}

	// Closed windows leave the plane.
	for id, w := range t.windows {
		if w.closed {
			t.plane.Remove(id)
			t.forgetFloat(id)
			if t.floatFocus == id {
				// A closed dialog gives the keyboard back to its window.
				t.floatFocus = 0
				if p := t.windows[w.parent]; p != nil && !p.closed {
					t.focusWindow(p)
				}
			}
			if t.fullscreen == id {
				t.fullscreen = 0
				t.statusChanged = true
			}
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
		if w.parent != 0 {
			// A dialog: it floats over its window at its own size, and
			// has the keyboard.
			w.floating = true
			w.w.ProposeDimensions(0, 0)
			t.focusWindow(w)
		} else {
			w.w.SetTiled(15) // top | bottom | left | right
			t.plane.Add(w.id)
			if w.appID == installerID {
				t.plane.SetWide(w.id, true) // the installer has room (live.go)
			}
		}
		t.focusChanged = true
	}
	t.newWindows = nil

	// Key bindings pressed since the last step.
	for _, a := range t.actions {
		a()
	}
	t.actions = nil
	t.drag()

	// Every window gets its cell's size less the title bar (a no-op for
	// those already that size), so a change of screen resizes everything.
	// (Windows two cells wide get the width of both and the gap between.)
	if t.layout.CellW > 0 {
		ch := t.layout.CellH - draw.TitleHeight
		for _, w := range t.windows {
			if w.floating || w.fullscreen || w.closed {
				continue
			}
			cw := t.layout.Width(t.plane.Span(w.id))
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
	} else if t.controls.open && t.controls.surface != nil {
		for _, s := range t.seats {
			s.s.FocusShellSurface(t.controls.surface.shell)
		}
	} else if t.settings.open && t.settings.surface != nil {
		for _, s := range t.seats {
			s.s.FocusShellSurface(t.settings.surface.shell)
		}
	} else if t.panel.open && t.panel.surface != nil {
		for _, s := range t.seats {
			s.s.FocusShellSurface(t.panel.surface.shell)
		}
	} else if t.overview.open && t.overview.surface != nil {
		for _, s := range t.seats {
			s.s.FocusShellSurface(t.overview.surface.shell)
		}
	} else if focused := t.focusedWindow(); focused != nil {
		for _, s := range t.seats {
			s.s.FocusWindow(focused.w)
		}
		// Focus moving to another window takes the screen back from a
		// fullscreen one.
		if fs := t.windows[t.fullscreen]; fs != nil && fs != focused {
			t.setFullscreen(fs, false)
		}
	} else {
		for _, s := range t.seats {
			s.s.ClearFocus()
		}
	}
	// The view follows where you are on the plane: the focused window's
	// cells, or the empty row jumped to.
	if t.layout.CellW > 0 && t.floatFocus == 0 {
		span := 1
		if id := t.plane.Focused(); id != 0 {
			span = t.plane.Span(id)
		}
		t.view = t.layout.FollowSpan(t.view, t.plane.Here(), span, t.cfg.Plane.CentreFocus)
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
	focused := t.focusedWindow()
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
		name := p.Cell.Name()
		if t.plane.Span(p.ID) == 2 {
			name += "–" + (plane.Cell{Col: p.Cell.Col + 1, Row: p.Cell.Row}).Name()
		}
		t.drawTitle(w, name, w == focused)
	}
	// Floating windows over the plane, the last raised on top.
	for _, id := range t.floatOrder {
		w := t.windows[id]
		if w == nil || w.node == nil || w.closed {
			continue
		}
		t.placeFloating(w)
		if !w.placed {
			continue // its size isn't known yet
		}
		w.node.SetPosition(int32(w.fx), int32(w.fy+draw.TitleHeight))
		w.w.SetBorders(15, 1, full(0x9E), full(0xA3), full(0xA8), full(0xFF))
		t.drawTitle(w, "Floating", w == focused)
		w.node.PlaceTop()
	}
	if fs := t.windows[t.fullscreen]; fs != nil && fs.node != nil {
		fs.node.PlaceTop()
	}
	if t.outW > 0 {
		if t.shell == nil {
			t.shell = newShell(t)
		}
		t.shell.update(t, t.statusChanged, t.fullscreen != 0)
		t.statusChanged = false
		t.placeNotes()
		t.placePanel()
		t.placeSettings()
		t.placeControls()
		t.placeOverview()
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
	// The look is in the key, so a change to it draws every title bar again.
	key := fmt.Sprintf("%d|%t|%s|%s|%g|%t|%v", w.width, focused, where, w.title, t.scale, draw.Dark, draw.Red)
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

// newPlane makes the plane config.star describes: how wide rows fill, and
// the names of its ranks and columns.
func newPlane(cfg desktopConfig) *plane.Plane {
	p := plane.New(cfg.Plane.RowWidth)
	p.Ranks, p.Columns = cfg.Plane.Ranks, cfg.Plane.Columns
	return p
}
