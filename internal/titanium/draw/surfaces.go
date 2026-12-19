package draw

import (
	"fmt"
	"image/color"
	"strings"
	"unicode"
)

// ── The bar ─────────────────────────────────────────────────────────────

// BarState is what the bar shows.
type BarState struct {
	Cell  string // the focused window's cell, "B3"
	App   string // its program, "Crystal"
	Title string // its title
	Date  string // "Wed 16 Dec"
	Time  string // "16:47"
	Pet   string // the companion's form, at the bar's end; "" for none
	// The control block at the left end: battery, Wi-Fi, power.
	Controls BarControls
}

// BarHeight is the bar's height; it is drawn BarInset in from the screen's
// sides and BarTop down from its top.
const (
	BarHeight = 48
	BarInset  = 12
	BarTop    = 10
)

// Bar draws the bar for a screen w wide. The canvas is the bar's own size
// plus the 1px rule under it. controls is how far the control block at its
// left end reaches, for clicks.
func Bar(w int, scale float64, f *Fonts, st BarState) (c *Canvas, controls float64) {
	bw := float64(w - 2*BarInset)
	c = NewCanvas(int(bw), BarHeight+1, scale, f)
	c.Pressed(0, 0, bw, BarHeight, 12, 3)

	const size, base = 14.0, 29.0 // type size, and its baseline in the bar
	// Left: the controls, then where you are and what's there.
	controls = 8 + barControls(c, 8, st.Controls)
	x := controls + 16

	// Left: where you are and what's there.
	if st.Cell != "" {
		x += c.Text(x, base, st.Cell, true, size, Ink) + 20
		if st.App != "" {
			x += c.Text(x, base, st.App, false, size, Muted) + 20
		}
	}

	// Right, laid out from the right edge inwards: the companion, the time
	// in its block, the date.
	r := bw - 8
	if st.Pet != "" {
		r -= PetSize(2)
		c.Pet(r, 8, 2, st.Pet)
		r -= 12
	}
	if st.Time != "" {
		tw := c.Measure(st.Time, true, size) + 24
		r -= tw
		c.RoundRect(r, 9, tw, 30, 2, Ink)
		c.Text(r+12, base, st.Time, true, size, Paper)
		r -= 20
	}
	if st.Date != "" {
		r -= c.Measure(st.Date, false, size)
		c.Text(r, base, st.Date, false, size, Ink)
		r -= 20
	}

	// The title takes what's left in the middle.
	if st.Title != "" && r-x > 40 {
		c.Text(x, base, c.Fit(st.Title, true, size, r-x), true, size, Ink)
	}
	return c, controls
}

// meter draws ten segments in a track, lit from the left in proportion to
// pct: a Rams-style level meter, not a progress pill.
func meter(c *Canvas, x, y, w, h float64, pct int) {
	c.RoundRect(x, y, w, h, 2, Plane)
	lit := (pct + 5) / 10
	segW := (w - 12 - 9*3) / 10
	for i := 0; i < 10; i++ {
		col := Rule
		if i < lit {
			col = Ink
		}
		c.RoundRect(x+6+float64(i)*(segW+3), y+3, segW, h-6, 2, col)
	}
}

// ── The minimap ─────────────────────────────────────────────────────────

// MapState is what the minimap shows: the part of the plane around where
// you are (the plane has no edge, so the minimap is a window onto it), and
// what's in it.
type MapState struct {
	Cols, Rows         int               // the cells shown
	FirstCol, FirstRow int               // the top-left cell shown
	AllCols, AllRows   int               // the plane in use, for the count
	Title              string            // where you are, when ranks or columns are named; else "Plane"
	Labels             map[[2]int]string // cell (col, row) → the program in it
	Focus              [2]int            // the focused cell
	HasFocus           bool
	OnScreen           map[[2]int]bool // cells the screen shows now
	Windows            int
	Pet                string // the companion's form, "" for none
	Said               string // what it's saying
}

// MinimapWidth is the minimap card's width. It sits MinimapMargin in from
// the screen's bottom-right corner.
const (
	MinimapWidth  = 300
	MinimapMargin = 24
)

// MinimapHeight is the card's height for a number of rows, and whether
// the companion lives in it.
func MinimapHeight(rows int, pet bool) int {
	h := 16 + 16 + 10 + rows*29 - 3 + 16 + 4
	if pet {
		h += 10 + 1 + 10 + 48
	}
	return h
}

// Minimap draws the minimap card, with the companion along its foot.
func Minimap(scale float64, f *Fonts, st MapState) *Canvas {
	h := MinimapHeight(st.Rows, st.Pet != "")
	c := NewCanvas(MinimapWidth, h+2, scale, f)
	c.Pressed(0, 0, MinimapWidth, float64(h), 20, 4)

	count := fmt.Sprintf("%d × %d · %d %s", max(st.AllCols, st.Cols), max(st.AllRows, st.Rows), st.Windows, plural(st.Windows, "window", "windows"))
	cw0 := c.Measure(count, false, 12)
	c.Text(MinimapWidth-16-cw0, 28, count, false, 12, Muted)
	title := st.Title
	if title == "" {
		title = "Plane"
	}
	c.Text(16, 28, c.Fit(title, true, 12, MinimapWidth-48-cw0), true, 12, Ink)

	inner := float64(MinimapWidth - 32)
	cw := (inner - float64(st.Cols-1)*3) / float64(st.Cols)
	// Short red ticks at an edge say the plane goes on that way.
	gridH := float64(st.Rows)*29 - 3
	if st.FirstCol > 0 {
		c.Rect(10, 42+gridH/2-8, 2, 16, Red)
	}
	if st.FirstCol+st.Cols < st.AllCols {
		c.Rect(MinimapWidth-12, 42+gridH/2-8, 2, 16, Red)
	}
	if st.FirstRow > 0 {
		c.Rect(MinimapWidth/2-8, 37, 16, 2, Red)
	}
	if st.FirstRow+st.Rows < st.AllRows {
		c.Rect(MinimapWidth/2-8, 42+gridH+2, 16, 2, Red)
	}
	for row := 0; row < st.Rows; row++ {
		for col := 0; col < st.Cols; col++ {
			x, y := 16+float64(col)*(cw+3), 42+float64(row)*29
			k := [2]int{st.FirstCol + col, st.FirstRow + row}
			label := st.Labels[k]
			switch {
			case st.HasFocus && k == st.Focus:
				c.Rect(x, y, cw, 26, Red)
				c.Frame(x, y, cw, 26, 2, Ink)
				cellLabel(c, x, y, cw, label, White)
			case st.OnScreen[k]:
				c.Frame(x, y, cw, 26, 2, Ink)
				cellLabel(c, x, y, cw, label, Ink)
			default:
				c.Frame(x, y, cw, 26, 1, Rule)
				cellLabel(c, x, y, cw, label, Muted)
			}
		}
	}
	if st.Pet != "" {
		// The companion and what it's saying, as on the board: its LCD,
		// and its words on a panel of the same green, in its pixel voice.
		y := 42 + float64(st.Rows)*29 - 3 + 10
		c.Rect(16, y, MinimapWidth-32, 1, Rule)
		y += 11
		c.Pet(16, y, 3, st.Pet)
		bx, bw := 16+PetSize(3)+10, float64(MinimapWidth)-32-PetSize(3)-10
		lines := c.WrapPixel(st.Said, 11, bw-16, 2)
		bh := 16 + float64(len(lines))*15
		c.RoundRect(bx, y+48-bh, bw, bh, 6, LCD)
		for i, line := range lines {
			c.PixelText(bx+8, y+48-bh+8+11+float64(i)*15, line, 11, LCDInk)
		}
	}
	return c
}

func cellLabel(c *Canvas, x, y, w float64, s string, col interface{ RGBA() (r, g, b, a uint32) }) {
	if s != "" {
		c.Text(x+4, y+12, c.Fit(s, false, 9, w-6), false, 9, col)
	}
}

func plural(n int, one, many string) string {
	if n == 1 {
		return one
	}
	return many
}

// ownNames are the names of Escapement's own windows whose app IDs aren't.
var ownNames = map[string]string{"escapement-installer": "Installer"}

// AppName turns a Wayland app ID into the name the bar and minimap show:
// the last part of a reverse-domain ID, capitalised ("org.mozilla.firefox"
// → "Firefox", "crystal" → "Crystal").
func AppName(appID string) string {
	if i := strings.LastIndexByte(appID, '.'); i >= 0 {
		appID = appID[i+1:]
	}
	if appID == "" {
		return ""
	}
	// Escapement's own, whose IDs aren't their names.
	if n, ok := ownNames[appID]; ok {
		return n
	}
	r := []rune(appID)
	r[0] = unicode.ToUpper(r[0])
	return string(r)
}

// ── Title bars ──────────────────────────────────────────────────────────

// TitleHeight is a window's title bar: a 4px strip (red on the focused
// window, the window's own grey otherwise) and a 32px bar under it.
const TitleHeight = 36

// TitleBar draws a window's title bar, w wide: its title on the left, and
// on the right where it is and what it is ("B3 · Editor"), as on the board.
func TitleBar(w int, scale float64, f *Fonts, focused bool, title, where string) *Canvas {
	c := NewCanvas(w, TitleHeight, scale, f)
	bg := Cellbg
	if focused {
		bg = Face // the focused window's lighter face
	}
	c.Rect(0, 0, float64(w), TitleHeight, bg)
	if focused {
		c.Rect(0, 0, float64(w), 4, Red)
	}
	c.Rect(0, TitleHeight-1, float64(w), 1, Rule) // the rule above the content
	// The window's grey outline continues up the bar's sides (and over its
	// top, where there's no red strip): titanium draws the bar 1px wider
	// each side than the window, to meet the outline river draws.
	c.Rect(0, 0, 1, TitleHeight, Rule)
	c.Rect(float64(w)-1, 0, 1, TitleHeight, Rule)
	if !focused {
		c.Rect(0, 0, float64(w), 1, Rule)
	}

	const size, base = 13.0, 4 + 21.0
	right := 0.0
	if where != "" {
		right = c.Measure(where, false, size)
		c.Text(float64(w)-17-right, base, where, false, size, Muted)
	}
	if title != "" {
		room := float64(w) - 32 - right - 16
		if room > 20 {
			c.Text(17, base, c.Fit(title, focused, size, room), focused, size, Ink)
		}
	}
	return c
}

// ── Search ──────────────────────────────────────────────────────────────

// MarkRed is the darker red that marks the matched part of a result (the
// board's #A8140E), readable as text where the bright red is a fill.
var MarkRed = rgb(0xA8, 0x14, 0x0E)

// SearchRow is one result: its text, which bytes of it matched (Start ==
// End for none), and the note on the right ("Settings", "Window at D3").
type SearchRow struct {
	Text       string
	Start, End int
	Note       string
}

// SearchSection is a titled group of results ("Apps", "On the plane").
type SearchSection struct {
	Title string
	Rows  []SearchRow
}

// SearchState is what the search column shows. Selected counts rows
// across all sections; the selected row is drawn as the board's red bar,
// with SelectedNote (say, "Open at D3 · Enter") on its right.
type SearchState struct {
	Query        string
	Count        string
	Sections     []SearchSection
	Selected     int
	SelectedNote string
}

// SearchWidth is the search column's width; it runs the screen's height.
const SearchWidth = 640

// Search draws the search column, h tall.
func Search(h int, scale float64, f *Fonts, st SearchState) *Canvas {
	c := NewCanvas(SearchWidth, h, scale, f)
	c.Rect(0, 0, SearchWidth, float64(h), Cellbg)
	c.Rect(SearchWidth-1, 0, 1, float64(h), Rule)

	const left, right = 56.0, SearchWidth - 56.0
	y := 48.0
	c.Text(left, y+12, "SEARCH EVERYTHING", true, 12, Muted)
	y += 20

	// The query, large, on a heavy rule; a block cursor after it.
	qy := y + 48
	q := st.Query
	qw := 0.0
	if q != "" {
		qw = c.Text(left, qy, c.Fit(q, true, 48, right-left-120), true, 48, Ink)
	}
	c.Rect(left+qw+4, qy-38, 4, 44, Red)
	if st.Count != "" {
		c.Text(right-c.Measure(st.Count, false, 13), qy, st.Count, false, 13, Muted)
	}
	y = qy + 8
	c.Rect(left, y, right-left, 3, Ink)
	y += 3 + 32

	row := 0
	for _, sec := range st.Sections {
		if len(sec.Rows) == 0 {
			continue
		}
		if y > float64(h)-120 {
			break // no room for more; the best are already shown
		}
		c.Text(left, y+12, strings.ToUpper(sec.Title), true, 12, Muted)
		y += 12 + 6
		for _, r := range sec.Rows {
			if y > float64(h)-80 {
				break
			}
			if row == st.Selected {
				// The chosen result: a red bar across the column's
				// width (12px past the text either side), name large.
				c.Rect(left-12, y, right-left+24, 48, Red)
				note := st.SelectedNote
				nw := c.Measure(note, false, 13)
				c.Text(left, y+34, c.Fit(r.Text, true, 28, right-left-nw-24), true, 28, White)
				c.Text(right-nw, y+30, note, false, 13, White)
				y += 48 + 6
			} else {
				marked(c, left, y+26, c.Fit(r.Text, false, 20, right-left-160), r.Start, r.End, 20)
				c.Text(right-c.Measure(r.Note, false, 13), y+24, r.Note, false, 13, Muted)
				y += 34 + 6
			}
			row++
		}
		y += 26
	}

	// Keys, along the foot of the column.
	c.Rect(left, float64(h)-64, right-left, 1, Rule)
	x := left
	for _, k := range [][2]string{{"Enter", "open"}, {"↑↓", "choose"}, {"Esc", "close"}} {
		x += c.Text(x, float64(h)-36, k[0], true, 13, Ink) + 6
		x += c.Text(x, float64(h)-36, k[1], false, 13, Ink) + 24
	}
	return c
}

// marked draws text with bytes [start, end) in bold dark red, the way the
// board marks what matched.
func marked(c *Canvas, x, y float64, s string, start, end int, px float64) {
	if start < 0 || end > len(s) || start >= end {
		c.Text(x, y, s, false, px, Ink)
		return
	}
	x += c.Text(x, y, s[:start], false, px, Ink)
	x += c.Text(x, y, s[start:end], true, px, MarkRed)
	c.Text(x, y, s[end:], false, px, Ink)
}

// ── Notifications ───────────────────────────────────────────────────────

// Note is one notification as the stack draws it.
type Note struct {
	App, When, Summary, Body string
	Urgent                   bool
}

// NotesWidth is the stack's width; it sits under the bar at the screen's
// right, NotesMargin in from the edge.
const (
	NotesWidth  = 360
	NotesMargin = 12
)

// Notes draws the stack of notifications, newest at the top, as pressed
// panels like the bar: the program and when, small, then the summary in
// bold and up to three lines of the body. An urgent one has Titanium's
// red down its left edge. It returns the canvas and each card's top and
// bottom (in points), for clicks.
func Notes(scale float64, f *Fonts, notes []Note) (*Canvas, [][2]int) {
	// Lay out first, to know the height.
	type laid struct {
		n     Note
		body  []string
		top   float64
		bottm float64
	}
	measure := NewCanvas(1, 1, scale, f)
	var cards []laid
	y := 0.0
	for _, n := range notes {
		body := measure.Wrap(n.Body, false, 13, NotesWidth-40, 3)
		h := 16 + 14 + 8 + 18 + float64(len(body))*18 + 14 + 4
		cards = append(cards, laid{n, body, y, y + h})
		y += h + 10
	}
	c := NewCanvas(NotesWidth, max(1, int(y)), scale, f)
	var rows [][2]int
	for _, k := range cards {
		h := k.bottm - k.top
		c.Pressed(0, k.top, NotesWidth, h-2, 12, 3)
		if k.n.Urgent {
			c.Rect(0, k.top+12, 4, h-2-24, Red)
		}
		ty := k.top + 16 + 11
		c.Text(20, ty, strings.ToUpper(c.Fit(k.n.App, true, 11, NotesWidth-120)), true, 11, Muted)
		c.Text(NotesWidth-20-c.Measure(k.n.When, false, 11), ty, k.n.When, false, 11, Muted)
		ty += 8 + 18
		c.Text(20, ty, c.Fit(k.n.Summary, true, 15, NotesWidth-40), true, 15, Ink)
		for _, line := range k.body {
			ty += 18
			c.Text(20, ty, line, false, 13, Ink)
		}
		rows = append(rows, [2]int{int(k.top), int(k.bottm)})
	}
	return c, rows
}

// ── The lock screen ─────────────────────────────────────────────────────

// LockState is what the lock screen shows.
type LockState struct {
	Time, Date string // "16:47", "Wednesday 16 December"
	User       string
	Typed      int    // characters typed so far (shown as squares, never text)
	Message    string // "That isn't the password." or "Checking…"
	Pet        string // the companion's form, asleep; "" for none
	PetName    string
	Battery    int // -1 for none
	Network    string
	Generation int
}

// Lock draws the lock screen, w×h points: the Lock board. The screen is
// divided by two rules, as a grid: time and date large at the lower left,
// the password under them, the companion asleep in the upper right, and
// the machine's state at the lower right.
func Lock(w, h int, scale float64, f *Fonts, st LockState) *Canvas {
	W, H := float64(w), float64(h)
	c := NewCanvas(w, h, scale, f)
	c.Rect(0, 0, W, H, Ground)
	c.Rect(0, H/2, W, 1, Rule)
	c.Rect(W*2/3, 0, 1, H, Rule)

	// Proportions from the 1440×960 board, so a smaller screen gets a
	// smaller clock rather than one that runs off the edge.
	k := min(W/1440, H/960)
	left := 72 * k

	// The companion, asleep.
	if st.Pet != "" {
		px, py := W*2/3+96*k, 96*k
		dot := max(4, float64(int(8*k)))
		c.Pet(px, py, dot, st.Pet)
		ty := py + PetSize(dot) + 16 + 16
		c.PixelText(px, ty, "Zz… "+st.PetName+" is asleep.", 16, Ink) // on the ground, not the LCD: the ground's ink
		for i, line := range c.Wrap("Your companion naps while the screen is locked. It'll wake when you come back.", false, 14, 300, 3) {
			c.Text(px, ty+16+22+float64(i)*22, line, false, 14, Muted)
		}
	}

	// The password: a label, the field (a square per character typed,
	// never the characters, and no dots), the Unlock button.
	base := H - 72*k
	label := "PASSWORD FOR " + strings.ToUpper(st.User)
	c.Text(left, base-48-6-12, label, true, 12, Muted)
	fieldW := 420.0
	c.Rect(left, base-3, fieldW, 3, Ink)
	for i := 0; i < st.Typed && float64(i)*22 < fieldW-22; i++ {
		c.Rect(left+float64(i)*22, base-30, 14, 14, Ink)
	}
	bx := left + fieldW + 24
	bw := c.Measure("Unlock", true, 16) + 48
	c.Rect(bx, base-48, bw, 48, Red)
	c.Text(bx+24, base-18, "Unlock", true, 16, White)
	if st.Message != "" {
		c.Text(bx+bw+24, base-18, st.Message, false, 14, MarkRed)
	}

	// The time, very large, and the date, over the password.
	dateY := base - 48 - 6 - 12 - 48
	c.Text(left, dateY, st.Date, false, 32*k, Ink)
	c.Text(left-8*k, dateY-32*k-24*k, st.Time, true, 240*k, Ink)

	// The machine, at the lower right.
	var lines []string
	if st.Battery >= 0 {
		lines = append(lines, fmt.Sprintf("Battery %d%%", st.Battery))
	}
	if st.Network != "" {
		lines = append(lines, st.Network)
	}
	if st.Generation > 0 {
		lines = append(lines, fmt.Sprintf("Generation %d", st.Generation))
	}
	for i, l := range lines {
		col := color.Color(Ink)
		if i == len(lines)-1 && st.Generation > 0 {
			col = Muted
		}
		y := base - float64(len(lines)-1-i)*24
		c.Text(W-72*k-c.Measure(l, false, 15), y, l, false, 15, col)
	}
	return c
}
