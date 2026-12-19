package main

import (
	"log"

	"github.com/factionparadox/EscapementLinux/internal/titanium/draw"
	"github.com/factionparadox/EscapementLinux/internal/titanium/river"
	"github.com/factionparadox/EscapementLinux/internal/titanium/shm"
	"github.com/factionparadox/EscapementLinux/internal/titanium/wl"
	"github.com/factionparadox/EscapementLinux/internal/titanium/wp"
)

// shell is everything titanium draws itself: the plane's background
// under the windows, and the bar and minimap over them. Each is a river
// shell surface (a surface only the window manager can make, placed in
// river's render list like a window), filled from an image in a shared
// memory buffer.
type shell struct {
	background, bar, minimap *surface
	bgW, bgH                 int     // the screen's size when last placed
	controlsW                float64 // how far the bar's control block reaches, for clicks
}

func newShell(t *Titanium) *shell {
	return &shell{
		background: newSurface(t),
		bar:        newSurface(t),
		minimap:    newSurface(t),
	}
}

// update redraws what changed and places everything. It runs in a render
// step, where shell surfaces may be moved.
// With a window fullscreen, the bar and minimap go under the windows.
func (s *shell) update(t *Titanium, status, under bool) {
	if s.bgW != t.outW || s.bgH != t.outH {
		s.bgW, s.bgH = t.outW, t.outH
		status = true
	}
	// The wallpaper is drawn off the main loop and shown when it's ready
	// (wallpaper.go); this asks for a new one if anything it shows changed.
	t.updateWallpaper()
	s.background.node.SetPosition(0, 0)

	if status || s.bar.buf == nil {
		bar, w := draw.Bar(t.outW, t.scale, t.fonts, t.barState())
		s.bar.paint(t, bar)
		s.controlsW = w
		s.minimap.paint(t, draw.Minimap(t.scale, t.fonts, t.mapState()))
	}
	s.bar.node.SetPosition(draw.BarInset, draw.BarTop)
	mh := s.minimap.h
	s.minimap.node.SetPosition(int32(t.outW-draw.MinimapMargin-draw.MinimapWidth), int32(t.outH-draw.MinimapMargin-mh))
	if under {
		s.bar.node.PlaceBottom()
		s.minimap.node.PlaceBottom()
	} else {
		s.bar.node.PlaceTop()
		s.minimap.node.PlaceTop()
	}
	s.background.node.PlaceBottom() // last, so it's under everything
}

// The most of the plane the minimap shows at once.
const mapCols, mapRows = 5, 6

// mapState is the minimap's view of the plane: the part around where you
// are, at most mapCols by mapRows.
func (t *Titanium) mapState() draw.MapState {
	here := t.plane.Here()
	allCols := t.plane.Cols() + 1 // and one to grow into
	allRows := max(t.plane.Rows()+1, 3)
	st := draw.MapState{
		Cols:     min(allCols, mapCols),
		Rows:     min(allRows, mapRows),
		AllCols:  allCols,
		AllRows:  allRows,
		Pet:      t.petForm(),
		Said:     t.pet.Said,
		Labels:   map[[2]int]string{},
		OnScreen: map[[2]int]bool{},
	}
	for _, p := range t.plane.Windows() {
		if w := t.windows[p.ID]; w != nil {
			for k := 0; k < t.plane.Span(p.ID); k++ { // both cells of a wide one
				st.Labels[[2]int{p.Cell.Col + k, p.Cell.Row}] = draw.AppName(w.appID)
			}
		}
		st.Windows++
	}
	if c, ok := t.plane.CellOf(t.plane.Focused()); ok {
		st.Focus, st.HasFocus = [2]int{c.Col, c.Row}, true
	}
	// Scroll the minimap so where you are is in it, keeping it at the
	// plane's top left while that's enough.
	if here.Col >= st.Cols {
		st.FirstCol = min(here.Col-st.Cols/2, allCols-st.Cols)
	}
	if here.Row >= st.Rows {
		st.FirstRow = min(here.Row-st.Rows/2, allRows-st.Rows)
	}
	if len(t.plane.Ranks) > 0 || len(t.plane.Columns) > 0 {
		st.Title = t.plane.Label(here)
	}
	if t.layout.CellW > 0 {
		first := t.view.X / (t.layout.CellW + t.layout.Gap)
		row := t.view.Y / (t.layout.CellH + t.layout.Gap)
		for col := first; col < first+t.layout.PerScreen; col++ {
			st.OnScreen[[2]int{col, row}] = true
		}
	}
	return st
}

// surface is one shell surface and the buffer showing on it.
type surface struct {
	wls      *wl.Surface
	shell    *river.ShellSurface
	node     *river.Node
	viewport *wp.Viewport // shows the buffer at its size in points
	buf      *wl.Buffer
	w, h     int // its size in points
}

func newSurface(t *Titanium) *surface {
	s := &surface{}
	var err error
	if s.wls, err = t.compositor.CreateSurface(); err != nil {
		log.Fatal(err)
	}
	if s.shell, err = t.wm.GetShellSurface(s.wls); err != nil {
		log.Fatal(err)
	}
	if s.node, err = s.shell.GetNode(); err != nil {
		log.Fatal(err)
	}
	t.scaleSurface(s)
	return s
}

// paint shows a canvas on the shell surface, in step with this render.
func (s *surface) paint(t *Titanium, c *draw.Canvas) {
	buf := t.showBuffer(s.wls, s.viewport, c, func() { s.shell.SyncNextCommit() })
	if buf == nil {
		return
	}
	s.buf, s.w, s.h = buf, c.W, c.H
}

// showBuffer shows a canvas on a surface (see shm.Show).
func (t *Titanium) showBuffer(wls *wl.Surface, vp *wp.Viewport, c *draw.Canvas, sync func()) *wl.Buffer {
	return shm.Show(t.shm, wls, vp, c, sync)
}
