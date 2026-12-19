package movement

import (
	"image"
	"image/color"
	"math"
	"strings"
)

// The movement's layout, in units, the mainplate of radius 1000 centred on
// the origin and the stem at twelve. The going train runs from the barrel
// through the centre, third and fourth wheels to the escape wheel; the
// pallet fork sits between it and the balance.
var (
	barrel  = Pt{-380, -280}
	centre  = Pt{0, 0}
	third   = Pt{292, 132}
	fourth  = Pt{472, 312}
	escape  = Pt{520, 538}
	pallet  = Pt{318, 585}
	balance = Pt{58, 642}
	crown   = Pt{-110, -600}
)

// Moving lists the circles the moving parts stay inside, so a scene knows
// which pixels a frame can change.
var Moving = []Circ{
	{third, 240}, {fourth, 218}, {escape, 186}, {pallet, 230}, {balance, 336},
}

// draw is one layer's drawing at one painter, with its scratch sheets.
type drawing struct {
	*Painter
	l       Look
	stripes *image.RGBA // a bridge's Côtes de Genève, drawn once per layer
}

func (d *drawing) ink(a float64) color.RGBA       { return alpha(d.l.Ink, a) }
func (d *drawing) construct(a float64) color.RGBA { return alpha(d.l.Construct, a) }

// ── parts ──────────────────────────────────────────────────────────────

// wheel draws a wheel: its teeth, the windows between its arms (showing
// the plate beneath), its hub, and its pitch circle as a drawing shows it.
func (d *drawing) wheel(c Pt, r float64, n, arms int, rot float64, club bool, hub float64) {
	if !d.near(c, r*1.25) {
		return
	}
	h := 2 * math.Pi * r / float64(n) * 0.55
	rin := r - h - r*0.09
	if club {
		rin = r * 0.7
	}
	if hub == 0 {
		hub = r * 0.2
	}
	arm := math.Max(r*0.07, 9)
	// The wheel is one shape: its toothed rim, with the windows between
	// its arms cut out, so the plate shows through them (as in a real
	// movement) and the wheel is filled once.
	g := gear(c, r, n, rot, club)
	shape := Shape{g.solid()}
	var windows [][]Pt
	for k := 0; k < arms; k++ {
		a0 := rot + 0.3 + float64(k)*2*math.Pi/float64(arms)
		a1 := a0 + 2*math.Pi/float64(arms)
		do, di := (arm/2)/rin, (arm/2)/(hub*1.25)
		w := append(arc(c, rin, a0+do, a1-do, 24), arc(c, hub*1.25, a1-di, a0+di, 8)...)
		shape = append(shape, Poly(w).hole())
		windows = append(windows, w)
	}
	d.Fill(shape, d.l.Wheel)
	d.Line(g, 1, d.ink(0.8), true)
	for _, w := range windows {
		d.Line(w, 0.8, d.ink(0.7), true)
	}
	d.Circle(c, hub*0.55, 0.8, d.ink(0.7))
	d.Circle(c, r, 0.7, d.construct(0.55), 14, 6, 3, 6)
}

// ruby draws a jewel: its setting, the stone with a shaded side and a lit
// facet, and the hole the pivot runs in.
func (d *drawing) ruby(c Pt, r float64) {
	if !d.near(c, r*2) {
		return
	}
	d.Circle(c, r*1.7, 0.9, d.ink(0.8))
	d.Disc(c, r, d.l.RubyDeep)
	d.Disc(c.add(Pt{-r * 0.12, -r * 0.12}), r*0.82, d.l.Ruby)
	d.Disc(c.add(Pt{-r * 0.36, -r * 0.36}), r*0.3, d.l.RubyLight)
	d.Disc(c, r*0.26, d.l.Window)
}

// stone draws a pallet stone or the impulse jewel: a ruby rectangle, set
// at a turn.
func (d *drawing) stone(c Pt, w, h, a float64) {
	body := Poly(rotated([]Pt{{c.X - w/2, c.Y - h/2}, {c.X + w/2, c.Y - h/2}, {c.X + w/2, c.Y + h/2}, {c.X - w/2, c.Y + h/2}}, c, a))
	d.Fill(Shape{body.solid()}, d.l.RubyDeep)
	in := Poly(rotated([]Pt{{c.X - w/2, c.Y - h/2}, {c.X + w/2 - w*0.18, c.Y - h/2}, {c.X + w/2 - w*0.18, c.Y + h/2 - h*0.22}, {c.X - w/2, c.Y + h/2 - h*0.22}}, c, a))
	d.Fill(Shape{in.solid()}, d.l.Ruby)
	lit := Poly(rotated([]Pt{{c.X - w/2, c.Y - h/2}, {c.X + w/2 - w*0.18, c.Y - h/2}, {c.X + w/2 - w*0.18, c.Y - h/2 + h*0.22}, {c.X - w/2, c.Y - h/2 + h*0.22}}, c, a))
	d.Fill(Shape{lit.solid()}, d.l.RubyLight)
}

// screw draws a screw head with its slot.
func (d *drawing) screw(c Pt, r, rot float64) {
	if !d.near(c, r) {
		return
	}
	d.Disc(c, r, d.l.Bridge)
	d.Circle(c, r, 1, d.ink(0.85))
	d.Circle(c, r*0.72, 0.6, d.ink(0.5))
	slot := Poly(rotated([]Pt{{c.X - r*0.8, c.Y - r*0.12}, {c.X + r*0.8, c.Y - r*0.12}, {c.X + r*0.8, c.Y + r*0.12}, {c.X - r*0.8, c.Y + r*0.12}}, c, rot))
	d.Fill(Shape{slot.solid()}, d.ink(0.75))
}

// bridge draws a bridge cut round circles: striped, bevelled at its edge,
// outlined, and engraved if it has words.
func (d *drawing) bridge(cs []Circ, engrave ...string) {
	reach := 0.0
	for _, c := range cs {
		reach = math.Max(reach, c.R)
	}
	if !d.near(cs[0].C, reach+cs[0].C.sub(cs[len(cs)-1].C).len()) {
		return
	}
	h := hull(cs, 64)
	d.FillFrom(Shape{h.solid()}, d.stripeSheet())
	// The bevel: a soft dark band just inside the edge, as a polished
	// chamfer reads in a drawing.
	in := make([]Circ, len(cs))
	bevel := 5 * d.Scale / d.K
	for i, c := range cs {
		in[i] = Circ{c.C, c.R - bevel/2}
	}
	d.Line(hull(in, 64), 5, d.ink(0.14), true)
	d.Line(h, 1.3, d.ink(0.9), true)
	// Engraving: spaced capitals, centred under the first circle's middle.
	for i, line := range engrave {
		size := 14.0
		if i > 0 {
			size = 8
		}
		at := cs[0].C.add(Pt{0, cs[0].R*0.78 + float64(i)*34})
		d.Text(at, strings.Join(strings.Split(line, ""), " "), size, d.ink(0.55), 0)
	}
}

// stripeSheet is the bridges' Côtes de Genève: broad diagonal bands of a
// lighter metal, drawn once over the layer and cut to each bridge. The
// bands are fixed to the movement (where x − y, in units, falls in every
// other 55), so they travel with it rather than crawling as the view
// moves.
func (d *drawing) stripeSheet() *image.RGBA {
	if d.stripes != nil {
		return d.stripes
	}
	b := d.Clip
	d.stripes = image.NewRGBA(b)
	fillRect(d.stripes, b, d.l.Bridge)
	sp := &Painter{Dst: d.stripes, K: d.K, Off: d.Off, Scale: d.Scale, Clip: b}
	// diag is x − y in units at a pixel; xAt is the pixel x on row y
	// where x − y is c.
	diag := func(x, y float64) float64 { return ((x + d.Off.X) - (y + d.Off.Y)) / d.K }
	xAt := func(c, y float64) float64 { return c*d.K + (y + d.Off.Y) - d.Off.X }
	y0, y1 := float64(b.Min.Y), float64(b.Max.Y)
	lo := math.Min(diag(float64(b.Min.X), y1), diag(float64(b.Min.X), y0))
	hi := math.Max(diag(float64(b.Max.X), y0), diag(float64(b.Max.X), y1))
	var bands Shape
	for c := math.Floor(lo/110) * 110; c <= hi; c += 110 {
		bands = append(bands, Poly{{xAt(c, y0), y0}, {xAt(c+55, y0), y0}, {xAt(c+55, y1), y1}, {xAt(c, y1), y1}}.solid())
	}
	sp.fillPx(bands, image.NewUniform(d.l.Stripe), image.Point{})
	return d.stripes
}

// leader draws a part's name with a line to it.
func (d *drawing) leader(from, to Pt, text string, anchor int) {
	d.Line([]Pt{from, to}, 0.7, d.construct(0.75), false)
	d.Disc(from, 3.5*d.Scale/d.K, d.construct(0.9))
	gap := 8 * d.Scale / d.K
	if anchor == 1 {
		gap = -gap
	}
	d.Text(to.add(Pt{gap, 5 * d.Scale / d.K}), text, 11, alpha(d.l.Muted, 0.9), anchor)
}

// centreMark is a dash-dot cross through an arbor.
func (d *drawing) centreMark(c Pt, r float64) {
	d.Line([]Pt{{c.X - r, c.Y}, {c.X + r, c.Y}}, 0.7, d.construct(0.6), false, 24, 6, 4, 6)
	d.Line([]Pt{{c.X, c.Y - r}, {c.X, c.Y + r}}, 0.7, d.construct(0.6), false, 24, 6, 4, 6)
}

// ── the layers ─────────────────────────────────────────────────────────

// Below draws everything under the moving parts: the drawing sheet, the
// mainplate and its graining, the barrel, centre wheel and keyless works,
// and the bridges over those.
func Below(p *Painter, l Look) {
	d := &drawing{Painter: p, l: l}
	fillRect(p.Dst, p.Clip, l.Sheet)

	// The sheet: faint squared paper, every 100 units, fixed to the
	// movement so it travels with it.
	b := p.Clip
	u0 := Pt{(float64(b.Min.X) + p.Off.X) / p.K, (float64(b.Min.Y) + p.Off.Y) / p.K}
	u1 := Pt{(float64(b.Max.X) + p.Off.X) / p.K, (float64(b.Max.Y) + p.Off.Y) / p.K}
	gridInk := alpha(l.Construct, 0.18)
	for x := math.Floor(u0.X/100) * 100; x <= u1.X; x += 100 {
		p.Line([]Pt{{x, u0.Y}, {x, u1.Y}}, 0.5, gridInk, false)
	}
	for y := math.Floor(u0.Y/100) * 100; y <= u1.Y; y += 100 {
		p.Line([]Pt{{u0.X, y}, {u1.X, y}}, 0.5, gridInk, false)
	}

	if !p.near(Pt{}, 1100) {
		return // the view is out on the sheet, past the movement
	}

	// The mainplate, perlaged: rings of graining on a staggered grid,
	// drawn on a sheet of their own and cut to the plate.
	grain := image.NewRGBA(b)
	fillRect(grain, b, l.Plate)
	gp := &Painter{Dst: grain, K: p.K, Off: p.Off, Scale: p.Scale, Clip: b}
	var rings Shape
	n := segs(26 * p.K)
	for gy := math.Floor(u0.Y/34)*34 - 34; gy <= u1.Y+34; gy += 34 {
		off := 0.0
		if int(math.Floor(gy/34))%2 != 0 {
			off = 17
		}
		for gx := math.Floor(u0.X/34)*34 - 34; gx <= u1.X+34; gx += 34 {
			c := Pt{gx + off, gy}
			if c.len() > 1030 {
				continue
			}
			rings = append(rings, stroke(gp.pts(circle(c, 26, n)), 1.0*p.Scale, true)...)
		}
	}
	gp.fillPx(rings, image.NewUniform(alpha(l.Perlage, 0.42)), image.Point{})
	p.FillFrom(Shape{circle(Pt{}, 1000, segs(1000*p.K)).solid()}, grain)
	p.Circle(Pt{}, 1000, 1.6, d.ink(0.9))
	p.Circle(Pt{}, 975, 0.7, d.ink(0.45))

	// The stem's slot at twelve, and the case screws' holes round the rim.
	slot := rect(-26, -1000, 52, 330)
	p.Fill(Shape{slot.solid()}, l.Window)
	p.Line(slot, 1, d.ink(0.8), true)
	for _, a := range []float64{0.2, 1.4, 2.6, 3.7, 4.9} {
		c := polar(Pt{}, 900, a)
		p.Disc(c, 18, l.Window)
		p.Circle(c, 18, 0.8, d.ink(0.7))
	}

	// Construction: the axes, and the line of the train.
	p.Line([]Pt{{-1200, 0}, {1200, 0}}, 0.7, d.construct(0.45), false, 40, 8, 6, 8)
	p.Line([]Pt{{0, -1200}, {0, 1200}}, 0.7, d.construct(0.45), false, 40, 8, 6, 8)
	p.Line([]Pt{barrel, centre, third, fourth, escape, pallet, balance}, 0.6, d.construct(0.5), false, 8, 8)

	// The barrel and the centre wheel turn too slowly to see (once in
	// eight hours, once an hour): they're drawn still.
	d.wheel(barrel, 427, 96, 5, 0.1, false, 110)
	d.wheel(centre, 282, 80, 4, 0.4, false, 0)

	// The balance's rim looks the same at every turn, so it's drawn here,
	// still; its arms, screws and hairspring move over it (MovingParts).
	if p.near(balance, 336) {
		p.Fill(ring(balance, 268, 300, segs(300*p.K)), l.Wheel)
		p.Circle(balance, 300, 1.1, d.ink(0.85))
		p.Circle(balance, 268, 1.1, d.ink(0.85))
		p.Circle(balance, 300, 0.7, d.construct(0.55), 14, 6, 3, 6)
	}

	// The barrel bridge, engraved, and the centre wheel's.
	d.bridge([]Circ{{barrel, 452}, {Pt{-150, -650}, 96}}, "ESCAPEMENT", "TITANIUM · EIGHTEEN JEWELS")
	d.bridge([]Circ{{centre, 76}, {Pt{-150, 190}, 62}})

	// The keyless works by the stem: the setting lever and the yoke, the
	// jumper spring, and the castle wheel on the stem.
	for _, pts := range [][]Pt{
		{{40, -770}, {250, -835}, {300, -790}, {290, -740}, {120, -700}},
		{{40, -650}, {250, -700}, {320, -660}, {300, -620}, {70, -600}},
	} {
		p.Fill(Shape{Poly(pts).solid()}, l.Wheel)
		p.Line(pts, 1, d.ink(0.85), true)
	}
	spring := []Pt{}
	for i := 0; i <= 24; i++ { // a curved leaf spring
		t := float64(i) / 24
		a, b, c, e := Pt{300, -760}, Pt{420, -720}, Pt{450, -600}, Pt{380, -540}
		q := a.mul((1 - t) * (1 - t) * (1 - t)).add(b.mul(3 * (1 - t) * (1 - t) * t)).add(c.mul(3 * (1 - t) * t * t)).add(e.mul(t * t * t))
		spring = append(spring, q)
	}
	p.Line(spring, 1.4, d.ink(0.8), false)
	castle := rect(-16, -760, 32, 70)
	p.Fill(Shape{castle.solid()}, l.Wheel)
	p.Line(castle, 1, d.ink(0.85), true)

	// On the barrel bridge: the ratchet wheel on the barrel arbor's
	// square, the crown wheel, and the click's little bridge.
	d.wheel(barrel, 232, 36, 0, 0.2, false, 60)
	sq := rect(barrel.X-32, barrel.Y-32, 64, 64)
	p.Fill(Shape{sq.solid()}, l.Window)
	p.Line(sq, 1, d.ink(0.8), true)
	d.wheel(crown, 108, 30, 0, 0.3, false, 30)
	d.bridge([]Circ{{Pt{-115, -430}, 26}, {Pt{-60, -385}, 18}})

	for _, s := range []struct {
		c   Pt
		r   float64
		rot float64
	}{{Pt{-700, -330}, 24, 0.3}, {Pt{-150, -650}, 24, 1.2}, {Pt{-700, -60}, 24, 2.0},
		{Pt{-150, 190}, 24, 0.9}, {Pt{-110, -260}, 24, 1.0}, {Pt{250, -800}, 18, 0.4}, {Pt{400, -545}, 16, 2.2}} {
		d.screw(s.c, s.r, s.rot)
	}
	d.ruby(centre, 13)
}

// The moving parts, in the order they're drawn (under to over).
const (
	partThird = iota
	partFourth
	partEscape
	partFork
	partBalance
	parts
)

// partAngle is the one number a part's drawing depends on.
func partAngle(st State, part int) float64 {
	return [parts]float64{st.Third, st.Fourth, st.Escape, st.Fork, st.Balance}[part]
}

// MovingParts draws the parts that move, as they stand in st.
func MovingParts(p *Painter, l Look, st State) {
	for part := 0; part < parts; part++ {
		drawPart(p, l, st, part)
	}
}

// drawPart draws one moving part.
func drawPart(p *Painter, l Look, st State, part int) {
	d := &drawing{Painter: p, l: l}
	switch part {
	case partThird:
		d.wheel(third, 218, 72, 4, 0.2+st.Third, false, 0)
		return
	case partFourth:
		d.wheel(fourth, 196, 70, 4, 0.7+st.Fourth, false, 0)
		return
	case partEscape:
		d.wheel(escape, 150, 15, 5, st.Escape, true, 34)
		return
	}

	// The pallet fork: two arms with their stones on the escape wheel, and
	// a lever with horns reaching to the balance's roller; the whole fork
	// swings about its arbor.
	if part == partFork && p.near(pallet, 260) {
		ang := math.Atan2(escape.Y-pallet.Y, escape.X-pallet.X)
		outlines := forkOutlines(st.Fork)
		fork := Shape{}
		for _, o := range outlines {
			fork = append(fork, Poly(o).solid())
		}
		p.Fill(fork, l.Bridge)
		for _, o := range outlines {
			p.Line(o, 1.2, d.ink(0.95), true)
		}
		for _, side := range []float64{-1, 1} {
			a := ang + side*0.55
			c := rotated([]Pt{polar(pallet, 182, a)}, pallet, st.Fork)[0]
			d.stone(c, 30, 22, a+st.Fork)
		}
	}

	// The balance: its rim with timing screws, three arms, the roller with
	// its impulse jewel, and the hairspring, which winds and unwinds as the
	// balance swings, its inner end turning with it, its outer end held.
	if part == partBalance && p.near(balance, 336) {
		bal := st.Balance
		// Each arm is filled as short lengths: a long diagonal band would
		// cost its whole box, mostly empty.
		for k := 0; k < 3; k++ {
			a := 0.3 + float64(k)*2*math.Pi/3 + bal
			n := Pt{-math.Sin(a) * 9, math.Cos(a) * 9}
			const pieces = 8
			for i := 0; i < pieces; i++ {
				q0 := polar(balance, 268*float64(i)/pieces, a)
				q1 := polar(balance, 268*float64(i+1)/pieces+1, a)
				p.Fill(Shape{Poly{q0.add(n), q1.add(n), q1.sub(n), q0.sub(n)}.solid()}, l.Wheel)
			}
			e := polar(balance, 268, a)
			p.Line([]Pt{balance.add(n), e.add(n)}, 0.9, d.ink(0.8), false)
			p.Line([]Pt{balance.sub(n), e.sub(n)}, 0.9, d.ink(0.8), false)
		}
		for k := 0; k < 18; k++ {
			c := polar(balance, 312, float64(k)*2*math.Pi/18+bal)
			p.Disc(c, 11, l.Bridge)
			p.Circle(c, 11, 0.8, d.ink(0.8))
		}
		p.Line(spiral(balance, 58, 205, 13, 1.2+bal, -bal*0.9, 13*60), 0.8, d.ink(0.75), false)
		p.Disc(balance, 44, l.Wheel)
		p.Circle(balance, 44, 0.9, d.ink(0.8))
		d.stone(polar(balance, 30, bal+math.Pi/2+0.4), 10, 16, bal+0.4)
	}
}

// forkOutlines is the pallet fork swung by a: its two arms (to the
// stones on the escape wheel) and its lever, with horns, to the balance's
// roller.
func forkOutlines(a float64) [][]Pt {
	ang := math.Atan2(escape.Y-pallet.Y, escape.X-pallet.X)
	la := math.Atan2(balance.Y-pallet.Y, balance.X-pallet.X)
	L := balance.sub(pallet).len() - 52
	var out [][]Pt
	for _, side := range []float64{-1, 1} {
		aa := ang + side*0.55
		tip := polar(pallet, 190, aa)
		n := Pt{-math.Sin(aa) * 13, math.Cos(aa) * 13}
		out = append(out, []Pt{pallet.add(n), tip.add(n), tip.sub(n), pallet.sub(n)})
	}
	n := Pt{-math.Sin(la), math.Cos(la)}
	f := polar(pallet, L, la)
	dir := Pt{math.Cos(la), math.Sin(la)}
	out = append(out, []Pt{
		pallet.add(n.mul(16)), f.add(n.mul(20)), f.add(n.mul(20)).add(dir.mul(28)), f.add(n.mul(6)),
		f.sub(n.mul(6)), f.sub(n.mul(20)).add(dir.mul(28)), f.sub(n.mul(20)), pallet.sub(n.mul(16)),
	})
	for i := range out {
		out[i] = rotated(out[i], pallet, a)
	}
	return out
}

// Box is a rectangle in movement units.
// Box is a rectangle of the movement. A round one stands for the circle
// that fills it: what a turning wheel sweeps.
type Box struct {
	Min, Max Pt
	Round    bool
}

func boxAround(c Pt, r float64) Box {
	return Box{Pt{c.X - r, c.Y - r}, Pt{c.X + r, c.Y + r}, true}
}

func boxOf(pts ...[]Pt) Box {
	b := Box{Min: Pt{math.Inf(1), math.Inf(1)}, Max: Pt{math.Inf(-1), math.Inf(-1)}}
	for _, ps := range pts {
		for _, q := range ps {
			b.Min.X, b.Min.Y = math.Min(b.Min.X, q.X), math.Min(b.Min.Y, q.Y)
			b.Max.X, b.Max.Y = math.Max(b.Max.X, q.X), math.Max(b.Max.Y, q.Y)
		}
	}
	return b
}

func (b Box) grow(m float64) Box {
	return Box{Min: Pt{b.Min.X - m, b.Min.Y - m}, Max: Pt{b.Max.X + m, b.Max.Y + m}}
}

// Swept lists the boxes a frame must redraw to go from a to b: for each
// part that moved, where it was and where it is, as tightly as the part
// allows. The balance is the one that moves every frame, so it's the most
// careful: its rim looks the same at every turn and is never redrawn,
// only the hairspring's disc, the timing screws where they were and are,
// and the arms' ends between the hairspring and the rim.
func Swept(a, b State) []Box {
	var out []Box
	if a.Third != b.Third {
		out = append(out, boxAround(third, 240))
	}
	if a.Fourth != b.Fourth {
		out = append(out, boxAround(fourth, 218))
	}
	if a.Escape != b.Escape {
		out = append(out, boxAround(escape, 186))
	}
	if a.Fork != b.Fork {
		out = append(out, boxOf(append(forkOutlines(a.Fork), forkOutlines(b.Fork)...)...).grow(24))
	}
	if a.Balance != b.Balance {
		out = append(out, boxAround(balance, 214))
		for _, bal := range []float64{a.Balance, b.Balance} {
			for k := 0; k < 18; k++ {
				out = append(out, boxAround(polar(balance, 312, float64(k)*2*math.Pi/18+bal), 15))
			}
			for k := 0; k < 3; k++ {
				ar := 0.3 + float64(k)*2*math.Pi/3 + bal
				out = append(out, boxOf([]Pt{polar(balance, 200, ar), polar(balance, 272, ar)}).grow(14))
			}
		}
	}
	return out
}

// Above draws what lies over the moving parts: the train bridge, the
// pallet and balance cocks with the regulator, their jewels and screws,
// and the drawing's own marks: centre lines, names, the plate's size.
func Above(p *Painter, l Look) {
	d := &drawing{Painter: p, l: l}
	if !p.near(Pt{}, 1300) {
		return
	}
	d.bridge([]Circ{{third, 70}, {fourth, 66}, {escape, 60}, {Pt{640, 380}, 58}})
	d.bridge([]Circ{{pallet, 50}, {Pt{360, 700}, 46}})
	d.bridge([]Circ{{balance, 80}, {Pt{-240, 905}, 96}})

	// The regulator on the balance cock: an index over a scale, slow to
	// fast.
	ia := -2.2
	p.Line([]Pt{balance, polar(balance, 330, ia)}, 2.2, d.ink(0.9), false)
	p.Line(arc(balance, 345, ia-0.25, ia+0.25, 24), 0.9, d.ink(0.7), false)
	for k := -5; k <= 5; k++ {
		a := ia + float64(k)*0.045
		r2 := 362.0
		if k%5 == 0 {
			r2 = 375
		}
		p.Line([]Pt{polar(balance, 345, a), polar(balance, r2, a)}, 0.8, d.ink(0.7), false)
	}
	p.Text(polar(balance, 392, ia-0.25).add(Pt{0, 6 * p.Scale / p.K}), "−", 13, l.Ink, 0)
	p.Text(polar(balance, 392, ia+0.25).add(Pt{0, 6 * p.Scale / p.K}), "+", 13, l.Ink, 0)

	for _, s := range []struct {
		c   Pt
		r   float64
		rot float64
	}{{Pt{640, 380}, 24, 2.4}, {Pt{360, 700}, 24, 1.5}, {Pt{-240, 905}, 24, 0.2}} {
		d.screw(s.c, s.r, s.rot)
	}
	for _, c := range []Pt{third, fourth, escape, pallet} {
		d.ruby(c, 13)
	}
	d.ruby(balance, 16)

	for _, m := range []struct {
		c Pt
		r float64
	}{{barrel, 480}, {centre, 330}, {third, 260}, {fourth, 240}, {escape, 190}, {pallet, 80}, {balance, 360}} {
		d.centreMark(m.c, m.r)
	}

	d.leader(Pt{-560, -540}, Pt{-900, -760}, "Barrel and mainspring", 1)
	d.leader(Pt{-150, 120}, Pt{-700, 380}, "Centre wheel · one turn an hour", 1)
	d.leader(Pt{330, -10}, Pt{760, -300}, "Third wheel", -1)
	d.leader(Pt{560, 330}, Pt{900, 230}, "Fourth wheel · seconds", -1)
	d.leader(Pt{640, 520}, Pt{960, 520}, "Escape wheel · 15 teeth", -1)
	d.leader(Pt{330, 640}, Pt{760, 880}, "Pallet fork, two jewels", -1)
	d.leader(Pt{-160, 560}, Pt{-760, 620}, "Balance and hairspring · one beat a second", 1)
	d.leader(Pt{-110, -680}, Pt{-300, -960}, "Crown wheel", 1)

	// The plate's diameter, dimensioned.
	c := d.construct(0.7)
	p.Line([]Pt{{-1000, 1060}, {1000, 1060}}, 0.7, c, false)
	p.Line([]Pt{{-1000, 1010}, {-1000, 1090}}, 0.7, c, false)
	p.Line([]Pt{{1000, 1010}, {1000, 1090}}, 0.7, c, false)
	for _, sx := range []float64{-1, 1} {
		p.Fill(Shape{Poly{{sx * 1000, 1060}, {sx*1000 - sx*30, 1051}, {sx*1000 - sx*30, 1069}}.solid()}, d.construct(0.8))
	}
	p.Text(Pt{0, 1050}, "Ø 41.00", 11, alpha(l.Muted, 0.9), 0)
}
