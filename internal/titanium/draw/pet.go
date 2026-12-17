package draw

import (
	"image/color"

	"github.com/factionparadox/EscapementLinux/internal/titanium/companion"
)

// The companion's LCD: a pale green screen with dark pixels, as on a
// digital pet (the Pet board).
var (
	LCD      = rgb(0xC7, 0xCF, 0xB7)
	LCDEdge  = rgb(0x9A, 0xA3, 0x8A)
	LCDInk   = rgb(0x2B, 0x2F, 0x26)
	lcdGhost = color.RGBA{0x2B, 0x2F, 0x26, 18} // unlit pixels, faintly there
)

// PetSize is the LCD's size for a dot size: 12 dots and 2 dots of margin
// each side.
func PetSize(dot float64) float64 { return dot * 16 }

// Pet draws the companion's LCD at x, y, each of the form's 12×12 pixels
// dot points square. An unknown form draws as the egg.
func (c *Canvas) Pet(x, y, dot float64, form string) {
	f, ok := companion.Forms[form]
	if !ok {
		f = companion.Forms["tick"]
	}
	size := PetSize(dot)
	r := max(4, dot*2)
	c.RoundRect(x, y, size, size, r, LCDEdge)
	c.RoundRect(x+1, y+1, size-2, size-2, r-1, LCD)
	for row := 0; row < 12; row++ {
		line := f.Sprite[row]
		for col := 0; col < 12 && col < len(line); col++ {
			px, py := x+dot*2+float64(col)*dot, y+dot*2+float64(row)*dot
			if line[col] == '#' {
				c.Rect(px, py, dot, dot, LCDInk)
			} else {
				c.blendRect(px, py, dot, dot, lcdGhost)
			}
		}
	}
}

// blendRect lays a translucent colour over a rectangle.
func (c *Canvas) blendRect(x, y, w, h float64, col color.RGBA) {
	for py := c.s(y); py < c.s(y+h); py++ {
		for px := c.s(x); px < c.s(x+w); px++ {
			c.blend(px, py, color.RGBA{col.R, col.G, col.B, 0xFF}, float64(col.A)/255)
		}
	}
}

// ── The companion's panel ───────────────────────────────────────────────

// Said is one line of the conversation.
type Said struct {
	Pet  bool // the companion said it (else the person)
	Text string
}

// PanelState is what the companion's panel shows.
type PanelState struct {
	Form, Name, Line string // "quill", "Quill", "writing line"
	Age              string // "75 days · generation 43"
	Mood             string
	Voice            string // "8B · loaded · 5.6 GB", or why there's none
	Diary            [][2]string
	Talk             []Said
	Input            string
	Thinking         bool // waiting for its reply
	CanTalk          bool
}

// CompanionPanel draws the companion's panel, the Companion board: on the left the
// companion on its device, what it is and its diary; on the right the
// conversation, with what's being typed along the foot.
func CompanionPanel(w, h int, scale float64, f *Fonts, st PanelState) *Canvas {
	W, H := float64(w), float64(h)
	c := NewCanvas(w, h, scale, f)
	c.Rect(0, 0, W, H, Plane)
	const leftW = 520.0
	c.Rect(leftW, 0, 1, H, Rule)

	// The device: a pressed-in titanium body, the LCD in a darker well, a
	// speaker of slots (not dots), and three round buttons, red in the
	// middle for talking.
	dx, dy, dw := (leftW-320)/2, 56.0, 320.0
	dh := 32 + 12 + PetSize(12) + 12 + 22 + 20 + 22 + 52 + 28
	c.RoundRect(dx, dy+2, dw, dh, 48, PanelRule)
	c.RoundRect(dx, dy, dw, dh, 48, PanelEdge)
	c.RoundRect(dx, dy, dw, dh-6, 48, Panel)
	well := PetSize(12) + 24
	c.RoundRect(dx+(dw-well)/2, dy+32, well, well, 26, PanelEdge)
	c.Pet(dx+(dw-well)/2+12, dy+32+12, 12, st.Form)
	sy := dy + 32 + well + 22
	for i := 0; i < 5; i++ {
		c.RoundRect(dx+(dw-136)/2, sy+float64(i)*5, 136, 2, 1, rgb(0x6E, 0x73, 0x78))
	}
	by := sy + 22 + 20
	circle := func(cx, cy, r float64, face, edge color.RGBA) {
		c.RoundRect(cx-r, cy-r, 2*r, 2*r, r, edge)
		c.RoundRect(cx-r, cy-r, 2*r, 2*r-3, r, face)
	}
	circle(dx+dw/2-24-26-20, by+26, 20, Plane, Rule)
	circle(dx+dw/2, by+26, 26, Red, MarkRed)
	circle(dx+dw/2+24+26+20, by+26, 20, Plane, Rule)

	// What it is: four facts in two columns.
	y := dy + dh + 32
	facts := [][2]string{{"FORM", st.Name + ", " + st.Line}, {"AGE", st.Age}, {"MOOD", st.Mood}, {"VOICE", st.Voice}}
	for i, fct := range facts {
		x := 56 + float64(i%2)*((leftW-112)/2+12)
		fy := y + float64(i/2)*52
		c.Text(x, fy+12, fct[0], true, 12, Muted)
		c.Text(x, fy+12+20, c.Fit(fct[1], true, 14, (leftW-112)/2-12), true, 14, Ink)
	}
	y += 2*52 + 12
	c.Rect(56, y, leftW-112, 1, Rule)
	y += 16
	c.Text(56, y+12, "DIARY", true, 12, Muted)
	y += 12 + 10
	for _, e := range st.Diary {
		if y > H-40 {
			break
		}
		c.Text(56, y+14, e[0], true, 14, Ink)
		c.Text(56+76, y+14, c.Fit(e[1], false, 14, leftW-112-76), false, 14, Ink)
		y += 26
	}

	// The conversation.
	rx, rw := leftW+72, W-leftW-72-72
	c.Text(rx, 56+32, st.Name, true, 32, Ink)
	note := "On this machine only · nothing leaves it"
	c.Text(rx+rw-c.Measure(note, false, 13), 56+32, note, false, 13, Muted)
	c.Rect(rx, 56+32+12, rw, 3, Ink)

	// Messages sit on the foot of the area, newest lowest, as many as fit.
	footY := H - 40 - 52
	type bubble struct {
		said  Said
		lines []string
		h     float64
	}
	var bubbles []bubble
	maxW := min(520, rw*0.75)
	talk := st.Talk
	if st.Thinking {
		talk = append(append([]Said(nil), talk...), Said{Pet: true, Text: "…"})
	}
	for _, s := range talk {
		var lines []string
		lh := 24.0
		if s.Pet {
			lines, lh = c.WrapPixel(s.Text, 14, maxW-32, 8), 22
		} else {
			lines = c.Wrap(s.Text, false, 16, maxW-32, 8)
		}
		bubbles = append(bubbles, bubble{s, lines, 28 + float64(len(lines))*lh})
	}
	by = footY - 24
	top := 56 + 32 + 15 + 24.0
	for i := len(bubbles) - 1; i >= 0; i-- {
		b := bubbles[i]
		if by-b.h < top {
			break
		}
		by -= b.h
		bw := 0.0
		for _, l := range b.lines {
			if b.said.Pet {
				bw = max(bw, c.MeasurePixel(l, 14))
			} else {
				bw = max(bw, c.Measure(l, false, 16))
			}
		}
		bw = min(maxW, bw+32)
		if b.said.Pet {
			c.RoundRect(rx, by, bw, b.h, 3, LCD)
			for j, l := range b.lines {
				c.PixelText(rx+16, by+14+16+float64(j)*22, l, 14, LCDInk)
			}
		} else {
			x := rx + rw - bw
			c.Rect(x, by, bw, b.h, Rule)
			c.Rect(x+1, by+1, bw-2, b.h-2, Cellbg)
			for j, l := range b.lines {
				c.Text(x+16, by+14+18+float64(j)*24, l, false, 16, Ink)
			}
		}
		by -= 20
	}
	if !st.CanTalk {
		// No voice: say how to give it one.
		msg := st.Name + " doesn't talk yet. companion(model = \"companion-8b\") in config.star gives it a voice that runs on this machine."
		for i, l := range c.Wrap(msg, false, 15, rw, 3) {
			c.Text(rx, footY+18+float64(i)*22, l, false, 15, Muted)
		}
		return c
	}

	// What's being typed, and Send.
	sendW := c.Measure("Send", true, 16) + 48
	c.Rect(rx, footY+49, rw-sendW-12, 3, Ink)
	if st.Input == "" {
		c.Text(rx, footY+34, "Say something to "+st.Name, false, 18, Muted)
	} else {
		c.Text(rx, footY+34, c.Fit(st.Input, false, 18, rw-sendW-24), false, 18, Ink)
	}
	c.RoundRect(rx+rw-sendW, footY, sendW, 52, 3, MarkRed)
	c.RoundRect(rx+rw-sendW, footY, sendW, 49, 3, Red)
	c.Text(rx+rw-sendW+24, footY+32, "Send", true, 16, White)
	return c
}
