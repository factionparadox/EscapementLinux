package draw

import "fmt"

// Overview (Super+Tab): the whole plane at once, every row and every
// window, to pick a place to go. The rows are numbered as Super+1 to 9 go
// to them.

// OverviewWindow is one window on the overview.
type OverviewWindow struct {
	Col, Row, Span int
	App, Title     string
	Focused        bool
}

// OverviewState is what the overview shows.
type OverviewState struct {
	Cols, Rows int
	Windows    []OverviewWindow
	Sel        [2]int // the chosen cell
	// The ranks' and columns' names, from the first ("" unnamed): shown in
	// the margins in place of the rows' numbers and columns' letters.
	RankNames, ColumnNames []string
}

// nameAt is the ith name, or "".
func nameAt(names []string, i int) string {
	if i < len(names) {
		return names[i]
	}
	return ""
}

// OverviewHit is a cell a click goes to.
type OverviewHit struct {
	X, Y, W, H float64
	Col, Row   int
}

// Overview draws the plane small, and says where each cell is.
func Overview(w, h int, scale float64, f *Fonts, st OverviewState, cellAspect float64) (*Canvas, []OverviewHit) {
	W, H := float64(w), float64(h)
	c := NewCanvas(w, h, scale, f)
	c.Rect(0, 0, W, H, Plane)
	c.Text(56, 88, "Plane", true, 32, Ink)
	count := fmt.Sprintf("%d × %d · %d %s", st.Cols, st.Rows, len(st.Windows), plural(len(st.Windows), "window", "windows"))
	c.Text(W-56-c.Measure(count, false, 15), 88, count, false, 15, Muted)
	c.Rect(56, 100, W-112, 3, Ink)

	// The cells: as big as fit, the screen's shape, with the ranks' names
	// (or the rows' numbers) in a margin on the left, and the columns'
	// names above, when they have them.
	const gap = 12.0
	numW := 40.0
	for r := 0; r < st.Rows; r++ {
		if n := nameAt(st.RankNames, r); n != "" {
			numW = max(numW, min(200, c.Measure(n, true, 15)+24))
		}
	}
	areaX, areaY := 56+numW, 136.0
	named := false
	for col := 0; col < st.Cols; col++ {
		named = named || nameAt(st.ColumnNames, col) != ""
	}
	if named {
		areaY += 26
	}
	areaW, areaH := W-112-numW, H-136-88
	cw := (areaW - gap*float64(st.Cols-1)) / float64(st.Cols)
	ch := cw / cellAspect
	if tall := (areaH - gap*float64(st.Rows-1)) / float64(st.Rows); ch > tall {
		ch, cw = tall, tall*cellAspect
	}
	at := func(col, row int) (float64, float64) {
		return areaX + float64(col)*(cw+gap), areaY + float64(row)*(ch+gap)
	}
	var hits []OverviewHit
	if named {
		for col := 0; col < st.Cols; col++ {
			x, _ := at(col, 0)
			if n := nameAt(st.ColumnNames, col); n != "" {
				c.Text(x, areaY-12, c.Fit(n, true, 13, cw), true, 13, Ink)
			}
		}
	}
	for r := 0; r < st.Rows; r++ {
		_, y := at(0, r)
		n := fmt.Sprint(r + 1)
		col := Muted
		if name := nameAt(st.RankNames, r); name != "" {
			n, col = c.Fit(name, true, 15, numW-16), Ink
		}
		c.Text(56, y+22, n, true, 15, col)
		for col := 0; col < st.Cols; col++ {
			x, y := at(col, r)
			c.Rect(x, y, cw, ch, Rule)
			c.Rect(x+1, y+1, cw-2, ch-2, Cellbg)
			hits = append(hits, OverviewHit{x, y, cw, ch, col, r})
		}
	}
	for _, win := range st.Windows {
		x, y := at(win.Col, win.Row)
		ww := cw*float64(win.Span) + gap*float64(win.Span-1)
		c.Pressed(x, y, ww, ch, 4, 3)
		if win.Focused {
			c.Rect(x, y, ww, 4, Red)
		}
		c.Text(x+14, y+30, c.Fit(win.App, true, 15, ww-28), true, 15, Ink)
		for i, l := range c.Wrap(win.Title, false, 13, ww-28, max(1, int((ch-56)/18))) {
			c.Text(x+14, y+52+float64(i)*18, l, false, 13, Muted)
		}
	}
	// The chosen cell, framed in red.
	sx, sy := at(st.Sel[0], st.Sel[1])
	sw := cw
	for _, win := range st.Windows {
		if win.Col == st.Sel[0] && win.Row == st.Sel[1] {
			sw = cw*float64(win.Span) + gap*float64(win.Span-1)
		}
	}
	c.Frame(sx-4, sy-4, sw+8, ch+8, 3, Red)

	x := 56.0
	for _, k := range [][2]string{{"Arrows", "choose"}, {"Enter", "go"}, {"Tab", "next window"}, {"Esc", "close"}} {
		x += keyCapWide(c, x, H-48, k[0]) + 8
		x += c.Text(x, H-32, k[1], false, 13, Muted) + 24
	}
	return c, hits
}
