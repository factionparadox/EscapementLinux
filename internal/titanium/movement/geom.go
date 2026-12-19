// Package movement draws Titanium's wallpaper: the inside of a watch,
// drawn as a watchmaker's plan, lying under the plane and moving in time.
//
// The movement is drawn in its own units: the mainplate is a circle of
// radius 1000 centred on the origin. A Painter maps those units onto an
// image's pixels; a Scene (scene.go) decides which part of the movement a
// screen shows, keeps the parts that don't move, and redraws only what
// moves each frame.
//
// This file is the geometry: points, outlines, and turning lines into
// shapes. Shapes are filled by x/image/vector, which counts how many times
// an outline winds round each pixel; so a hole (the inside of a ring) is an
// outline that runs the other way, and everything that should simply add
// up (the pieces of a stroked line) is made to run the same way.
package movement

import (
	"math"
	"sort"
)

// Pt is a point, in movement units or, once mapped, in pixels.
type Pt struct{ X, Y float64 }

func (p Pt) add(q Pt) Pt          { return Pt{p.X + q.X, p.Y + q.Y} }
func (p Pt) sub(q Pt) Pt          { return Pt{p.X - q.X, p.Y - q.Y} }
func (p Pt) mul(k float64) Pt     { return Pt{p.X * k, p.Y * k} }
func (p Pt) len() float64         { return math.Hypot(p.X, p.Y) }
func polar(c Pt, r, a float64) Pt { return Pt{c.X + r*math.Cos(a), c.Y + r*math.Sin(a)} }

// Poly is a closed outline.
type Poly []Pt

// Shape is any number of outlines filled together: holes run the other
// way from the outline round them.
type Shape []Poly

// area is a polygon's signed area: positive when it runs one way round,
// negative the other.
func (p Poly) area() float64 {
	a := 0.0
	for i := range p {
		q, r := p[i], p[(i+1)%len(p)]
		a += q.X*r.Y - r.X*q.Y
	}
	return a / 2
}

// solid makes an outline run the filling way round; hole makes it run the
// other, cutting a hole in whatever it's filled with.
func (p Poly) solid() Poly {
	if p.area() < 0 {
		return p.reversed()
	}
	return p
}

func (p Poly) hole() Poly {
	if p.area() > 0 {
		return p.reversed()
	}
	return p
}

func (p Poly) reversed() Poly {
	q := make(Poly, len(p))
	for i := range p {
		q[len(p)-1-i] = p[i]
	}
	return q
}

// segs is how many straight pieces a curve of radius r (in pixels, so big
// curves stay smooth and small ones stay cheap) is drawn with.
func segs(rpx float64) int {
	n := int(math.Ceil(math.Sqrt(rpx) * 4))
	return min(max(n, 10), 360)
}

// circle is a circle as an outline.
func circle(c Pt, r float64, n int) Poly {
	p := make(Poly, n)
	for i := range p {
		p[i] = polar(c, r, float64(i)*2*math.Pi/float64(n))
	}
	return p
}

// arc is a run of points along a circle from angle a0 to a1.
func arc(c Pt, r, a0, a1 float64, n int) []Pt {
	pts := make([]Pt, n+1)
	for i := range pts {
		pts[i] = polar(c, r, a0+(a1-a0)*float64(i)/float64(n))
	}
	return pts
}

// ring is the band between two circles.
func ring(c Pt, r0, r1 float64, n int) Shape {
	return Shape{circle(c, r1, n).solid(), circle(c, r0, n).hole()}
}

// rect is a rectangle's outline.
func rect(x, y, w, h float64) Poly {
	return Poly{{x, y}, {x + w, y}, {x + w, y + h}, {x, y + h}}
}

// rotated turns points about c by a (radians).
func rotated(pts []Pt, c Pt, a float64) []Pt {
	s, co := math.Sin(a), math.Cos(a)
	out := make([]Pt, len(pts))
	for i, p := range pts {
		d := p.sub(c)
		out[i] = Pt{c.X + d.X*co - d.Y*s, c.Y + d.X*s + d.Y*co}
	}
	return out
}

// Circ is a circle by its centre and radius, for hulls.
type Circ struct {
	C Pt
	R float64
}

// hull is the outline round a set of circles: arcs joined by straight
// tangents, the way a watch bridge is cut.
func hull(cs []Circ, n int) Poly {
	var pts []Pt
	for _, c := range cs {
		pts = append(pts, circle(c.C, c.R, n)...)
	}
	sort.Slice(pts, func(i, j int) bool {
		if pts[i].X != pts[j].X {
			return pts[i].X < pts[j].X
		}
		return pts[i].Y < pts[j].Y
	})
	cross := func(o, a, b Pt) float64 { return (a.X-o.X)*(b.Y-o.Y) - (a.Y-o.Y)*(b.X-o.X) }
	var lower, upper []Pt
	for _, p := range pts {
		for len(lower) >= 2 && cross(lower[len(lower)-2], lower[len(lower)-1], p) <= 0 {
			lower = lower[:len(lower)-1]
		}
		lower = append(lower, p)
	}
	for i := len(pts) - 1; i >= 0; i-- {
		p := pts[i]
		for len(upper) >= 2 && cross(upper[len(upper)-2], upper[len(upper)-1], p) <= 0 {
			upper = upper[:len(upper)-1]
		}
		upper = append(upper, p)
	}
	return Poly(append(lower[:len(lower)-1], upper[:len(upper)-1]...))
}

// gear is a wheel's toothed outline: n teeth on pitch radius r, turned by
// rot. Club teeth are the escape wheel's: long, leaning, with a flat tip.
func gear(c Pt, r float64, n int, rot float64, club bool) Poly {
	p := 2 * math.Pi / float64(n)
	h := 2 * math.Pi * r / float64(n) * 0.55
	if club {
		h = r * 0.2
	}
	rr, rt := r-h*0.55, r+h*0.45
	out := make(Poly, 0, n*5)
	for i := 0; i < n; i++ {
		a := rot + float64(i)*p
		if club {
			out = append(out, polar(c, rr, a), polar(c, rt, a+0.30*p), polar(c, rt, a+0.48*p),
				polar(c, rt-h*0.25, a+0.52*p), polar(c, rr, a+0.62*p))
		} else {
			out = append(out, polar(c, rr, a), polar(c, rr, a+0.42*p), polar(c, rt, a+0.52*p),
				polar(c, rt, a+0.82*p), polar(c, rr, a+0.92*p))
		}
	}
	return out
}

// spiral is an Archimedean spiral from radius r0 to r1 over turns, its
// inner end at angle a0. twist turns each point by twist×(1-s), s running
// 0 at the inner end to 1 at the outer: the inner end turns with the
// balance while the outer end is held, as a hairspring winds and unwinds.
func spiral(c Pt, r0, r1, turns, a0, twist float64, n int) []Pt {
	pts := make([]Pt, n+1)
	for i := range pts {
		s := float64(i) / float64(n)
		a := a0 + s*turns*2*math.Pi + twist*(1-s)
		pts[i] = polar(c, r0+(r1-r0)*s, a)
	}
	return pts
}

// stroke turns an open line (or a closed one, with closed) into a shape a
// given width: a band along each piece, and a round joint at each point so
// bends don't show gaps. Every piece runs the same way, so where they
// overlap they simply cover.
func stroke(pts []Pt, w float64, closed bool) Shape {
	var s Shape
	n := len(pts)
	if n < 2 {
		return s
	}
	last := n - 1
	if closed {
		last = n
	}
	jn := segs(w) / 2
	jn = max(jn, 6)
	for i := 0; i < last; i++ {
		a, b := pts[i], pts[(i+1)%n]
		d := b.sub(a)
		l := d.len()
		if l == 0 {
			continue
		}
		nx := Pt{-d.Y / l * w / 2, d.X / l * w / 2}
		s = append(s, Poly{a.add(nx), b.add(nx), b.sub(nx), a.sub(nx)}.solid())
		if w > 1.5 { // a hairline needs no joints: they'd be under a pixel
			s = append(s, circle(b, w/2, jn).solid())
		}
	}
	return s
}

// dash cuts a line into dashes: pattern alternates on and off lengths.
func dash(pts []Pt, pattern []float64, closed bool) [][]Pt {
	if len(pattern) == 0 {
		return [][]Pt{pts}
	}
	if closed && len(pts) > 0 {
		pts = append(append([]Pt{}, pts...), pts[0])
	}
	var out [][]Pt
	var cur []Pt
	k, left, on := 0, pattern[0], true
	if on {
		cur = []Pt{pts[0]}
	}
	for i := 0; i+1 < len(pts); i++ {
		a, b := pts[i], pts[i+1]
		seg := b.sub(a).len()
		pos := 0.0
		for seg-pos > left {
			pos += left
			p := a.add(b.sub(a).mul(pos / seg))
			if on {
				cur = append(cur, p)
				out = append(out, cur)
				cur = nil
			} else {
				cur = []Pt{p}
			}
			on = !on
			k = (k + 1) % len(pattern)
			left = pattern[k]
		}
		left -= seg - pos
		if on {
			cur = append(cur, b)
		}
	}
	if on && len(cur) > 1 {
		out = append(out, cur)
	}
	return out
}
