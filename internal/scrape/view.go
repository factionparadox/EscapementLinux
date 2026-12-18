package scrape

import (
	"strings"

	"github.com/factionparadox/EscapementLinux/internal/titanium/draw"
)

// Drawing Scrape's window, in Titanium's look: the titanium greys, the one
// red only where the keyboard is, flat shapes, no pills. On the left the
// places; across the top the path, the nest you're in in bold; then the
// list, nests first; along the foot what's picked out and the keys.

// Row is one line of the list as drawn.
type Row struct {
	Name     string
	Kind     string // or, in Shells, where it was thrown from
	Size     string
	When     string
	Nest     bool
	Clutched bool // picked out
}

// Place is one of the places down the left.
type Place struct {
	Name string
	Note string // a count, for Shells
}

// Footer is what the foot of the window is doing: showing details, asking
// for a name, asking y or n, or showing progress.
type Footer struct {
	Status string // what the cursor's on, or the clutch, or what just happened
	Error  bool   // Status is something that went wrong

	Prompt string // asking for text: what for ("Rename", "New nest", "Go to")
	Text   string // what's typed
	Caret  int    // where the caret is, in runes

	Question string // asking y or n

	Progress string  // carrying: what ("Carrying 3 eggs")
	Fraction float64 // and how far, 0 to 1

	Keys [][2]string // key caps and what they do
}

// ViewState is the whole window.
type ViewState struct {
	Places      []Place
	Place       int  // the place you're in, -1 if none
	PlaceCursor int  // where the keyboard is among the places
	InPlaces    bool // the keyboard is on the places, not the list

	Crumbs []string // the path, nest by nest
	Count  string   // "3 nests · 12 eggs"
	Shells bool     // the list is Shells: its columns are From and Thrown

	Rows   []Row
	Cursor int    // the row the keyboard is on
	Top    int    // the first row shown (the list scrolls)
	Empty  string // what to say when there are no rows

	Foot Footer
}

// Hit is a place a click lands: a row, a place, or a crumb of the path.
type Hit struct {
	X, Y, W, H float64
	Row        int // ≥ 0: this row
	Place      int // ≥ 0: this place
	Crumb      int // ≥ 0: this crumb (go to that nest)
}

// Geometry, in points.
const (
	sideW    = 220.0 // the places
	rowH     = 36.0  // one row of the list
	listTop  = 96.0  // where the rows start
	footH    = 64.0  // the foot
	padX     = 32.0  // the list's margin
	keyCapH  = 22.0
	glyphBox = 22.0
)

// Scrape's colours are all Titanium's (draw's palette), so it follows the
// light or dark look: the cursor's row is draw.Face, a clutched egg's is
// draw.Cellbg. They're read when drawing, never copied, since ApplyLook
// changes them.

// Rows is how many rows fit in a window h points high.
func Rows(h int) int {
	n := int((float64(h) - listTop - footH) / rowH)
	return max(n, 1)
}

// View draws the window, w×h points at a scale, and says where clicks
// land.
func View(w, h int, scale float64, f *draw.Fonts, st ViewState) (*draw.Canvas, []Hit) {
	W, H := float64(w), float64(h)
	c := draw.NewCanvas(w, h, scale, f)
	var hits []Hit
	c.Rect(0, 0, W, H, draw.Panel)

	// ── The places ─────────────────────────────────────────────────────
	c.Rect(0, 0, sideW, H, draw.Plane)
	c.Text(24, 46, "Scrape", true, 22, draw.Ink)
	c.Rect(24, 56, sideW-48, 3, draw.Ink)
	y := 72.0
	for i, p := range st.Places {
		if i == len(st.Places)-1 { // Shells, set apart
			y += 12
			c.Rect(24, y-6, sideW-48, 1, draw.Rule)
		}
		here := i == st.Place
		switch {
		case st.InPlaces && i == st.PlaceCursor:
			c.Rect(8, y+8, 4, 20, draw.Red)
		case here:
			c.Rect(8, y+8, 4, 20, draw.Ink)
		}
		if i == len(st.Places)-1 {
			shellGlyph(c, 24+8, y+18, 16)
		} else {
			nestGlyph(c, 24+8, y+18, 16, false)
		}
		col := draw.Muted
		if here {
			col = draw.Ink
		}
		c.Text(48, y+23, p.Name, here, 15, col)
		if p.Note != "" {
			c.Text(sideW-24-c.Measure(p.Note, false, 12), y+23, p.Note, false, 12, draw.Muted)
		}
		hits = append(hits, Hit{X: 0, Y: y, W: sideW, H: 36, Row: -1, Place: i, Crumb: -1})
		y += 36
	}

	// ── The path ───────────────────────────────────────────────────────
	x0 := sideW + padX
	listW := W - x0 - padX
	countW := c.Measure(st.Count, false, 13)
	c.Text(W-padX-countW, 46, st.Count, false, 13, draw.Muted)
	crumbHits := drawCrumbs(c, x0, 46, listW-countW-24, st.Crumbs)
	hits = append(hits, crumbHits...)
	c.Rect(x0, 56, listW, 3, draw.Ink)

	// ── The list ───────────────────────────────────────────────────────
	whenW, sizeW, kindW := 140.0, 84.0, 130.0
	if st.Shells {
		kindW = 240 // From: a path
	}
	if listW < 640 { // narrow: fewer columns
		whenW, kindW = 0, min(kindW, 110)
	}
	nameW := listW - 44 - kindW - sizeW - whenW - 24
	if nameW < 160 {
		// Narrower still (half a screen): names matter more than kinds,
		// which the glyph beside each already shows, so Kind goes too.
		kindW = 0
		nameW = listW - 44 - sizeW - whenW - 24
	}
	cols := []struct {
		title string
		x     float64
		right bool
	}{
		{"NAME", x0 + 44, false},
		{map[bool]string{false: "KIND", true: "FROM"}[st.Shells], x0 + 44 + nameW + 24, false},
		{"SIZE", x0 + 44 + nameW + 24 + kindW + sizeW - 12, true},
	}
	if whenW > 0 {
		cols = append(cols, struct {
			title string
			x     float64
			right bool
		}{map[bool]string{false: "CHANGED", true: "THROWN"}[st.Shells], W - padX - whenW + 12, false})
	}
	for i, col := range cols {
		if i == 1 && kindW == 0 {
			continue // no Kind column
		}
		x := col.x
		if col.right {
			x -= c.Measure(col.title, true, 11)
		}
		c.Text(x, 82, col.title, true, 11, draw.Muted)
	}
	c.Rect(x0, 89, listW, 1, draw.Rule)

	n := Rows(h)
	if len(st.Rows) == 0 && st.Empty != "" {
		c.Text(x0+(listW-c.Measure(st.Empty, false, 15))/2, listTop+rowH*2, st.Empty, false, 15, draw.Muted)
	}
	for i := st.Top; i < len(st.Rows) && i < st.Top+n; i++ {
		r := st.Rows[i]
		ry := listTop + float64(i-st.Top)*rowH
		switch {
		case i == st.Cursor:
			c.Rect(x0-12, ry, listW+24, rowH, draw.Face)
			bar := draw.Rule
			if !st.InPlaces {
				bar = draw.Red
			}
			c.Rect(x0-12, ry, 4, rowH, bar)
		case r.Clutched:
			c.Rect(x0-12, ry, listW+24, rowH, draw.Cellbg)
		}
		gx, gy := x0+8+glyphBox/2, ry+rowH/2
		if r.Nest {
			nestGlyph(c, gx, gy, glyphBox, r.Clutched)
		} else {
			eggGlyph(c, gx, gy, glyphBox, r.Clutched)
		}
		base := ry + rowH/2 + 5
		c.Text(x0+44, base, c.Fit(r.Name, r.Nest, 15, nameW), r.Nest, 15, draw.Ink)
		if kindW > 0 {
			c.Text(cols[1].x, base, c.Fit(r.Kind, false, 13, kindW-12), false, 13, draw.Muted)
		}
		c.Text(cols[2].x-c.Measure(r.Size, false, 13), base, r.Size, false, 13, draw.Muted)
		if whenW > 0 {
			c.Text(cols[3].x, base, c.Fit(r.When, false, 13, whenW-12), false, 13, draw.Muted)
		}
		hits = append(hits, Hit{X: x0 - 12, Y: ry, W: listW + 24, H: rowH, Row: i, Place: -1, Crumb: -1})
	}
	// A scroll mark: where the shown rows sit in the whole list.
	if len(st.Rows) > n {
		trackY, trackH := listTop, float64(n)*rowH
		markH := max(24, trackH*float64(n)/float64(len(st.Rows)))
		markY := trackY + (trackH-markH)*float64(st.Top)/float64(len(st.Rows)-n)
		c.Rect(W-12, trackY, 3, trackH, draw.Cellbg)
		c.Rect(W-12, markY, 3, markH, draw.Muted)
	}

	drawFoot(c, x0, H, listW, st.Foot)
	return c, hits
}

// drawCrumbs writes the path: earlier nests muted, separated by slashes,
// the one you're in bold. Too long, it loses nests from the front ("…").
func drawCrumbs(c *draw.Canvas, x, base, maxW float64, crumbs []string) []Hit {
	if len(crumbs) == 0 {
		return nil
	}
	sep := " / "
	width := func(from int) float64 {
		w := 0.0
		if from > 0 {
			w += c.Measure("…"+sep, false, 22)
		}
		for i := from; i < len(crumbs); i++ {
			w += c.Measure(crumbs[i], i == len(crumbs)-1, 22)
			if i < len(crumbs)-1 {
				w += c.Measure(sep, false, 22)
			}
		}
		return w
	}
	from := 0
	for from < len(crumbs)-1 && width(from) > maxW {
		from++
	}
	var hits []Hit
	start := x
	if from > 0 {
		x += c.Text(x, base, "…"+sep, false, 22, draw.Muted)
	}
	for i := from; i < len(crumbs); i++ {
		last := i == len(crumbs)-1
		name := crumbs[i]
		if last {
			name = c.Fit(name, true, 22, maxW-(x-start))
		}
		col := draw.Muted
		if last {
			col = draw.Ink
		}
		w := c.Text(x, base, name, last, 22, col)
		hits = append(hits, Hit{X: x, Y: base - 24, W: w, H: 32, Row: -1, Place: -1, Crumb: i})
		x += w
		if !last {
			x += c.Text(x, base, sep, false, 22, draw.Rule)
		}
	}
	return hits
}

// drawFoot draws the foot: progress, a question, a prompt, or the status,
// with the keys on the right.
func drawFoot(c *draw.Canvas, x0, H, listW float64, f Footer) {
	top := H - footH
	c.Rect(x0, top, listW, 1, draw.Rule)
	base := top + 38
	switch {
	case f.Progress != "":
		w := c.Text(x0, base, f.Progress, true, 14, draw.Ink)
		bx, bw := x0+w+16, min(240, listW/3)
		c.Rect(bx, base-8, bw, 6, draw.Cellbg)
		c.Rect(bx, base-8, bw*min(1, max(0, f.Fraction)), 6, draw.Ink)
	case f.Question != "":
		c.Text(x0, base, c.Fit(f.Question, true, 14, listW-160), true, 14, draw.Ink)
	case f.Prompt != "":
		w := c.Text(x0, base, f.Prompt, true, 14, draw.Ink)
		fx, fw := x0+w+12, listW-w-12-200
		if fw < 220 {
			// Narrow (half a screen): the box gets the room, and Enter
			// and Esc go without saying.
			fw, f.Keys = listW-w-12, nil
		}
		c.Rect(fx, base-20, fw, 30, draw.Rule)
		c.Rect(fx+1, base-19, fw-2, 28, draw.Field)
		runes := []rune(f.Text)
		before := string(runes[:min(f.Caret, len(runes))])
		// Keep the caret in view: drop text from the front if need be.
		cut := 0
		for c.Measure(string([]rune(before)[cut:]), false, 15) > fw-24 && cut < len([]rune(before)) {
			cut++
		}
		shown := string(runes[cut:])
		c.Text(fx+10, base, c.Fit(shown, false, 15, fw-20), false, 15, draw.Ink)
		cx := fx + 10 + c.Measure(string([]rune(before)[cut:]), false, 15)
		c.Rect(cx, base-15, 2, 19, draw.Red) // the keyboard is here
	default:
		col := draw.Muted
		if f.Error {
			col = draw.Red
		}
		c.Text(x0, base, c.Fit(f.Status, false, 14, listW*0.45), false, 14, col)
	}
	// The keys, right-aligned.
	x := x0 + listW
	for i := len(f.Keys) - 1; i >= 0; i-- {
		k := f.Keys[i]
		w := c.Measure(k[1], false, 12)
		x -= w
		if x < x0+listW*0.45 {
			break
		}
		c.Text(x, base, k[1], false, 12, draw.Muted)
		capW := c.Measure(k[0], true, 11) + 12
		x -= capW + 6
		c.RoundRect(x, base-15, capW, keyCapH-2, 3, draw.Ink)
		c.Text(x+6, base-1, k[0], true, 11, draw.Paper)
		x -= 16
	}
}

// eggGlyph is an egg: an oval a little broader below, outlined in the
// metal, or dark when picked out.
func eggGlyph(c *draw.Canvas, cx, cy, size float64, dark bool) {
	rx, ry := size*0.3, size*0.42
	c.Ellipse(cx, cy, rx, ry, 0, draw.Muted)
	c.Ellipse(cx, cy+size*0.08, rx, ry*0.8, 0, draw.Muted) // broader below
	if !dark {
		c.Ellipse(cx, cy, rx-1.5, ry-1.5, 0, draw.Face)
		c.Ellipse(cx, cy+size*0.08, rx-1.5, ry*0.8-1.5, 0, draw.Face)
	} else {
		c.Ellipse(cx, cy, rx, ry, 0, draw.Ink)
		c.Ellipse(cx, cy+size*0.08, rx, ry*0.8, 0, draw.Ink)
	}
}

// nestGlyph is a nest: a shallow bowl with an egg sitting in it; dark when
// picked out.
func nestGlyph(c *draw.Canvas, cx, cy, size float64, dark bool) {
	bowl := draw.Muted
	if dark {
		bowl = draw.Ink
	}
	// The egg first, so the bowl hides its lower half.
	eggCol := draw.Shell
	if dark {
		eggCol = draw.Rule
	}
	c.Ellipse(cx, cy-size*0.1, size*0.18, size*0.24, 0, eggCol)
	// The bowl: the lower half of an oval, its rim a little below centre.
	rim := cy + size*0.02
	c.Ellipse(cx, rim, size*0.5, size*0.4, rim, bowl)
	// Two twigs across it, lighter, for the woven look.
	c.Rect(cx-size*0.38, rim+size*0.1, size*0.76, 1, draw.Rule)
	c.Rect(cx-size*0.28, rim+size*0.22, size*0.56, 1, draw.Rule)
}

// shellGlyph is Shells: an egg broken open, two halves apart.
func shellGlyph(c *draw.Canvas, cx, cy, size float64) {
	// The bottom half, a bowl.
	c.Ellipse(cx, cy, size*0.34, size*0.4, cy, draw.Muted)
	// The top half, lifted and tipped to one side: a cap.
	top := cy - size*0.18
	c.Ellipse(cx+size*0.06, top, size*0.3, size*0.32, 0, draw.Muted)
	c.Rect(cx-size*0.4, top, size*0.8, size*0.4, draw.Plane) // cut the cap's lower half off
	// The jagged break along the bowl's rim.
	for i := 0; i < 4; i++ {
		x := cx - size*0.3 + float64(i)*size*0.16
		c.Rect(x, cy-1.5, size*0.08, 1.5, draw.Muted)
	}
}

// Crumbs splits a path for the header, naming the person's home "Home".
func Crumbs(path, home string) []string {
	if home != "" && (path == home || strings.HasPrefix(path, home+"/")) {
		rest := strings.TrimPrefix(strings.TrimPrefix(path, home), "/")
		out := []string{"Home"}
		if rest != "" {
			out = append(out, strings.Split(rest, "/")...)
		}
		return out
	}
	if path == "/" {
		return []string{"Root"}
	}
	return append([]string{"Root"}, strings.Split(strings.TrimPrefix(path, "/"), "/")...)
}

// CrumbPath is the path of crumb i of a path (Home's crumb is home).
func CrumbPath(path, home string, i int) string {
	cr := Crumbs(path, home)
	if i >= len(cr)-1 {
		return path
	}
	var base string
	var parts []string
	if cr[0] == "Home" && home != "" && (path == home || strings.HasPrefix(path, home+"/")) {
		base, parts = home, cr[1:i+1]
	} else {
		base, parts = "/", cr[1:i+1]
	}
	if len(parts) == 0 {
		return base
	}
	return strings.TrimSuffix(base, "/") + "/" + strings.Join(parts, "/")
}
