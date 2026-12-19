// Package draw paints Titanium's own surfaces, the bar, the minimap and
// the plane's background, into plain images, which cmd/titanium copies
// into Wayland buffers. Nothing here knows about Wayland, so each surface
// can be drawn in a test and looked at as a PNG.
//
// The look is the approved "Desktop: the plane" board: titanium greys, one
// red, type set in TeX Gyre Heros (a free Helvetica), controls that look
// pressed into the metal (a darker line along their lower edge, as on a
// Braun radio), rectangles with modest rounding, and no pill shapes.
package draw

import (
	"fmt"
	"image"
	"image/color"
	"image/draw"
	"math"
	"os"
	"path/filepath"
	"strings"

	"golang.org/x/image/font"
	"golang.org/x/image/font/opentype"
	"golang.org/x/image/math/fixed"
)

// The palette, from the design board. These are the light look's colours;
// ApplyLook swaps in the dark ones, and the accent, before anything draws.
var (
	Plane     = rgb(0xBF, 0xC3, 0xC7) // the plane behind the windows
	Panel     = rgb(0xD3, 0xD6, 0xD9) // the bar and the minimap
	PanelEdge = rgb(0xA9, 0xAE, 0xB3) // the pressed-in lower edge
	PanelRule = rgb(0x8D, 0x92, 0x97) // the line under that
	Cellbg    = rgb(0xD8, 0xDB, 0xDE) // an empty cell, a meter's track
	Face      = rgb(0xE4, 0xE6, 0xE8) // a focused title bar, Scrape's cursor row
	Field     = rgb(0xFF, 0xFF, 0xFF) // inside a text box
	Ground    = rgb(0xC4, 0xC8, 0xCC) // behind the lock screen
	Grille    = rgb(0x6E, 0x73, 0x78) // the companion's speaker slots
	Rule      = rgb(0x9E, 0xA3, 0xA8) // cell outlines, unlit meter segments
	Ink       = rgb(0x14, 0x15, 0x17) // text, lit segments, the time block
	Muted     = rgb(0x4A, 0x4E, 0x53) // secondary text
	Paper     = rgb(0xF4, 0xF2, 0xEE) // text on ink
	Shell     = rgb(0xF4, 0xF2, 0xEE) // an egg: cream in both looks
	Red       = rgb(0xE2, 0x23, 0x1A) // Titanium's one red: focus (the accent)
	White     = rgb(0xFF, 0xFF, 0xFF) // text on red
)

// Dark reports whether the dark look is in use.
var Dark bool

// ApplyLook sets the palette from config.star's look(mode, accent): mode
// "dark" turns the greys over (graphite for the ground, pale grey ink, the
// same steps between them), anything else keeps the light ones. accent is
// a "#RRGGBB" colour for Red, and MarkRed is made from it; "" or anything
// unreadable keeps Titanium's red. Call it before drawing; what's already
// drawn keeps its colours until it's drawn again.
func ApplyLook(mode, accent string) {
	Dark = mode == "dark"
	if Dark {
		Plane = rgb(0x26, 0x28, 0x2B)
		Panel = rgb(0x33, 0x36, 0x3A)
		PanelEdge = rgb(0x1E, 0x20, 0x22)
		PanelRule = rgb(0x12, 0x13, 0x14)
		Cellbg = rgb(0x2E, 0x31, 0x35)
		Face = rgb(0x3B, 0x3F, 0x44)
		Field = rgb(0x1C, 0x1D, 0x1F)
		Ground = rgb(0x22, 0x24, 0x27)
		Grille = rgb(0x8E, 0x93, 0x98)
		Rule = rgb(0x58, 0x5D, 0x62)
		Ink = rgb(0xE6, 0xE8, 0xEA)
		Muted = rgb(0xA4, 0xA9, 0xAE)
		Paper = rgb(0x1C, 0x1D, 0x1F)
	} else {
		Plane = rgb(0xBF, 0xC3, 0xC7)
		Panel = rgb(0xD3, 0xD6, 0xD9)
		PanelEdge = rgb(0xA9, 0xAE, 0xB3)
		PanelRule = rgb(0x8D, 0x92, 0x97)
		Cellbg = rgb(0xD8, 0xDB, 0xDE)
		Face = rgb(0xE4, 0xE6, 0xE8)
		Field = rgb(0xFF, 0xFF, 0xFF)
		Ground = rgb(0xC4, 0xC8, 0xCC)
		Grille = rgb(0x6E, 0x73, 0x78)
		Rule = rgb(0x9E, 0xA3, 0xA8)
		Ink = rgb(0x14, 0x15, 0x17)
		Muted = rgb(0x4A, 0x4E, 0x53)
		Paper = rgb(0xF4, 0xF2, 0xEE)
	}
	Red, MarkRed = rgb(0xE2, 0x23, 0x1A), rgb(0xA8, 0x14, 0x0E)
	if c, ok := ParseHex(accent); ok && c != Red {
		// Another accent: its darker mark is about three quarters of it.
		Red = c
		MarkRed = rgb(uint8(int(c.R)*3/4), uint8(int(c.G)*3/4), uint8(int(c.B)*3/4))
	}
	if Dark {
		// A darker red would sink into graphite; the accent itself reads.
		MarkRed = Red
	}
}

// ParseHex reads "#RRGGBB" into a colour.
func ParseHex(s string) (color.RGBA, bool) {
	var r, g, b uint8
	if len(s) != 7 || s[0] != '#' {
		return color.RGBA{}, false
	}
	if _, err := fmt.Sscanf(s[1:], "%02x%02x%02x", &r, &g, &b); err != nil {
		return color.RGBA{}, false
	}
	return rgb(r, g, b), true
}

func rgb(r, g, b uint8) color.RGBA { return color.RGBA{r, g, b, 0xFF} }

// Fonts is the type Titanium draws with.
type Fonts struct {
	Regular, Bold *opentype.Font
	// Pixel is Silkscreen, the companion's voice (as on an LCD), or nil if
	// it isn't installed, when the regular face stands in.
	Pixel *opentype.Font
}

// PixelFontPaths are where Silkscreen is looked for.
var PixelFontPaths = []string{"/usr/share/fonts/silkscreen/Silkscreen-Regular.ttf"}

// FontDirs are where the typeface is looked for, the system's first.
var FontDirs = []string{"/usr/share/fonts/tex-gyre"}

// LoadFonts reads TeX Gyre Heros, regular and bold.
func LoadFonts() (*Fonts, error) {
	var f Fonts
	for _, want := range []struct {
		file string
		into **opentype.Font
	}{{"texgyreheros-regular.otf", &f.Regular}, {"texgyreheros-bold.otf", &f.Bold}} {
		var err error
		for _, dir := range FontDirs {
			var b []byte
			if b, err = os.ReadFile(filepath.Join(dir, want.file)); err != nil {
				continue
			}
			if *want.into, err = opentype.Parse(b); err == nil {
				break
			}
		}
		if *want.into == nil {
			return nil, err
		}
	}
	paths := PixelFontPaths
	if p := os.Getenv("TITANIUM_PIXEL_FONT"); p != "" { // for development
		paths = append([]string{p}, paths...)
	}
	for _, p := range paths {
		if b, err := os.ReadFile(p); err == nil {
			if px, err := opentype.Parse(b); err == nil {
				f.Pixel = px
				break
			}
		}
	}
	return &f, nil
}

// Face is a font at a size in pixels, for one scale.
func (f *Fonts) Face(bold bool, px float64) font.Face {
	src := f.Regular
	if bold {
		src = f.Bold
	}
	face, err := opentype.NewFace(src, &opentype.FaceOptions{Size: px, DPI: 72, Hinting: font.HintingFull})
	if err != nil {
		panic(err) // only for a size of zero or less, which callers never ask for
	}
	return face
}

// Canvas is an image being drawn on, with the scale for HiDPI screens: all
// measurements given to its methods are in design pixels and multiplied
// by Scale.
type Canvas struct {
	*image.RGBA
	Scale float64
	W, H  int // its size in design pixels (points); the image is W×H times Scale
	fonts *Fonts
}

// NewCanvas makes a w×h (design pixels) transparent canvas, its image
// w×h times scale, rounded up.
func NewCanvas(w, h int, scale float64, fonts *Fonts) *Canvas {
	pw, ph := int(math.Ceil(float64(w)*scale)), int(math.Ceil(float64(h)*scale))
	return &Canvas{image.NewRGBA(image.Rect(0, 0, pw, ph)), scale, w, h, fonts}
}

func (c *Canvas) s(v float64) int { return int(math.Round(v * c.Scale)) }

// Rect fills a rectangle.
func (c *Canvas) Rect(x, y, w, h float64, col color.Color) {
	r := image.Rect(c.s(x), c.s(y), c.s(x+w), c.s(y+h))
	draw.Draw(c.RGBA, r, image.NewUniform(col), image.Point{}, draw.Over)
}

// Frame draws a rectangle's outline, t thick, inside its edges.
func (c *Canvas) Frame(x, y, w, h, t float64, col color.Color) {
	c.Rect(x, y, w, t, col)
	c.Rect(x, y+h-t, w, t, col)
	c.Rect(x, y, t, h, col)
	c.Rect(x+w-t, y, t, h, col)
}

// RoundRect fills a rectangle with corners of radius r, antialiased.
// (Kept to modest radii: Titanium has no pills, so r is always well under
// half the height.)
func (c *Canvas) RoundRect(x, y, w, h, r float64, col color.RGBA) {
	x0, y0, x1, y1 := x*c.Scale, y*c.Scale, (x+w)*c.Scale, (y+h)*c.Scale
	r *= c.Scale
	for py := int(y0); py < int(math.Ceil(y1)); py++ {
		for px := int(x0); px < int(math.Ceil(x1)); px++ {
			// Coverage of this pixel by the rounded rectangle, sampled 4×4.
			cov := 0
			for sy := 0; sy < 4; sy++ {
				for sx := 0; sx < 4; sx++ {
					fx, fy := float64(px)+(float64(sx)+0.5)/4, float64(py)+(float64(sy)+0.5)/4
					if inRoundRect(fx, fy, x0, y0, x1, y1, r) {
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

// Ellipse fills an ellipse (centre cx, cy; radii rx, ry), antialiased.
// below cuts it at a height: only the part under y = below is drawn (a
// bowl), or all of it when below is 0.
func (c *Canvas) Ellipse(cx, cy, rx, ry, below float64, col color.RGBA) {
	cx, cy, rx, ry = cx*c.Scale, cy*c.Scale, rx*c.Scale, ry*c.Scale
	cut := math.Inf(-1)
	if below != 0 {
		cut = below * c.Scale
	}
	for py := int(cy - ry); py < int(math.Ceil(cy+ry)); py++ {
		for px := int(cx - rx); px < int(math.Ceil(cx+rx)); px++ {
			cov := 0
			for sy := 0; sy < 4; sy++ {
				for sx := 0; sx < 4; sx++ {
					fx, fy := float64(px)+(float64(sx)+0.5)/4, float64(py)+(float64(sy)+0.5)/4
					dx, dy := (fx-cx)/rx, (fy-cy)/ry
					if dx*dx+dy*dy <= 1 && fy >= cut {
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

func inRoundRect(x, y, x0, y0, x1, y1, r float64) bool {
	if x < x0 || x >= x1 || y < y0 || y >= y1 {
		return false
	}
	cx := math.Max(x0+r, math.Min(x, x1-r))
	cy := math.Max(y0+r, math.Min(y, y1-r))
	return (x-cx)*(x-cx)+(y-cy)*(y-cy) <= r*r
}

// blend lays a colour over a pixel with coverage a (0 to 1).
func (c *Canvas) blend(x, y int, col color.RGBA, a float64) {
	if !(image.Point{x, y}.In(c.Bounds())) {
		return
	}
	o := c.RGBAAt(x, y)
	mix := func(dst, src uint8) uint8 { return uint8(float64(src)*a + float64(dst)*(1-a) + 0.5) }
	c.SetRGBA(x, y, color.RGBA{mix(o.R, col.R), mix(o.G, col.G), mix(o.B, col.B), mix(o.A, 0xFF)})
}

// Pressed draws a panel pressed into the metal: a rounded panel with a
// darker band along its lower edge and a rule under that (the bar and the
// minimap on the board: box-shadow inset 0 -edge, 0 1 rule).
func (c *Canvas) Pressed(x, y, w, h, r, edge float64) {
	c.RoundRect(x, y+1, w, h, r, PanelRule) // the 1px rule showing below
	c.RoundRect(x, y, w, h, r, PanelEdge)   // the darker lower edge
	c.RoundRect(x, y, w, h-edge, r, Panel)  // the face
}

// Text draws a string with its baseline at y, returning its width.
func (c *Canvas) Text(x, y float64, s string, bold bool, px float64, col color.Color) float64 {
	face := c.fonts.Face(bold, px*c.Scale)
	defer face.Close()
	d := font.Drawer{Dst: c.RGBA, Src: image.NewUniform(col), Face: face,
		Dot: fixed.P(c.s(x), c.s(y))}
	d.DrawString(s)
	return float64(d.MeasureString(s).Round()) / c.Scale
}

// PixelText draws in Silkscreen, the companion's voice, returning the
// width. Silkscreen is drawn unhinted at whole multiples of its design
// size where it can be, so its pixels stay square.
func (c *Canvas) PixelText(x, y float64, s string, px float64, col color.Color) float64 {
	src := c.fonts.Pixel
	if src == nil {
		return c.Text(x, y, s, false, px, col)
	}
	face, err := opentype.NewFace(src, &opentype.FaceOptions{Size: px * c.Scale, DPI: 72, Hinting: font.HintingNone})
	if err != nil {
		return 0
	}
	defer face.Close()
	d := font.Drawer{Dst: c.RGBA, Src: image.NewUniform(col), Face: face, Dot: fixed.P(c.s(x), c.s(y))}
	d.DrawString(s)
	return float64(d.MeasureString(s).Round()) / c.Scale
}

// Measure is a string's width in design pixels.
func (c *Canvas) Measure(s string, bold bool, px float64) float64 {
	face := c.fonts.Face(bold, px*c.Scale)
	defer face.Close()
	return float64(font.MeasureString(face, s).Round()) / c.Scale
}

// Fit shortens s with "…" until it fits in w.
func (c *Canvas) Fit(s string, bold bool, px, w float64) string {
	if c.Measure(s, bold, px) <= w {
		return s
	}
	r := []rune(s)
	for len(r) > 0 && c.Measure(string(r)+"…", bold, px) > w {
		r = r[:len(r)-1]
	}
	return string(r) + "…"
}

// Wrap breaks s into lines no wider than w, at spaces, keeping at most
// max lines (the last ending "…" if there was more).
func (c *Canvas) Wrap(s string, bold bool, px, w float64, max int) []string {
	return c.wrap(s, w, max, func(t string) float64 { return c.Measure(t, bold, px) })
}

// WrapPixel is Wrap for the companion's pixel face.
func (c *Canvas) WrapPixel(s string, px, w float64, max int) []string {
	return c.wrap(s, w, max, func(t string) float64 { return c.MeasurePixel(t, px) })
}

// MeasurePixel is a string's width in the companion's pixel face.
func (c *Canvas) MeasurePixel(s string, px float64) float64 {
	if c.fonts.Pixel == nil {
		return c.Measure(s, false, px)
	}
	face, err := opentype.NewFace(c.fonts.Pixel, &opentype.FaceOptions{Size: px * c.Scale, DPI: 72, Hinting: font.HintingNone})
	if err != nil {
		return 0
	}
	defer face.Close()
	return float64(font.MeasureString(face, s).Round()) / c.Scale
}

func (c *Canvas) wrap(s string, w float64, max int, measure func(string) float64) []string {
	fit := func(t string) string {
		if measure(t) <= w {
			return t
		}
		r := []rune(t)
		for len(r) > 0 && measure(string(r)+"…") > w {
			r = r[:len(r)-1]
		}
		return string(r) + "…"
	}
	var lines []string
	line := ""
	words := strings.Fields(s)
	for i, word := range words {
		try := word
		if line != "" {
			try = line + " " + word
		}
		if measure(try) <= w || line == "" {
			line = try
			continue
		}
		lines = append(lines, line)
		line = word
		if len(lines) == max {
			rest := strings.Join(words[i:], " ")
			lines[max-1] = fit(lines[max-1] + " " + rest)
			return lines
		}
	}
	if line != "" {
		lines = append(lines, fit(line))
	}
	return lines
}

// Wrap makes a canvas over an image that already exists (scale pixels to
// the point), so other packages can write on it in Titanium's typefaces.
func Wrap(img *image.RGBA, scale float64, fonts *Fonts) *Canvas {
	b := img.Bounds()
	return &Canvas{img, scale, int(float64(b.Dx()) / scale), int(float64(b.Dy()) / scale), fonts}
}
