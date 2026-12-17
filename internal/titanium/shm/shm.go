// Package shm shows Titanium's drawings on Wayland surfaces through shared
// memory buffers. titanium and titanium-lock both use it.
package shm

import (
	"log"
	"math"

	"golang.org/x/sys/unix"

	"github.com/factionparadox/EscapementLinux/internal/titanium/draw"
	"github.com/factionparadox/EscapementLinux/internal/titanium/wl"
	"github.com/factionparadox/EscapementLinux/internal/titanium/wp"
)

// Show copies an image into a new shared memory buffer (in the
// little-endian ARGB8888 layout every compositor takes, which is B, G, R, A
// in memory; the image is already premultiplied, as Wayland wants),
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
	for i := 0; i < size; i += 4 {
		mem[i], mem[i+1], mem[i+2], mem[i+3] = img.Pix[i+2], img.Pix[i+1], img.Pix[i], img.Pix[i+3]
	}
	unix.Munmap(mem)

	pool, err := pool0.CreatePool(fd, int32(size))
	if err != nil {
		log.Print(err)
		return nil
	}
	buf, err := pool.CreateBuffer(0, int32(w), int32(h), int32(w*4), 0) // 0: ARGB8888
	pool.Destroy()                                                      // the buffer keeps the memory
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
