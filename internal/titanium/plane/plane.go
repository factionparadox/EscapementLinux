// Package plane is Titanium's desktop model: one flat grid of cells,
// scrolled like a sheet of paper under the screen, with no workspaces.
// Every window sits in one cell. Cells are named like a spreadsheet's:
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
	cell  map[uint32]Cell // and the other way round
	focus uint32          // the focused window, or 0 for none
}

// New makes an empty plane rowWidth cells wide (at least 1).
func New(rowWidth int) *Plane {
	if rowWidth < 1 {
		rowWidth = 1
	}
	return &Plane{RowWidth: rowWidth, at: map[Cell]uint32{}, cell: map[uint32]Cell{}}
}

// Add puts a new window on the plane and focuses it. It goes in the first
// empty cell after the focused one, reading the plane like a page (along
// the row, then down), so a new window opens beside the one you're using.
func (p *Plane) Add(id uint32) Cell {
	start := 0
	if c, ok := p.cell[p.focus]; ok {
		start = p.index(c) + 1
	}
	for i := start; ; i++ {
		c := p.cellAt(i)
		if _, used := p.at[c]; !used {
			p.at[c], p.cell[id] = id, c
			p.focus = id
			return c
		}
	}
}

// NextFree is the cell Add would put a new window in now, so the search
// can say where an app will open ("Open at D3").
func (p *Plane) NextFree() Cell {
	start := 0
	if c, ok := p.cell[p.focus]; ok {
		start = p.index(c) + 1
	}
	for i := start; ; i++ {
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
	delete(p.at, c)
	delete(p.cell, id)
	if p.focus == id {
		p.focus = p.nearest(c)
	}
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
		return false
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

// MoveWindow moves the focused window one cell in a direction, swapping
// with the window there if there is one. Columns stop at the row's width
// and rows at 1; going further down makes a new row.
func (p *Plane) MoveWindow(d Direction) bool {
	from, ok := p.cell[p.focus]
	if !ok {
		return false
	}
	to := from
	switch d {
	case Left:
		to.Col--
	case Right:
		to.Col++
	case Up:
		to.Row--
	case Down:
		to.Row++
	}
	if to.Col < 0 || to.Col >= p.RowWidth || to.Row < 0 {
		return false
	}
	other, occupied := p.at[to]
	p.at[to], p.cell[p.focus] = p.focus, to
	if occupied {
		p.at[from], p.cell[other] = other, from
	} else {
		delete(p.at, from)
	}
	return true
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
