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
