package jewel

// layout.go is the panes: each is a view onto a document, with its own
// cursor and scroll, and they're arranged as a tree of splits, as in
// Neovim. :sp puts a new pane below, :vs beside; Ctrl+W then moves among
// them.
//
// Sizes are in cells: a fixed-width grid that both the terminal and the
// native window draw on. A pane is its text plus one status row under it,
// and panes side by side have a one-column rule between them.

import "unicode/utf8"

// Window is a pane: a document, and where in it this pane is looking.
type Window struct {
	Doc       *Doc
	Cur       Pos
	Want      int // the screen column up and down aim for
	Top, Left int // the first line and screen column showing

	// Where it is on the grid, from the last layout: X, Y, W are the
	// text area (gutter included); H is the text rows (the status row is
	// the one after).
	X, Y, W, H int

	// The start of a Visual selection (the cursor is the other end).
	Anchor Pos

	// Wrap shows long lines over several rows, broken between words,
	// rather than scrolling sideways (:set nowrap turns it off).
	Wrap bool
}

// node is a pane, or a split holding two or more side by side (across) or
// one above the other.
type node struct {
	win    *Window
	across bool // children side by side (:vs); otherwise stacked (:sp)
	kids   []*node
	parent *node
}

// leaves is every pane under n, in order.
func (n *node) leaves() []*Window {
	if n.win != nil {
		return []*Window{n.win}
	}
	var out []*Window
	for _, k := range n.kids {
		out = append(out, k.leaves()...)
	}
	return out
}

// find is the node holding w.
func (n *node) find(w *Window) *node {
	if n.win == w {
		return n
	}
	for _, k := range n.kids {
		if f := k.find(w); f != nil {
			return f
		}
	}
	return nil
}

// layout gives each pane under n its place in the rectangle (x, y, w, h)
// of the grid. Splits share their space equally.
func (n *node) layout(x, y, w, h int) {
	if n.win != nil {
		n.win.X, n.win.Y, n.win.W, n.win.H = x, y, max(1, w), max(1, h-1)
		return
	}
	k := len(n.kids)
	if n.across {
		// k panes and k-1 one-column rules between them.
		avail := w - (k - 1)
		at := x
		for i, kid := range n.kids {
			cw := avail / k
			if i < avail%k {
				cw++
			}
			kid.layout(at, y, cw, h)
			at += cw + 1
		}
		return
	}
	at := y
	for i, kid := range n.kids {
		ch := h / k
		if i < h%k {
			ch++
		}
		kid.layout(x, at, w, ch)
		at += ch
	}
}

// rules is where the one-column rules between side-by-side panes go:
// (x, y, height) for each.
func (n *node) rules(out *[][3]int) {
	if n.win != nil {
		return
	}
	if n.across {
		for _, k := range n.kids[:len(n.kids)-1] {
			x, y, _, h := k.box()
			*out = append(*out, [3]int{x + k.width(), y, h})
		}
	}
	for _, k := range n.kids {
		k.rules(out)
	}
}

// box is the rectangle n covers (status rows included).
func (n *node) box() (x, y, w, h int) {
	ls := n.leaves()
	x, y = ls[0].X, ls[0].Y
	x2, y2 := x, y
	for _, l := range ls {
		x, y = min(x, l.X), min(y, l.Y)
		x2, y2 = max(x2, l.X+l.W), max(y2, l.Y+l.H+1)
	}
	return x, y, x2 - x, y2 - y
}

func (n *node) width() int { _, _, w, _ := n.box(); return w }

// split puts nw beside (across) or below w, sharing w's space.
func (n *node) split(w, nw *Window, across bool) {
	at := n.find(w)
	if at == nil {
		return
	}
	p := at.parent
	if p != nil && p.across == across {
		// Same direction as the split it's in: one more child there,
		// right after w.
		for i, k := range p.kids {
			if k == at {
				nn := &node{win: nw, parent: p}
				p.kids = append(p.kids[:i+1], append([]*node{nn}, p.kids[i+1:]...)...)
				return
			}
		}
	}
	// Otherwise w's place becomes a split of w and nw.
	old := &node{win: w, parent: at}
	nn := &node{win: nw, parent: at}
	at.win, at.across, at.kids = nil, across, []*node{old, nn}
}

// remove takes w's pane away; its space goes to its neighbours. It
// returns false for the last pane, which can't be removed.
func (n *node) remove(w *Window) bool {
	at := n.find(w)
	if at == nil || at.parent == nil {
		return false
	}
	p := at.parent
	for i, k := range p.kids {
		if k == at {
			p.kids = append(p.kids[:i], p.kids[i+1:]...)
			break
		}
	}
	if len(p.kids) == 1 {
		// A split of one is just that one.
		only := p.kids[0]
		p.win, p.across, p.kids = only.win, only.across, only.kids
		for _, k := range p.kids {
			k.parent = p
		}
	}
	return true
}

// ── Scrolling ────────────────────────────────────────────────────────────

// TabWidth is how many columns a tab takes on screen.
const TabWidth = 4

// GutterWidth is the line numbers' column in a pane: the numbers, a
// space, and a column for marks.
func (w *Window) GutterWidth() int {
	return max(3, len(itoa(len(w.Doc.Buf.Lines)))) + 2
}

// TextWidth is how many columns of text fit beside the gutter.
func (w *Window) TextWidth() int { return max(1, w.W-w.GutterWidth()) }

// Show scrolls so the cursor is on screen, keeping a few rows above and
// below it in view where it can (Neovim's scrolloff).
func (w *Window) Show() {
	const off = 3
	rows, tw := w.H, w.TextWidth()
	o := min(off, (rows-1)/2)
	b := w.Doc.Buf
	if !w.Wrap {
		if w.Cur.Line < w.Top+o {
			w.Top = max(0, w.Cur.Line-o)
		}
		if w.Cur.Line > w.Top+rows-1-o {
			w.Top = w.Cur.Line - rows + 1 + o
		}
		w.Top = max(0, min(w.Top, len(b.Lines)-1))
		v := VisCol(b.Lines[w.Cur.Line], w.Cur.Col)
		switch {
		case v < w.Left:
			w.Left = max(0, v-tw/4)
		case v >= w.Left+tw:
			w.Left = v - tw + tw/4 + 1
		}
		return
	}
	// Wrapped: count rows, not lines. Above: the cursor's line, less a
	// few lines of margin, is the top.
	w.Left = 0
	if w.Cur.Line < w.Top {
		w.Top = w.Cur.Line
	}
	// Above: up until there are a few rows above the cursor (or the top).
	for w.Top > 0 && w.rowOf(w.Cur) < o {
		w.Top--
	}
	// Below: move the top down until the cursor's row, and a few rows
	// after it, fit.
	for w.Top < w.Cur.Line {
		r := w.rowOf(w.Cur)
		after := 0
		for l := w.Cur.Line; l < len(b.Lines) && after <= o; l++ {
			n := len(WrapLine(b.Lines[l], tw))
			if l == w.Cur.Line {
				n -= w.segOf(w.Cur) + 1
			}
			after += n
		}
		if r+min(o, after) < rows {
			break
		}
		w.Top++
	}
}

// rowOf is how many rows down from the top of the pane p is shown, when
// wrapping.
func (w *Window) rowOf(p Pos) int {
	tw := w.TextWidth()
	r := 0
	for l := w.Top; l < p.Line && l < len(w.Doc.Buf.Lines); l++ {
		r += len(WrapLine(w.Doc.Buf.Lines[l], tw))
	}
	return r + w.segOf(p)
}

// segOf is which of its line's rows p is on, when wrapping.
func (w *Window) segOf(p Pos) int {
	segs := WrapLine(w.Doc.Buf.Lines[p.Line], w.TextWidth())
	for i, sg := range segs {
		if p.Col < sg.To || i == len(segs)-1 {
			return i
		}
	}
	return 0
}

// Seg is one row of a wrapped line: characters From to To (not included),
// and the screen column the row starts at.
type Seg struct{ From, To, Vis int }

// WrapLine breaks a line into rows at most width columns wide, between
// words where it can. An empty line is one row.
func WrapLine(s string, width int) []Seg {
	r := []rune(s)
	if width < 2 {
		return []Seg{{0, len(r), 0}}
	}
	var out []Seg
	from, fromVis, v, space := 0, 0, 0, -1
	for i := 0; i < len(r); i++ {
		cw := CellWidth(r[i], v)
		if v+cw-fromVis > width && i > from {
			// Break after the last space in the row, or here if none.
			cut := i
			if space > from {
				cut = space + 1
			}
			out = append(out, Seg{from, cut, fromVis})
			fromVis = VisCol(s, cut)
			from, space = cut, -1
			v = fromVis
			i = cut - 1
			continue
		}
		if r[i] == ' ' || r[i] == '\t' {
			space = i
		}
		v += cw
	}
	return append(out, Seg{from, len(r), fromVis})
}

// ── Screen columns ───────────────────────────────────────────────────────

// VisCol is the screen column of character col in a line, with tabs
// taking it to the next tab stop and wide characters two columns.
func VisCol(line string, col int) int {
	v, i := 0, 0
	for _, r := range line {
		if i == col {
			break
		}
		v += CellWidth(r, v)
		i++
	}
	return v
}

// ColAt is the character at (or just before) screen column vis.
func ColAt(line string, vis int) int {
	v, i := 0, 0
	for _, r := range line {
		w := CellWidth(r, v)
		if v+w > vis {
			return i
		}
		v += w
		i++
	}
	return i
}

// CellWidth is how many columns r takes when it starts at column v.
func CellWidth(r rune, v int) int {
	switch {
	case r == '\t':
		return TabWidth - v%TabWidth
	case r < 32 || r == 0x7f:
		return 1 // shown as a faint ^
	}
	return runeWidth(r)
}

// runeWidth is 2 for wide characters (CJK, most emoji), else 1.
func runeWidth(r rune) int {
	switch {
	case r >= 0x1100 && (r <= 0x115f || r == 0x2329 || r == 0x232a ||
		(r >= 0x2e80 && r <= 0xa4cf && r != 0x303f) || (r >= 0xac00 && r <= 0xd7a3) ||
		(r >= 0xf900 && r <= 0xfaff) || (r >= 0xfe30 && r <= 0xfe6f) || (r >= 0xff00 && r <= 0xff60) ||
		(r >= 0xffe0 && r <= 0xffe6) || (r >= 0x1f300 && r <= 0x1f64f) || (r >= 0x1f900 && r <= 0x1f9ff) ||
		(r >= 0x20000 && r <= 0x3fffd)):
		return 2
	}
	return 1
}

// itoa is strconv.Itoa without the import, for widths.
func itoa(n int) string {
	if n == 0 {
		return "0"
	}
	var b [20]byte
	i := len(b)
	for n > 0 {
		i--
		b[i] = byte('0' + n%10)
		n /= 10
	}
	return string(b[i:])
}

// lineLen is a line's length in characters.
func lineLen(s string) int { return utf8.RuneCountInString(s) }
