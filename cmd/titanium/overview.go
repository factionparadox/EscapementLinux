package main

import (
	"github.com/factionparadox/EscapementLinux/internal/titanium/draw"
	"github.com/factionparadox/EscapementLinux/internal/titanium/plane"
)

// overview is Super+Tab: the whole plane at once (see draw.Overview).
type overview struct {
	open    bool
	dirty   bool
	sel     plane.Cell
	surface *surface
	hits    []draw.OverviewHit
}

// overviewRows is how many rows the overview shows: those in use and one
// more to go to (at least three), and as far down as the choice has gone.
func (t *Titanium) overviewRows() int {
	return max(t.plane.Rows()+1, 3, t.overview.sel.Row+1)
}

func (t *Titanium) toggleOverview() {
	o := &t.overview
	if o.open {
		o.open, o.dirty = false, true
		return
	}
	o.open, o.dirty, o.sel = true, true, t.plane.Here()
	if t.controls.open {
		t.closeControls()
	}
	t.search.open, t.search.dirty = false, true
	t.panel.open, t.panel.dirty = false, true
	t.settings.open, t.settings.dirty = false, true
}

// overviewKey handles a key while the overview is open.
func (t *Titanium) overviewKey(key uint32) {
	o := &t.overview
	switch t.search.keymap.Sym(key, t.search.mods) {
	case symEscape:
		o.open = false
	case symLeft:
		o.sel.Col = max(0, o.sel.Col-1)
	case symRight:
		// As far as one column past the last in use: the plane goes on.
		o.sel.Col = min(t.plane.Cols(), o.sel.Col+1)
	case symUp:
		o.sel.Row = max(0, o.sel.Row-1)
	case symDown:
		// As far as row 9 (Super+9's), or one past the last in use.
		o.sel.Row = min(max(t.plane.Rows(), 8), o.sel.Row+1)
	case symTab:
		// The next window after the chosen cell, in reading order.
		ws := t.plane.Windows()
		for i, p := range ws {
			if p.Cell.Row > o.sel.Row || p.Cell.Row == o.sel.Row && p.Cell.Col > o.sel.Col {
				o.sel = p.Cell
				break
			}
			if i == len(ws)-1 {
				o.sel = ws[0].Cell
			}
		}
	case symReturn, symKPEnter, symSpace:
		t.goToCell(o.sel)
	}
	o.dirty = true
	t.wm.ManageDirty()
}

// goToCell goes to a cell from the overview and closes it.
func (t *Titanium) goToCell(c plane.Cell) {
	// The second cell of a wide window is that window too.
	if id := t.plane.At(c); id != 0 {
		c, _ = t.plane.CellOf(id)
	}
	t.plane.GoTo(c)
	t.floatFocus = 0
	t.overview.open, t.overview.dirty = false, true
	t.focusChanged = true
	t.wm.ManageDirty()
}

// clickOverview goes to the cell clicked.
func (t *Titanium) clickOverview(x, y int) {
	for _, h := range t.overview.hits {
		if fx, fy := float64(x), float64(y); fx >= h.X && fx < h.X+h.W && fy >= h.Y && fy < h.Y+h.H {
			t.goToCell(plane.Cell{Col: h.Col, Row: h.Row})
			return
		}
	}
}

// placeOverview draws and places the overview in a render step.
func (t *Titanium) placeOverview() {
	o := &t.overview
	if o.surface == nil {
		if !o.open {
			return
		}
		o.surface = newSurface(t)
	}
	if o.dirty {
		o.dirty = false
		if o.open {
			st := draw.OverviewState{Cols: max(t.plane.Cols()+1, o.sel.Col+1), Rows: t.overviewRows(), Sel: [2]int{o.sel.Col, o.sel.Row},
				RankNames: t.plane.Ranks, ColumnNames: t.plane.Columns}
			focused := t.plane.Focused()
			for _, p := range t.plane.Windows() {
				if w := t.windows[p.ID]; w != nil {
					st.Windows = append(st.Windows, draw.OverviewWindow{Col: p.Cell.Col, Row: p.Cell.Row,
						Span: t.plane.Span(p.ID), App: draw.AppName(w.appID), Title: w.title, Focused: p.ID == focused})
				}
			}
			aspect := 660.0 / 808
			if t.layout.CellH > 0 {
				aspect = float64(t.layout.CellW) / float64(t.layout.CellH)
			}
			c, hits := draw.Overview(t.outW, t.outH, t.scale, t.fonts, st, aspect)
			o.surface.paint(t, c)
			o.hits = hits
		} else {
			o.surface.clear()
			o.hits = nil
		}
	}
	if o.open {
		o.surface.node.SetPosition(0, 0)
		o.surface.node.PlaceTop()
	}
}
