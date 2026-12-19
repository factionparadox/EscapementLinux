package jewel

// termview.go draws the same Screen in a terminal, for when there's no
// desktop: the console (Ctrl+Alt+F2), ssh, or the installer's console
// fallback. It's the same editor with the same keys; only the drawing
// differs: a row of open files at the top, the panes, and the bar.

import (
	"strings"

	"github.com/charmbracelet/lipgloss"
	"github.com/charmbracelet/x/ansi"
)

// TermView draws the screen for a terminal w×h characters. The panes'
// grid is h-2 rows: one above for the files, one below for the bar.
func TermView(s *Screen, w, h int) string {
	lines := make([]string, 0, h)
	lines = append(lines, termTabs(s, w))
	grid := make([]string, s.H)
	segs := make([][]seg, s.H)
	for _, p := range s.Panes {
		for r, row := range p.Rows {
			segs[p.Y+r] = append(segs[p.Y+r], seg{p.X, termRow(p, row, s)})
		}
		segs[p.Y+p.H] = append(segs[p.Y+p.H], seg{p.X, termStatus(p)})
	}
	for _, r := range s.Rules {
		for y := r[1]; y < r[1]+r[2] && y < len(segs); y++ {
			segs[y] = append(segs[y], seg{r[0], st.rule.Render("│")})
		}
	}
	for y := range grid {
		grid[y] = join(segs[y], s.W)
	}
	if s.Comp != nil {
		termCompletion(grid, s)
	}
	if s.Hover != nil {
		termHover(grid, s)
	}
	if s.Palette != nil {
		termPalette(grid, s)
	}
	for _, g := range grid {
		lines = append(lines, pad(g, w))
	}
	lines = append(lines, termBar(s, w))
	for len(lines) < h {
		lines = append(lines, blank(w))
	}
	return strings.Join(lines[:h], "\n")
}

// seg is a piece of a grid row, starting at column x.
type seg struct {
	x int
	s string
}

// join puts a row's pieces in order, with blanks between.
func join(segs []seg, w int) string {
	for i := 1; i < len(segs); i++ {
		for j := i; j > 0 && segs[j].x < segs[j-1].x; j-- {
			segs[j], segs[j-1] = segs[j-1], segs[j]
		}
	}
	var b strings.Builder
	at := 0
	for _, sg := range segs {
		if sg.x > at {
			b.WriteString(blank(sg.x - at))
			at = sg.x
		}
		b.WriteString(sg.s)
		at += lipgloss.Width(sg.s)
	}
	if at < w {
		b.WriteString(blank(w - at))
	}
	return b.String()
}

// pad fills a line out to w columns, or cuts it to w.
func pad(s string, w int) string {
	n := lipgloss.Width(s)
	if n > w {
		return ansi.Truncate(s, w, "")
	}
	return s + blank(w-n)
}

// blank is n columns of the background.
func blank(n int) string {
	if n <= 0 {
		return ""
	}
	return st.text.Render(strings.Repeat(" ", n))
}

// termTabs is the top row: Jewel, then the files open.
func termTabs(s *Screen, w int) string {
	out := st.cursor.Render("■") + blank(1) + st.title.Render("Jewel") + blank(3)
	for _, t := range s.Tabs {
		if t.Current {
			out += st.title.Underline(true).Render(t.Name)
		} else {
			out += st.titleDim.Render(t.Name)
		}
		if t.Modified {
			out += st.statusBad.Render(" ■")
		}
		out += blank(3)
	}
	return pad(out, w)
}

// termRow draws one row of a pane: the gutter, then the text.
func termRow(p PaneView, row Row, s *Screen) string {
	var b strings.Builder
	// The gutter: a mark for a problem, then the number.
	mark := blank(1)
	switch row.Mark {
	case 1:
		mark = st.gutterBad.Render("■")
	case 2:
		mark = st.gutter.Render("■")
	}
	b.WriteString(mark)
	num := row.Num
	numStyle := st.gutter
	if row.Here {
		numStyle = st.gutterHere
	}
	b.WriteString(numStyle.Render(strings.Repeat(" ", max(0, p.Gutter-2-len(num))) + num + " "))
	// The text, a run of same-styled cells at a time.
	var run strings.Builder
	var runStyle lipgloss.Style
	runKey := -1
	flush := func() {
		if run.Len() > 0 {
			b.WriteString(runStyle.Render(run.String()))
			run.Reset()
		}
	}
	last := -1
	for i, c := range row.Cells {
		if c.R == 0 {
			continue // the second half of a wide character
		}
		if c.R != ' ' {
			last = i
		}
		style := classStyle(c.Class)
		key := int(c.Class)
		switch {
		case c.Flags&FCursor != 0 && p.Focused && s.Palette == nil:
			style, key = st.cursor, 100
			if s.Insert {
				style, key = st.cursor.Underline(true), 101
			}
		case c.Flags&FSelected != 0:
			style, key = style.Background(marked), key+20
		case c.Flags&FMatch != 0:
			style, key = style.Background(marked).Underline(true), key+30
		case c.Flags&FBand != 0 && p.Focused:
			style, key = style.Background(band), key+40
		}
		if c.Flags&(FError|FWarning) != 0 && key < 100 {
			style, key = style.Underline(true), key+50
			if c.Flags&FError != 0 {
				style, key = style.Foreground(red), key+60
			}
		}
		if c.Flags&FFaint != 0 {
			style, key = style.Foreground(faint), key+70
		}
		if key != runKey {
			flush()
			runStyle, runKey = style, key
		}
		run.WriteRune(c.R)
	}
	flush()
	out := b.String()
	// A problem's message after the text, if there's room.
	if row.Virtual != "" {
		at := p.Gutter + last + 3
		room := p.W - at - 1
		if room > 10 {
			style := st.gutter
			if row.Mark == 1 {
				style = st.statusBad
			}
			out = ansi.Truncate(out, at, "") + style.Render(truncate("■ "+row.Virtual, room))
			out = pad(out, p.W)
		}
	}
	return out
}

// truncate cuts plain text to w columns, ending with … when cut.
func truncate(s string, w int) string {
	if lipgloss.Width(s) <= w {
		return s
	}
	return ansi.Truncate(s, max(0, w), "…")
}

// termStatus is the row under a pane.
func termStatus(p PaneView) string {
	t := p.Status
	name := st.titleDim.Render(" " + t.Name)
	if p.Focused {
		name = st.title.Render(" " + t.Name)
	}
	left := name
	if t.Modified {
		left += st.statusBad.Render(" ■ changed")
	} else if t.ReadOnly {
		left += st.titleDim.Render(" read-only")
	}
	right := t.Lang + "  " + itoa(t.Line) + ":" + itoa(t.Col) + " "
	if n := t.Errors + t.Warnings; n > 0 {
		right = plural(n, "problem") + "  " + right
	}
	gap := p.W - lipgloss.Width(left) - lipgloss.Width(right)
	style := st.status.Reverse(p.Focused)
	if gap < 1 {
		return pad(style.Render(ansi.Strip(left)), p.W)
	}
	return style.Render(ansi.Strip(left) + strings.Repeat(" ", gap) + right)
}

// termBar is the bottom row: the mode, then the command line, a
// question, a message or the hint.
func termBar(s *Screen, w int) string {
	mode := " " + strings.ToUpper(s.Mode.Name()) + " "
	out := st.key.Render(mode)
	if s.Mode == Insert {
		out = st.cursor.Bold(true).Render(mode)
	}
	out += blank(1)
	switch {
	case s.CmdKind != "":
		r := []rune(s.CmdText)
		cur := min(s.CmdCur, len(r))
		after := " "
		rest := ""
		if cur < len(r) {
			after, rest = string(r[cur]), string(r[cur+1:])
		}
		out += st.prompt.Render(s.CmdKind) + st.text.Render(string(r[:cur])) + st.cursor.Render(after) + st.text.Render(rest)
	case s.Ask != nil:
		out += st.prompt.Render(s.Ask.Text) + blank(2)
		for _, k := range s.Ask.Keys {
			out += st.key.Render(" "+k[0]+" ") + blank(1) + st.keyLabel.Render(k[1]) + blank(2)
		}
	case s.Msg != "":
		if s.MsgBad {
			out += st.statusBad.Render(truncate(s.Msg, w-lipgloss.Width(out)))
		} else {
			out += st.text.Render(truncate(s.Msg, w-lipgloss.Width(out)))
		}
	default:
		out += st.status.Render(truncate(s.Hint, w-lipgloss.Width(out)))
	}
	right := ""
	if s.Pending != "" && s.Pending != " " {
		right = st.title.Render(s.Pending) + blank(1)
	}
	if s.Record != 0 {
		right += st.statusBad.Render("recording into "+string(s.Record)) + blank(1)
	}
	if gap := w - lipgloss.Width(out) - lipgloss.Width(right); gap > 0 {
		return out + blank(gap) + right
	}
	return pad(out, w)
}

// overlay puts s over a grid row from column x.
func overlay(line string, x int, s string) string {
	return ansi.Truncate(line, x, "") + s + ansi.TruncateLeft(line, x+lipgloss.Width(s), "")
}

// termCompletion draws the suggestions under the word being completed.
func termCompletion(grid []string, s *Screen) {
	c := s.Comp
	n := min(len(c.Items), 8)
	top := 0
	if c.Sel >= n {
		top = c.Sel - n + 1
	}
	width := 0
	for _, it := range c.Items[top : top+n] {
		width = max(width, lipgloss.Width(it.Label)+2+min(30, lipgloss.Width(it.Detail)))
	}
	width = min(width+2, s.W)
	y := s.CompY
	if y+n > len(grid) {
		y = max(0, s.CompY-1-n)
	}
	x := max(0, min(s.CompX, s.W-width))
	for i := 0; i < n && y+i < len(grid); i++ {
		it := c.Items[top+i]
		line := " " + it.Label
		if it.Detail != "" {
			line += "  " + truncate(it.Detail, width-lipgloss.Width(line)-3)
		}
		style := st.key.Bold(false)
		if top+i == c.Sel {
			style = st.cursor
		}
		grid[y+i] = overlay(grid[y+i], x, style.Render(truncate(line, width)+strings.Repeat(" ", max(0, width-lipgloss.Width(line)))))
	}
}

// termHover draws K's note under the cursor.
func termHover(grid []string, s *Screen) {
	h := s.Hover
	width := 0
	for _, l := range h.Lines {
		width = max(width, lipgloss.Width(l)+2)
	}
	width = min(width, s.W)
	y := s.HoverY
	if y+len(h.Lines) > len(grid) {
		y = max(0, s.HoverY-1-len(h.Lines))
	}
	x := max(0, min(s.HoverX, s.W-width))
	for i, l := range h.Lines {
		if y+i >= len(grid) {
			break
		}
		l = " " + strings.ReplaceAll(l, "\t", "  ")
		grid[y+i] = overlay(grid[y+i], x, st.key.Bold(false).Render(truncate(l, width)+strings.Repeat(" ", max(0, width-lipgloss.Width(l)))))
	}
}

// termPalette draws the palette over the top of the panes.
func termPalette(grid []string, s *Screen) {
	p := s.Palette
	width := min(s.W, 90)
	x := (s.W - width) / 2
	rows := min(len(p.Shown), len(grid)-4)
	if p.Sel < p.Top {
		p.Top = p.Sel
	}
	if p.Sel >= p.Top+rows {
		p.Top = p.Sel - rows + 1
	}
	box := func(i int, content string, style lipgloss.Style) {
		if i < len(grid) {
			grid[i] = overlay(grid[i], x, style.Render(truncate(content, width)+strings.Repeat(" ", max(0, width-lipgloss.Width(content)))))
		}
	}
	box(0, " "+strings.ToUpper(p.Title), st.key)
	box(1, " > "+p.Query+"▏", st.key.Bold(false))
	if len(p.Shown) == 0 {
		box(2, "   Nothing matches.", st.key.Bold(false))
		return
	}
	for i := 0; i < rows; i++ {
		it := p.Shown[p.Top+i]
		line := "   " + it.Label
		if it.Detail != "" {
			gap := width - lipgloss.Width(line) - lipgloss.Width(it.Detail) - 2
			if gap > 1 {
				line += strings.Repeat(" ", gap) + it.Detail
			}
		}
		style := st.key.Bold(false)
		if p.Top+i == p.Sel {
			style = st.cursor
		}
		box(2+i, line, style)
	}
}
