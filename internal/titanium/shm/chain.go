package shm

import (
	"image"
	"log"

	"golang.org/x/sys/unix"

	"github.com/factionparadox/EscapementLinux/internal/titanium/wl"
	"github.com/factionparadox/EscapementLinux/internal/titanium/wp"
)

// Chain shows a surface that changes often (the wallpaper's moving parts,
// many times a second) without making a new buffer every time: it keeps
// two, and draws into whichever the compositor has given back.
//
// Each buffer remembers what has changed since it was last filled, and
// only that is copied into it; and each commit tells the compositor only
// what changed, so it updates just those patches of its texture and of
// the screen. A frame where a little moved costs a little, all the way
// to the display. That's why, unlike Show, a chain keeps to one pixel
// layout: a buffer in another layout would make the compositor upload
// the whole screen as a new texture, thirty times a second.
type Chain struct {
	bufs   [2]*chainBuf
	next   int
	w, h   int
	damage []image.Rectangle // changed since the last commit
}

type chainBuf struct {
	buf    *wl.Buffer
	mem    []byte
	format uint32
	busy   bool              // the compositor has it
	stale  []image.Rectangle // what's changed since it was last filled
	filled bool              // filled at least once
}

// NewChain makes a chain of buffers w×h pixels.
func NewChain(pool0 *wl.Shm, w, h int) (*Chain, error) {
	c := &Chain{w: w, h: h}
	mu.Lock()
	format := uint32(formatARGB)
	if offers[pool0] {
		format = formatABGR // the image's own layout: copied straight
	}
	mu.Unlock()
	for i := range c.bufs {
		b, err := newChainBuf(pool0, w, h, format)
		if err != nil {
			c.Destroy()
			return nil, err
		}
		c.bufs[i] = b
	}
	return c, nil
}

func newChainBuf(pool0 *wl.Shm, w, h int, format uint32) (*chainBuf, error) {
	size := w * h * 4
	fd, err := unix.MemfdCreate("titanium-chain", unix.MFD_CLOEXEC)
	if err != nil {
		return nil, err
	}
	defer unix.Close(fd)
	if err := unix.Ftruncate(fd, int64(size)); err != nil {
		return nil, err
	}
	mem, err := unix.Mmap(fd, 0, size, unix.PROT_READ|unix.PROT_WRITE, unix.MAP_SHARED)
	if err != nil {
		return nil, err
	}
	pool, err := pool0.CreatePool(fd, int32(size))
	if err != nil {
		unix.Munmap(mem)
		return nil, err
	}
	buf, err := pool.CreateBuffer(0, int32(w), int32(h), int32(w*4), format)
	pool.Destroy()
	if err != nil {
		unix.Munmap(mem)
		return nil, err
	}
	b := &chainBuf{buf: buf, mem: mem, format: format}
	buf.SetReleaseHandler(func(wl.BufferReleaseEvent) { b.busy = false })
	return b, nil
}

// Fits says whether the chain's buffers are w×h pixels.
func (c *Chain) Fits(w, h int) bool { return c.w == w && c.h == h }

// Destroy lets the buffers go. Call it when the surface's size changes or
// it's no longer shown.
func (c *Chain) Destroy() {
	for i, b := range c.bufs {
		if b == nil {
			continue
		}
		b.buf.Destroy()
		unix.Munmap(b.mem)
		c.bufs[i] = nil
	}
}

// Present shows img's rectangle src (w×h, the chain's size) on a surface,
// shown at logical size lw×lh. dirty lists what changed in img since the
// last Present, in img's coordinates. It returns false, changing nothing
// on screen, when the compositor still has the buffer it would draw into:
// the changes are kept for next time.
func (c *Chain) Present(wls *wl.Surface, vp *wp.Viewport, img *image.RGBA, src image.Rectangle, dirty []image.Rectangle, lw, lh int, scale float64) bool {
	for _, r := range dirty {
		if r = r.Intersect(src).Sub(src.Min); !r.Empty() {
			c.damage = appendMerged(c.damage, r)
			for _, b := range c.bufs {
				if b != nil {
					b.stale = appendMerged(b.stale, r)
				}
			}
		}
	}
	b := c.bufs[c.next]
	if b == nil || b.busy {
		return false
	}
	if !b.filled {
		// Never filled: all of it, and the first commit shows all of it.
		b.stale = []image.Rectangle{image.Rect(0, 0, c.w, c.h)}
		c.damage = appendMerged(c.damage, b.stale[0])
		b.filled = true
	}
	for _, r := range b.stale {
		copyRect(b.mem, b.format, c.w, img, src.Min, r)
	}
	b.stale = b.stale[:0]
	b.busy = true
	c.next = 1 - c.next

	wls.Attach(b.buf, 0, 0)
	if vp != nil {
		vp.SetDestination(int32(lw), int32(lh))
	} else if scale == float64(int(scale)) {
		wls.SetBufferScale(int32(scale))
	}
	for _, r := range c.damage {
		wls.DamageBuffer(int32(r.Min.X), int32(r.Min.Y), int32(r.Dx()), int32(r.Dy()))
	}
	c.damage = c.damage[:0]
	if err := wls.Commit(); err != nil {
		log.Print(err)
	}
	return true
}

// appendMerged adds a rectangle to a list of what's changed, keeping the
// list short: past a handful, everything is one rectangle round it all.
func appendMerged(rs []image.Rectangle, r image.Rectangle) []image.Rectangle {
	for i, q := range rs {
		if r.In(q) {
			return rs
		}
		if q.In(r) {
			rs[i] = r
			return rs
		}
	}
	rs = append(rs, r)
	if len(rs) > 24 {
		u := rs[0]
		for _, q := range rs[1:] {
			u = u.Union(q)
		}
		rs = append(rs[:0], u)
	}
	return rs
}

// copyRect copies rectangle r of the chain's picture (img from origin o)
// into a buffer's memory, in its layout.
func copyRect(mem []byte, format uint32, w int, img *image.RGBA, o image.Point, r image.Rectangle) {
	for y := r.Min.Y; y < r.Max.Y; y++ {
		srow := img.Pix[img.PixOffset(o.X+r.Min.X, o.Y+y):]
		drow := mem[(y*w+r.Min.X)*4:]
		n := r.Dx() * 4
		if format == formatABGR {
			copy(drow[:n], srow[:n]) // R, G, B, A both
			continue
		}
		for i := 0; i < n; i += 4 { // B, G, R, A in memory
			drow[i], drow[i+1], drow[i+2], drow[i+3] = srow[i+2], srow[i+1], srow[i], srow[i+3]
		}
	}
}
