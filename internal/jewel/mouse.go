package jewel

// mouse.go is the mouse, for both front ends, in grid cells: a click puts
// the cursor there (and moves to that pane), a double click selects the
// word, dragging selects (in Visual mode), and the wheel scrolls the pane
// under the pointer.

// MouseKind is what the mouse did.
type MouseKind int

const (
	Press MouseKind = iota
	DoublePress
	Drag
	Release
	WheelUp
	WheelDown
)

// Mouse handles the mouse at grid cell (x, y).
func (e *Editor) Mouse(kind MouseKind, x, y int) {
	if e.Palette != nil || e.Ask != nil || e.Mode == Command {
		return
	}
	w := e.winAt(x, y)
	if w == nil {
		return
	}
	switch kind {
	case WheelUp, WheelDown:
		step := 3
		if kind == WheelUp {
			step = -3
		}
		w.Top = max(0, min(len(w.Doc.Buf.Lines)-1, w.Top+step))
		// The cursor stays on screen, as in Vim.
		if w.Cur.Line < w.Top {
			w.Cur.Line = w.Top
		} else if w.Cur.Line > w.Top+w.H-1 {
			w.Cur.Line = w.Top + w.H - 1
		}
		w.Cur = w.Doc.Buf.Clamp(w.Cur)
		if w == e.Win {
			e.clampNormal()
		}
		return
	}
	row := y - w.Y
	if row >= w.H {
		return // the status row
	}
	p, vis := w.posAt(max(0, row), max(0, x-w.X-w.GutterWidth()))
	e.Completion, e.Hover = nil, nil
	switch kind {
	case Press:
		if w != e.Win && e.Mode != Insert {
			e.Mode = Normal
		}
		e.Win = w
		if e.Mode == Visual || e.Mode == VisualLine {
			e.Mode = Normal
		}
		w.Cur = w.Doc.Buf.Clamp(p)
		w.Anchor = w.Cur
		w.Want = vis
		w.Doc.Hist.Break()
		e.clampNormal()
	case DoublePress:
		e.Win = w
		w.Cur = p
		if a, b, _, ok := e.textObject("iw", 1); ok && a != b {
			w.Anchor, w.Cur = a, w.Doc.Buf.Left(b)
			e.Mode = Visual
		}
	case Drag:
		if w != e.Win {
			return
		}
		if p != w.Anchor && e.Mode != Visual && e.Mode != VisualLine {
			if e.Mode == Insert {
				e.endChange()
			}
			e.Mode = Visual
		}
		w.Cur = w.Doc.Buf.Clamp(p)
	}
	w.Show()
}

// posAt is the text position at a row and column of a pane's text (the
// gutter left out), and its screen column in the line.
func (w *Window) posAt(row, col int) (Pos, int) {
	b := w.Doc.Buf
	if !w.Wrap {
		l := min(w.Top+row, len(b.Lines)-1)
		vis := col + w.Left
		return Pos{l, ColAt(b.Lines[l], vis)}, vis
	}
	r := 0
	for l := w.Top; l < len(b.Lines); l++ {
		segs := WrapLine(b.Lines[l], w.TextWidth())
		if row < r+len(segs) {
			sg := segs[row-r]
			vis := sg.Vis + col
			c := ColAt(b.Lines[l], vis)
			if c > sg.To || (c == sg.To && sg.To < b.LineLen(l)) {
				c = max(sg.From, sg.To-1)
			}
			return Pos{l, c}, vis
		}
		r += len(segs)
	}
	last := len(b.Lines) - 1
	return Pos{last, b.LineLen(last)}, 0
}

// winAt is the pane at a grid cell (its status row included).
func (e *Editor) winAt(x, y int) *Window {
	for _, w := range e.Windows() {
		if x >= w.X && x < w.X+w.W && y >= w.Y && y <= w.Y+w.H {
			return w
		}
	}
	return nil
}

// ShowDoc shows the ith open file in the current pane (a click on its tab).
func (e *Editor) ShowDoc(i int) {
	if i >= 0 && i < len(e.Docs) {
		e.show(e.Docs[i])
	}
}

// Title is the window's title: the file, and whether it has unsaved
// changes.
func (e *Editor) Title() string {
	d := e.Win.Doc
	t := d.Name()
	if d.Modified() {
		t += ", changed" // in words: the title's typeface has no ■
	}
	return t + " · Jewel"
}
