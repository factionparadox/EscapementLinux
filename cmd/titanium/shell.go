package main

import (
	"image"
	"log"

	"golang.org/x/sys/unix"

	"github.com/factionparadox/EscapementLinux/internal/titanium/draw"
	"github.com/factionparadox/EscapementLinux/internal/titanium/river"
	"github.com/factionparadox/EscapementLinux/internal/titanium/wl"
)

// shell is everything titanium draws itself: the plane's background
// under the windows, and the bar and minimap over them. Each is a river
// shell surface (a surface only the window manager can make, placed in
// river's render list like a window), filled from an image in a shared
// memory buffer.
type shell struct {
	background, bar, minimap *surface
	bgW, bgH                 int // the size the background was drawn at
}

func newShell(t *Titanium) *shell {
	return &shell{
		background: newSurface(t),
		bar:        newSurface(t),
		minimap:    newSurface(t),
	}
}

// update redraws what changed and places everything. It runs in a render
// step, where shell surfaces may be moved.
func (s *shell) update(t *Titanium, status bool) {
	if s.bgW != t.outW || s.bgH != t.outH {
		bg := draw.NewCanvas(t.outW, t.outH, 1, t.fonts)
		bg.Rect(0, 0, float64(t.outW), float64(t.outH), draw.Plane)
		s.background.paint(t, bg.RGBA)
		s.bgW, s.bgH = t.outW, t.outH
		status = true
	}
	s.background.node.SetPosition(0, 0)
	s.background.node.PlaceBottom()

	if status || s.bar.buf == nil {
		s.bar.paint(t, draw.Bar(t.outW, 1, t.fonts, t.barState()).RGBA)
		s.minimap.paint(t, draw.Minimap(1, t.fonts, t.mapState()).RGBA)
	}
	s.bar.node.SetPosition(draw.BarInset, draw.BarTop)
	s.bar.node.PlaceTop()
	mh := s.minimap.h
	s.minimap.node.SetPosition(int32(t.outW-draw.MinimapMargin-draw.MinimapWidth), int32(t.outH-draw.MinimapMargin-mh))
	s.minimap.node.PlaceTop()
}

// mapState is the minimap's view of the plane.
func (t *Titanium) mapState() draw.MapState {
	st := draw.MapState{
		Cols:     t.plane.RowWidth,
		Rows:     min(max(t.plane.Rows()+1, 3), 6), // the rows in use, and one to grow into
		Labels:   map[[2]int]string{},
		OnScreen: map[[2]int]bool{},
	}
	for _, p := range t.plane.Windows() {
		if w := t.windows[p.ID]; w != nil {
			st.Labels[[2]int{p.Cell.Col, p.Cell.Row}] = draw.AppName(w.appID)
		}
		st.Windows++
	}
	if c, ok := t.plane.CellOf(t.plane.Focused()); ok {
		st.Focus, st.HasFocus = [2]int{c.Col, c.Row}, true
	}
	if t.layout.CellW > 0 {
		first := t.view.X / (t.layout.CellW + t.layout.Gap)
		row := t.view.Y / (t.layout.CellH + t.layout.Gap)
		for col := first; col < first+t.layout.PerScreen; col++ {
			st.OnScreen[[2]int{col, row}] = true
		}
	}
	return st
}

// surface is one shell surface and the buffer showing on it.
type surface struct {
	wls   *wl.Surface
	shell *river.ShellSurface
	node  *river.Node
	buf   *wl.Buffer
	w, h  int
}

func newSurface(t *Titanium) *surface {
	s := &surface{}
	var err error
	if s.wls, err = t.compositor.CreateSurface(); err != nil {
		log.Fatal(err)
	}
	if s.shell, err = t.wm.GetShellSurface(s.wls); err != nil {
		log.Fatal(err)
	}
	if s.node, err = s.shell.GetNode(); err != nil {
		log.Fatal(err)
	}
	return s
}

// paint shows an image on the shell surface, in step with this render.
func (s *surface) paint(t *Titanium, img *image.RGBA) {
	buf := t.showBuffer(s.wls, img, func() { s.shell.SyncNextCommit() })
	if buf == nil {
		return
	}
	s.buf, s.w, s.h = buf, img.Bounds().Dx(), img.Bounds().Dy()
}

// showBuffer copies an image into a new shared memory buffer (in the
// little-endian ARGB8888 layout every compositor takes, which is B, G, R, A
// in memory; the image is already premultiplied, as Wayland wants),
// attaches it to a surface and commits. sync runs just before the commit,
// to tie the commit to the current render step.
func (t *Titanium) showBuffer(wls *wl.Surface, img *image.RGBA, sync func()) *wl.Buffer {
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

	pool, err := t.shm.CreatePool(fd, int32(size))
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
	wls.DamageBuffer(0, 0, int32(w), int32(h))
	sync()
	wls.Commit()
	return buf
}
