package draw

import (
	"fmt"
	"image/color"
)

// Settings (Super+,): the plane's settings, set with Rams controls rather
// than toggles of the phone kind. A slide switch is a rectangular track with
// a square ridged knob; a choice is a row of keys, the chosen one pressed
// down and dark; a number is a pair of keys either side of its value.
// Red marks only where the keyboard is, as everywhere in Titanium.

// SettingKind is how a setting is shown.
type SettingKind int

const (
	Choice  SettingKind = iota // a row of keys, one pressed
	Switch                     // off or on (Options[0] is off)
	Stepper                    // − value +, for a run of numbers
)

// SettingRow is one setting as drawn.
type SettingRow struct {
	Label   string
	Help    string
	Kind    SettingKind
	Options []string // what each choice is called; Value indexes it
	Value   int
	Later   bool // only takes effect in the next generation
	Changed bool // differs from config.star
}

// SettingsState is the whole panel.
type SettingsState struct {
	Sections   []string
	Section    int // the section shown
	Rows       []SettingRow
	Row        int // the setting the keyboard is on
	Generation int
	Pending    int    // settings changed and not yet in config.star
	Note       string // a line under the button (e.g. why it can't apply)
}

// SettingsHit is a place on the panel a click does something: show a
// section, choose an option of a setting, or make the generation.
type SettingsHit struct {
	X, Y, W, H float64
	Section    int // ≥ 0: show this section
	Row        int // ≥ 0: set this row…
	Option     int // …to this option
	Apply      bool
}

// Settings' geometry, in points.
const (
	settingsLeftW = 340.0 // the section column
	settingsRowH  = 92.0  // one setting
	settingsKeyH  = 36.0  // a key's height
)

// Settings draws the panel, and says where clicks land.
func Settings(w, h int, scale float64, f *Fonts, st SettingsState) (*Canvas, []SettingsHit) {
	W, H := float64(w), float64(h)
	c := NewCanvas(w, h, scale, f)
	var hits []SettingsHit
	c.Rect(0, 0, W, H, Plane)
	c.Rect(settingsLeftW, 0, 1, H, Rule)

	// The sections, down the left.
	c.Text(56, 88, "Settings", true, 32, Ink)
	c.Rect(56, 100, settingsLeftW-112, 3, Ink)
	for i, s := range st.Sections {
		y := 128 + float64(i)*48
		if i == st.Section {
			c.Rect(40, y+12, 4, 24, Red)
			c.Text(56, y+30, s, true, 17, Ink)
		} else {
			c.Text(56, y+30, s, false, 17, Muted)
		}
		hits = append(hits, SettingsHit{X: 0, Y: y, W: settingsLeftW, H: 48, Section: i, Row: -1})
	}

	// Its foot: the generation, what's waiting for the next one, and the
	// button that makes it.
	by := H - 56 - 44
	pend := "Nothing changed since config.star"
	if st.Pending > 0 {
		pend = fmt.Sprintf("%d %s not in config.star yet; making a generation keeps %s",
			st.Pending, plural(st.Pending, "change", "changes"), plural(st.Pending, "it", "them"))
	}
	lines := c.Wrap(pend, false, 14, settingsLeftW-112, 2)
	ty := by - 20 - float64(len(lines))*20
	if st.Note != "" {
		ty -= 22
	}
	c.Text(56, ty-14, fmt.Sprintf("GENERATION %d", st.Generation), true, 12, Muted)
	for i, l := range lines {
		c.Text(56, ty+12+float64(i)*20, l, false, 14, Ink)
	}
	if st.Note != "" {
		c.Text(56, by-14, c.Fit(st.Note, false, 13, settingsLeftW-112), false, 13, Muted)
	}
	bw := settingsLeftW - 112
	on := st.Pending > 0
	c.Pressed(56, by, bw, 44, 4, 3)
	ink := Ink
	if !on {
		ink = Rule
	}
	c.Text(56+16, by+27, "Make generation", true, 15, ink)
	keyCap(c, 56+bw-16-22, by+10, "G", on)
	hits = append(hits, SettingsHit{X: 56, Y: by, W: bw, H: 44, Section: -1, Row: -1, Apply: true})

	// The section's settings.
	rx, rw := settingsLeftW+72, W-settingsLeftW-72-72
	if st.Section < len(st.Sections) {
		c.Text(rx, 88, st.Sections[st.Section], true, 32, Ink)
	}
	c.Rect(rx, 100, rw, 3, Ink)
	labelW := min(400, rw*0.45)
	for i, r := range st.Rows {
		y := 112 + float64(i)*settingsRowH
		if i == st.Row {
			c.Rect(rx-12, y+4, rw+24, settingsRowH-8, Panel)
			c.Rect(rx-12, y+4, 4, settingsRowH-8, Red)
		}
		lx := rx + 8
		x := lx + c.Text(lx, y+34, r.Label, true, 16, Ink)
		switch {
		case r.Changed && r.Later:
			c.Text(x+10, y+34, "changed · next generation", false, 13, Muted)
		case r.Changed:
			c.Text(x+10, y+34, "changed", false, 13, Muted)
		case r.Later:
			c.Text(x+10, y+34, "next generation", false, 13, Muted)
		}
		if i < len(st.Rows)-1 {
			c.Rect(rx, y+settingsRowH, rw, 1, Rule)
		}
		// The control first, so the help can wrap short of it: a row of
		// six choices leaves less room than labelW.
		cy := y + settingsRowH/2
		right := rx + rw - 8
		helpW := labelW
		for _, hit := range drawControl(c, r, right, cy) {
			helpW = min(helpW, hit.X-lx-24)
			hit.Row, hit.Section = i, -1
			hits = append(hits, hit)
		}
		for j, l := range c.Wrap(r.Help, false, 13, helpW, 2) {
			c.Text(lx, y+56+float64(j)*18, l, false, 13, Muted)
		}
	}

	// What the keys do, along the foot.
	x := rx
	for _, k := range [][2]string{{"Up Down", "setting"}, {"Left Right", "change"}, {"Tab", "section"}, {"Esc", "close"}} {
		x += keyCapWide(c, x, H-48, k[0]) + 8
		x += c.Text(x, H-32, k[1], false, 13, Muted) + 24
	}
	return c, hits
}

// drawControl draws a setting's control, right-aligned to right and
// centred on cy, returning where clicks on it choose what.
func drawControl(c *Canvas, r SettingRow, right, cy float64) []SettingsHit {
	var hits []SettingsHit
	switch r.Kind {
	case Switch:
		// Off [▮▮ ] On: a slide switch. The track shows dark where the knob
		// has slid away from, so on reads as dark, off as bare metal.
		tw, th := 64.0, 30.0
		onW := c.Measure("On", false, 14)
		x := right - onW - 10 - tw
		y := cy - th/2
		c.Text(x-10-c.Measure("Off", false, 14), cy+5, "Off", r.Value == 0, 14, ink(r.Value == 0))
		c.Text(x+tw+10, cy+5, "On", r.Value == 1, 14, ink(r.Value == 1))
		c.RoundRect(x, y, tw, th, 4, Rule)
		well := Cellbg
		if r.Value == 1 {
			well = Ink
		}
		c.RoundRect(x+2, y+2, tw-4, th-4, 3, well)
		kx := x + 2
		if r.Value == 1 {
			kx = x + tw - 2 - 30
		}
		c.Pressed(kx, y+2, 30, th-4, 3, 3)
		for i := -1; i <= 1; i++ { // the knob's ridges
			c.Rect(kx+15+float64(i)*5, y+8, 1, th-18, PanelRule)
		}
		hits = append(hits, SettingsHit{X: x - 40, Y: y - 6, W: tw + 50 + onW, H: th + 12, Option: 1 - r.Value})

	case Stepper:
		// [−] value [+]
		kw, vw := 36.0, 80.0
		x := right - kw - 6 - vw - 6 - kw
		y := cy - settingsKeyH/2
		hits = append(hits, stepKey(c, x, y, "−", r.Value > 0, r.Value-1))
		c.Rect(x+kw+6, y, vw, settingsKeyH, Rule)
		c.Rect(x+kw+7, y+1, vw-2, settingsKeyH-2, Cellbg)
		v := ""
		if r.Value >= 0 && r.Value < len(r.Options) {
			v = r.Options[r.Value]
		}
		c.Text(x+kw+6+(vw-c.Measure(v, true, 16))/2, cy+6, v, true, 16, Ink)
		hits = append(hits, stepKey(c, x+kw+6+vw+6, y, "+", r.Value < len(r.Options)-1, r.Value+1))

	default:
		// A row of keys, the chosen one pressed in.
		widths := make([]float64, len(r.Options))
		total := 0.0
		for i, o := range r.Options {
			widths[i] = max(52, c.Measure(o, true, 14)+28)
			total += widths[i] + 6
		}
		x := right - total + 6
		y := cy - settingsKeyH/2
		for i, o := range r.Options {
			kw := widths[i]
			if i == r.Value {
				// Pressed in: sunk by its edge's depth, dark, light lettering.
				c.RoundRect(x, y+2, kw, settingsKeyH-2, 4, Ink)
				c.Text(x+(kw-c.Measure(o, true, 14))/2, cy+6, o, true, 14, Paper)
			} else {
				c.Pressed(x, y, kw, settingsKeyH, 4, 3)
				c.Text(x+(kw-c.Measure(o, false, 14))/2, cy+4, o, false, 14, Ink)
			}
			hits = append(hits, SettingsHit{X: x, Y: y, W: kw, H: settingsKeyH, Option: i})
			x += kw + 6
		}
	}
	return hits
}

// stepKey is one of a stepper's keys; it does nothing at the end of the
// run, and looks it.
func stepKey(c *Canvas, x, y float64, label string, on bool, to int) SettingsHit {
	c.Pressed(x, y, 36, settingsKeyH, 4, 3)
	col := Ink
	if !on {
		col = Rule
	}
	c.Text(x+(36-c.Measure(label, true, 18))/2, y+settingsKeyH/2+6, label, true, 18, col)
	if !on {
		return SettingsHit{Option: -1}
	}
	return SettingsHit{X: x, Y: y, W: 36, H: settingsKeyH, Option: to}
}

// keyCap is a keyboard key's cap, as the installer's footer draws them.
func keyCap(c *Canvas, x, y float64, label string, on bool) {
	col := Ink
	if !on {
		col = Rule
	}
	c.RoundRect(x, y, 22, 22, 3, col)
	c.Text(x+(22-c.Measure(label, true, 12))/2, y+16, label, true, 12, Paper)
}

// keyCapWide is a cap sized to its label, returning its width.
func keyCapWide(c *Canvas, x, y float64, label string) float64 {
	w := c.Measure(label, true, 12) + 14
	c.RoundRect(x, y, w, 22, 3, Ink)
	c.Text(x+7, y+16, label, true, 12, Paper)
	return w
}

func ink(on bool) color.RGBA {
	if on {
		return Ink
	}
	return Muted
}
