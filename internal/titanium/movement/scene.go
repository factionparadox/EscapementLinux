package movement

import (
	"image"
	"image/draw"
	"math"

	tdraw "github.com/factionparadox/EscapementLinux/internal/titanium/draw"
)

// Scene is the movement as one screen shows it. The still layers (all
// but the moving parts) are drawn once for a view, by Build; each Frame
// then redraws only the patches where a moving part has moved, from kept
// copies of what lies beneath and above the moving parts there. So a
// frame costs the moving parts' area, not the screen's, and a frame where
// nothing has moved costs nothing.
type Scene struct {
	Look  Look
	Fonts *tdraw.Fonts
	Scale float64 // pixels per point
	K     float64 // pixels per movement unit
	Off   Pt      // the view: see Painter

	Img   *image.RGBA     // the screen's background as it stands
	box   image.Rectangle // where moving parts can be, on this screen
	below *image.RGBA     // the still layers under the moving parts, over box
	above *image.RGBA     // those over them (transparent elsewhere), over box
	// The tiles of above that hold anything (see solidTiles).
	aboveTiles []image.Rectangle
	// The tiles above wholly covers (bridges, cocks): nothing moving can
	// be seen in them, so no frame draws them. By index, as in Frame.
	opaque []bool
	some   []bool // the tiles above has anything in
	last   State
	built  bool

	// What's hidden under windows (pixel rectangles, see Hide), and the
	// tiles a frame passed over because they were: they're behind, and
	// drawn as soon as they can be seen again.
	hidden []image.Rectangle
	stale  []bool

	// Each moving part's fills as last worked out, and the angle they were
	// worked out for: a part that hasn't moved is replayed, not redrawn
	// from its geometry.
	cache [parts]struct {
		angle float64
		items []item
		ok    bool
	}
}

// items is a part's fills at its angle in st, worked out once.
func (s *Scene) items(st State, part int) []item {
	c := &s.cache[part]
	a := partAngle(st, part)
	if c.ok && c.angle == a {
		return c.items
	}
	var rec []item
	p := s.painter(s.Img, s.Img.Bounds())
	p.rec = &rec
	drawPart(p, s.Look, st, part)
	c.angle, c.items, c.ok = a, rec, true
	return rec
}

// NewScene is a scene w×h pixels. The plate's radius is the screen's
// height in points (so it reaches past every edge at home, and the plane
// travels across it), and the movement's centre sits a little below the
// middle of the screen at home.
func NewScene(w, h int, scale float64, look Look, fonts *tdraw.Fonts) *Scene {
	k := float64(h) / 1000
	return &Scene{
		Look: look, Fonts: fonts, Scale: scale, K: k,
		Img: image.NewRGBA(image.Rect(0, 0, w, h)),
	}
}

// SetView places the movement for a view of the plane: x and y are the
// plane's coordinates (in points) of the screen's top-left corner. The
// movement moves at a third of the plane's speed, so it reads as lying
// deeper than the windows. It reports whether the view changed, when the
// scene needs building again.
func (s *Scene) SetView(x, y int) bool {
	// At the plane's first cell, the screen's centre falls between the
	// centre wheel and the balance, so the balance beats in plain sight
	// on the screen Titanium starts on.
	b := s.Img.Bounds()
	focus := Pt{230, 430}.mul(s.K)
	cx, cy := float64(b.Dx())/2-focus.X, float64(b.Dy())/2-focus.Y
	off := Pt{float64(x)*s.Scale/3 - cx, float64(y)*s.Scale/3 - cy}
	if off == s.Off && s.built {
		return false
	}
	s.Off, s.built = off, false
	return true
}

func (s *Scene) painter(dst *image.RGBA, clip image.Rectangle) *Painter {
	return &Painter{Dst: dst, K: s.K, Off: s.Off, Scale: s.Scale, Clip: clip, Fonts: s.Fonts}
}

// boxOf is the pixel box a moving part's circle covers on screen.
func (s *Scene) boxOf(c Circ) image.Rectangle {
	p := s.painter(s.Img, s.Img.Bounds())
	q, r := p.px(c.C), c.R*s.K
	return image.Rect(int(q.X-r)-2, int(q.Y-r)-2, int(q.X+r)+3, int(q.Y+r)+3).Intersect(s.Img.Bounds())
}

// Build draws the whole background for the view, with the moving parts as
// they stand in st, and keeps the still layers round the moving parts for
// the frames to come. It's the costly part, done when the view changes:
// it can run off the main loop, on a scene of its own.
func (s *Scene) Build(st State) {
	s.stale = nil // everything is drawn
	full := s.Img.Bounds()
	s.box = image.Rectangle{}
	for _, c := range Moving {
		s.box = s.box.Union(s.boxOf(c))
	}
	for i := range s.cache {
		s.cache[i].ok = false // the view moved: every part's pixels with it
	}
	Below(s.painter(s.Img, full), s.Look)
	s.below = nil
	s.above = nil
	if !s.box.Empty() {
		s.below = image.NewRGBA(s.box)
		draw.Draw(s.below, s.box, s.Img, s.box.Min, draw.Src)
		p := s.painter(s.Img, s.box)
		for part := 0; part < parts; part++ {
			p.play(s.items(st, part))
		}
	}
	above := image.NewRGBA(full)
	Above(s.painter(above, full), s.Look)
	draw.Draw(s.Img, full, above, image.Point{}, draw.Over)
	s.aboveTiles = nil
	if !s.box.Empty() {
		s.above = image.NewRGBA(s.box)
		draw.Draw(s.above, s.box, above, s.box.Min, draw.Src)
		s.aboveTiles, s.some, s.opaque = solidTiles(s.above)
	}
	s.last, s.built = st, true
}

// tile is the size of the squares the above layer is laid back in.
const tile = 32

// solidTiles lists the tiles of an image that hold anything: laying the
// above layer back over a patch need only touch those, and most of it is
// empty (the gaps between bridges, the plate round the balance).
// It also says, tile by tile in rows from the top left, which have
// anything in them and which are wholly opaque.
func solidTiles(img *image.RGBA) (out []image.Rectangle, some, opaque []bool) {
	b := img.Bounds()
	for y := b.Min.Y; y < b.Max.Y; y += tile {
		for x := b.Min.X; x < b.Max.X; x += tile {
			r := image.Rect(x, y, x+tile, y+tile).Intersect(b)
			any, all := false, true
			for py := r.Min.Y; py < r.Max.Y; py++ {
				row := img.Pix[img.PixOffset(r.Min.X, py) : img.PixOffset(r.Max.X-1, py)+4]
				for i := 3; i < len(row); i += 4 {
					if row[i] != 0 {
						any = true
					}
					if row[i] != 255 {
						all = false
					}
				}
			}
			if any {
				out = append(out, r)
			}
			some, opaque = append(some, any), append(opaque, all)
		}
	}
	return out, some, opaque
}

// Visible is where moving parts can be on screen: nothing to animate
// where it's empty or covered.
func (s *Scene) Visible() image.Rectangle { return s.box }

// Hide says what's covered (by windows, the bar): rectangles of pixels
// nothing of the background shows through. A frame doesn't draw a tile
// wholly under one, so with windows open a frame costs only the slivers
// of movement between them.
func (s *Scene) Hide(rs []image.Rectangle) { s.hidden = rs }

// covered says whether a tile is wholly under one hidden rectangle.
func (s *Scene) covered(t image.Rectangle) bool {
	for _, h := range s.hidden {
		if t.In(h) {
			return true
		}
	}
	return false
}

// Frame redraws the moving parts that have moved since the last frame,
// and says which pixels changed. What each part swept is marked on a grid
// of tiles, and each row of marked tiles redrawn as runs: no pixel twice,
// and no more than the parts swept.
func (s *Scene) Frame(st State) []image.Rectangle {
	if !s.built || s.box.Empty() {
		return nil
	}
	p := s.painter(s.Img, s.Img.Bounds())
	b := s.box
	cols, rows := (b.Dx()+tile-1)/tile, (b.Dy()+tile-1)/tile
	marked := make([]bool, cols*rows)
	if len(s.stale) != cols*rows {
		s.stale = make([]bool, cols*rows)
	}
	any := false
	for _, sw := range Swept(s.last, st) {
		q0, q1 := p.px(sw.Min), p.px(sw.Max)
		r := image.Rect(int(q0.X)-2, int(q0.Y)-2, int(q1.X)+3, int(q1.Y)+3).Intersect(b)
		if r.Empty() {
			continue
		}
		// A round box (a wheel, the hairspring) marks only the tiles
		// that reach into its circle, not its square's corners.
		c := Pt{(q0.X + q1.X) / 2, (q0.Y + q1.Y) / 2}
		rad := (q1.X-q0.X)/2 + 2
		for ty := (r.Min.Y - b.Min.Y) / tile; ty <= (r.Max.Y-1-b.Min.Y)/tile; ty++ {
			for tx := (r.Min.X - b.Min.X) / tile; tx <= (r.Max.X-1-b.Min.X)/tile; tx++ {
				if sw.Round {
					x0, y0 := float64(b.Min.X+tx*tile), float64(b.Min.Y+ty*tile)
					nx := math.Max(x0, math.Min(c.X, x0+tile)) // the tile's nearest
					ny := math.Max(y0, math.Min(c.Y, y0+tile)) // point to the centre
					if (nx-c.X)*(nx-c.X)+(ny-c.Y)*(ny-c.Y) > rad*rad {
						continue
					}
				}
				marked[ty*cols+tx] = true
			}
		}
	}
	// Tiles left behind under windows that can be seen now are drawn too;
	// tiles under windows are left, and remembered.
	for i := range marked {
		if !marked[i] && !s.stale[i] {
			continue
		}
		if i < len(s.opaque) && s.opaque[i] {
			marked[i], s.stale[i] = false, false // under a bridge
			continue
		}
		t := image.Rect(b.Min.X+i%cols*tile, b.Min.Y+i/cols*tile, b.Min.X+(i%cols+1)*tile, b.Min.Y+(i/cols+1)*tile).Intersect(b)
		if s.covered(t) {
			marked[i], s.stale[i] = false, true
		} else {
			marked[i], s.stale[i] = true, false
			any = true
		}
	}
	var dirty []image.Rectangle
	if any {
		for ty := 0; ty < rows; ty++ {
			for tx := 0; tx < cols; {
				if !marked[ty*cols+tx] {
					tx++
					continue
				}
				start := tx
				for tx < cols && marked[ty*cols+tx] {
					tx++
				}
				r := image.Rect(b.Min.X+start*tile, b.Min.Y+ty*tile, b.Min.X+tx*tile, b.Min.Y+(ty+1)*tile).Intersect(b)
				// A run directly under one of the same width joins it.
				if n := len(dirty); n > 0 && dirty[n-1].Min.X == r.Min.X && dirty[n-1].Max.X == r.Max.X && dirty[n-1].Max.Y == r.Min.Y {
					dirty[n-1].Max.Y = r.Max.Y
				} else {
					dirty = append(dirty, r)
				}
			}
		}
	}
	if len(dirty) == 0 {
		s.last = st
		return nil
	}
	// What's beneath, everywhere being redrawn; then each moving part's
	// fills, each rasterised once and laid only on the marked tiles; then
	// what lies over them.
	all := dirty[0]
	for _, r := range dirty {
		draw.Draw(s.Img, r, s.below, r.Min, draw.Src)
		all = all.Union(r)
	}
	p = s.painter(s.Img, all)
	p.only = &tiles{b: b, size: tile, cols: cols, marked: marked}
	for part := 0; part < parts; part++ {
		p.play(s.items(st, part))
	}
	for i, m := range marked {
		if m && s.some[i] {
			over(s.Img, image.Rect(b.Min.X+i%cols*tile, b.Min.Y+i/cols*tile, b.Min.X+(i%cols+1)*tile, b.Min.Y+(i/cols+1)*tile).Intersect(b), s.above)
		}
	}
	s.last = st
	return dirty
}

// over lays src over dst in r (both premultiplied, src in the same
// coordinates). It's image/draw's Over, but it skips the clear pixels and
// copies the opaque ones, which are nearly all of what lies over the
// moving parts.
func over(dst *image.RGBA, r image.Rectangle, src *image.RGBA) {
	n := r.Dx() * 4
	for y := r.Min.Y; y < r.Max.Y; y++ {
		d := dst.Pix[dst.PixOffset(r.Min.X, y):][:n]
		sp := src.Pix[src.PixOffset(r.Min.X, y):][:n]
		for i := 0; i < n; i += 4 {
			switch a := uint32(sp[i+3]); a {
			case 0:
			case 255:
				copy(d[i:i+4], sp[i:i+4])
			default:
				k := 255 - a
				d[i+0] = uint8(uint32(sp[i+0]) + uint32(d[i+0])*k/255)
				d[i+1] = uint8(uint32(sp[i+1]) + uint32(d[i+1])*k/255)
				d[i+2] = uint8(uint32(sp[i+2]) + uint32(d[i+2])*k/255)
				d[i+3] = uint8(a + uint32(d[i+3])*k/255)
			}
		}
	}
}
