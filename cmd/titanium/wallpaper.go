package main

import (
	"fmt"
	"image"
	"image/color"
	_ "image/jpeg" // pictures for the wallpaper
	_ "image/png"
	"log"
	"math"
	"os"
	"path/filepath"
	"strings"
	"sync/atomic"
	"time"

	xdraw "golang.org/x/image/draw"

	"github.com/factionparadox/EscapementLinux/internal/titanium/draw"
	"github.com/factionparadox/EscapementLinux/internal/titanium/movement"
	"github.com/factionparadox/EscapementLinux/internal/titanium/shm"
)

// The wallpaper: what lies under the plane's windows. By default it's the
// movement, a watch's works drawn as a technical plan, running at one beat
// a second (see package movement); it can be the plain grey, or a picture
// (look(wallpaper = …) in config.star, or Settings).
//
// The movement is drawn by a goroutine of its own, so a beat never holds
// up a key press. It and the main loop pass the picture back and forth:
// the goroutine draws a frame and hands it over, the main loop copies what
// changed into a shared-memory buffer (shm.Chain) and hands it back. Only
// one of them touches the picture at a time, so there's nothing to lock.
//
// For the battery's sake it runs at 30 frames a second on mains, 20 on
// battery, and with power saving on it only ticks: one frame a second, the
// balance caught at the end of each swing. It stops altogether while it
// can't be seen: under windows, under a fullscreen window or the overview,
// behind the lock, or when nobody's touched anything for dim_after. And
// a frame only redraws the patches where a part has moved: most of the
// screen is drawn once, when the view changes.

// screenLocked is set while titanium-lock is running (lock.go): the
// wallpaper stops behind it.
var screenLocked atomic.Bool

// wallKey is everything a wallpaper picture is drawn from. When it
// changes, the picture is drawn again from scratch.
type wallKey struct {
	w, h   int // pixels
	scale  float64
	look   string // light or dark, and the accent
	paper  string // "movement", "plain" or a picture's path
	motion bool
	vx, vy int // the view, for the movement's parallax
}

// wallReq asks the drawing goroutine for a new picture. The colours are
// read on the main loop, where the look changes, and handed over.
type wallReq struct {
	key   wallKey
	look  movement.Look
	plain color.RGBA
}

// wallShow is a picture (or the changed parts of one) handed to the main
// loop to show.
type wallShow struct {
	img   *image.RGBA
	dirty []image.Rectangle
	box   image.Rectangle // where the moving parts are, in points (empty: none)
}

// wallpaper is the main loop's side.
type wallpaper struct {
	asked   wallKey
	started bool
	chain   *shm.Chain
	box     image.Rectangle // the moving parts, in points, as last drawn
	fps     int32           // as last set

	reqs chan wallReq  // to the drawing goroutine; the latest wins
	ack  chan struct{} // "shown: the picture is yours again"
	wake chan struct{} // "the pace has changed"
	pace atomic.Int32  // frames a second; 0: still
	// What covers the wallpaper, in pixels: the windows, the bar and the
	// minimap. Frames don't draw what's wholly under them.
	hidden atomic.Pointer[[]image.Rectangle]
	out    func(wallShow) // hands a picture to the main loop
}

// startWallpaper starts the drawing goroutine.
func (t *Titanium) startWallpaper() {
	wp := &t.wall
	wp.reqs = make(chan wallReq, 1)
	wp.ack = make(chan struct{}, 1)
	wp.wake = make(chan struct{}, 1)
	wp.out = func(s wallShow) { t.later(func() { t.showWallpaper(s) }) }
	wp.started = true
	go wp.run(t.fonts)
}

// paper is the wallpaper config.star asks for ("movement" if unset).
func (t *Titanium) paper() string {
	if p := t.cfg.Look.Wallpaper; p != "" {
		return p
	}
	return "movement"
}

// motion is whether the movement runs (look(motion = …), on if unset).
func (t *Titanium) motion() bool {
	return t.cfg.Look.Motion == nil || *t.cfg.Look.Motion
}

// updateWallpaper asks for a new picture if what it's drawn from has
// changed, and sets the pace. It runs in every render step.
func (t *Titanium) updateWallpaper() {
	if t.outW <= 0 {
		return
	}
	if !t.wall.started {
		t.startWallpaper()
	}
	pw, ph := pixels(t.outW, t.scale), pixels(t.outH, t.scale)
	k := wallKey{w: pw, h: ph, scale: t.scale,
		look:  fmt.Sprint(draw.Dark, draw.Red),
		paper: t.paper(), motion: t.motion()}
	if k.paper == "movement" {
		k.vx, k.vy = t.view.X, t.view.Y
	}
	hidden := t.covers(t.scale)
	t.wall.hidden.Store(&hidden)
	if t.wall.chain == nil && t.shell != nil {
		// Until the first picture is drawn (the movement takes a moment),
		// the plain grey, so the screen's never empty.
		img := image.NewRGBA(image.Rect(0, 0, pw, ph))
		xdraw.Draw(img, img.Bounds(), image.NewUniform(rgba(draw.Plane)), image.Point{}, xdraw.Src)
		t.presentWallpaper(wallShow{img: img, dirty: []image.Rectangle{img.Bounds()}})
	}
	if k != t.wall.asked {
		t.wall.asked = k
		r := wallReq{key: k, look: movement.CurrentLook(), plain: rgba(draw.Plane)}
		select { // only the latest request matters
		case <-t.wall.reqs:
		default:
		}
		t.wall.reqs <- r
	}
	t.paceWallpaper()
}

// pixels is a size in points at a scale, as draw.NewCanvas works it out.
func pixels(pt int, scale float64) int { return int(math.Ceil(float64(pt) * scale)) }

func rgba(c color.Color) color.RGBA {
	r, g, b, a := c.RGBA()
	return color.RGBA{uint8(r >> 8), uint8(g >> 8), uint8(b >> 8), uint8(a >> 8)}
}

// paceWallpaper works out how fast the movement should run now.
func (t *Titanium) paceWallpaper() {
	if !t.wall.started {
		return
	}
	var fps int32
	switch {
	case t.paper() != "movement" || !t.motion():
	case t.dim.away, screenLocked.Load(), t.fullscreen != 0, t.overview.open:
	case t.wallCovered():
	case t.controls.saving == 1:
		fps = 1 // a tick a second
	case t.controls.power.State == "discharging":
		fps = 20
	default:
		fps = 30
	}
	if fps != t.wall.fps {
		t.wall.fps = fps
		t.wall.pace.Store(fps)
		select {
		case t.wall.wake <- struct{}{}:
		default:
		}
	}
}

// covers is what lies over the wallpaper, each window with its title
// bar, and the bar and minimap: in points at scale 1, or else in pixels,
// cut inwards to whole pixels (only what's wholly covered).
func (t *Titanium) covers(scale float64) []image.Rectangle {
	var rects []image.Rectangle
	add := func(x, y, w, h int) {
		if w <= 0 || h <= 0 {
			return
		}
		rects = append(rects, image.Rect(
			int(math.Ceil(float64(x)*scale)), int(math.Ceil(float64(y)*scale)),
			int(math.Floor(float64(x+w)*scale)), int(math.Floor(float64(y+h)*scale))))
	}
	for _, p := range t.plane.Windows() {
		w := t.windows[p.ID]
		if w == nil || w.closed {
			continue
		}
		x, y := t.layout.OnScreen(t.view, p.Cell)
		add(x, y, w.width, draw.TitleHeight+w.height)
	}
	for _, id := range t.floatOrder {
		if w := t.windows[id]; w != nil && !w.closed && w.placed {
			add(w.fx, w.fy, w.width, draw.TitleHeight+w.height)
		}
	}
	// The bar and the minimap have rounded corners the wallpaper shows
	// through: only what's well inside them counts.
	const in = 12
	if s := t.shell; s != nil {
		add(draw.BarInset+in, draw.BarTop, s.bar.w-2*in, s.bar.h)
		add(t.outW-draw.MinimapMargin-draw.MinimapWidth+in, t.outH-draw.MinimapMargin-s.minimap.h, s.minimap.w-2*in, s.minimap.h)
	}
	return rects
}

// wallCovered says whether the moving parts can't be seen: off the screen,
// or under windows. It looks at a grid of points over them.
func (t *Titanium) wallCovered() bool {
	box := t.wall.box.Intersect(image.Rect(0, 0, t.outW, t.outH))
	if box.Empty() {
		return true
	}
	rects := t.covers(1)
	const n = 12
	for i := 0; i <= n; i++ {
		for j := 0; j <= n; j++ {
			pt := image.Pt(box.Min.X+(box.Dx()-1)*i/n, box.Min.Y+(box.Dy()-1)*j/n)
			seen := true
			for _, r := range rects {
				if pt.In(r) {
					seen = false
					break
				}
			}
			if seen {
				return false
			}
		}
	}
	return true
}

// showWallpaper shows a picture the drawing goroutine handed over, then
// hands it back (main loop).
func (t *Titanium) showWallpaper(s wallShow) {
	defer func() { t.wall.ack <- struct{}{} }()
	t.presentWallpaper(s)
}

// presentWallpaper copies what changed in a picture to the screen.
func (t *Titanium) presentWallpaper(s wallShow) {
	if t.shell == nil {
		return
	}
	bg := t.shell.background
	b := s.img.Bounds()
	wp := &t.wall
	if wp.chain == nil || !wp.chain.Fits(b.Dx(), b.Dy()) {
		if wp.chain != nil {
			wp.chain.Destroy()
		}
		var err error
		if wp.chain, err = shm.NewChain(t.shm, b.Dx(), b.Dy()); err != nil {
			log.Print(err)
			return
		}
		s.dirty = []image.Rectangle{b}
	}
	wp.chain.Present(bg.wls, bg.viewport, s.img, b, s.dirty, t.outW, t.outH, t.scale)
	if s.box != wp.box {
		wp.box = s.box
		t.paceWallpaper()
	}
}

// run is the drawing goroutine.
func (wp *wallpaper) run(fonts *draw.Fonts) {
	var (
		scene   *movement.Scene
		key     wallKey
		waiting bool     // the main loop has the picture
		pending *wallReq // a request that came while it had
	)
	timer := time.NewTimer(time.Hour)
	// next is when to draw the next frame: on the next whole frame of the
	// pace, so frames fall on the beat.
	next := func() time.Duration {
		fps := wp.pace.Load()
		if fps <= 0 || screenLocked.Load() {
			return time.Second // look again in a while
		}
		period := time.Second / time.Duration(fps)
		now := time.Now()
		return now.Truncate(period).Add(period).Sub(now)
	}
	build := func(r wallReq) {
		var show wallShow
		switch r.key.paper {
		case "movement":
			if scene == nil || key.w != r.key.w || key.h != r.key.h || key.scale != r.key.scale || key.look != r.key.look {
				scene = movement.NewScene(r.key.w, r.key.h, r.key.scale, r.look, fonts)
			}
			scene.SetView(r.key.vx, r.key.vy)
			st := movement.Still()
			if r.key.motion {
				st = movement.At(time.Now())
			}
			scene.Build(st)
			show = wallShow{img: scene.Img, box: boxNow(scene, r.key.scale)}
		case "plain":
			scene = nil
			show.img = image.NewRGBA(image.Rect(0, 0, r.key.w, r.key.h))
			xdraw.Draw(show.img, show.img.Bounds(), image.NewUniform(r.plain), image.Point{}, xdraw.Src)
		default:
			scene = nil
			show.img = picture(r.key.paper, r.key.w, r.key.h, r.plain)
		}
		key = r.key
		show.dirty = []image.Rectangle{show.img.Bounds()}
		waiting = true
		wp.out(show)
	}
	for {
		select {
		case r := <-wp.reqs:
			if waiting {
				pending = &r
				continue
			}
			build(r)
		case <-wp.ack:
			waiting = false
			if pending != nil {
				r := *pending
				pending = nil
				build(r)
			}
		case <-wp.wake:
		case <-timer.C:
			fps := wp.pace.Load()
			if waiting || scene == nil || !key.motion || fps <= 0 || screenLocked.Load() {
				break
			}
			now := time.Now()
			if fps == 1 {
				// Ticking: each second shows the balance at the end of
				// its swing, just after the beat.
				now = now.Truncate(time.Second).Add(time.Second / 2)
			}
			if h := wp.hidden.Load(); h != nil {
				scene.Hide(*h)
			}
			if dirty := scene.Frame(movement.At(now)); len(dirty) > 0 {
				waiting = true
				wp.out(wallShow{img: scene.Img, dirty: dirty, box: boxNow(scene, key.scale)})
			}
		}
		if !timer.Stop() {
			select {
			case <-timer.C:
			default:
			}
		}
		timer.Reset(next())
	}
}

// boxNow is where the moving parts are, in points.
func boxNow(s *movement.Scene, scale float64) image.Rectangle {
	v := s.Visible()
	return image.Rect(int(float64(v.Min.X)/scale), int(float64(v.Min.Y)/scale),
		int(float64(v.Max.X)/scale)+1, int(float64(v.Max.Y)/scale)+1)
}

// picture reads a picture and scales it to fill w×h pixels, cropping what
// overhangs. If it can't be read, the plain grey stands in.
func picture(path string, w, h int, plain color.RGBA) *image.RGBA {
	out := image.NewRGBA(image.Rect(0, 0, w, h))
	xdraw.Draw(out, out.Bounds(), image.NewUniform(plain), image.Point{}, xdraw.Src)
	if strings.HasPrefix(path, "~/") {
		home, _ := os.UserHomeDir()
		path = filepath.Join(home, path[2:])
	}
	f, err := os.Open(path)
	if err != nil {
		log.Printf("wallpaper: %v", err)
		return out
	}
	defer f.Close()
	src, _, err := image.Decode(f)
	if err != nil {
		log.Printf("wallpaper: %s: %v", path, err)
		return out
	}
	sb := src.Bounds()
	if sb.Empty() {
		return out
	}
	// Cover: the larger of the two scales, centred.
	k := max(float64(w)/float64(sb.Dx()), float64(h)/float64(sb.Dy()))
	dw, dh := int(float64(sb.Dx())*k+0.5), int(float64(sb.Dy())*k+0.5)
	dst := image.Rect((w-dw)/2, (h-dh)/2, (w-dw)/2+dw, (h-dh)/2+dh)
	xdraw.CatmullRom.Scale(out, dst, src, sb, xdraw.Over, nil)
	return out
}
