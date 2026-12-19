// Package shm shows Titanium's drawings on Wayland surfaces through shared
// memory buffers. titanium and titanium-lock both use it.
package shm

import (
	"log"
	"math"
	"sync"

	"golang.org/x/sys/unix"

	"github.com/factionparadox/EscapementLinux/internal/titanium/draw"
	"github.com/factionparadox/EscapementLinux/internal/titanium/wl"
	"github.com/factionparadox/EscapementLinux/internal/titanium/wp"
)

// The two pixel layouts a buffer can be in, as wl_shm numbers them:
// ARGB8888 (0, which every compositor takes) and ABGR8888 (the DRM code
// "AB24", which wlroots offers wherever it has a GPU renderer).
const (
	formatARGB = 0
	formatABGR = 0x34324241
)

// Each surface's buffers alternate between those two layouts, where the
// compositor offers both. A compositor that is handed a buffer the same
// size and layout as the last may patch its texture in place rather than
// make a new one, and on some GPUs that patch comes out sheared: rows of
// the old picture slid sideways into a staircase (seen on the bar on a
// Framework 13 Pro). A buffer in the other layout can't be patched in, so
// every drawing becomes a whole new texture. Titanium redraws rarely (a
// minute's clock, a change of focus), so the cost is nothing.
var (
	mu      sync.Mutex
	offers  = map[*wl.Shm]bool{}     // compositors offering ABGR8888
	flipped = map[*wl.Surface]bool{} // surfaces whose last buffer was ARGB
)

// Watch listens for the pixel layouts the compositor offers. Call it as
// soon as wl_shm is bound, before the first roundtrip.
func Watch(s *wl.Shm) {
	s.SetFormatHandler(func(e wl.ShmFormatEvent) {
		if e.Format == formatABGR {
			mu.Lock()
			offers[s] = true
			mu.Unlock()
		}
	})
}

// nextFormat picks the layout for a surface's next buffer.
func nextFormat(s *wl.Shm, wls *wl.Surface) uint32 {
	mu.Lock()
	defer mu.Unlock()
	if !offers[s] {
		return formatARGB
	}
	flipped[wls] = !flipped[wls]
	if flipped[wls] {
		return formatARGB
	}
	return formatABGR
}

// Show copies an image into a new shared memory buffer (in ARGB8888, which
// is B, G, R, A in memory, or ABGR8888, see above; the image is already
// premultiplied, as Wayland wants),
// attaches it to a surface and commits. sync runs just before the commit,
// to tie the commit to the current render step.
func Show(pool0 *wl.Shm, wls *wl.Surface, vp *wp.Viewport, c *draw.Canvas, sync func()) *wl.Buffer {
	img := c.RGBA
	w, h := img.Bounds().Dx(), img.Bounds().Dy()
	size := w * h * 4
	fd, err := unix.MemfdCreate("titanium", unix.MFD_CLOEXEC)
	if err != nil {
		log.Print(err)
		return nil
	}
	defer unix.Close(fd)
	if err := unix.Ftruncate(fd, int64(size)); err != nil {
		log.Print(err)
		return nil
	}
	mem, err := unix.Mmap(fd, 0, size, unix.PROT_READ|unix.PROT_WRITE, unix.MAP_SHARED)
	if err != nil {
		log.Print(err)
		return nil
	}
	format := nextFormat(pool0, wls)
	if format == formatABGR {
		// ABGR8888 is R, G, B, A in memory: the image's own layout.
		copy(mem, img.Pix[:size])
	} else {
		for i := 0; i < size; i += 4 {
			mem[i], mem[i+1], mem[i+2], mem[i+3] = img.Pix[i+2], img.Pix[i+1], img.Pix[i], img.Pix[i+3]
		}
	}
	unix.Munmap(mem)

	pool, err := pool0.CreatePool(fd, int32(size))
	if err != nil {
		log.Print(err)
		return nil
	}
	buf, err := pool.CreateBuffer(0, int32(w), int32(h), int32(w*4), format)
	pool.Destroy() // the buffer keeps the memory
	if err != nil {
		log.Print(err)
		return nil
	}
	// The compositor owns a buffer from the commit until it sends release:
	// an OpenGL renderer may keep reading it (or a texture made from it)
	// until then. So a buffer is destroyed when released, never sooner;
	// destroying the one just replaced, as titanium first did, left stale
	// and garbled patches on screen under river's OpenGL renderer.
	buf.SetReleaseHandler(func(wl.BufferReleaseEvent) { buf.Destroy() })
	wls.Attach(buf, 0, 0)
	// The buffer is drawn at the screen's scale; the viewport shows it at
	// its size in points. (Without a viewporter, a whole-number scale says
	// the same thing through the buffer scale.)
	if vp != nil {
		vp.SetDestination(int32(c.W), int32(c.H))
	} else if c.Scale == math.Trunc(c.Scale) {
		wls.SetBufferScale(int32(c.Scale))
	}
	wls.DamageBuffer(0, 0, int32(w), int32(h))
	sync()
	wls.Commit()
	return buf
}
