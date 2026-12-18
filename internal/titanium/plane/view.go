package plane

// The geometry of the plane on a screen, following the approved design
// (the "Desktop: the plane" board): on a 1440×960 screen, cells 660×808 a
// gap of 40 apart, two side by side, under a band of 72 for the bar, with
// the neighbouring cells peeking in at the edges to show the plane goes on.

// Layout is the plane's geometry for one screen size.
type Layout struct {
	ScreenW, ScreenH int
	Gap              int // between cells and at the screen's edges
	Top              int // the band at the top kept for the bar
	PerScreen        int // columns that fit on the screen at once
	CellW, CellH     int
}

// BarBand is the height kept clear at the top: the bar's 48, its 10 above
// and 14 below.
const BarBand = 72

// NewLayout works out cell sizes for a screen. Two columns fit when each
// can be at least 480 wide; otherwise one, as on a small laptop or a
// portrait screen.
func NewLayout(w, h, gap int) Layout {
	if gap <= 0 {
		gap = 40
	}
	l := Layout{ScreenW: w, ScreenH: h, Gap: gap, Top: BarBand, PerScreen: 2}
	if (w-3*gap)/2 < 480 {
		l.PerScreen = 1
	}
	l.CellW = (w - (l.PerScreen+1)*gap) / l.PerScreen
	l.CellH = h - l.Top - 2*gap
	if l.CellH < 100 {
		l.CellH = 100
	}
	return l
}

// Origin is a cell's top-left corner on the plane, before scrolling.
func (l Layout) Origin(c Cell) (x, y int) {
	return l.Gap + c.Col*(l.CellW+l.Gap), l.Top + c.Row*(l.CellH+l.Gap)
}

// Width is how wide a window of span cells is drawn: the cells and the
// gap between them. On a screen one cell wide, a two-cell window is one
// cell wide (it can't be wider than the screen).
func (l Layout) Width(span int) int {
	span = min(span, l.PerScreen)
	return span*l.CellW + (span-1)*l.Gap
}

// View is the part of the plane on screen: the plane's coordinates of the
// screen's top-left corner.
type View struct{ X, Y int }

// OnScreen is where a cell's top-left corner is on the screen.
func (l Layout) OnScreen(v View, c Cell) (x, y int) {
	px, py := l.Origin(c)
	return px - v.X, py - v.Y
}

// Follow moves the view the least it can so cell c is wholly on screen;
// with centre, it puts c in the middle instead. Scrolling is by whole cells
// (the view's corner always sits at a cell's corner minus the gap), so
// windows land where the grid says rather than at odd offsets.
func (l Layout) Follow(v View, c Cell, centre bool) View {
	return l.FollowSpan(v, c, 1, centre)
}

// FollowSpan is Follow for a window span cells wide.
func (l Layout) FollowSpan(v View, c Cell, span int, centre bool) View {
	span = min(span, l.PerScreen)
	stepX, stepY := l.CellW+l.Gap, l.CellH+l.Gap
	if centre && l.PerScreen > 1 {
		// Centring a two-wide screen on one cell means half a cell either
		// side; the view moves by half cells to do it.
		ox, _ := l.Origin(c)
		v.X = ox + l.Width(span)/2 - l.ScreenW/2
	} else {
		first := v.X / stepX // the leftmost column fully on screen
		switch {
		case c.Col < first:
			first = c.Col
		case c.Col+span > first+l.PerScreen:
			first = c.Col + span - l.PerScreen
		}
		v.X = first * stepX
	}
	v.Y = c.Row * stepY // one row on screen at a time
	return v
}
