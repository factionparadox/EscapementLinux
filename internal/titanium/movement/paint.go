package movement

import (
	"encoding/binary"
	"image"
	"image/color"
	"image/draw"
	"math"

	"golang.org/x/image/vector"

	tdraw "github.com/factionparadox/EscapementLinux/internal/titanium/draw"
)

// Painter draws onto an image: movement units in, pixels out. A unit
// point u lands on the image at u×K − Off; line widths and type sizes are
// given in points (the screen's design pixels) and drawn at Scale pixels
// each, as everything else in Titanium is.
type Painter struct {
	Dst   *image.RGBA
	K     float64 // pixels per movement unit
	Off   Pt      // the pixel position of the movement's origin, negated
	Scale float64 // pixels per point
	Clip  image.Rectangle
	Fonts *tdraw.Fonts

	// rec, when set, collects what would be filled instead of filling it:
	// a part's shapes, worked out once and replayed (see Scene).
	rec *[]item

	// only, when set, limits filling to its marked tiles (a frame's dirty
	// patches): each shape is rasterised once, however many tiles it
	// crosses, and blended only where the picture is being redrawn.
	only *tiles

	r    vector.Rasterizer
	mask image.Alpha // the coverage of the shape being filled, reused
}

// tiles is a grid of squares over part of an image, some marked.
type tiles struct {
	b      image.Rectangle // what the grid covers
	size   int             // a square's side, in pixels
	cols   int
	marked []bool
}

// extent is the box round the marked tiles that meet r, cut to r: all of
// r a shape needs rasterising in.
func (t *tiles) extent(r image.Rectangle) image.Rectangle {
	var e image.Rectangle
	t.spans(r, func(run image.Rectangle) { e = e.Union(run) })
	return e
}

// spans calls f with each row of marked tiles that meets r, cut to r.
func (t *tiles) spans(r image.Rectangle, f func(image.Rectangle)) {
	r = r.Intersect(t.b)
	if r.Empty() {
		return
	}
	tx0, tx1 := (r.Min.X-t.b.Min.X)/t.size, (r.Max.X-1-t.b.Min.X)/t.size
	for ty := (r.Min.Y - t.b.Min.Y) / t.size; ty <= (r.Max.Y-1-t.b.Min.Y)/t.size; ty++ {
		for tx := tx0; tx <= tx1; {
			if !t.marked[ty*t.cols+tx] {
				tx++
				continue
			}
			start := tx
			for tx <= tx1 && t.marked[ty*t.cols+tx] {
				tx++
			}
			run := image.Rect(t.b.Min.X+start*t.size, t.b.Min.Y+ty*t.size,
				t.b.Min.X+tx*t.size, t.b.Min.Y+(ty+1)*t.size)
			if run = run.Intersect(r); !run.Empty() {
				f(run)
			}
		}
	}
}

// item is one recorded fill: a shape in pixels, what fills it, and the
// box it covers.
type item struct {
	shape Shape
	src   image.Image
	sp    image.Point
	b     image.Rectangle
}

// play fills recorded items that touch the clip, cut to it.
func (p *Painter) play(items []item) {
	for _, it := range items {
		if it.b.Overlaps(p.Clip) {
			p.fillPx(it.shape, it.src, it.sp)
		}
	}
}

// px maps a movement point to a pixel position.
func (p *Painter) px(u Pt) Pt { return Pt{u.X*p.K - p.Off.X, u.Y*p.K - p.Off.Y} }

// pts maps a run of movement points to pixels.
func (p *Painter) pts(us []Pt) []Pt {
	out := make([]Pt, len(us))
	for i, u := range us {
		out[i] = p.px(u)
	}
	return out
}

// shapePx maps a shape to pixels.
func (p *Painter) shapePx(s Shape) Shape {
	out := make(Shape, len(s))
	for i, poly := range s {
		out[i] = Poly(p.pts(poly))
	}
	return out
}

// bounds is the pixel box a pixel shape covers, cut to the clip.
func (p *Painter) bounds(s Shape) image.Rectangle {
	x0, y0, x1, y1 := math.Inf(1), math.Inf(1), math.Inf(-1), math.Inf(-1)
	for _, poly := range s {
		for _, q := range poly {
			x0, y0 = math.Min(x0, q.X), math.Min(y0, q.Y)
			x1, y1 = math.Max(x1, q.X), math.Max(y1, q.Y)
		}
	}
	if x0 > x1 {
		return image.Rectangle{}
	}
	r := image.Rect(int(math.Floor(x0)), int(math.Floor(y0)), int(math.Ceil(x1))+1, int(math.Ceil(y1))+1)
	return r.Intersect(p.Clip).Intersect(p.Dst.Bounds())
}

// fillPx fills a shape already in pixels with src. The rasteriser is only
// ever as big as the shape (cut to the clip): its cost is the area it
// covers, so small parts stay cheap however big the screen.
func (p *Painter) fillPx(s Shape, src image.Image, sp image.Point) {
	if p.rec != nil {
		clip := p.Clip
		p.Clip = p.Dst.Bounds()
		b := p.bounds(s)
		p.Clip = clip
		if !b.Empty() {
			*p.rec = append(*p.rec, item{s, src, sp, b})
		}
		return
	}
	b := p.bounds(s)
	if p.only != nil {
		b = p.only.extent(b) // a big wheel crossing a few dirty tiles
	}
	if b.Empty() {
		return
	}
	w, h := b.Dx(), b.Dy()
	p.r.Reset(w, h)
	ox, oy := float64(b.Min.X), float64(b.Min.Y)
	for _, poly := range s {
		if len(poly) < 3 {
			continue
		}
		p.r.MoveTo(float32(poly[0].X-ox), float32(poly[0].Y-oy))
		for _, q := range poly[1:] {
			p.r.LineTo(float32(q.X-ox), float32(q.Y-oy))
		}
		p.r.ClosePath()
	}
	// The coverage goes into an alpha mask first (the rasteriser's fastest
	// path), and the colour is blended through it in a plain loop that
	// skips every pixel the shape doesn't touch: most of a thin line's or a
	// ring's box.
	if cap(p.mask.Pix) < w*h {
		p.mask.Pix = make([]uint8, w*h)
	}
	p.mask.Pix = p.mask.Pix[:w*h]
	clear(p.mask.Pix)
	p.mask.Stride, p.mask.Rect = w, image.Rect(0, 0, w, h)
	p.r.Draw(&p.mask, p.mask.Rect, image.Opaque, image.Point{})
	var uc color.RGBA
	if u, ok := src.(*image.Uniform); ok {
		uc = color.RGBAModel.Convert(u.C).(color.RGBA)
	}
	blend := func(r image.Rectangle) {
		switch src := src.(type) {
		case *image.Uniform:
			blendUniform(p.Dst, r, &p.mask, b.Min, uc)
		case *image.RGBA:
			blendFrom(p.Dst, r, &p.mask, b.Min, src, sp.Add(r.Min.Sub(b.Min)))
		}
	}
	if p.only != nil {
		p.only.spans(b, blend)
	} else {
		blend(b)
	}
}

// blendUniform lays a colour (premultiplied) over dst in r through mask.
// Where the mask is full and the colour opaque (the inside of every
// fill), it's a plain store; elsewhere a blend.
func blendUniform(dst *image.RGBA, r image.Rectangle, mask *image.Alpha, mo image.Point, c color.RGBA) {
	sr, sg, sb, sa := uint32(c.R), uint32(c.G), uint32(c.B), uint32(c.A)
	packed := sr | sg<<8 | sb<<16 | sa<<24
	opaque := sa == 255
	n := r.Dx()
	for y := 0; y < r.Dy(); y++ {
		mrow := mask.Pix[(r.Min.Y+y-mo.Y)*mask.Stride+r.Min.X-mo.X:][:n]
		d := dst.Pix[dst.PixOffset(r.Min.X, r.Min.Y+y):][:n*4]
		for x, m := range mrow {
			if m == 0 {
				continue
			}
			i := x * 4
			if m == 255 && opaque {
				binary.LittleEndian.PutUint32(d[i:i+4], packed)
				continue
			}
			mm := uint32(m)
			k := 255 - div255(sa*mm) // what shows through
			d[i+0] = uint8(div255(sr*mm + uint32(d[i+0])*k))
			d[i+1] = uint8(div255(sg*mm + uint32(d[i+1])*k))
			d[i+2] = uint8(div255(sb*mm + uint32(d[i+2])*k))
			d[i+3] = uint8(div255(sa*mm + uint32(d[i+3])*k))
		}
	}
}

// div255 is v/255, rounded, for v up to 255×255×2: the blends' divide,
// without a divide.
func div255(v uint32) uint32 { return (v + 128 + (v+128)>>8) >> 8 }

// blendFrom lays src (at sp) over dst in r through mask.
func blendFrom(dst *image.RGBA, r image.Rectangle, mask *image.Alpha, mo image.Point, src *image.RGBA, sp image.Point) {
	for y := 0; y < r.Dy(); y++ {
		mrow := mask.Pix[(r.Min.Y+y-mo.Y)*mask.Stride+r.Min.X-mo.X:][:r.Dx()]
		d := dst.Pix[dst.PixOffset(r.Min.X, r.Min.Y+y):]
		s := src.Pix[src.PixOffset(sp.X, sp.Y+y):]
		for x, m := range mrow {
			if m == 0 {
				continue
			}
			mm := uint32(m)
			i := x * 4
			sa := uint32(s[i+3]) * mm / 255
			d[i+0] = uint8((uint32(s[i+0])*mm + uint32(d[i+0])*(255-sa)) / 255)
			d[i+1] = uint8((uint32(s[i+1])*mm + uint32(d[i+1])*(255-sa)) / 255)
			d[i+2] = uint8((uint32(s[i+2])*mm + uint32(d[i+2])*(255-sa)) / 255)
			d[i+3] = uint8((uint32(s[i+3])*mm + uint32(d[i+3])*(255-sa)) / 255)
		}
	}
}

// Fill fills a shape (in movement units) with a colour.
func (p *Painter) Fill(s Shape, c color.Color) {
	p.fillPx(p.shapePx(s), image.NewUniform(c), image.Point{})
}

// FillFrom fills a shape with what's in another image at the same pixels:
// how the plate gets its graining and a bridge its stripes, each drawn on
// a sheet of its own and cut to the part's outline.
func (p *Painter) FillFrom(s Shape, src *image.RGBA) {
	ps := p.shapePx(s)
	b := p.bounds(ps)
	p.fillPx(ps, src, b.Min)
}

// Line draws a line (in movement units) w points wide; dashes, in points,
// alternate on and off, and none draws it whole.
func (p *Painter) Line(us []Pt, w float64, c color.Color, closed bool, dashes ...float64) {
	pts := p.pts(us)
	wpx := w * p.Scale
	if len(dashes) == 0 {
		p.strokePx(pts, wpx, closed, image.NewUniform(c))
		return
	}
	pat := make([]float64, len(dashes))
	for i, d := range dashes {
		pat[i] = d * p.Scale
	}
	src := image.NewUniform(c)
	for _, piece := range dash(pts, pat, closed) {
		p.strokePx(piece, wpx, false, src)
	}
}

// strokePx strokes a line already in pixels. The rasteriser's cost is the
// box a shape covers, so a long thin line (a circle's outline, say) is
// filled in short runs, each with a small box, rather than as one shape
// whose box is mostly empty.
func (p *Painter) strokePx(pts []Pt, wpx float64, closed bool, src image.Image) {
	if len(pts) < 2 {
		return
	}
	const most = 40.0 // a run's box, at most, in pixels each way
	n := len(pts)
	if closed {
		pts = append(append([]Pt{}, pts...), pts[0])
		n++
	}
	start := 0
	x0, y0, x1, y1 := pts[0].X, pts[0].Y, pts[0].X, pts[0].Y
	for i := 1; i < n; i++ {
		q := pts[i]
		nx0, ny0, nx1, ny1 := math.Min(x0, q.X), math.Min(y0, q.Y), math.Max(x1, q.X), math.Max(y1, q.Y)
		if (nx1-nx0 > most || ny1-ny0 > most) && i-start > 1 {
			p.fillPx(stroke(pts[start:i], wpx, false), src, image.Point{})
			start = i - 1
			nx0, ny0, nx1, ny1 = math.Min(pts[start].X, q.X), math.Min(pts[start].Y, q.Y), math.Max(pts[start].X, q.X), math.Max(pts[start].Y, q.Y)
		}
		x0, y0, x1, y1 = nx0, ny0, nx1, ny1
	}
	p.fillPx(stroke(pts[start:n], wpx, false), src, image.Point{})
}

// Circle draws a circle's outline.
func (p *Painter) Circle(c Pt, r, w float64, col color.Color, dashes ...float64) {
	p.Line(circle(c, r, segs(r*p.K)), w, col, true, dashes...)
}

// Disc fills a circle.
func (p *Painter) Disc(c Pt, r float64, col color.Color) {
	p.Fill(Shape{circle(c, r, segs(r*p.K)).solid()}, col)
}

// Text writes text at a movement point, size in points; anchor is
// -1 (start there), 0 (centred) or 1 (end there). Letters can be spaced
// out, as engraving is.
func (p *Painter) Text(at Pt, s string, size float64, col color.Color, anchor int) {
	if p.Fonts == nil {
		return
	}
	c := tdraw.Wrap(p.Dst, p.Scale, p.Fonts)
	q := p.px(at)
	x, y := q.X/p.Scale, q.Y/p.Scale
	switch anchor {
	case 0:
		x -= c.Measure(s, false, size) / 2
	case 1:
		x -= c.Measure(s, false, size)
	}
	c.Text(x, y, s, false, size, col)
}

// near reports whether a circle (in units) can touch the clip at all, so
// whole parts off screen are skipped before any work.
func (p *Painter) near(c Pt, r float64) bool {
	q := p.px(c)
	rp := r * p.K
	b := image.Rect(int(q.X-rp)-2, int(q.Y-rp)-2, int(q.X+rp)+3, int(q.Y+rp)+3)
	return b.Overlaps(p.Clip)
}

// fillRect fills pixels directly: the sheet behind everything.
func fillRect(dst *image.RGBA, r image.Rectangle, c color.Color) {
	draw.Draw(dst, r, image.NewUniform(c), image.Point{}, draw.Src)
}
