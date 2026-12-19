package jewel

// view.go draws the screen:
//
//	■ JEWEL  ~/notes/config.star  ■ changed          Starlark  Ln 12, Col 5
//	━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
//	  1  # The whole system, in one file.
//	  2  packages("audacity", "go")
//	   …
//	Saved, and wind is happy with it.
//	 1 Help  2 Save  3 Mark  4 Replace  5 Copy  6 Move  7 Search  8 Delete  9 Go to  10 Quit
//
// The text area shows line numbers in a faint gutter (the cursor's line
// number in ink, a line with a problem marked with a red square), the
// cursor's line on a pale band, the marked block on a darker one, and the
// cursor itself as a red cell: the one red thing on the screen while all
// is well.

import (
	"fmt"
	"os"
	"path/filepath"
	"strings"
	"unicode"

	"github.com/charmbracelet/lipgloss"
	"github.com/mattn/go-runewidth"
)

// textTop is the first screen row of the text (below the title and rule).
const textTop = 2

// rows is how many lines of text fit on screen.
func (e *Editor) rows() int { return max(1, e.h-4) }

// gutterWidth is the line-number column: a mark, the numbers, a space.
func (e *Editor) gutterWidth() int { return len(fmt.Sprint(len(e.buf.Lines))) + 3 }

// textWidth is how many columns of text fit beside the gutter.
func (e *Editor) textWidth() int { return max(1, e.w-e.gutterWidth()) }

// runeWidth is a character's width on screen: 2 for wide (CJK, most
// emoji), 1 otherwise, never 0 so every character can hold the cursor.
func runeWidth(r rune) int { return max(1, runewidth.RuneWidth(r)) }

// show scrolls so the cursor is on screen, with a little room around it
// sideways so the text doesn't jump a column at a time.
func (e *Editor) show() {
	rows, tw := e.rows(), e.textWidth()
	switch {
	case e.cur.Line < e.top:
		e.top = e.cur.Line
	case e.cur.Line >= e.top+rows:
		e.top = e.cur.Line - rows + 1
	}
	v := visCol(e.buf.Lines[e.cur.Line], e.cur.Col)
	switch {
	case v < e.left:
		e.left = max(0, v-tw/4)
	case v >= e.left+tw:
		e.left = v - tw + tw/4 + 1
	}
}

func (e *Editor) View() string {
	if e.w <= 0 || e.h <= 0 {
		return ""
	}
	lines := make([]string, 0, e.h)
	lines = append(lines, e.titleLine(), st.rule.Render(strings.Repeat("━", e.w)))
	if e.help {
		lines = append(lines, e.helpLines()...)
	} else {
		for row := 0; row < e.rows(); row++ {
			lines = append(lines, e.textLine(e.top+row))
		}
	}
	lines = append(lines, e.statusLine(), e.keyBarLine())
	return strings.Join(lines, "\n")
}

// pad fills a line out to w columns, or cuts it to w.
func pad(s string, w int) string {
	n := lipgloss.Width(s)
	if n > w {
		// MaxWidth cuts styled text without breaking its colour codes.
		return lipgloss.NewStyle().MaxWidth(w).Render(s)
	}
	return s + blank(w-n)
}

// blank is n columns of paper.
func blank(n int) string {
	if n <= 0 {
		return ""
	}
	return st.text.Render(strings.Repeat(" ", n))
}

// truncate cuts plain text to w columns, ending with … when it's cut.
func truncate(s string, w int) string {
	if lipgloss.Width(s) <= w {
		return s
	}
	if w <= 1 {
		return runewidth.Truncate(s, w, "")
	}
	return runewidth.Truncate(s, w, "…")
}

// titleLine is the top line: the name, the file, whether it has unsaved
// changes, and on the right the language and where the cursor is.
func (e *Editor) titleLine() string {
	name := e.Path
	if home, err := os.UserHomeDir(); err == nil && home != "/" && strings.HasPrefix(name, home+"/") {
		name = "~" + strings.TrimPrefix(name, home)
	}
	left := st.cursor.Render("■") + blank(1) + st.title.Render("JEWEL") + blank(2) + st.text.Render(name)
	switch {
	case e.Modified():
		left += blank(2) + st.statusBad.Render("■ changed")
	case e.readOnly:
		left += blank(2) + st.titleDim.Render("read-only")
	}
	right := st.titleDim.Render(fmt.Sprintf("%s  Ln %d, Col %d", e.hl.Lang.Name(), e.cur.Line+1,
		visCol(e.buf.Lines[e.cur.Line], e.cur.Col)+1))
	gap := e.w - lipgloss.Width(left) - lipgloss.Width(right)
	if gap < 2 {
		// Narrow: the file name gives way first.
		left = st.cursor.Render("■") + blank(1) + st.title.Render("JEWEL") + blank(2) + st.text.Render(truncate(filepath.Base(e.Path), max(4, e.w-lipgloss.Width(right)-12)))
		gap = max(1, e.w-lipgloss.Width(left)-lipgloss.Width(right))
	}
	return pad(left+blank(gap)+right, e.w)
}

// textLine draws line l of the text (or the blank below the end).
func (e *Editor) textLine(l int) string {
	gw := e.gutterWidth()
	if l >= len(e.buf.Lines) {
		return blank(e.w)
	}
	here := l == e.cur.Line
	// The gutter: a red square on a line with a problem, then the number.
	num := fmt.Sprintf("%*d ", gw-2, l+1)
	mark := " "
	if e.problem != nil && e.problem.Line == l+1 {
		mark = st.gutterBad.Render("■")
	}
	numStyle := st.gutter
	if here {
		numStyle = st.gutterHere
	}
	if mark == " " {
		mark = blank(1)
	}
	out := mark + blank(1) + numStyle.Render(num[1:])

	// The text, a run of same-styled characters at a time.
	line := []rune(e.buf.Lines[l])
	cls := e.hl.Line(e.buf, l)
	selA, selB := order(e.sel.a, e.sel.b)
	tw := e.textWidth()
	var run strings.Builder
	var runStyle lipgloss.Style
	runKey := -1
	flush := func() {
		if run.Len() > 0 {
			out += runStyle.Render(run.String())
			run.Reset()
		}
	}
	put := func(s string, style lipgloss.Style, key int) {
		if key != runKey {
			flush()
			runStyle, runKey = style, key
		}
		run.WriteString(s)
	}
	// styleAt is the style of character i (or of the space after the
	// line's end when i is past it), and a key telling styles apart so
	// runs can be joined.
	styleAt := func(i int) (lipgloss.Style, int) {
		c := cText
		if i < len(cls) {
			c = cls[i]
		}
		s := classStyle(c)
		key := int(c)
		p := Pos{l, i}
		switch {
		case here && i == e.cur.Col && e.prompt == nil && e.confirm == nil:
			return st.cursor, 100
		case e.sel.active && !p.Before(selA) && p.Before(selB):
			return s.Background(marked), key + 20
		case here:
			return s.Background(band), key + 40
		}
		return s, key
	}

	v := 0 // screen column within the line
	for i, r := range line {
		w := cellWidth(r, v)
		// Only the part from e.left to e.left+tw shows.
		if v+w > e.left && v < e.left+tw {
			style, key := styleAt(i)
			var s string
			switch {
			case r == '\t':
				s = strings.Repeat(" ", w)
			case r < 32 || r == 0x7f || !unicode.IsPrint(r):
				s = "^"
				if key != 100 {
					style, key = style.Foreground(faint), key+60
				}
			default:
				s = string(r)
			}
			// A wide character cut by the left edge shows as a space.
			if v < e.left {
				s = strings.Repeat(" ", v+w-e.left)
			}
			put(s, style, key)
		}
		v += w
		if v >= e.left+tw {
			break
		}
	}
	// The cursor past the line's end, and the band to the screen's edge.
	if v < e.left+tw {
		if here && e.cur.Col >= len(line) {
			style, key := styleAt(len(line))
			put(" ", style, key)
			v++
		}
		rest := e.left + tw - max(v, e.left)
		if rest > 0 {
			if here {
				put(strings.Repeat(" ", rest), st.text.Background(band), 999)
			} else {
				put(strings.Repeat(" ", rest), st.text, 998)
			}
		}
	}
	flush()
	return out
}

// statusLine is the second line from the bottom: a prompt being typed, a
// question, a message, or, with nothing to say, how big the marked block is.
func (e *Editor) statusLine() string {
	switch {
	case e.prompt != nil:
		s := st.prompt.Render(e.prompt.label) + blank(1) + st.text.Render(e.prompt.value) + st.cursor.Render(" ")
		return pad(s, e.w)
	case e.confirm != nil:
		s := st.prompt.Render(e.confirm.text) + blank(2)
		for _, k := range e.confirm.keys {
			s += st.key.Render(" "+k[0]+" ") + blank(1) + st.keyLabel.Render(k[1]) + blank(2)
		}
		return pad(s, e.w)
	case e.msg != "":
		if e.bad {
			return pad(st.statusBad.Render(truncate(e.msg, e.w)), e.w)
		}
		return pad(st.status.Render(truncate(e.msg, e.w)), e.w)
	case e.problem != nil:
		return pad(st.statusBad.Render(truncate("Problem: "+e.problem.Error(), e.w)), e.w)
	case e.sel.active && e.sel.a != e.sel.b:
		a, b := order(e.sel.a, e.sel.b)
		n := b.Line - a.Line + 1
		what := fmt.Sprintf("%d characters marked", len([]rune(e.buf.Slice(a, b))))
		if n > 1 {
			what = fmt.Sprintf("%d lines marked", n)
		}
		if e.sel.live && !e.sel.shift {
			what += " (F3 to fix the block)"
		}
		return pad(st.status.Render(what), e.w)
	}
	return blank(e.w)
}

// segment is one key on the key bar, and the screen columns it covers
// (so a click there presses it).
type segment struct {
	key, label string
	from, to   int
}

// keyNames are the function keys' labels, long and short.
var keyNames = [][3]string{
	{"f1", "Help", "Help"}, {"f2", "Save", "Save"}, {"f3", "Mark", "Mark"}, {"f4", "Replace", "Repl"},
	{"f5", "Copy", "Copy"}, {"f6", "Move", "Move"}, {"f7", "Search", "Find"}, {"f8", "Delete", "Del"},
	{"f9", "Go to", "Goto"}, {"f10", "Quit", "Quit"},
}

// keyBar lays out the bottom line's ten keys evenly across w columns,
// with shorter labels when it's narrow.
func keyBar(w int) []segment {
	each := max(1, w/len(keyNames))
	var segs []segment
	for i, k := range keyNames {
		// A key is its number, then its label, then at least a space.
		label := k[1]
		if each < len(k[0])-1+len(label)+1 {
			label = k[2]
		}
		segs = append(segs, segment{key: k[0], label: label, from: i * each, to: (i + 1) * each})
	}
	segs[len(segs)-1].to = w
	return segs
}

// keyBarLine draws the key bar: each number in an ink block, then its label.
func (e *Editor) keyBarLine() string {
	var out string
	for _, s := range keyBar(e.w) {
		n := strings.TrimPrefix(s.key, "f")
		// The number in an ink block, the label straight after, as in
		// Midnight Commander: "1Help 2Save …".
		cell := st.key.Render(n) + st.keyLabel.Render(s.label)
		out += pad(cell, s.to-s.from)
	}
	return pad(out, e.w)
}

// helpText is F1's page.
var helpText = [][2]string{
	{"", "Moving"},
	{"Arrows, Home, End", "move; Home again goes to the very start of the line"},
	{"Ctrl+arrows", "a word at a time"},
	{"PgUp, PgDn, Ctrl+Home/End", "a screen at a time; the top or end"},
	{"F9  or Ctrl+L", "go to a line by its number"},
	{"", "Marking a block"},
	{"Shift+arrows, or drag", "mark as you go; the next plain move lets go"},
	{"F3", "start a block, F3 again to fix it; then move elsewhere and"},
	{"F5  F6  F8", "copy it here, move it here, delete it"},
	{"Ctrl+C  Ctrl+X  Ctrl+V", "copy, cut, paste (with nothing marked: the line)"},
	{"Ctrl+K", "cut the line; several in a row paste back together"},
	{"Ctrl+A", "mark everything"},
	{"Tab, Shift+Tab", "indent, or take out an indent, on every marked line"},
	{"", "Finding"},
	{"F7  or Ctrl+F", "search; lower case ignores case, a capital doesn't"},
	{"Ctrl+G", "find the next one"},
	{"F4  or Ctrl+R", "replace: y, n, a for all the rest, Esc to stop"},
	{"", "Keeping it"},
	{"F2  or Ctrl+S", "save. A config.star is then checked by wind"},
	{"Ctrl+Z  Ctrl+Y", "undo, redo"},
	{"F10  or Ctrl+Q", "leave (asks first if it isn't saved)"},
}

// helpLines draws the help page in the text area.
func (e *Editor) helpLines() []string {
	out := []string{blank(e.w)}
	for _, h := range helpText {
		if h[0] == "" {
			out = append(out, blank(e.w), pad(blank(2)+st.title.Render(strings.ToUpper(h[1])), e.w))
			continue
		}
		out = append(out, pad(blank(2)+st.text.Render(fmt.Sprintf("%-28s", h[0]))+st.titleDim.Render(h[1]), e.w))
	}
	out = append(out, blank(e.w), pad(blank(2)+st.status.Render("Any key to go back to the text."), e.w))
	for len(out) < e.rows() {
		out = append(out, blank(e.w))
	}
	return out[:e.rows()]
}
