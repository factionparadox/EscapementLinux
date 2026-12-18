package main

import (
	"github.com/factionparadox/EscapementLinux/internal/titanium/draw"
	"github.com/factionparadox/EscapementLinux/internal/titanium/river"
)

// Floating windows, fullscreen, and moving and resizing with the pointer.
//
// Most windows sit on the plane. Some float over it instead, at a place on
// the screen rather than in a cell: dialogs (a window with a parent, such as
// a file picker or "save changes?") always start floating, over the window
// they belong to, and Super+Shift+Space floats any window or puts it back
// on the plane. Floating windows stay where they are on the screen while the
// plane scrolls under them.
//
// Super+F makes a window fullscreen (and so do programs, a video in Firefox
// say); the bar and the minimap go under it until it's back.
//
// Super with the left button drags a window; with the right button, resizes
// it. A window on the plane that's dragged starts floating, from where it
// was, so it doesn't jump.

// Linux's button codes (input-event-codes.h).
const (
	btnLeft  = 0x110
	btnRight = 0x111
)

// pointerOp is a drag in progress.
type pointerOp struct {
	active   bool
	released bool // the buttons are up: end it in the next manage step
	seat     *river.Seat
	id       uint32
	resize   bool
	x0, y0   int // where the window was when it started
	w0, h0   int // and how big
	dx, dy   int // how far the pointer has gone since
}

// focusedWindow is the window with the keyboard: a floating one if one is
// focused, otherwise the plane's.
func (t *Titanium) focusedWindow() *window {
	if w := t.windows[t.floatFocus]; w != nil && w.floating && !w.closed {
		return w
	}
	return t.windows[t.plane.Focused()]
}

// focusWindow gives a window the keyboard: a floating one is raised too.
func (t *Titanium) focusWindow(w *window) {
	if w.floating {
		t.floatFocus = w.id
		t.raise(w.id)
	} else {
		t.floatFocus = 0
		t.plane.Focus(w.id)
	}
	t.focusChanged = true
}

// raise puts a floating window on top of the others.
func (t *Titanium) raise(id uint32) {
	t.forgetFloat(id)
	t.floatOrder = append(t.floatOrder, id)
}

// forgetFloat takes a window out of the floating stack.
func (t *Titanium) forgetFloat(id uint32) {
	for i, f := range t.floatOrder {
		if f == id {
			t.floatOrder = append(t.floatOrder[:i], t.floatOrder[i+1:]...)
			return
		}
	}
}

// float takes a window off the plane, keeping the size and place it has on
// screen now (or, for a new window, its own size, centred once known).
func (t *Titanium) float(w *window, onScreen bool) {
	if w.floating {
		return
	}
	if onScreen {
		if c, ok := t.plane.CellOf(w.id); ok {
			x, y := t.layout.OnScreen(t.view, c)
			w.fx, w.fy, w.placed = x, y, true
		}
	}
	t.plane.Remove(w.id)
	w.floating = true
	t.focusWindow(w)
	t.statusChanged = true
}

// tile puts a floating window back on the plane, beside the focused one.
func (t *Titanium) tile(w *window) {
	if !w.floating {
		return
	}
	w.floating, w.placed = false, false
	t.forgetFloat(w.id)
	t.floatFocus = 0
	t.plane.Add(w.id)
	w.w.ProposeDimensions(int32(t.layout.Width(1)), int32(t.layout.CellH-draw.TitleHeight))
	t.focusChanged = true
}

// toggleFloat is Super+Shift+Space.
func (t *Titanium) toggleFloat() {
	w := t.focusedWindow()
	if w == nil {
		return
	}
	if w.floating {
		t.tile(w)
		return
	}
	// Floated from the plane, it's made no bigger than two thirds of the
	// screen, and centred, so the plane still shows around it.
	t.float(w, false)
	nw, nh := min(w.width, t.outW*2/3), min(w.height, t.outH*2/3)
	w.w.ProposeDimensions(int32(nw), int32(nh))
	w.fx, w.fy, w.placed = (t.outW-nw)/2, max(72, (t.outH-nh-draw.TitleHeight)/2), true
}

// placeFloating gives a new floating window its place once its size is
// known: centred over its parent if that's on screen, else on the screen,
// kept below the bar.
func (t *Titanium) placeFloating(w *window) {
	if w.placed || w.width <= 0 {
		return
	}
	cx, cy := t.outW/2, (t.outH+draw.TitleHeight)/2
	if p := t.windows[w.parent]; p != nil && !p.closed {
		if px, py, ok := t.onScreen(p); ok {
			cx, cy = px+p.width/2, py+p.height/2
		}
	}
	w.fx = cx - w.width/2
	w.fy = cy - (w.height+draw.TitleHeight)/2
	w.fx = max(0, min(w.fx, t.outW-w.width))
	w.fy = max(72, min(w.fy, t.outH-w.height-draw.TitleHeight)) // 72: under the bar
	w.placed = true
}

// onScreen is where a window's title bar starts on screen.
func (t *Titanium) onScreen(w *window) (x, y int, ok bool) {
	if w.floating {
		return w.fx, w.fy, w.placed
	}
	c, ok := t.plane.CellOf(w.id)
	if !ok {
		return 0, 0, false
	}
	x, y = t.layout.OnScreen(t.view, c)
	return x, y, true
}

// setFullscreen puts a window fullscreen on the one screen, or back.
func (t *Titanium) setFullscreen(w *window, on bool) {
	if w == nil || w.fullscreen == on || t.output == nil {
		return
	}
	w.fullscreen = on
	if on {
		if old := t.windows[t.fullscreen]; old != nil && old != w {
			t.setFullscreen(old, false)
		}
		w.w.Fullscreen(t.output)
		w.w.InformFullscreen()
		t.fullscreen = w.id
		t.focusWindow(w)
	} else {
		w.w.ExitFullscreen()
		w.w.InformNotFullscreen()
		if t.fullscreen == w.id {
			t.fullscreen = 0
		}
	}
	t.statusChanged = true
}

// startDrag begins moving (or resizing) the window under the pointer. It
// runs in a manage step.
func (t *Titanium) startDrag(s *river.Seat, resize bool) {
	w := t.windows[t.pointerWindow]
	if w == nil || w.closed || w.fullscreen || t.op.active {
		return
	}
	t.float(w, true)
	t.focusWindow(w)
	t.op = pointerOp{active: true, seat: s, id: w.id, resize: resize,
		x0: w.fx, y0: w.fy, w0: w.width, h0: w.height}
	if resize {
		w.w.InformResizeStart()
	}
	s.OpStartPointer()
}

// drag carries a drag on in a manage step: the window follows the pointer,
// or takes the size the pointer gives it; the buttons coming up end it.
func (t *Titanium) drag() {
	op := &t.op
	if !op.active {
		return
	}
	w := t.windows[op.id]
	if w == nil || w.closed {
		op.released = true
	} else if op.resize {
		w.w.ProposeDimensions(int32(max(op.w0+op.dx, 200)), int32(max(op.h0+op.dy, 120)))
	} else {
		w.fx, w.fy = op.x0+op.dx, max(0, op.y0+op.dy)
	}
	if op.released {
		if w != nil && !w.closed && op.resize {
			w.w.InformResizeEnd()
		}
		op.seat.OpEnd()
		*op = pointerOp{}
	}
}

// watchPointer follows which window the pointer is over, and a drag's
// progress.
func (t *Titanium) watchPointer(s *river.Seat) {
	s.SetPointerEnterHandler(func(e river.SeatPointerEnterEvent) {
		if e.Window != nil {
			t.pointerWindow = e.Window.ID()
		}
	})
	s.SetPointerLeaveHandler(func(river.SeatPointerLeaveEvent) { t.pointerWindow = 0 })
	s.SetOpDeltaHandler(func(e river.SeatOpDeltaEvent) { t.op.dx, t.op.dy = int(e.Dx), int(e.Dy) })
	s.SetOpReleaseHandler(func(river.SeatOpReleaseEvent) { t.op.released = true })
}

// bindPointer makes Super+left drag and Super+right resize, for a seat.
func (t *Titanium) bindPointer(s *seat) {
	for _, b := range []struct {
		button uint32
		resize bool
	}{{btnLeft, false}, {btnRight, true}} {
		b := b
		pb, err := s.s.GetPointerBinding(b.button, modSuper)
		if err != nil {
			continue
		}
		pb.SetPressedHandler(func(river.PointerBindingPressedEvent) {
			t.actions = append(t.actions, func() { t.startDrag(s.s, b.resize) })
			t.wm.ManageDirty()
		})
		pb.Enable()
	}
}
