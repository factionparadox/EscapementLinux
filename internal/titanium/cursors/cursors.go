// Package cursors draws Titanium's cursor theme: the pointer and its
// kin, in ink with a paper edge so they show on anything, red only for
// the part that matters (what's spinning while you wait, the bar across
// what you can't do). Each is drawn on a 32-unit grid as flat geometry,
// like the icons, at every size a screen is likely to want, and written
// as XCursor files (internal/titanium/xcursor) under every name programs
// ask for.
package cursors

import (
	"image"
	"image/color"
	"math"
	"os"
	"path/filepath"

	"github.com/factionparadox/EscapementLinux/internal/titanium/draw"
	"github.com/factionparadox/EscapementLinux/internal/titanium/xcursor"
)

// Sizes are the nominal sizes written: 24 is the usual, and the rest are
// for scaled screens (a Framework 13 Pro at 2× wants 48).
var Sizes = []int{24, 32, 48, 64, 72, 96}

var (
	ink   = color.RGBA{0x14, 0x15, 0x17, 0xFF}
	paper = color.RGBA{0xF4, 0xF2, 0xEE, 0xFF}
	red   = color.RGBA{0xE2, 0x23, 0x1A, 0xFF}
)

// edge is the paper edge's width, in grid units.
const edge = 1.6

// cursor is one cursor: how to draw it (frame counts from 0; still ones
// have one), its hotspot on the grid, and its frames.
type cursor struct {
	name    string
	hotX    float64
	hotY    float64
	frames  int
	delayMs int
	draw    func(c *draw.Canvas, frame int)
	aliases []string
}

// Write writes every cursor into dir/cursors, each under its own name with
// the other names programs use linked to it.
func Write(dir string) error {
	out := filepath.Join(dir, "cursors")
	if err := os.MkdirAll(out, 0o755); err != nil {
		return err
	}
	for _, cu := range all() {
		var imgs []xcursor.Image
		for _, size := range Sizes {
			for f := 0; f < max(cu.frames, 1); f++ {
				imgs = append(imgs, render(cu, size, f))
			}
		}
		if err := os.WriteFile(filepath.Join(out, cu.name), xcursor.Encode(imgs), 0o644); err != nil {
			return err
		}
		for _, a := range cu.aliases {
			p := filepath.Join(out, a)
			os.Remove(p)
			if err := os.Symlink(cu.name, p); err != nil {
				return err
			}
		}
	}
	return nil
}

// Names lists every name written, the cursors' own and their aliases.
func Names() []string {
	var n []string
	for _, cu := range all() {
		n = append(n, cu.name)
		n = append(n, cu.aliases...)
	}
	return n
}

// render draws one frame at one size: the shape, then its paper edge
// grown out from it underneath.
func render(cu cursor, size, frame int) xcursor.Image {
	scale := float64(size) / 32
	c := draw.NewCanvas(32, 32, scale, nil)
	cu.draw(c, frame)
	shape := c.RGBA
	b := shape.Bounds()
	out := image.NewRGBA(b)
	r := edge * scale
	ri := int(math.Ceil(r))
	for y := b.Min.Y; y < b.Max.Y; y++ {
		for x := b.Min.X; x < b.Max.X; x++ {
			// The edge: the most of the shape within r, fading over the
			// last pixel so it stays smooth.
			e := 0.0
			for dy := -ri; dy <= ri; dy++ {
				for dx := -ri; dx <= ri; dx++ {
					d := math.Hypot(float64(dx), float64(dy))
					w := math.Min(1, math.Max(0, r+0.5-d))
					if w == 0 || !(image.Point{x + dx, y + dy}.In(b)) {
						continue
					}
					e = math.Max(e, w*float64(shape.RGBAAt(x+dx, y+dy).A)/255)
				}
			}
			s := shape.RGBAAt(x, y)
			sa := float64(s.A) / 255
			// The shape over the edge, both premultiplied.
			mix := func(sc, pc uint8) uint8 {
				return uint8(math.Round(float64(sc) + float64(pc)*e*(1-sa)))
			}
			out.SetRGBA(x, y, color.RGBA{mix(s.R, paper.R), mix(s.G, paper.G), mix(s.B, paper.B),
				uint8(math.Round(255 * (sa + e*(1-sa))))})
		}
	}
	return xcursor.Image{Size: size, Pixels: out, DelayMs: cu.delayMs,
		HotX: min(int(cu.hotX*scale), b.Dx()-1), HotY: min(int(cu.hotY*scale), b.Dy()-1)}
}

// ── shapes ───────────────────────────────────────────────────────────────

// arrowPts is the pointer: a narrow arrowhead with its tail, the tip at 4,3.
var arrowPts = []float64{4, 3, 4, 25.5, 9.5, 20.5, 13.2, 28.5, 16.8, 26.9, 13.2, 19, 20.5, 19}

// at moves and scales a shape's points: (x, y) → (ox + x·k, oy + y·k).
func at(pts []float64, ox, oy, k float64) []float64 {
	out := make([]float64, len(pts))
	for i := 0; i < len(pts); i += 2 {
		out[i], out[i+1] = ox+pts[i]*k, oy+pts[i+1]*k
	}
	return out
}

// turn rotates points by deg about cx, cy.
func turn(pts []float64, cx, cy, deg float64) []float64 {
	a := deg * math.Pi / 180
	s, co := math.Sin(a), math.Cos(a)
	out := make([]float64, len(pts))
	for i := 0; i < len(pts); i += 2 {
		x, y := pts[i]-cx, pts[i+1]-cy
		out[i], out[i+1] = cx+x*co-y*s, cy+x*s+y*co
	}
	return out
}

// rect is a rectangle's points.
func rect(x, y, w, h float64) []float64 { return []float64{x, y, x + w, y, x + w, y + h, x, y + h} }

// doubleArrow is a two-headed arrow across the middle, left to right,
// turned by deg; bars adds two short bars across its middle (for resizing
// a column or row rather than a window).
func doubleArrow(deg float64, bars bool) func(*draw.Canvas, int) {
	return func(c *draw.Canvas, _ int) {
		head := func(pts []float64) { c.Poly(turn(pts, 16, 16, deg), ink) }
		head([]float64{3, 16, 10, 9, 10, 23})  // left head
		head([]float64{29, 16, 22, 9, 22, 23}) // right head
		if bars {
			head(rect(9.5, 14.6, 5, 2.8))
			head(rect(17.5, 14.6, 5, 2.8))
			head(rect(14.6, 6, 2.8, 20))
		} else {
			head(rect(9.5, 14.6, 13, 2.8))
		}
	}
}

// ring draws a ring as a polygon (outer, then inner back the other way),
// from a0 to a1 degrees, clockwise from the top.
func ring(c *draw.Canvas, cx, cy, ro, ri, a0, a1 float64, col color.RGBA) {
	var pts []float64
	n := int(math.Max(8, (a1-a0)/6))
	for i := 0; i <= n; i++ {
		a := (a0 + (a1-a0)*float64(i)/float64(n) - 90) * math.Pi / 180
		pts = append(pts, cx+ro*math.Cos(a), cy+ro*math.Sin(a))
	}
	for i := n; i >= 0; i-- {
		a := (a0 + (a1-a0)*float64(i)/float64(n) - 90) * math.Pi / 180
		pts = append(pts, cx+ri*math.Cos(a), cy+ri*math.Sin(a))
	}
	c.Poly(pts, col)
}

// spinner is the waiting ring: ink, with a red quarter going round.
func spinner(c *draw.Canvas, cx, cy, ro, ri float64, frame, frames int) {
	ring(c, cx, cy, ro, ri, 0, 360, ink)
	start := 360 * float64(frame) / float64(frames)
	ring(c, cx, cy, ro, ri, start, start+90, red)
}

// hand is the pointing hand: a finger up, its knuckles, the palm, a thumb.
func hand(c *draw.Canvas) {
	c.RoundRect(11, 2.5, 5, 16, 2.5, ink)     // the finger
	c.RoundRect(15.6, 10.5, 4.6, 9, 2.3, ink) // the knuckles
	c.RoundRect(19.8, 11.5, 4.6, 8, 2.3, ink)
	c.RoundRect(24, 13, 4, 7, 2, ink)
	c.RoundRect(6, 14, 5.5, 8, 2.75, ink) // the thumb
	c.Poly([]float64{8, 18, 28, 16.5, 28, 22, 24, 29, 13, 29, 8, 23}, ink)
}

// openHand is for something that can be dragged: four fingers spread.
func openHand(c *draw.Canvas) {
	for i, x := range []float64{9, 13.5, 18, 22.5} {
		top := []float64{7, 4.5, 5.5, 8}[i]
		c.RoundRect(x, top, 4.2, 16-top+4, 2.1, ink)
	}
	c.RoundRect(4, 15, 5.5, 8, 2.75, ink)
	c.Poly([]float64{8, 17, 27, 17, 26.5, 23, 22.5, 29, 12, 29, 8, 23}, ink)
}

// closedHand is a hand holding on.
func closedHand(c *draw.Canvas) {
	for _, x := range []float64{9, 13.5, 18, 22.5} {
		c.RoundRect(x, 11, 4.2, 8, 2.1, ink)
	}
	c.Poly([]float64{8, 15, 27, 15, 26.5, 23, 22.5, 28, 12, 28, 8, 23}, ink)
}

// badge draws a small mark at the arrow's lower right, on a paper square.
func badge(c *draw.Canvas, mark func(c *draw.Canvas)) {
	c.Poly(arrowPts, ink)
	c.RoundRect(18, 18, 12, 12, 2, ink)
	mark(c)
}

// all is every cursor.
func all() []cursor {
	arrow := func(c *draw.Canvas, _ int) { c.Poly(arrowPts, ink) }
	return []cursor{
		{name: "default", hotX: 4, hotY: 3, draw: arrow,
			aliases: []string{"left_ptr", "arrow", "top_left_arrow", "X_cursor", "x-cursor", "right_ptr"}},
		{name: "pointer", hotX: 13.5, hotY: 3, draw: func(c *draw.Canvas, _ int) { hand(c) },
			aliases: []string{"hand", "hand1", "hand2", "pointing_hand", "e29285e634086352946a0e7090d73106", "9d800788f1b08800ae810202380a0822"}},
		{name: "text", hotX: 16, hotY: 16, draw: func(c *draw.Canvas, _ int) {
			c.Poly(rect(14.8, 6, 2.4, 20), ink)
			c.Poly(rect(11, 4.5, 10, 2.4), ink)
			c.Poly(rect(11, 25.1, 10, 2.4), ink)
		}, aliases: []string{"xterm", "ibeam"}},
		{name: "vertical-text", hotX: 16, hotY: 16, draw: func(c *draw.Canvas, _ int) {
			c.Poly(rect(6, 14.8, 20, 2.4), ink)
			c.Poly(rect(4.5, 11, 2.4, 10), ink)
			c.Poly(rect(25.1, 11, 2.4, 10), ink)
		}},
		{name: "crosshair", hotX: 16, hotY: 16, draw: func(c *draw.Canvas, _ int) {
			c.Poly(rect(14.9, 3, 2.2, 10), ink)
			c.Poly(rect(14.9, 19, 2.2, 10), ink)
			c.Poly(rect(3, 14.9, 10, 2.2), ink)
			c.Poly(rect(19, 14.9, 10, 2.2), ink)
			c.Poly(rect(15, 15, 2, 2), red)
		}, aliases: []string{"cross", "tcross", "cross_reverse", "diamond_cross"}},
		{name: "cell", hotX: 16, hotY: 16, draw: func(c *draw.Canvas, _ int) {
			c.Poly(rect(13, 4, 6, 24), ink)
			c.Poly(rect(4, 13, 24, 6), ink)
		}, aliases: []string{"plus"}},
		{name: "wait", hotX: 16, hotY: 16, frames: 12, delayMs: 60, draw: func(c *draw.Canvas, f int) {
			spinner(c, 16, 16, 11, 7, f, 12)
		}, aliases: []string{"watch", "clock"}},
		{name: "progress", hotX: 4, hotY: 3, frames: 12, delayMs: 60, draw: func(c *draw.Canvas, f int) {
			c.Poly(arrowPts, ink)
			spinner(c, 24, 24, 6.5, 4, f, 12)
		}, aliases: []string{"left_ptr_watch", "half-busy", "08e8e1c95fe2fc01f976f1e063a24ccd", "3ecb610c1bf2410f44200f48c40d3599"}},
		{name: "help", hotX: 4, hotY: 3, draw: func(c *draw.Canvas, _ int) {
			badge(c, func(c *draw.Canvas) {
				// A question mark of squares: the hook, the stem, the dot.
				c.Poly(rect(21, 20, 6, 1.8), paper)
				c.Poly(rect(25.2, 20, 1.8, 4), paper)
				c.Poly(rect(23.1, 22.6, 3.9, 1.8), paper)
				c.Poly(rect(23.1, 22.6, 1.8, 2.8), paper)
				c.Poly(rect(23.1, 26.4, 1.8, 1.8), red)
			})
		}, aliases: []string{"question_arrow", "whats_this", "left_ptr_help", "5c6cd98b3f3ebcb1f9c7f1c204630408", "d9ce0ab605698f320427677b458ad60b"}},
		{name: "copy", hotX: 4, hotY: 3, draw: func(c *draw.Canvas, _ int) {
			badge(c, func(c *draw.Canvas) {
				c.Poly(rect(23.1, 20.5, 1.8, 7), paper)
				c.Poly(rect(20.5, 23.1, 7, 1.8), paper)
			})
		}, aliases: []string{"dnd-copy", "1081e37283d90000800003c07f3ef6bf", "6407b0e94181790501fd1e167b474872"}},
		{name: "alias", hotX: 4, hotY: 3, draw: func(c *draw.Canvas, _ int) {
			badge(c, func(c *draw.Canvas) {
				c.Poly([]float64{21, 27, 21, 22, 25, 22, 25, 20, 28, 23, 25, 26, 25, 24, 23, 24, 23, 27}, paper)
			})
		}, aliases: []string{"dnd-link", "link", "3085a0e285430894940527032f8b26df", "640fb0e74195791501fd1ed57b41487f"}},
		{name: "context-menu", hotX: 4, hotY: 3, draw: func(c *draw.Canvas, _ int) {
			badge(c, func(c *draw.Canvas) {
				for i := 0; i < 3; i++ {
					c.Poly(rect(20.5, 20.5+float64(i)*2.6, 7, 1.5), paper)
				}
			})
		}},
		{name: "move", hotX: 16, hotY: 16, draw: func(c *draw.Canvas, _ int) {
			for _, d := range []float64{0, 90, 180, 270} {
				c.Poly(turn([]float64{29, 16, 23.5, 10.5, 23.5, 21.5}, 16, 16, d), ink)
			}
			c.Poly(rect(14.6, 8, 2.8, 16), ink)
			c.Poly(rect(8, 14.6, 16, 2.8), ink)
		}, aliases: []string{"fleur", "all-scroll", "size_all", "dnd-move", "4498f0e0c1937ffe01fd06f973665830", "9081237383d90e509aa00f00170e968f"}},
		{name: "grab", hotX: 16, hotY: 14, draw: func(c *draw.Canvas, _ int) { openHand(c) },
			aliases: []string{"openhand", "5aca4d189052212118709018842178c0"}},
		{name: "grabbing", hotX: 16, hotY: 16, draw: func(c *draw.Canvas, _ int) { closedHand(c) },
			aliases: []string{"closedhand", "dnd-none", "208530c400c041818281048008011002"}},
		{name: "not-allowed", hotX: 16, hotY: 16, draw: func(c *draw.Canvas, _ int) {
			ring(c, 16, 16, 11, 8, 0, 360, ink)
			c.Poly(turn(rect(5.5, 14.5, 21, 3), 16, 16, 45), red)
		}, aliases: []string{"crossed_circle", "forbidden", "no-drop", "dnd-no-drop", "circle", "03b6e0fcb3499374a867c041f52298f0"}},
		{name: "zoom-in", hotX: 13, hotY: 13, draw: func(c *draw.Canvas, _ int) {
			ring(c, 13, 13, 9.5, 6.8, 0, 360, ink)
			c.Poly(turn(rect(19, 17.5, 10, 4), 19, 19.5, 45), ink)
			c.Poly(rect(12.1, 9, 1.8, 8), red)
			c.Poly(rect(9, 12.1, 8, 1.8), red)
		}},
		{name: "zoom-out", hotX: 13, hotY: 13, draw: func(c *draw.Canvas, _ int) {
			ring(c, 13, 13, 9.5, 6.8, 0, 360, ink)
			c.Poly(turn(rect(19, 17.5, 10, 4), 19, 19.5, 45), ink)
			c.Poly(rect(9, 12.1, 8, 1.8), red)
		}},
		{name: "ew-resize", hotX: 16, hotY: 16, draw: doubleArrow(0, false),
			aliases: []string{"e-resize", "w-resize", "sb_h_double_arrow", "h_double_arrow", "size_hor", "left_side", "right_side", "028006030e0e7ebffc7f7070c0600140"}},
		{name: "ns-resize", hotX: 16, hotY: 16, draw: doubleArrow(90, false),
			aliases: []string{"n-resize", "s-resize", "sb_v_double_arrow", "v_double_arrow", "size_ver", "top_side", "bottom_side", "double_arrow", "00008160000006810000408080010102"}},
		{name: "nesw-resize", hotX: 16, hotY: 16, draw: doubleArrow(-45, false),
			aliases: []string{"ne-resize", "sw-resize", "fd_double_arrow", "size_bdiag", "top_right_corner", "bottom_left_corner", "fcf1c3c7cd4491d801f1e1c78f100000"}},
		{name: "nwse-resize", hotX: 16, hotY: 16, draw: doubleArrow(45, false),
			aliases: []string{"nw-resize", "se-resize", "bd_double_arrow", "size_fdiag", "top_left_corner", "bottom_right_corner", "c7088f0f3e6c8088236ef8e1e3e70000"}},
		{name: "col-resize", hotX: 16, hotY: 16, draw: doubleArrow(0, true),
			aliases: []string{"split_h", "14fef782d02440884392942c11205230"}},
		{name: "row-resize", hotX: 16, hotY: 16, draw: doubleArrow(90, true),
			aliases: []string{"split_v", "2870a09082c103050810ffdffffe0204"}},
	}
}
