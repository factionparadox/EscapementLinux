package jewel

// screen.go describes what's on screen, for a front end to draw: each
// pane's rows as cells (a character, what it is, and how it's marked), its
// status, the bottom bar, and any popup. The native window and the
// terminal draw the same Screen, each in its own way.

import (
	"fmt"
	"strings"
)

// Flags mark a cell.
type Flags uint16

const (
	FCursor   Flags = 1 << iota // the cursor is here (in the focused pane)
	FSelected                   // in the Visual selection
	FMatch                      // a search match
	FBand                       // on the cursor's line
	FError                      // under a problem
	FWarning                    // under a warning
	FFaint                      // a control character, shown as ^
)

// Cell is one column of a row.
type Cell struct {
	R     rune // 0 for the second column of a wide character
	Class Class
	Flags Flags
}

// Row is one line of a pane.
type Row struct {
	Num     string // the line number, as shown ("" past the end)
	Here    bool   // the cursor's line
	Mark    int    // a problem on the line: 1 error, 2 warning, 0 none
	Cells   []Cell // exactly as many as the pane's text is wide
	Beyond  bool   // past the end of the file
	Virtual string // a problem's message, shown after the text if there's room
}

// PaneStatus is the line under a pane.
type PaneStatus struct {
	Name, Path         string
	Modified, ReadOnly bool
	Lang               string
	Line, Col, Lines   int
	Errors, Warnings   int
}

// PaneView is one pane, ready to draw.
type PaneView struct {
	X, Y, W, H int // the text area, gutter included; the status row is Y+H
	Gutter     int
	Rows       []Row
	Focused    bool
	Status     PaneStatus
	// Where the cursor is in the text area (-1 when it isn't showing).
	CurRow, CurCol int
}

// Screen is everything to draw.
type Screen struct {
	W, H  int
	Panes []PaneView
	Rules [][3]int // x, y, height of the rules between side-by-side panes

	Tabs []Tab

	Mode     Mode
	Insert   bool // the cursor is a bar, between characters
	Hint     string
	Pending  string // keys of a command not yet complete
	Record   rune   // recording a macro into this register
	CmdKind  string
	CmdText  string
	CmdCur   int
	Msg      string
	MsgBad   bool
	Ask      *Question
	Palette  *Palette
	Comp     *Completion
	CompX    int // where the completion list hangs from (the word's start)
	CompY    int
	Hover    *Hover
	HoverX   int
	HoverY   int
	Problems int // in all open files
}

// Tab is an open file, for the strip along the top.
type Tab struct {
	Name     string
	Modified bool
	Current  bool
}

// Screen describes the screen as it is now.
func (e *Editor) Screen() *Screen {
	s := &Screen{W: e.W, H: e.H, Mode: e.Mode, Insert: e.Mode == Insert, Rules: e.Rules(),
		Msg: e.Msg, MsgBad: e.MsgBad, Ask: e.Ask, Palette: e.Palette, Record: e.recording}
	for _, d := range e.Docs {
		s.Tabs = append(s.Tabs, Tab{d.Name(), d.Modified(), d == e.Win.Doc})
		s.Problems += len(d.Diags())
	}
	for _, w := range e.Windows() {
		s.Panes = append(s.Panes, e.pane(w))
	}
	if e.Mode == Command {
		s.CmdKind, s.CmdText, s.CmdCur = e.CmdLine()
	}
	if len(e.pending) > 0 {
		s.Pending = strings.Join(e.pending, "")
	}
	s.Hint = e.hint()
	if c := e.Completion; c != nil {
		s.Comp = c
		s.CompX, s.CompY = e.cellOf(e.Win, c.From)
		s.CompY++
	}
	if h := e.Hover; h != nil {
		s.Hover = h
		s.HoverX, s.HoverY = e.cellOf(e.Win, h.At)
		s.HoverY++
	}
	return s
}

// cellOf is where a position in a pane's document is on the grid.
func (e *Editor) cellOf(w *Window, p Pos) (int, int) {
	vis := VisCol(w.Doc.Buf.Lines[p.Line], p.Col)
	if w.Wrap {
		segs := WrapLine(w.Doc.Buf.Lines[p.Line], w.TextWidth())
		return w.X + w.GutterWidth() + vis - segs[w.segOf(p)].Vis, w.Y + w.rowOf(p)
	}
	return w.X + w.GutterWidth() + vis - w.Left, w.Y + p.Line - w.Top
}

// hint is the bottom bar's help: how to get on in the mode Jewel's in.
func (e *Editor) hint() string {
	if len(e.pending) == 1 && e.pending[0] == " " {
		return LeaderHint
	}
	switch e.Mode {
	case Insert:
		return "Esc for commands · Ctrl+S saves · Ctrl+Q leaves · Ctrl+P finds a file · F1 keys"
	case Normal:
		return "i to type · : for commands · Space for the palette · Ctrl+S saves · Ctrl+Q leaves"
	case Visual, VisualLine:
		return "d deletes · y copies · c changes · > indents · Esc stops selecting"
	case Command:
		if e.cmdKind == ":" {
			return "Enter runs it · Tab completes · Up for earlier ones · Esc cancels"
		}
		return "Enter goes there · then n and N for the next and previous · Esc cancels"
	}
	return ""
}

// pane lays out one pane's rows.
func (e *Editor) pane(w *Window) PaneView {
	d := w.Doc
	b := d.Buf
	gw := w.GutterWidth()
	tw := w.TextWidth()
	v := PaneView{X: w.X, Y: w.Y, W: w.W, H: w.H, Gutter: gw, Focused: w == e.Win, CurRow: -1, CurCol: -1}
	v.Status = PaneStatus{Name: d.Name(), Path: ShortPath(d.Path), Modified: d.Modified(), ReadOnly: d.ReadOnly,
		Lang: d.HL.Lang.Name(), Line: w.Cur.Line + 1, Col: VisCol(b.Lines[w.Cur.Line], w.Cur.Col) + 1, Lines: len(b.Lines)}
	diags := d.Diags()
	for _, x := range diags {
		if x.Severity == 1 {
			v.Status.Errors++
		} else if x.Severity == 2 {
			v.Status.Warnings++
		}
	}
	// The selection, if this pane has the cursor and Jewel is in Visual mode.
	var selA, selB Pos
	sel := v.Focused && (e.Mode == Visual || e.Mode == VisualLine)
	if sel {
		selA, selB = order(w.Anchor, w.Cur)
		if e.Mode == VisualLine {
			selA, selB = Pos{selA.Line, 0}, Pos{selB.Line, 1 << 30}
		} else {
			selB = Pos{selB.Line, selB.Col + 1}
		}
	}
	// The rows: each line's (several, when it wraps), until the pane is
	// full; then blank rows past the end of the file.
	for l := w.Top; len(v.Rows) < w.H; l++ {
		if l >= len(b.Lines) {
			row := Row{Cells: make([]Cell, tw), Beyond: true}
			for i := range row.Cells {
				row.Cells[i] = Cell{R: ' '}
			}
			v.Rows = append(v.Rows, row)
			continue
		}
		segs := []Seg{{0, b.LineLen(l), w.Left}}
		if w.Wrap {
			segs = WrapLine(b.Lines[l], tw)
		}
		for k, sg := range segs {
			if len(v.Rows) >= w.H {
				break
			}
			row := e.renderRow(w, &v, l, sg, k == len(segs)-1, diags, sel, selA, selB)
			if k > 0 {
				row.Num, row.Mark, row.Virtual = "", 0, ""
			} else if k < len(segs)-1 {
				row.Virtual = "" // the note goes after the line's last row
			}
			if k > 0 && len(segs) > 1 && row.Mark == 0 {
				row.Virtual = ""
			}
			v.Rows = append(v.Rows, row)
		}
	}
	// A note for a wrapped line moves to its last row.
	return v
}

// renderRow lays out one row of a pane: line l's characters in sg (from
// its screen column sg.Vis), marked for the cursor, selection, matches and
// problems.
func (e *Editor) renderRow(w *Window, v *PaneView, l int, sg Seg, lastSeg bool, diags []Diag, sel bool, selA, selB Pos) Row {
	d := w.Doc
	b := d.Buf
	tw := w.TextWidth()
	row := Row{Cells: make([]Cell, tw)}
	for i := range row.Cells {
		row.Cells[i] = Cell{R: ' '}
	}
	row.Here = l == w.Cur.Line
	switch {
	case e.Relative && !row.Here:
		row.Num = fmt.Sprint(abs(l - w.Cur.Line))
	case e.Number || e.Relative:
		row.Num = fmt.Sprint(l + 1)
	}
	if x, ok := d.DiagAt(l); ok {
		row.Mark = min(x.Severity, 2)
		row.Virtual = x.Msg
	}
	line := []rune(b.Lines[l])
	cls := d.HL.Line(b, l)
	matches := e.Matches(d, l)
	inMatch := func(c int) bool {
		for _, m := range matches {
			if c >= m[0] && c < m[1] {
				return true
			}
		}
		return false
	}
	under := func(c int) Flags {
		for _, x := range diags {
			if x.Line > l || x.EndLine < l {
				continue
			}
			a, z := 0, len(line)
			if x.Line == l {
				a = x.Col
			}
			if x.EndLine == l {
				z = x.EndCol
			}
			if z <= a { // a point: mark the character there
				z = a + 1
			}
			if c >= a && c < z {
				if x.Severity == 1 {
					return FError
				}
				return FWarning
			}
		}
		return 0
	}
	left := sg.Vis
	col := VisCol(b.Lines[l], sg.From) // screen column in the line
	for i := sg.From; i < sg.To && i < len(line); i++ {
		ch := line[i]
		cw := CellWidth(ch, col)
		for k := 0; k < cw; k++ {
			at := col + k - left
			if at < 0 || at >= tw {
				continue
			}
			c := Cell{R: ch, Class: cls[i]}
			switch {
			case ch == '\t':
				c.R = ' '
			case ch < 32 || ch == 0x7f:
				c.R, c.Flags = '^', FFaint
			case k > 0:
				c.R = 0 // the second column of a wide character
			}
			if row.Here {
				c.Flags |= FBand
			}
			p := Pos{l, i}
			if sel && !p.Before(selA) && p.Before(selB) {
				c.Flags |= FSelected
			}
			if inMatch(i) {
				c.Flags |= FMatch
			}
			c.Flags |= under(i)
			row.Cells[at] = c
		}
		col += cw
		if col-left >= tw && !w.Wrap {
			break
		}
	}
	// Past the line's end: the band, and the selection's newline.
	endAt := col - left
	for at := max(0, endAt); at < tw; at++ {
		if row.Here {
			row.Cells[at].Flags |= FBand
		}
	}
	if lastSeg && sel && endAt >= 0 && endAt < tw {
		if p := (Pos{l, len(line)}); !p.Before(selA) && p.Before(selB) {
			row.Cells[endAt].Flags |= FSelected
		}
	}
	// The cursor, if it's on this row.
	if row.Here && v.Focused {
		inSeg := w.Cur.Col >= sg.From && (w.Cur.Col < sg.To || lastSeg)
		if inSeg {
			cc := VisCol(b.Lines[l], w.Cur.Col) - left
			if cc >= 0 && cc < tw {
				v.CurRow, v.CurCol = len(v.Rows), cc
				if e.Mode != Command && e.Palette == nil {
					row.Cells[cc].Flags |= FCursor
				}
			}
		}
	}
	return row
}
