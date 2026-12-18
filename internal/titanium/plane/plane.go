// Package plane is Titanium's desktop model: one flat grid of cells,
// scrolled like a sheet of paper under the screen, with no workspaces.
// Every window sits in one cell, or across two side by side (Super+R). Cells are named like a spreadsheet's:
// columns A, B, C… and rows 1, 2, 3…, so "B3" is the second column of the
// third row, and that name is what the bar and the minimap show.
//
// This package is only the arrangement: where windows are, which has
// focus, and which part of the plane the screen shows. It knows nothing
// of Wayland, so it is tested on its own; cmd/titanium turns it into
// requests to river.
package plane

import (
	"fmt"
	"sort"
)

// Cell is a place on the plane: Col 0 is column A, Row 0 is row 1.
type Cell struct{ Col, Row int }

// Name is the cell's spreadsheet name: {1, 2} is "B3".
func (c Cell) Name() string {
	col, n := "", c.Col
	for {
		col = string(rune('A'+n%26)) + col
		n = n/26 - 1
		if n < 0 {
			break
		}
	}
	return fmt.Sprintf("%s%d", col, c.Row+1)
}

// Plane is the grid and what is on it. Windows are identified by an ID
// the caller chooses (cmd/titanium uses river's object IDs).
type Plane struct {
	// RowWidth is how many columns a row has before new windows go on to
	// the next row (config.star's plane(row_width = …)).
	RowWidth int

	at    map[Cell]uint32 // which window is in each occupied cell
	cell  map[uint32]Cell // and the other way round: a window's first cell
	span  map[uint32]int  // windows two cells wide (one, if not here)
	focus uint32          // the focused window, or 0 for none
	// here is where you are with no window focused: an empty row jumped to
	// with Super+number. New windows open there.
	here Cell
}

// New makes an empty plane rowWidth cells wide (at least 1).
func New(rowWidth int) *Plane {
	if rowWidth < 1 {
		rowWidth = 1
	}
	return &Plane{RowWidth: rowWidth, at: map[Cell]uint32{}, cell: map[uint32]Cell{}, span: map[uint32]int{}}
}

// Add puts a new window on the plane and focuses it. It goes in the first
// empty cell after the focused one, reading the plane like a page (along
// the row, then down), so a new window opens beside the one you're using.
func (p *Plane) Add(id uint32) Cell {
	c := p.NextFree()
	p.at[c], p.cell[id] = id, c
	p.focus = id
	return c
}

// start is where looking for a free cell begins: after the focused window,
// or at the place jumped to when nothing is focused.
func (p *Plane) start() int {
	if c, ok := p.cell[p.focus]; ok {
		return p.index(c) + p.Span(p.focus)
	}
	return p.index(p.here)
}

// NextFree is the cell Add would put a new window in now, so the search
// can say where an app will open ("Open at D3").
func (p *Plane) NextFree() Cell {
	for i := p.start(); ; i++ {
		if c := p.cellAt(i); p.at[c] == 0 {
			return c
		}
	}
}

// Remove takes a window off the plane. If it had focus, focus goes to its
// nearest neighbour, so closing a window leaves you somewhere nearby.
func (p *Plane) Remove(id uint32) {
	c, ok := p.cell[id]
	if !ok {
		return
	}
	for _, f := range p.footprint(id) {
		delete(p.at, f)
	}
	delete(p.cell, id)
	delete(p.span, id)
	if p.focus == id {
		p.focus = p.nearest(c)
		if p.focus == 0 {
			p.here = c
		}
	}
}

// Span is how many cells wide a window is: 1, or 2.
func (p *Plane) Span(id uint32) int {
	if p.span[id] == 2 {
		return 2
	}
	return 1
}

// footprint is the cells a window covers.
func (p *Plane) footprint(id uint32) []Cell {
	c, ok := p.cell[id]
	if !ok {
		return nil
	}
	if p.Span(id) == 2 {
		return []Cell{c, {c.Col + 1, c.Row}}
	}
	return []Cell{c}
}

// SetWide makes a window two cells wide, or one again. Widening takes the
// cell to its right (or, at the end of a row, the one to its left); a
// window there moves to the next free cell. It reports whether anything
// changed: a row one cell wide has no room for it.
func (p *Plane) SetWide(id uint32, wide bool) bool {
	c, ok := p.cell[id]
	if !ok || wide == (p.Span(id) == 2) {
		return false
	}
	if !wide {
		delete(p.at, Cell{c.Col + 1, c.Row})
		delete(p.span, id)
		return true
	}
	if p.RowWidth < 2 {
		return false
	}
	other := Cell{c.Col + 1, c.Row}
	if other.Col >= p.RowWidth {
		other = Cell{c.Col - 1, c.Row}
	}
	displaced := p.at[other]
	if displaced != 0 {
		if p.Span(displaced) == 2 {
			p.SetWide(displaced, false) // it gives up its second cell first
			displaced = p.at[other]
		}
		if displaced != 0 {
			delete(p.at, other)
			delete(p.cell, displaced)
		}
	}
	if other.Col < c.Col {
		delete(p.at, c)
		c = other
		p.cell[id] = c
	}
	p.span[id] = 2
	p.at[c], p.at[Cell{c.Col + 1, c.Row}] = id, id
	if displaced != 0 {
		// It goes to the first free cell after the widened window.
		for i := p.index(c) + 2; ; i++ {
			if f := p.cellAt(i); p.at[f] == 0 {
				p.at[f], p.cell[displaced] = displaced, f
				break
			}
		}
	}
	return true
}

// Here is where you are on the plane: the focused window's cell, or the
// place jumped to (an empty row) when nothing is focused.
func (p *Plane) Here() Cell {
	if c, ok := p.cell[p.focus]; ok {
		return c
	}
	return p.here
}

// GoToRow focuses the first window of a row (Super+number). An empty row
// is still gone to: nothing is focused, and new windows open there.
func (p *Plane) GoToRow(row int) {
	for _, w := range p.Windows() {
		if w.Cell.Row == row {
			p.focus = w.ID
			return
		}
	}
	p.focus, p.here = 0, Cell{0, row}
}

// SendToRow moves the focused window to the first place in a row with room
// for it, and goes with it. It reports whether there was room.
func (p *Plane) SendToRow(row int) bool {
	id := p.focus
	from, ok := p.cell[id]
	if !ok || from.Row == row {
		return false
	}
	w := p.Span(id)
	for col := 0; col+w <= p.RowWidth; col++ {
		free := true
		for k := 0; k < w; k++ {
			if p.at[Cell{col + k, row}] != 0 {
				free = false
			}
		}
		if free {
			for _, f := range p.footprint(id) {
				delete(p.at, f)
			}
			p.cell[id] = Cell{col, row}
			for _, f := range p.footprint(id) {
				p.at[f] = id
			}
			return true
		}
	}
	return false
}

// Focused is the focused window, 0 if there are none.
func (p *Plane) Focused() uint32 { return p.focus }

// Focus focuses a window, if it's on the plane.
func (p *Plane) Focus(id uint32) {
	if _, ok := p.cell[id]; ok {
		p.focus = id
	}
}

// CellOf is where a window is.
func (p *Plane) CellOf(id uint32) (Cell, bool) {
	c, ok := p.cell[id]
	return c, ok
}

// At is the window in a cell, 0 if it's empty.
func (p *Plane) At(c Cell) uint32 { return p.at[c] }

// Windows lists every window with its cell, in page order.
func (p *Plane) Windows() []Placed {
	out := make([]Placed, 0, len(p.cell))
	for id, c := range p.cell {
		out = append(out, Placed{id, c})
	}
	sort.Slice(out, func(i, j int) bool { return p.index(out[i].Cell) < p.index(out[j].Cell) })
	return out
}

// Placed is a window and its cell.
type Placed struct {
	ID   uint32
	Cell Cell
}

// Rows is how many rows the plane has in use (at least 1), for the minimap.
func (p *Plane) Rows() int {
	rows := 1
	for c := range p.at {
		rows = max(rows, c.Row+1)
	}
	return rows
}

// Direction is one of the four ways to move on the plane.
type Direction int

const (
	Left Direction = iota
	Right
	Up
	Down
)

// MoveFocus focuses the nearest window in a direction: along the row or
// column first, and failing that the closest one anywhere on that side.
// It reports whether focus moved.
func (p *Plane) MoveFocus(d Direction) bool {
	from, ok := p.cell[p.focus]
	if !ok {
		from = p.here // on an empty row: from where you are
	}
	best, bestScore := uint32(0), 1<<30
	for id, c := range p.cell {
		dc, dr := c.Col-from.Col, c.Row-from.Row
		var along, across int
		switch d {
		case Left:
			along, across = -dc, dr
		case Right:
			along, across = dc, dr
		case Up:
			along, across = -dr, dc
		case Down:
			along, across = dr, dc
		}
		if along <= 0 {
			continue // not on that side
		}
		// Straight ahead beats diagonal: being off the line counts for
		// more than being further along it.
		score := along + 4*abs(across)
		if score < bestScore {
			best, bestScore = id, score
		}
	}
	if best == 0 {
		return false
	}
	p.focus = best
	return true
}

// MoveWindow moves the focused window one cell in a direction, trading
// places with whatever is there. Along a row, a neighbour trades places
// whole (a two-cell window passes a one-cell one in one move); up or down,
// the windows above or below must fit in the cells it leaves. Columns stop
// at the row's width and rows at 1; going further down makes a new row.
func (p *Plane) MoveWindow(d Direction) bool {
	id := p.focus
	from, ok := p.cell[id]
	if !ok {
		return false
	}
	w := p.Span(id)
	switch d {
	case Left, Right:
		// The neighbour on that side, if any, and its width.
		var n Cell
		if d == Right {
			n = Cell{from.Col + w, from.Row}
		} else {
			n = Cell{from.Col - 1, from.Row}
		}
		if n.Col < 0 || n.Col >= p.RowWidth {
			return false
		}
		other := p.at[n]
		if other == 0 {
			step := 1
			if d == Left {
				step = -1
			}
			p.place(id, Cell{from.Col + step, from.Row})
			return true
		}
		ow := p.Span(other)
		oc := p.cell[other]
		// Trade places: the pair keeps the same cells between them.
		if d == Right {
			p.place2(id, Cell{from.Col + ow, from.Row}, other, from)
		} else {
			p.place2(id, oc, other, Cell{oc.Col + w, from.Row})
		}
		return true
	default:
		to := from
		if d == Up {
			to.Row--
		} else {
			to.Row++
		}
		if to.Row < 0 {
			return false
		}
		// Whatever is in the cells it moves into must lie within them, to
		// move into the cells it leaves, column for column.
		seen := map[uint32]bool{}
		for k := 0; k < w; k++ {
			o := p.at[Cell{to.Col + k, to.Row}]
			if o == 0 || seen[o] {
				continue
			}
			seen[o] = true
			oc := p.cell[o]
			if oc.Col < to.Col || oc.Col+p.Span(o) > to.Col+w {
				return false
			}
		}
		moves := map[uint32]Cell{id: to}
		for o := range seen {
			oc := p.cell[o]
			moves[o] = Cell{oc.Col, from.Row}
		}
		p.placeAll(moves)
		return true
	}
}

// place moves one window to a new first cell.
func (p *Plane) place(id uint32, c Cell) { p.placeAll(map[uint32]Cell{id: c}) }

// place2 moves two windows at once.
func (p *Plane) place2(a uint32, ac Cell, b uint32, bc Cell) {
	p.placeAll(map[uint32]Cell{a: ac, b: bc})
}

// placeAll moves windows to new first cells together: all are lifted off
// the grid first, then put down, so they can trade cells.
func (p *Plane) placeAll(moves map[uint32]Cell) {
	for id := range moves {
		for _, f := range p.footprint(id) {
			delete(p.at, f)
		}
	}
	for id, c := range moves {
		p.cell[id] = c
		for _, f := range p.footprint(id) {
			p.at[f] = id
		}
	}
}

// index is a cell's place in page order; cellAt is the reverse.
func (p *Plane) index(c Cell) int  { return c.Row*p.RowWidth + c.Col }
func (p *Plane) cellAt(i int) Cell { return Cell{i % p.RowWidth, i / p.RowWidth} }

// nearest is the window closest to a cell (ties going to the earlier one
// in page order), or 0 if the plane is empty.
func (p *Plane) nearest(c Cell) uint32 {
	best, bestD := uint32(0), 1<<30
	for _, w := range p.Windows() {
		if d := abs(w.Cell.Col-c.Col) + abs(w.Cell.Row-c.Row); d < bestD {
			best, bestD = w.ID, d
		}
	}
	return best
}

func abs(n int) int {
	if n < 0 {
		return -n
	}
	return n
}

// GoTo goes to a cell (the overview): the window there, if there is one;
// otherwise the cell itself, with nothing focused, for new windows to open
// in.
func (p *Plane) GoTo(c Cell) {
	if id := p.at[c]; id != 0 {
		p.focus = id
		return
	}
	p.focus, p.here = 0, c
}
