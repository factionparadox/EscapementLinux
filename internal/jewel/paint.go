package jewel

// paint.go draws Jewel's native window in Titanium's look, with Titanium's
// own drawing code (internal/titanium/draw), so it sits on the desktop as
// one of its own: the titanium greys, flat shapes, TeX Gyre Heros for
// everything around the text, and the one red only for what needs
// noticing: the cursor, Insert mode, unsaved changes and problems.
//
// The text itself is in BlexMono (IBM Plex Mono), Crystal's typeface, on a
// grid of cells. Glyphs are drawn from a cache, so a redraw only paints.
//
//	┌──────────────────────────────────────────────────────────────┐
//	│ ■ Jewel   config.star ■   main.go   notes.txt                │  the files open
//	│ ┌──────────────────────────────────────────────────────────┐ │
//	│ │  10  desktop(                                            │ │  a pane's text
//	│ │  11      look = look(mode = "light"),                    │ │
//	│ ├──────────────────────────────────────────────────────────┤ │
//	│ │ config.star  ~/escapement                 Starlark  12:5 │ │  its status
//	│ └──────────────────────────────────────────────────────────┘ │
//	│ NORMAL  i to type · : for commands · Space for the palette   │  the mode, and help
//	└──────────────────────────────────────────────────────────────┘

import (
	"errors"
	"image"
	"image/color"
	stddraw "image/draw"
	"math"
	"os"
	"path/filepath"
	"strings"

	"golang.org/x/image/font"
	"golang.org/x/image/font/opentype"
	"golang.org/x/image/math/fixed"

	"github.com/factionparadox/EscapementLinux/internal/titanium/draw"
)

// Geometry, in points.
const (
	monoSize = 15.0 // the text's size
	lineGap  = 1.5  // a line is this many times the size
	headerH  = 46.0 // the strip of open files along the top
	barH     = 42.0 // the bar along the bottom
	padX     = 14.0 // the grid's margin at the sides
)

// MonoPaths are where BlexMono is looked for: the Nerd Fonts' "Mono"
// variant (every glyph one cell wide), then Plex Mono itself, then TeX
// Gyre Cursor, which Escapement always has.
var MonoPaths = [][4]string{
	{"/usr/share/fonts/TTF/BlexMonoNerdFontMono-Regular.ttf", "/usr/share/fonts/TTF/BlexMonoNerdFontMono-Bold.ttf",
		"/usr/share/fonts/TTF/BlexMonoNerdFontMono-Italic.ttf", "/usr/share/fonts/TTF/BlexMonoNerdFontMono-BoldItalic.ttf"},
	{"/usr/share/fonts/TTF/IBMPlexMono-Regular.ttf", "/usr/share/fonts/TTF/IBMPlexMono-Bold.ttf",
		"/usr/share/fonts/TTF/IBMPlexMono-Italic.ttf", "/usr/share/fonts/TTF/IBMPlexMono-BoldItalic.ttf"},
	{"/usr/share/fonts/tex-gyre/texgyrecursor-regular.otf", "/usr/share/fonts/tex-gyre/texgyrecursor-bold.otf",
		"/usr/share/fonts/tex-gyre/texgyrecursor-italic.otf", "/usr/share/fonts/tex-gyre/texgyrecursor-bolditalic.otf"},
}

// MonoFonts are the text's four styles, parsed.
type MonoFonts [4]*opentype.Font

// LoadMono reads the first of MonoPaths that's there.
func LoadMono() (*MonoFonts, error) {
	for _, set := range MonoPaths {
		var m MonoFonts
		ok := true
		for i, p := range set {
			b, err := os.ReadFile(p)
			if err != nil {
				if i == 0 {
					ok = false
					break
				}
				m[i] = m[i&1] // no italic: the upright one
				continue
			}
			if m[i], err = opentype.Parse(b); err != nil {
				ok = false
				break
			}
		}
		if ok && m[1] == nil {
			m[1] = m[0]
		}
		if ok {
			return &m, nil
		}
	}
	return nil, errors.New("no monospaced font: install ttf-ibmplex-mono-nerd")
}

// Grid is the text's typeface at one scale, with the cell size and a cache
// of drawn glyphs.
type Grid struct {
	Scale      float64
	CW, CH     int // a cell, in pixels
	ascent     int
	faces      [4]font.Face
	cache      map[glyphKey]*glyph
	X0, Y0     int // where the grid starts in the window, in pixels
	Cols, Rows int
}

type glyphKey struct {
	r     rune
	style int
}

type glyph struct {
	mask *image.Alpha
	off  image.Point // the mask's top left, from the pen
}

// NewGrid sets the text's typeface up at a scale.
func NewGrid(m *MonoFonts, scale float64) *Grid {
	g := &Grid{Scale: scale, cache: map[glyphKey]*glyph{}}
	for i, f := range m {
		g.faces[i], _ = opentype.NewFace(f, &opentype.FaceOptions{Size: monoSize * scale, DPI: 72, Hinting: font.HintingFull})
	}
	adv, _ := g.faces[0].GlyphAdvance('M')
	g.CW = max(1, adv.Round())
	g.CH = int(math.Round(monoSize * lineGap * scale))
	met := g.faces[0].Metrics()
	text := met.Ascent.Round() + met.Descent.Round()
	g.ascent = (g.CH-text)/2 + met.Ascent.Round()
	return g
}

// Fit works out how many cells fit in a window w×h points.
func (g *Grid) Fit(w, h int) {
	g.X0 = int(math.Round(padX * g.Scale))
	g.Y0 = int(math.Round(headerH * g.Scale))
	pw := int(math.Ceil(float64(w) * g.Scale))
	ph := int(math.Ceil(float64(h) * g.Scale))
	g.Cols = max(10, (pw-2*g.X0)/g.CW)
	g.Rows = max(3, (ph-g.Y0-int(math.Round(barH*g.Scale)))/g.CH)
}

// Cell is the grid cell under a point in the window (in points).
func (g *Grid) Cell(x, y float64) (int, int) {
	px, py := x*g.Scale-float64(g.X0), y*g.Scale-float64(g.Y0)
	return int(math.Floor(px / float64(g.CW))), int(math.Floor(py / float64(g.CH)))
}

// glyph draws (once) and returns the glyph for r in a style.
func (g *Grid) glyph(r rune, style int) *glyph {
	k := glyphKey{r, style}
	if gl, ok := g.cache[k]; ok {
		return gl
	}
	dr, mask, mp, _, ok := g.faces[style].Glyph(fixed.Point26_6{}, r)
	gl := &glyph{}
	if ok && !dr.Empty() {
		// The face reuses its mask's memory: keep a copy.
		a := image.NewAlpha(image.Rect(0, 0, dr.Dx(), dr.Dy()))
		stddraw.Draw(a, a.Bounds(), mask, mp, stddraw.Src)
		gl.mask, gl.off = a, dr.Min
	}
	g.cache[k] = gl
	return gl
}

// put draws r with its pen at pixel (x, y) (the baseline's left end).
func (g *Grid) put(dst *image.RGBA, x, y int, r rune, style int, col color.Color) {
	gl := g.glyph(r, style)
	if gl.mask == nil {
		return
	}
	at := image.Rect(x+gl.off.X, y+gl.off.Y, x+gl.off.X+gl.mask.Rect.Dx(), y+gl.off.Y+gl.mask.Rect.Dy())
	stddraw.DrawMask(dst, at, image.NewUniform(col), image.Point{}, gl.mask, image.Point{}, stddraw.Over)
}

// fill paints a rectangle given in pixels.
func fill(dst *image.RGBA, x, y, w, h int, col color.Color) {
	stddraw.Draw(dst, image.Rect(x, y, x+w, y+h), image.NewUniform(col), image.Point{}, stddraw.Over)
}

// Tab hits: where each open file's name is along the top, for clicks.
type TabHit struct {
	X, W float64
	I    int
}

// tint is ink at an opacity, for the bands laid over the text.
func tint(a uint8) color.RGBA {
	r, g, b, _ := draw.Ink.RGBA()
	f := float64(a) / 255
	return color.RGBA{uint8(float64(r>>8) * f), uint8(float64(g>>8) * f), uint8(float64(b>>8) * f), a}
}

// steelRGB is strings' colour: a cool grey-blue, the one colour in the text
// besides ink, grey and the red.
func steelRGB() color.RGBA {
	if draw.Dark {
		return color.RGBA{0xA9, 0xBC, 0xCB, 0xFF}
	}
	return color.RGBA{0x3F, 0x54, 0x66, 0xFF}
}

// Paint draws the whole window, w×h points, and returns where the tabs
// are.
func Paint(w, h int, g *Grid, f *draw.Fonts, s *Screen) (*draw.Canvas, []TabHit) {
	c := draw.NewCanvas(w, h, g.Scale, f)
	W, H := float64(w), float64(h)
	c.Rect(0, 0, W, H, draw.Panel)
	tabs := paintTabs(c, W, s)
	for _, p := range s.Panes {
		paintPane(c, g, &p, s)
	}
	for _, r := range s.Rules {
		x := g.X0 + r[0]*g.CW + g.CW/2
		fill(c.RGBA, x, g.Y0+r[1]*g.CH, max(1, int(g.Scale)), (r[2])*g.CH, draw.Rule)
	}
	paintBar(c, g, W, H, s)
	if s.Comp != nil {
		paintCompletion(c, g, s)
	}
	if s.Hover != nil {
		paintHover(c, g, s)
	}
	if s.Palette != nil {
		paintPalette(c, W, H, s.Palette)
	}
	return c, tabs
}

// paintTabs draws the strip of open files.
func paintTabs(c *draw.Canvas, W float64, s *Screen) []TabHit {
	x := padX
	c.Rect(x, 17, 10, 10, draw.Red)
	x += 18
	x += c.Text(x, 27, "Jewel", true, 15, draw.Ink) + 28
	var hits []TabHit
	for i, t := range s.Tabs {
		if x > W-80 {
			c.Text(x, 27, "…", false, 14, draw.Muted)
			break
		}
		start := x
		col := draw.Muted
		if t.Current {
			col = draw.Ink
		}
		x += c.Text(x, 27, t.Name, t.Current, 14, col)
		if t.Modified {
			c.Rect(x+6, 18, 6, 6, draw.Red)
			x += 12
		}
		if t.Current {
			c.Rect(start, headerH-10, x-start, 3, draw.Ink)
		}
		hits = append(hits, TabHit{start - 8, x - start + 16, i})
		x += 24
	}
	return hits
}

// paintPane draws one pane: its text on the white of a text box, the line
// numbers, the cursor, and the status row under it.
func paintPane(c *draw.Canvas, g *Grid, p *PaneView, s *Screen) {
	img := c.RGBA
	x0, y0 := g.X0+p.X*g.CW, g.Y0+p.Y*g.CH
	fill(img, x0, y0, p.W*g.CW, p.H*g.CH, draw.Field)
	band, sel, match := tint(0x0d), tint(0x2e), tint(0x1c)
	if draw.Dark {
		band, sel, match = tint(0x10), tint(0x38), tint(0x26)
	}
	text := draw.Ink
	for r, row := range p.Rows {
		y := y0 + r*g.CH
		if row.Here && p.Focused {
			fill(img, x0, y, p.W*g.CW, g.CH, band)
		}
		// The gutter: a square for a problem, then the number.
		if row.Mark > 0 {
			col := draw.Muted
			if row.Mark == 1 {
				col = draw.Red
			}
			sq := max(4, int(6*g.Scale))
			fill(img, x0+g.CW/2, y+(g.CH-sq)/2, sq, sq, col)
		}
		if row.Num != "" {
			col := draw.Rule
			style := 0
			if row.Here {
				col, style = draw.Muted, 1
			}
			nx := x0 + (p.Gutter-1-len(row.Num))*g.CW
			for i, ch := range row.Num {
				g.put(img, nx+i*g.CW, y+g.ascent, ch, style, col)
			}
		}
		// The text.
		tx := x0 + p.Gutter*g.CW
		last := 0 // the last column with text in it, for the problem's note
		for i, cell := range row.Cells {
			x := tx + i*g.CW
			if cell.Flags&FSelected != 0 {
				fill(img, x, y, g.CW, g.CH, sel)
			}
			if cell.Flags&FMatch != 0 {
				fill(img, x, y, g.CW, g.CH, match)
				fill(img, x, y+g.CH-max(1, int(2*g.Scale)), g.CW, max(1, int(2*g.Scale)), draw.Ink)
			}
			col, style := classColour(cell.Class, text)
			if cell.Flags&FFaint != 0 {
				col = draw.Rule
			}
			cursor := cell.Flags&FCursor != 0 && p.Focused && s.Palette == nil
			if cursor && !s.Insert {
				fill(img, x, y, g.CW, g.CH, draw.Red)
				col = draw.White
			}
			if cell.R != ' ' && cell.R != 0 {
				g.put(img, x, y+g.ascent, cell.R, style, col)
				last = i
			}
			if cursor && s.Insert {
				fill(img, x, y+int(2*g.Scale), max(2, int(2*g.Scale)), g.CH-int(4*g.Scale), draw.Red)
			}
			// A problem: a line under it, red for an error.
			if cell.Flags&(FError|FWarning) != 0 {
				col := draw.Red
				if cell.Flags&FError == 0 {
					col = draw.Muted
				}
				th := max(1, int(1.5*g.Scale))
				fill(img, x, y+g.CH-th-int(g.Scale), g.CW, th, col)
			}
		}
		// The problem's message after the text, in the interface's type,
		// when there's room.
		if row.Virtual != "" {
			vx := float64(tx+(last+3)*g.CW) / g.Scale
			room := float64(tx+len(row.Cells)*g.CW)/g.Scale - vx - 8
			if room > 60 {
				col := draw.Muted
				if row.Mark == 1 {
					col = draw.Red
				}
				msg := c.Fit(row.Virtual, false, 12, room-12)
				by := float64(y+g.ascent) / g.Scale
				c.Rect(vx, by-7, 5, 5, col)
				c.Text(vx+10, by, msg, false, 12, col)
			}
		}
	}
	paintStatus(c, g, p)
}

// classColour is the colour and style (0 regular, 1 bold, 2 italic) a
// class of text is drawn in.
func classColour(cl Class, ink color.Color) (color.Color, int) {
	switch cl {
	case cKeyword, cCall:
		return ink, 1
	case cString:
		return steelRGB(), 0
	case cNumber:
		return steelRGB(), 1
	case cComment:
		return draw.Muted, 2
	}
	return ink, 0
}

// paintStatus draws the row under a pane: its file, whether it's changed,
// and where the cursor is.
func paintStatus(c *draw.Canvas, g *Grid, p *PaneView) {
	sc := g.Scale
	x := float64(g.X0+p.X*g.CW) / sc
	y := float64(g.Y0+(p.Y+p.H)*g.CH) / sc
	w := float64(p.W*g.CW) / sc
	h := float64(g.CH) / sc
	c.Rect(x, y, w, h, draw.Face)
	if p.Focused {
		c.Rect(x, y, w, 2, draw.Ink)
	} else {
		c.Rect(x, y, w, 1, draw.Rule)
	}
	base := y + h/2 + 5
	st := p.Status
	col := draw.Muted
	if p.Focused {
		col = draw.Ink
	}
	tx := x + 10
	tx += c.Text(tx, base, st.Name, p.Focused, 13, col) + 10
	if st.Modified {
		c.Rect(tx, base-8, 6, 6, draw.Red)
		tx += c.Text(tx+10, base, "changed", false, 12, draw.Red) + 22
	} else if st.ReadOnly {
		tx += c.Text(tx, base, "read-only", false, 12, draw.Muted) + 12
	}
	right := st.Lang + "    " + itoa(st.Line) + ":" + itoa(st.Col) + "  of " + itoa(st.Lines)
	if n := st.Errors + st.Warnings; n > 0 {
		right = plural(n, "problem") + "    " + right
	}
	rw := c.Measure(right, false, 12)
	if dir := filepath.Dir(st.Path); st.Path != "" && tx+c.Measure(dir, false, 12)+24 < x+w-rw-20 {
		c.Text(tx, base, dir, false, 12, draw.Muted)
	}
	if st.Errors > 0 {
		c.Rect(x+w-rw-24, base-8, 6, 6, draw.Red)
	}
	c.Text(x+w-rw-10, base, right, false, 12, draw.Muted)
}

func plural(n int, word string) string {
	if n == 1 {
		return "1 " + word
	}
	return itoa(n) + " " + word + "s"
}

// paintBar draws the bottom bar: the mode, then the command being typed,
// a question, a message, or how to get on.
func paintBar(c *draw.Canvas, g *Grid, W, H float64, s *Screen) {
	y := H - barH
	c.Rect(0, y, W, barH, draw.Panel)
	c.Rect(0, y, W, 1, draw.Rule)
	base := y + barH/2 + 5
	// The mode, in a block: red while typing, ink otherwise.
	mode := strings.ToUpper(s.Mode.Name())
	mw := c.Measure(mode, true, 11) + 20
	block := draw.Ink
	ink := draw.Paper
	if s.Mode == Insert {
		block, ink = draw.Red, draw.White
	}
	c.Rect(padX, y+9, mw, barH-18, block)
	c.Text(padX+10, base-1, mode, true, 11, ink)
	x := padX + mw + 16
	right := W - padX
	if s.Record != 0 {
		t := "recording into " + string(s.Record)
		tw := c.Measure(t, false, 12)
		c.Rect(right-tw-12, base-8, 6, 6, draw.Red)
		c.Text(right-tw, base, t, false, 12, draw.Red)
		right -= tw + 28
	}
	if s.Pending != "" && s.Pending != " " {
		tw := c.Measure(s.Pending, true, 13)
		c.Text(right-tw, base, s.Pending, true, 13, draw.Muted)
		right -= tw + 20
	}
	switch {
	case s.CmdKind != "":
		// The command line: a text box with the command in the code's type.
		bw := right - x
		c.Rect(x, y+8, bw, barH-16, draw.Field)
		c.Rect(x, y+barH-9, bw, 1, draw.Ink)
		px := int((x + 10) * g.Scale)
		py := int((y+8)*g.Scale) + (int((barH-16)*g.Scale)-g.CH)/2 + g.ascent
		line := []rune(s.CmdKind + s.CmdText)
		for i, r := range line {
			g.put(c.RGBA, px+i*g.CW, py, r, 0, draw.Ink)
		}
		cx := px + (len([]rune(s.CmdKind))+s.CmdCur)*g.CW
		fill(c.RGBA, cx, py-g.ascent+int(3*g.Scale), max(2, int(2*g.Scale)), g.CH-int(6*g.Scale), draw.Red)
	case s.Ask != nil:
		x += c.Text(x, base, s.Ask.Text, true, 14, draw.Ink) + 20
		for _, k := range s.Ask.Keys {
			kw := c.Measure(k[0], true, 12) + 14
			c.Rect(x, y+11, kw, barH-22, draw.Ink)
			c.Text(x+7, base-1, k[0], true, 12, draw.Paper)
			x += kw + 8
			x += c.Text(x, base, k[1], false, 13, draw.Muted) + 18
		}
	case s.Msg != "":
		col := draw.Ink
		if s.MsgBad {
			col = draw.Red
		}
		c.Text(x, base, c.Fit(s.Msg, s.MsgBad, 14, right-x-16), s.MsgBad, 14, col)
	default:
		c.Text(x, base, c.Fit(s.Hint, false, 13, right-x-16), false, 13, draw.Muted)
	}
}

// panel draws a floating panel, Titanium's way: pressed into the metal.
func panel(c *draw.Canvas, x, y, w, h float64) {
	c.Pressed(x, y, w, h, 10, 3)
}

// paintPalette draws the palette, near the top in the middle.
func paintPalette(c *draw.Canvas, W, H float64, p *Palette) {
	const rowH = 32.0
	w := math.Min(760, W-64)
	rows := min(len(p.Shown), int((H-headerH-barH-140)/rowH), 14)
	h := 104 + float64(max(rows, 1))*rowH
	x, y := (W-w)/2, headerH+12
	panel(c, x, y, w, h)
	c.Text(x+24, y+28, strings.ToUpper(p.Title), true, 11, draw.Muted)
	// The query, in a text box, with its caret.
	c.Rect(x+16, y+40, w-32, 40, draw.Field)
	c.Rect(x+16, y+79, w-32, 1, draw.Ink)
	qw := c.Text(x+28, y+67, p.Query, false, 18, draw.Ink)
	c.Rect(x+29+qw, y+48, 2, 24, draw.Red)
	if len(p.Shown) == 0 {
		c.Text(x+28, y+120, "Nothing matches.", false, 14, draw.Muted)
		return
	}
	// Keep the chosen row in view.
	if p.Sel < p.Top {
		p.Top = p.Sel
	}
	if p.Sel >= p.Top+rows {
		p.Top = p.Sel - rows + 1
	}
	ry := y + 92
	for i := p.Top; i < min(len(p.Shown), p.Top+rows); i++ {
		it := p.Shown[i]
		if i == p.Sel {
			c.Rect(x+16, ry, w-32, rowH, draw.Face)
			c.Rect(x+16, ry+6, 4, rowH-12, draw.Red)
		}
		base := ry + rowH/2 + 5
		dw := 0.0
		if it.Detail != "" {
			dw = c.Measure(it.Detail, false, 12)
			c.Text(x+w-32-dw, base, it.Detail, false, 12, draw.Muted)
		}
		paintMatched(c, x+32, base, c.Fit(it.Label, false, 15, w-96-dw), it.Hits)
		ry += rowH
	}
}

// paintMatched draws a label with the letters the query matched in bold.
func paintMatched(c *draw.Canvas, x, base float64, label string, hits []int) {
	hit := map[int]bool{}
	for _, h := range hits {
		hit[h] = true
	}
	// Runs of matched and unmatched letters.
	r := []rune(label)
	start := 0
	for i := 1; i <= len(r); i++ {
		if i == len(r) || hit[i] != hit[start] {
			col := draw.Muted
			if hit[start] || len(hits) == 0 {
				col = draw.Ink
			}
			x += c.Text(x, base, string(r[start:i]), hit[start], 15, col)
			start = i
		}
	}
}

// paintCompletion draws the suggestions under the word being completed.
func paintCompletion(c *draw.Canvas, g *Grid, s *Screen) {
	cp := s.Comp
	n := min(len(cp.Items), 10)
	top := 0
	if cp.Sel >= n {
		top = cp.Sel - n + 1
	}
	labelW := 0
	for _, it := range cp.Items[top : top+n] {
		labelW = max(labelW, len([]rune(it.Label)))
	}
	labelW = min(labelW, 40)
	sc := g.Scale
	cw := float64(g.CW) / sc
	ch := float64(g.CH) / sc
	w := float64(labelW+2)*cw + 220
	h := float64(n)*ch + 12
	x := float64(g.X0)/sc + float64(s.CompX)*cw - cw
	y := float64(g.Y0)/sc + float64(s.CompY)*ch + 2
	W, H := float64(c.W), float64(c.H)
	if x+w > W-8 {
		x = W - 8 - w
	}
	if y+h > H-barH {
		y = float64(g.Y0)/sc + float64(s.CompY-1)*ch - h - 2
	}
	panel(c, x, y, w, h)
	for i := 0; i < n; i++ {
		it := cp.Items[top+i]
		ry := y + 6 + float64(i)*ch
		if top+i == cp.Sel {
			c.Rect(x+4, ry, w-8, ch, draw.Face)
			c.Rect(x+4, ry+4, 3, ch-8, draw.Red)
		}
		px, py := int((x+cw)*sc), int(ry*sc)+g.ascent
		for k, r := range []rune(it.Label) {
			if k >= labelW {
				break
			}
			g.put(c.RGBA, px+k*g.CW, py, r, 0, draw.Ink)
		}
		if it.Detail != "" {
			dx := x + float64(labelW+2)*cw
			c.Text(dx, ry+ch/2+4, c.Fit(it.Detail, false, 11, w-(dx-x)-10), false, 11, draw.Muted)
		}
	}
}

// paintHover draws K's note under the cursor.
func paintHover(c *draw.Canvas, g *Grid, s *Screen) {
	hv := s.Hover
	sc := g.Scale
	cw, ch := float64(g.CW)/sc, float64(g.CH)/sc
	longest := 0
	for _, l := range hv.Lines {
		longest = max(longest, len([]rune(l)))
	}
	cols := min(longest, 90)
	w := float64(cols+2) * cw
	h := float64(len(hv.Lines))*ch + 16
	x := float64(g.X0)/sc + float64(s.HoverX)*cw
	y := float64(g.Y0)/sc + float64(s.HoverY)*ch + 4
	W, H := float64(c.W), float64(c.H)
	x = math.Max(8, math.Min(x, W-8-w))
	if y+h > H-barH {
		y = math.Max(headerH, float64(g.Y0)/sc+float64(s.HoverY-1)*ch-h-4)
	}
	panel(c, x, y, w, h)
	for i, l := range hv.Lines {
		px, py := int((x+cw)*sc), int((y+8+float64(i)*ch)*sc)+g.ascent
		for k, r := range []rune(l) {
			if k >= cols {
				break
			}
			if r == '\t' {
				continue
			}
			g.put(c.RGBA, px+k*g.CW, py, r, 0, draw.Ink)
		}
	}
}
