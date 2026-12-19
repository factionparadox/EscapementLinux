package draw

import (
	"fmt"
	"image/color"
	"math"
	"strings"
)

// ── Controls (the bar's top-left corner, Super+B) ───────────────────────
//
// The battery, Wi-Fi and power, in a block at the bar's left end that
// opens a panel under it: the battery and power saving, the networks in
// range, the screen's brightness and the volume, and Lock, Sleep, Restart
// and Shut down. It's drawn as the rest of Titanium is: pressed metal,
// greys, keys, and red only where the keyboard is.

// The glyphs are drawn, not taken from a font, so they share the bar's
// geometry: square ends, no curves but the power ring.

// BatteryGlyph draws a battery 24×12 at x, y: a case, its terminal, and a
// fill in proportion to pct. Charging adds a bolt through it.
func (c *Canvas) BatteryGlyph(x, y float64, pct int, charging bool, ink, ground color.RGBA) {
	c.RoundRect(x, y, 22, 12, 2, ink)
	c.RoundRect(x+1.5, y+1.5, 19, 9, 1, ground)
	c.Rect(x+22, y+3.5, 2, 5, ink)
	if pct > 0 {
		c.Rect(x+3, y+3, 16*float64(min(pct, 100))/100, 6, ink)
	}
	if charging {
		// A bolt in the ground's colour, outlined by the ink around it.
		bolt := []float64{x + 12.5, y - 1, x + 7, y + 7, x + 10.5, y + 7, x + 9.5, y + 13, x + 15, y + 5, x + 11.5, y + 5}
		c.Poly(bolt, ground)
		c.PolyLine(bolt, 1, ink)
	}
}

// SignalGlyph draws four bars rising left to right, 16×12 at x, y, the
// first bars of them lit.
func (c *Canvas) SignalGlyph(x, y float64, bars int, lit, unlit color.RGBA) {
	for i := 0; i < 4; i++ {
		h := 3 + float64(i)*3
		col := unlit
		if i < bars {
			col = lit
		}
		c.Rect(x+float64(i)*4, y+12-h, 3, h, col)
	}
}

// WiredGlyph draws a network socket, 14×12 at x, y.
func (c *Canvas) WiredGlyph(x, y float64, ink, ground color.RGBA) {
	c.RoundRect(x, y, 14, 12, 1.5, ink)
	c.Rect(x+2, y+2, 10, 6, ground)
	c.Rect(x+4, y+8, 6, 2, ground)
	for i := 0; i < 3; i++ {
		c.Rect(x+3.5+float64(i)*2.5, y+2, 1, 2, ink)
	}
}

// PowerGlyph draws the power symbol, a ring broken at the top with a bar
// through the break, r across at cx, cy.
func (c *Canvas) PowerGlyph(cx, cy, r float64, ink, ground color.RGBA) {
	c.Ellipse(cx, cy, r, r, 0, ink)
	c.Ellipse(cx, cy, r-1.6, r-1.6, 0, ground)
	c.Rect(cx-2.4, cy-r-0.5, 4.8, r, ground) // the break
	c.Rect(cx-0.8, cy-r-1, 1.6, r+0.5, ink)  // the bar
}

// LockGlyph draws a padlock, 10×12 at x, y.
func (c *Canvas) LockGlyph(x, y float64, ink, ground color.RGBA) {
	c.Ellipse(x+5, y+4, 3.6, 3.6, 0, ink)
	c.Ellipse(x+5, y+4, 2.2, 2.2, 0, ground)
	c.RoundRect(x, y+5, 10, 7, 1, ink)
}

// Poly fills a polygon given as x, y pairs, antialiased (even-odd).
func (c *Canvas) Poly(pts []float64, col color.RGBA) {
	n := len(pts) / 2
	if n < 3 {
		return
	}
	minX, minY, maxX, maxY := math.Inf(1), math.Inf(1), math.Inf(-1), math.Inf(-1)
	sp := make([]float64, len(pts))
	for i := 0; i < n; i++ {
		sp[2*i], sp[2*i+1] = pts[2*i]*c.Scale, pts[2*i+1]*c.Scale
		minX, maxX = math.Min(minX, sp[2*i]), math.Max(maxX, sp[2*i])
		minY, maxY = math.Min(minY, sp[2*i+1]), math.Max(maxY, sp[2*i+1])
	}
	inside := func(x, y float64) bool {
		in := false
		for i, j := 0, n-1; i < n; j, i = i, i+1 {
			xi, yi, xj, yj := sp[2*i], sp[2*i+1], sp[2*j], sp[2*j+1]
			if (yi > y) != (yj > y) && x < (xj-xi)*(y-yi)/(yj-yi)+xi {
				in = !in
			}
		}
		return in
	}
	for py := int(minY); py < int(math.Ceil(maxY)); py++ {
		for px := int(minX); px < int(math.Ceil(maxX)); px++ {
			cov := 0
			for sy := 0; sy < 4; sy++ {
				for sx := 0; sx < 4; sx++ {
					if inside(float64(px)+(float64(sx)+0.5)/4, float64(py)+(float64(sy)+0.5)/4) {
						cov++
					}
				}
			}
			if cov > 0 {
				c.blend(px, py, col, float64(cov)/16)
			}
		}
	}
}

// PolyLine strokes a closed polygon's outline, w thick: each edge filled
// as a thin quadrilateral.
func (c *Canvas) PolyLine(pts []float64, w float64, col color.RGBA) {
	n := len(pts) / 2
	for i := 0; i < n; i++ {
		x0, y0 := pts[2*i], pts[2*i+1]
		x1, y1 := pts[2*((i+1)%n)], pts[2*((i+1)%n)+1]
		dx, dy := x1-x0, y1-y0
		l := math.Hypot(dx, dy)
		if l == 0 {
			continue
		}
		nx, ny := -dy/l*w/2, dx/l*w/2
		c.Poly([]float64{x0 + nx, y0 + ny, x1 + nx, y1 + ny, x1 - nx, y1 - ny, x0 - nx, y0 - ny}, col)
	}
}

// BarControls is what the bar's control block shows.
type BarControls struct {
	Battery  int  // percent, -1 for none
	Charging bool // or plugged in
	Net      string
	Bars     int  // Wi-Fi's strength, 0 to 4
	Open     bool // the panel is open: the block is pressed in
}

// barControls draws the block at x in the bar, returning its width.
func barControls(c *Canvas, x float64, st BarControls) float64 {
	const h, y = 32.0, 8.0
	w := 16.0
	if st.Battery >= 0 {
		w += 24 + 6 + c.Measure(pct(st.Battery), true, 13) + 14
	}
	w += 16 + 14 + 16 + 12
	ink, ground := Ink, Panel
	if st.Open {
		c.RoundRect(x, y+2, w, h-2, 4, Ink) // pressed in: sunk, dark
		ink, ground = Paper, Ink
	} else {
		c.Pressed(x, y, w, h, 4, 3)
		ground = Panel
	}
	cy := y + h/2 - 1
	if st.Open {
		cy = y + h/2
	}
	px := x + 12
	if st.Battery >= 0 {
		c.BatteryGlyph(px, cy-6, st.Battery, st.Charging, ink, ground)
		px += 24 + 6
		px += c.Text(px, cy+5, pct(st.Battery), true, 13, ink) + 14
	}
	dim := Rule
	if st.Open {
		dim = Muted
	}
	switch st.Net {
	case "wired":
		c.WiredGlyph(px+1, cy-6, ink, ground)
	case "wifi":
		c.SignalGlyph(px, cy-6, st.Bars, ink, dim)
	default:
		c.SignalGlyph(px, cy-6, 0, ink, dim)
	}
	px += 16 + 14
	c.PowerGlyph(px+7, cy, 7, ink, ground)
	return w
}

func pct(n int) string { return fmt.Sprintf("%d%%", n) }

// ControlKind is what a line of the Controls panel is.
type ControlKind int

const (
	CtlSwitch  ControlKind = iota // a slide switch: power saving, Wi-Fi
	CtlNetwork                    // a Wi-Fi network to join
	CtlLevel                      // a level from 0 to 100: brightness, volume
	CtlPower                      // a key on the last line: Lock, Sleep…
)

// ControlItem is one thing in the panel the keyboard can be on.
type ControlItem struct {
	Section string // a heading, shown when it changes from the last item's
	Kind    ControlKind
	Label   string
	On      bool   // a switch's state; a level's mute
	Value   int    // a level's percent
	Note    string // to the right: "Connected", "Saved", "Muted"…
	Bars    int    // a network's strength, 1 to 4
	Secured bool   // a network needing a passphrase (a lock is drawn)
	Strong  bool   // in bold: the connected network
}

// ControlsState is the whole panel.
type ControlsState struct {
	Battery     int    // percent, -1 for none
	BatteryLine string // "On battery · 3 h 12 min left"
	Items       []ControlItem
	Sel         int // the item the keyboard is on
	// A network's passphrase being typed: its item, and how many
	// characters (shown as squares, never the characters).
	Asking, Typed int
	Message       string // under the networks: "Joining Home…", or what went wrong
	Question      string // "Restart now?": answered with Y or N
}

// ControlsHit is a place on the panel a click does something.
type ControlsHit struct {
	X, Y, W, H float64
	Item       int
	Level      bool // a level's track: where along it sets the value
}

// ControlsWidth is the panel's width.
const ControlsWidth = 420

// Row heights in the panel.
const (
	ctlRowH   = 40.0
	ctlAskH   = 76.0
	ctlPowerH = 64.0
)

// Controls draws the panel, and says where clicks land.
func Controls(scale float64, f *Fonts, st ControlsState) (*Canvas, []ControlsHit) {
	// Measure first: the panel is as tall as what's in it.
	h := 44.0
	if st.Battery >= 0 {
		h += 64
	}
	section := ""
	for i, it := range st.Items {
		if it.Section != section && it.Kind != CtlPower {
			h += 30
			section = it.Section
		}
		switch {
		case it.Kind == CtlPower:
			if i == 0 || st.Items[i-1].Kind != CtlPower {
				h += 12 + ctlPowerH
			}
		case i == st.Asking:
			h += ctlAskH
		default:
			h += ctlRowH
		}
	}
	if st.Message != "" {
		h += 24
	}
	if st.Question != "" {
		h += 56
	}
	h += 12

	W := float64(ControlsWidth)
	c := NewCanvas(ControlsWidth, int(h)+1, scale, f)
	c.Pressed(0, 0, W, h, 12, 3)
	var hits []ControlsHit

	c.Text(16, 28, "Controls", true, 12, Ink)
	hint := "Super+B"
	c.Text(W-16-c.Measure(hint, false, 12), 28, hint, false, 12, Muted)
	c.Rect(16, 40, W-32, 1, Rule)
	y := 44.0

	// The battery: its charge large, the meter, and how long it has.
	if st.Battery >= 0 {
		c.Text(16, y+38, pct(st.Battery), true, 30, Ink)
		meter(c, W-16-150, y+20, 150, 18, st.Battery)
		c.Text(16, y+58, c.Fit(st.BatteryLine, false, 13, W-32), false, 13, Muted)
		y += 64
	}

	section = ""
	for i, it := range st.Items {
		if it.Section != section && it.Kind != CtlPower {
			section = it.Section
			c.Text(16, y+22, strings.ToUpper(section), true, 11, Muted)
			y += 30
		}
		sel := i == st.Sel && st.Question == ""
		if it.Kind == CtlPower {
			continue // the keys are laid out together, below
		}
		rh := ctlRowH
		if i == st.Asking {
			rh = ctlAskH
		}
		if sel {
			c.Rect(8, y, W-16, rh, Face)
			c.Rect(8, y, 3, rh, Red)
		}
		cy := y + 20
		switch it.Kind {
		case CtlSwitch:
			c.Text(20, cy+5, it.Label, false, 14, Ink)
			v := 0
			if it.On {
				v = 1
			}
			for _, sh := range drawControlSmall(c, v, W-20, cy) {
				hits = append(hits, ControlsHit{X: sh.X, Y: sh.Y, W: sh.W, H: sh.H, Item: i})
			}
		case CtlNetwork:
			c.SignalGlyph(20, cy-7, it.Bars, Ink, Rule)
			x := 46.0
			right := W - 20
			if it.Note != "" {
				right -= c.Measure(it.Note, false, 12)
				c.Text(right, cy+5, it.Note, false, 12, Muted)
				right -= 10
			}
			if it.Secured {
				right -= 10
				c.LockGlyph(right, cy-7, Muted, panelOr(sel))
				right -= 10
			}
			c.Text(x, cy+5, c.Fit(it.Label, it.Strong, 14, right-x), it.Strong, 14, Ink)
			hits = append(hits, ControlsHit{X: 8, Y: y, W: W - 16, H: rh, Item: i})
			if i == st.Asking {
				// The passphrase: a square per character, never the
				// characters, on a rule, as the lock screen's password.
				fy := y + 58
				c.Rect(46, fy, W-46-20, 2, Ink)
				for k := 0; k < st.Typed && 46+float64(k)*16 < W-40; k++ {
					c.Rect(46+float64(k)*16, fy-16, 10, 10, Ink)
				}
				if st.Typed == 0 {
					c.Text(46, fy-6, "Passphrase", false, 13, Muted)
				}
				c.Rect(46+float64(st.Typed)*16, fy-20, 2, 16, Red) // the caret
				note := "Enter joins · Esc goes back"
				c.Text(W-20-c.Measure(note, false, 11), fy+14, note, false, 11, Muted)
			}
		case CtlLevel:
			c.Text(20, cy+5, it.Label, false, 14, Ink)
			tw := 200.0
			tx := W - 20 - 44 - tw
			meter(c, tx, cy-8, tw, 16, it.Value)
			val := pct(it.Value)
			col := Ink
			if it.On {
				val, col = "Muted", Muted
			}
			c.Text(W-20-c.Measure(val, true, 13), cy+5, val, true, 13, col)
			hits = append(hits, ControlsHit{X: tx, Y: y, W: tw, H: rh, Item: i, Level: true})
		}
		y += rh
	}
	if st.Message != "" {
		c.Text(20, y+16, c.Fit(st.Message, false, 13, W-40), false, 13, Muted)
		y += 24
	}

	// The power keys, along the bottom, as a row of keys.
	var keys []int
	for i, it := range st.Items {
		if it.Kind == CtlPower {
			keys = append(keys, i)
		}
	}
	if len(keys) > 0 {
		y += 12
		if y > 44+12 { // something above them: rule them off from it
			c.Rect(16, y-6, W-32, 1, Rule)
		}
		y += 8
		kw := (W - 32 - float64(len(keys)-1)*8) / float64(len(keys))
		for n, i := range keys {
			kx := 16 + float64(n)*(kw+8)
			it := st.Items[i]
			if i == st.Sel && st.Question == "" {
				c.RoundRect(kx-3, y-3, kw+6, 48+6, 6, Red)
			}
			c.Pressed(kx, y, kw, 48, 4, 3)
			c.Text(kx+(kw-c.Measure(it.Label, true, 13))/2, y+29, it.Label, true, 13, Ink)
			hits = append(hits, ControlsHit{X: kx, Y: y, W: kw, H: 48, Item: i})
		}
		y += ctlPowerH - 8
	}

	// A question waiting for Y or N, across the bottom in ink.
	if st.Question != "" {
		c.RoundRect(8, y+4, W-16, 44, 4, Ink)
		c.Text(20, y+32, st.Question, true, 14, Paper)
		x := W - 20
		for _, k := range [][2]string{{"N", "no"}, {"Y", "yes"}} {
			x -= c.Measure(k[1], false, 12)
			c.Text(x, y+31, k[1], false, 12, Paper)
			x -= 6 + 22
			c.RoundRect(x, y+15, 22, 22, 3, Paper)
			c.Text(x+(22-c.Measure(k[0], true, 12))/2, y+31, k[0], true, 12, Ink)
			x -= 14
		}
	}
	return c, hits
}

// drawControlSmall is Settings' slide switch, for a 40-point row.
func drawControlSmall(c *Canvas, value int, right, cy float64) []SettingsHit {
	tw, th := 52.0, 24.0
	x := right - tw
	y := cy - th/2
	c.RoundRect(x, y, tw, th, 4, Rule)
	well := Cellbg
	if value == 1 {
		well = Ink
	}
	c.RoundRect(x+2, y+2, tw-4, th-4, 3, well)
	kx := x + 2
	if value == 1 {
		kx = x + tw - 2 - 24
	}
	c.Pressed(kx, y+2, 24, th-4, 3, 3)
	for i := -1; i <= 1; i++ {
		c.Rect(kx+12+float64(i)*4, y+7, 1, th-15, PanelRule)
	}
	return []SettingsHit{{X: x - 10, Y: y - 6, W: tw + 20, H: th + 12}}
}

func panelOr(sel bool) color.RGBA {
	if sel {
		return Face
	}
	return Panel
}
