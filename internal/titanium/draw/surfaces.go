package draw

import (
	"fmt"
	"strings"
	"unicode"
)

// ── The bar ─────────────────────────────────────────────────────────────

// BarState is what the bar shows.
type BarState struct {
	Cell    string // the focused window's cell, "B3"
	App     string // its program, "Crystal"
	Title   string // its title
	Battery int    // percent, or -1 for a machine with no battery
	Network string // "Wi-Fi Home", "Wired", "Offline"
	Date    string // "Wed 16 Dec"
	Time    string // "16:47"
}

// BarHeight is the bar's height; it is drawn BarInset in from the screen's
// sides and BarTop down from its top.
const (
	BarHeight = 48
	BarInset  = 12
	BarTop    = 10
)

// Bar draws the bar for a screen w wide. The canvas is the bar's own size
// plus the 1px rule under it.
func Bar(w int, scale float64, f *Fonts, st BarState) *Canvas {
	bw := float64(w - 2*BarInset)
	c := NewCanvas(int(bw), BarHeight+1, scale, f)
	c.Pressed(0, 0, bw, BarHeight, 12, 3)

	const size, base = 14.0, 29.0 // type size, and its baseline in the bar
	x := 20.0

	// Left: where you are and what's there.
	if st.Cell != "" {
		x += c.Text(x, base, st.Cell, true, size, Ink) + 20
		if st.App != "" {
			x += c.Text(x, base, st.App, false, size, Muted) + 20
		}
	}

	// Right, laid out from the right edge inwards: the time in its block,
	// the date, the network, the battery meter.
	r := bw - 8
	if st.Time != "" {
		tw := c.Measure(st.Time, true, size) + 24
		r -= tw
		c.RoundRect(r, 9, tw, 30, 2, Ink)
		c.Text(r+12, base, st.Time, true, size, Paper)
		r -= 20
	}
	for _, s := range []string{st.Date, st.Network} {
		if s == "" {
			continue
		}
		r -= c.Measure(s, false, size)
		c.Text(r, base, s, false, size, Ink)
		r -= 20
	}
	if st.Battery >= 0 {
		r -= 120
		meter(c, r, 16, 120, 16, st.Battery)
		r -= 20
	}

	// The title takes what's left in the middle.
	if st.Title != "" && r-x > 40 {
		c.Text(x, base, c.Fit(st.Title, true, size, r-x), true, size, Ink)
	}
	return c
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

// MapState is what the minimap shows: the plane's grid and what is in it.
type MapState struct {
	Cols, Rows int
	Labels     map[[2]int]string // cell (col, row) → the program in it
	Focus      [2]int            // the focused cell
	HasFocus   bool
	OnScreen   map[[2]int]bool // cells the screen shows now
	Windows    int
}

// MinimapWidth is the minimap card's width. It sits MinimapMargin in from
// the screen's bottom-right corner.
const (
	MinimapWidth  = 300
	MinimapMargin = 24
)

// MinimapHeight is the card's height for a number of rows.
func MinimapHeight(rows int) int { return 16 + 16 + 10 + rows*29 - 3 + 16 + 4 }

// Minimap draws the minimap card.
func Minimap(scale float64, f *Fonts, st MapState) *Canvas {
	h := MinimapHeight(st.Rows)
	c := NewCanvas(MinimapWidth, h+2, scale, f)
	c.Pressed(0, 0, MinimapWidth, float64(h), 20, 4)

	c.Text(16, 28, "Plane", true, 12, Ink)
	count := fmt.Sprintf("%d × %d · %d %s", st.Cols, st.Rows, st.Windows, plural(st.Windows, "window", "windows"))
	c.Text(MinimapWidth-16-c.Measure(count, false, 12), 28, count, false, 12, Muted)

	inner := float64(MinimapWidth - 32)
	cw := (inner - float64(st.Cols-1)*3) / float64(st.Cols)
	for row := 0; row < st.Rows; row++ {
		for col := 0; col < st.Cols; col++ {
			x, y := 16+float64(col)*(cw+3), 42+float64(row)*29
			k := [2]int{col, row}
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
		bg = rgb(0xE4, 0xE6, 0xE8) // the focused window's lighter face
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
