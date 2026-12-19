package movement

import (
	"image"
	"image/png"
	"os"
	"testing"
	"time"

	tdraw "github.com/factionparadox/EscapementLinux/internal/titanium/draw"
)

// fonts is TeX Gyre Heros, from where Titanium looks or $TITANIUM_FONTS;
// without it the labels are left out, and the rest still drawn.
func fonts() *tdraw.Fonts {
	if d := os.Getenv("TITANIUM_FONTS"); d != "" {
		tdraw.FontDirs = append([]string{d}, tdraw.FontDirs...)
	}
	f, err := tdraw.LoadFonts()
	if err != nil {
		return nil
	}
	return f
}

// scene is a Framework 13 Pro's screen: 2880×1920 pixels at 2×.
func scene(mode string, x, y int) *Scene {
	tdraw.ApplyLook(mode, "")
	s := NewScene(2880, 1920, 2, CurrentLook(), fonts())
	s.SetView(x, y)
	return s
}

func save(t *testing.T, name string, s *Scene) {
	os.MkdirAll("testdata", 0o755)
	f, err := os.Create("testdata/" + name + ".png")
	if err != nil {
		t.Fatal(err)
	}
	defer f.Close()
	png.Encode(f, s.Img)
}

// A scene builds, and a frame a moment later changes only where the
// moving parts are, and less than the screen.
func TestScene(t *testing.T) {
	for _, mode := range []string{"light", "dark"} {
		s := scene(mode, 0, 0)
		t0 := time.Unix(1_800_000_000, 2e8)
		s.Build(At(t0))
		save(t, "home-"+mode, s)
		dirty := s.Frame(At(t0.Add(33 * time.Millisecond)))
		if len(dirty) == 0 {
			t.Fatalf("%s: the balance moved but nothing was redrawn", mode)
		}
		area := 0
		for _, r := range dirty {
			if !r.In(s.Visible()) {
				t.Errorf("%s: redrew %v, outside the moving parts' %v", mode, r, s.Visible())
			}
			area += r.Dx() * r.Dy()
		}
		if area >= 2880*1920/2 {
			t.Errorf("%s: a frame redrew %d pixels", mode, area)
		}
		if again := s.Frame(At(t0.Add(33 * time.Millisecond))); len(again) != 0 {
			t.Errorf("%s: nothing moved, but %v redrawn", mode, again)
		}
	}
	// Down a rank: the view has moved over the movement.
	s := scene("light", 0, 888)
	s.Build(Still())
	save(t, "rank2-light", s)
}

// The cost of building a view, and of a frame of the balance swinging.
func BenchmarkBuild(b *testing.B) {
	s := scene("light", 0, 0)
	for b.Loop() {
		s.built = false
		s.Build(Still())
	}
}

func BenchmarkFrame(b *testing.B) {
	s := scene("light", 0, 0)
	t0 := time.Unix(1_800_000_000, 2e8)
	s.Build(At(t0))
	i := 0
	for b.Loop() {
		i++
		s.Frame(At(t0.Add(time.Duration(i) * 33 * time.Millisecond)))
	}
}

// A frame between beats: only the balance and hairspring move.
func BenchmarkSwing(b *testing.B) {
	s := scene("light", 0, 0)
	t0 := time.Unix(1_800_000_000, 2e8)
	s.Build(At(t0))
	i := 0
	for b.Loop() {
		i++
		s.Frame(At(t0.Add(time.Duration(i%18+1) * 33 * time.Millisecond)))
	}
}

// A frame on the beat: the fork, escape wheel and train move too.
func BenchmarkBeat(b *testing.B) {
	s := scene("light", 0, 0)
	t0 := time.Unix(1_800_000_000, 0)
	s.Build(At(t0))
	i := 0
	for b.Loop() {
		i++
		s.Frame(At(t0.Add(time.Duration(i)*time.Second + 40*time.Millisecond)))
	}
}

// Tiles under a window aren't drawn, but they're remembered: once the
// window's gone they're drawn, and the picture is as if they'd never
// been passed over.
func TestHidden(t *testing.T) {
	a, b := scene("light", 0, 0), scene("light", 0, 0)
	t0 := time.Unix(1_800_000_000, 2e8)
	a.Build(At(t0))
	b.Build(At(t0))
	a.Hide([]image.Rectangle{a.Img.Bounds()})
	if d := a.Frame(At(t0.Add(33 * time.Millisecond))); len(d) != 0 {
		t.Errorf("drew %d runs under a window over everything", len(d))
	}
	a.Hide(nil)
	t1 := t0.Add(66 * time.Millisecond)
	a.Frame(At(t1))
	b.Frame(At(t0.Add(33 * time.Millisecond)))
	b.Frame(At(t1))
	// Equal, give or take the rasteriser's rounding at a shape's edge (it
	// works from where a fill's box starts, which depends on the tiles).
	n, most := 0, 0
	for i := range a.Img.Pix {
		d := int(a.Img.Pix[i]) - int(b.Img.Pix[i])
		if d < 0 {
			d = -d
		}
		if d > 0 {
			n++
		}
		most = max(most, d)
	}
	if most > 2 {
		t.Errorf("the tiles passed over weren't caught up: %d bytes differ, by up to %d", n, most)
	}
}
