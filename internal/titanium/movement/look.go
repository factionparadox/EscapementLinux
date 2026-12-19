package movement

import (
	"image/color"
	"math"
	"time"

	tdraw "github.com/factionparadox/EscapementLinux/internal/titanium/draw"
)

// Look is the movement's colours, made from Titanium's palette so it
// follows light and dark: metal in the titanium greys, ink for the lines,
// and the red only in the rubies, the jewels a watch runs on.
type Look struct {
	Sheet     color.RGBA // the drawing sheet round the movement: the plane
	Plate     color.RGBA // the mainplate
	Perlage   color.RGBA // its circular graining
	Wheel     color.RGBA // the wheels' metal
	Window    color.RGBA // the plate seen through a wheel's crossings
	Bridge    color.RGBA // bridges and cocks
	Stripe    color.RGBA // their Côtes de Genève
	Ink       color.RGBA // the drawn lines
	Muted     color.RGBA // the labels
	Construct color.RGBA // centre lines, pitch circles, dimensions
	Ruby      color.RGBA // a jewel's body
	RubyDeep  color.RGBA // its shaded side
	RubyLight color.RGBA // its lit facet
}

// mix is a between b and c: 0 is b, 1 is c.
func mix(b, c color.RGBA, a float64) color.RGBA {
	m := func(x, y uint8) uint8 { return uint8(math.Round(float64(x) + (float64(y)-float64(x))*a)) }
	return color.RGBA{m(b.R, c.R), m(b.G, c.G), m(b.B, c.B), 0xFF}
}

// alpha is a colour at a given opacity, premultiplied as the rasteriser
// wants it.
func alpha(c color.RGBA, a float64) color.RGBA {
	m := func(x uint8) uint8 { return uint8(math.Round(float64(x) * a)) }
	return color.RGBA{m(c.R), m(c.G), m(c.B), uint8(math.Round(255 * a))}
}

// CurrentLook is the look for the palette Titanium is using now (after
// draw.ApplyLook).
func CurrentLook() Look {
	plane, panel := tdraw.Plane, tdraw.Panel
	return Look{
		Sheet:     plane,
		Plate:     mix(plane, panel, 0.35),
		Perlage:   mix(plane, tdraw.PanelEdge, 0.55),
		Wheel:     mix(plane, panel, 0.6),
		Window:    mix(plane, tdraw.PanelEdge, 0.45),
		Bridge:    panel,
		Stripe:    tdraw.Cellbg,
		Ink:       tdraw.Ink,
		Muted:     tdraw.Muted,
		Construct: tdraw.Grille,
		// The rubies keep Titanium's red whatever the accent: they're the
		// stones, not a highlight.
		Ruby:      color.RGBA{0xE2, 0x23, 0x1A, 0xFF},
		RubyDeep:  color.RGBA{0xA8, 0x16, 0x12, 0xFF},
		RubyLight: color.RGBA{0xF4, 0x6A, 0x5F, 0xFF},
	}
}

// State is where the moving parts are at one moment.
type State struct {
	Balance float64 // the balance wheel's turn from rest, radians
	Fork    float64 // the pallet fork's swing, radians
	Escape  float64 // the escape wheel's turn
	Fourth  float64 // the fourth wheel's: it carries the seconds
	Third   float64 // the third wheel's
}

// The beat. A real watch of this calibre beats five times a second, too
// fast to see; this one beats once a second, as a regulator clock does,
// on the second. Between beats the balance swings across smoothly; on
// each beat the fork flicks to the other side, its stone releases the
// escape wheel, which snaps forward half a tooth (12°), and the train
// moves on with it: the fourth wheel a sixtieth of a turn, so it's a true
// seconds wheel, the third wheel an eighth of that.
const (
	amplitude = 110 * math.Pi / 180 // the balance's swing either side
	forkThrow = 0.16                // the fork's, either side
	snap      = 0.09                // seconds the escape takes
	escStep   = 2 * math.Pi / 30    // half a tooth of fifteen
)

// At is the state at time t.
func At(t time.Time) State {
	secs := float64(t.UnixNano()%(3600*1e9)) / 1e9 // an hour's worth keeps floats exact
	s := math.Floor(secs)
	frac := secs - s
	// e runs 0 to 1 over the snap, quick then settling.
	e := 1.0
	if frac < snap {
		x := frac / snap
		e = 1 - (1-x)*(1-x)*(1-x)
	}
	side := 1.0
	if int(s)%2 == 1 {
		side = -1
	}
	return State{
		Balance: amplitude * math.Sin(math.Pi*secs),
		Fork:    forkThrow * (-side + 2*side*e),
		Escape:  (s + e) * escStep,
		// The slow wheels jump straight to their next place: their step is
		// too small to need easing, and so they're redrawn once a beat.
		Fourth: (math.Mod(s, 60) + 1) * 2 * math.Pi / 60,
		Third:  -(s + 1) * 2 * math.Pi / 480,
	}
}

// Still is how the movement stands when it isn't moving: mid-beat, the
// balance at the end of its swing.
func Still() State { return At(time.Unix(0, 5e8)) }
