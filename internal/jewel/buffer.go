// Package jewel is Escapement's text editor: a full-screen editor in the
// manner of Midnight Commander's, with function keys along the bottom, a
// block you mark with F3 and copy, move or delete with F5, F6 and F8, and
// the everyday shortcuts (Ctrl+S, Ctrl+Z, Shift and the arrows) as well.
//
// Files:
//
//	buffer.go   the text, the cursor, the marked block, and undo
//	syntax.go   colouring Go, Starlark and shell
//	check.go    checking a file when it's saved (Starlark, Go, config.star)
//	look.go     the colours, light or dark, and the console's own
//	editor.go   the program: keys, mouse, prompts, saving
//	view.go     drawing the screen
package jewel

import (
	"strings"
	"unicode"
	"unicode/utf8"
)

// Pos is a place in the text: a line, and a column counted in characters
// (runes), not bytes or screen cells. Both start at 0.
type Pos struct{ Line, Col int }

// Before reports whether p comes before q in the text.
func (p Pos) Before(q Pos) bool {
	return p.Line < q.Line || (p.Line == q.Line && p.Col < q.Col)
}

// order returns a and b with the earlier one first.
func order(a, b Pos) (Pos, Pos) {
	if b.Before(a) {
		return b, a
	}
	return a, b
}

// Buffer is the text being edited, one string per line without its
// newline. Lines are never changed in place: an edit makes new strings
// and a new slice, so an undo snapshot only has to keep the old slice.
type Buffer struct {
	Lines []string
	// dirtyFrom is the first line whose colouring may have changed since
	// the highlighter last looked (see syntax.go); edits lower it.
	dirtyFrom int
}

// NewBuffer splits text into lines. An empty text is one empty line, so
// there's always somewhere for the cursor to be.
func NewBuffer(text string) *Buffer {
	return &Buffer{Lines: strings.Split(text, "\n")}
}

// Text joins the lines back together with newlines.
func (b *Buffer) Text() string { return strings.Join(b.Lines, "\n") }

// runes is a line as characters.
func (b *Buffer) runes(line int) []rune { return []rune(b.Lines[line]) }

// LineLen is a line's length in characters.
func (b *Buffer) LineLen(line int) int { return utf8.RuneCountInString(b.Lines[line]) }

// touched records that lines from line on may need colouring again.
func (b *Buffer) touched(line int) {
	if line < b.dirtyFrom {
		b.dirtyFrom = line
	}
}

// Clamp keeps a position inside the text.
func (b *Buffer) Clamp(p Pos) Pos {
	p.Line = max(0, min(p.Line, len(b.Lines)-1))
	p.Col = max(0, min(p.Col, b.LineLen(p.Line)))
	return p
}

// Insert puts text (which may run over several lines) at p, and returns
// where it ends: the place the cursor goes after typing or pasting it.
func (b *Buffer) Insert(p Pos, text string) Pos {
	p = b.Clamp(p)
	line := b.runes(p.Line)
	head, tail := string(line[:p.Col]), string(line[p.Col:])
	parts := strings.Split(text, "\n")
	// The new lines: the first joins on to what was before p, the last
	// carries what was after it.
	repl := make([]string, len(parts))
	copy(repl, parts)
	repl[0] = head + repl[0]
	end := Pos{Line: p.Line + len(parts) - 1, Col: utf8.RuneCountInString(repl[len(repl)-1])}
	repl[len(repl)-1] += tail
	b.splice(p.Line, p.Line+1, repl)
	b.touched(p.Line)
	return end
}

// Delete removes the text from a to b (in either order) and returns it.
func (b *Buffer) Delete(a, c Pos) string {
	a, c = order(b.Clamp(a), b.Clamp(c))
	gone := b.Slice(a, c)
	first, last := b.runes(a.Line), b.runes(c.Line)
	joined := string(first[:a.Col]) + string(last[c.Col:])
	b.splice(a.Line, c.Line+1, []string{joined})
	b.touched(a.Line)
	return gone
}

// Slice returns the text from a to b (in either order).
func (b *Buffer) Slice(a, c Pos) string {
	a, c = order(b.Clamp(a), b.Clamp(c))
	if a.Line == c.Line {
		return string(b.runes(a.Line)[a.Col:c.Col])
	}
	var s strings.Builder
	s.WriteString(string(b.runes(a.Line)[a.Col:]))
	for l := a.Line + 1; l < c.Line; l++ {
		s.WriteString("\n")
		s.WriteString(b.Lines[l])
	}
	s.WriteString("\n")
	s.WriteString(string(b.runes(c.Line)[:c.Col]))
	return s.String()
}

// End is the position just after the last character.
func (b *Buffer) End() Pos {
	last := len(b.Lines) - 1
	return Pos{last, b.LineLen(last)}
}

// splice replaces lines [from, to) with repl, in a new slice, so a
// snapshot holding the old slice still sees the old text.
func (b *Buffer) splice(from, to int, repl []string) {
	out := make([]string, 0, len(b.Lines)-(to-from)+len(repl))
	out = append(out, b.Lines[:from]...)
	out = append(out, repl...)
	out = append(out, b.Lines[to:]...)
	b.Lines = out
}

// Left and Right step one character, across line ends.
func (b *Buffer) Left(p Pos) Pos {
	switch {
	case p.Col > 0:
		p.Col--
	case p.Line > 0:
		p.Line--
		p.Col = b.LineLen(p.Line)
	}
	return p
}

func (b *Buffer) Right(p Pos) Pos {
	switch {
	case p.Col < b.LineLen(p.Line):
		p.Col++
	case p.Line < len(b.Lines)-1:
		p.Line++
		p.Col = 0
	}
	return p
}

// wordChar is what a word is made of, for Ctrl+arrow and double-click.
func wordChar(r rune) bool { return r == '_' || unicode.IsLetter(r) || unicode.IsDigit(r) }

// WordLeft and WordRight jump to the start of the previous word and the
// end of the next, the way most editors' Ctrl+arrows do.
func (b *Buffer) WordLeft(p Pos) Pos {
	if p.Col == 0 {
		return b.Left(p)
	}
	line := b.runes(p.Line)
	c := p.Col
	for c > 0 && !wordChar(line[c-1]) {
		c--
	}
	for c > 0 && wordChar(line[c-1]) {
		c--
	}
	return Pos{p.Line, c}
}

func (b *Buffer) WordRight(p Pos) Pos {
	line := b.runes(p.Line)
	if p.Col >= len(line) {
		return b.Right(p)
	}
	c := p.Col
	for c < len(line) && !wordChar(line[c]) {
		c++
	}
	for c < len(line) && wordChar(line[c]) {
		c++
	}
	return Pos{p.Line, c}
}

// Indent is a line's leading spaces and tabs.
func (b *Buffer) Indent(line int) string {
	s := b.Lines[line]
	return s[:len(s)-len(strings.TrimLeft(s, " \t"))]
}

// Home is where Home takes the cursor: the first character after the
// indent, or, from there, the very start of the line.
func (b *Buffer) Home(p Pos) Pos {
	ind := utf8.RuneCountInString(b.Indent(p.Line))
	if p.Col == ind {
		return Pos{p.Line, 0}
	}
	return Pos{p.Line, ind}
}

// Find looks for what from p onwards (wrapping round to the top), and
// returns where the match starts and ends. With fold, case is ignored.
func (b *Buffer) Find(what string, from Pos, fold bool) (Pos, Pos, bool) {
	if what == "" {
		return Pos{}, Pos{}, false
	}
	norm := func(s string) string {
		if fold {
			return strings.ToLower(s)
		}
		return s
	}
	needle := norm(what)
	n := len(b.Lines)
	// Searching line by line keeps it simple; a needle with a newline in
	// it (pasted into the prompt) is searched for on its first line only.
	if i := strings.IndexByte(needle, '\n'); i >= 0 {
		needle = needle[:i]
	}
	for k := 0; k <= n; k++ {
		l := (from.Line + k) % n
		line := []rune(norm(b.Lines[l]))
		start := 0
		if k == 0 {
			start = min(from.Col, len(line))
		}
		if i := strings.Index(string(line[start:]), needle); i >= 0 {
			c := start + utf8.RuneCountInString(string(line[start:])[:i])
			return Pos{l, c}, Pos{l, c + utf8.RuneCountInString(needle)}, true
		}
	}
	return Pos{}, Pos{}, false
}

// ── Undo ─────────────────────────────────────────────────────────────────

// snapshot is the text and the cursor as they were before a change.
type snapshot struct {
	lines []string
	cur   Pos
}

// History keeps snapshots for undo and redo. Each holds only the slice of
// line strings (which are never changed in place), so it's cheap.
type History struct {
	undo, redo []snapshot
	// kind and at say what the last change was and where it left the
	// cursor: typing that carries straight on from it joins the same undo
	// step, so Ctrl+Z takes back a word or a line, not a letter.
	kind string
	at   Pos
}

// maxUndo is how many steps are kept.
const maxUndo = 1000

// Save records the state before a change of the given kind ("type",
// "delete", or "" for a change that always stands alone), unless it
// simply continues the last change.
func (h *History) Save(b *Buffer, cur Pos, kind string) {
	if kind != "" && kind == h.kind && cur == h.at {
		return
	}
	h.undo = append(h.undo, snapshot{b.Lines, cur})
	if len(h.undo) > maxUndo {
		h.undo = h.undo[1:]
	}
	h.redo = nil
	h.kind = kind
}

// After records where the cursor ended up, so the next keypress can tell
// whether it carries on from here.
func (h *History) After(cur Pos) { h.at = cur }

// Break ends the current run of typing: the next change starts a new step.
func (h *History) Break() { h.kind = "" }

// Undo and Redo swap the text for the step before or after, and return
// where the cursor goes. ok is false when there's nothing to undo or redo.
func (h *History) Undo(b *Buffer, cur Pos) (Pos, bool) {
	if len(h.undo) == 0 {
		return cur, false
	}
	s := h.undo[len(h.undo)-1]
	h.undo = h.undo[:len(h.undo)-1]
	h.redo = append(h.redo, snapshot{b.Lines, cur})
	b.Lines = s.lines
	b.dirtyFrom = 0
	h.kind = ""
	return s.cur, true
}

func (h *History) Redo(b *Buffer, cur Pos) (Pos, bool) {
	if len(h.redo) == 0 {
		return cur, false
	}
	s := h.redo[len(h.redo)-1]
	h.redo = h.redo[:len(h.redo)-1]
	h.undo = append(h.undo, snapshot{b.Lines, cur})
	b.Lines = s.lines
	b.dirtyFrom = 0
	h.kind = ""
	return s.cur, true
}
