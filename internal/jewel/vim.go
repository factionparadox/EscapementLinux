package jewel

// vim.go is Normal and Visual mode: Vim's grammar of
//
//	["x] [count] operator [count] motion-or-text-object
//	["x] [count] command
//
// read a key at a time from the keys typed so far (e.pending), so "d2w"
// waits after "d" and "d2", and runs at "w".
//
// Operators: d c y > < g~ gu gU (doubled for whole lines: dd, cc, yy, >>).
// Motions: h j k l w W b B e E ge gE 0 ^ $ g_ gg G H M L f F t T ; , % { }
// n N * # and the marks ` '. Text objects: iw aw iW aW i" a" i' a' i` a`
// i( a( ib i[ a[ i{ a{ iB i< a< ip ap.

import (
	"regexp"
	"strconv"
	"strings"
	"unicode"
)

// mkind is how a motion's range is taken by an operator.
type mkind int

const (
	exclusive mkind = iota // up to, not including, where it lands
	inclusive              // including where it lands
	linewise               // whole lines
)

// named reports whether k is a named key (<Esc>) rather than a character.
func named(k string) bool { return len(k) > 2 && k[0] == '<' && k[len(k)-1] == '>' }

// normalKey takes a key in Normal or Visual mode.
func (e *Editor) normalKey(k string) {
	if k == "<Esc>" && len(e.pending) == 0 {
		if e.Mode == Visual || e.Mode == VisualLine {
			e.Mode = Normal
		}
		e.Completion = nil
		e.clampNormal()
		return
	}
	if k == "<Esc>" || k == "<C-c>" {
		e.pending = nil
		return
	}
	// The keys so far are taken out of pending while they run, so a
	// command that types keys itself (".", "@a") starts afresh.
	keys := append(e.pending, k)
	e.pending = nil
	if e.run(keys) == needMore {
		e.pending = keys
	}
}

// parse results.
const (
	done = iota
	needMore
	bad
)

// cmd is a Normal-mode command as read so far.
type cmd struct {
	reg    rune
	count  int // 0: none given
	op     string
	count2 int
	keys   []string // the whole command's keys, for "."
}

// n is the count to use: the two counts multiplied, or 1.
func (c cmd) n() int {
	a, b := max(c.count, 1), max(c.count2, 1)
	return a * b
}

// run reads the keys typed so far as a command, and carries it out once
// it's complete.
func (e *Editor) run(keys []string) int {
	c := cmd{keys: keys}
	i := 0
	next := func() (string, bool) {
		if i >= len(keys) {
			return "", false
		}
		i++
		return keys[i-1], true
	}
	k, ok := next()
	if k == `"` {
		r, ok := next()
		if !ok {
			return needMore
		}
		c.reg = []rune(r)[0]
		if k, ok = next(); !ok {
			return needMore
		}
	}
	for ok && isDigit(k) && !(k == "0" && c.count == 0) {
		c.count = c.count*10 + int(k[0]-'0')
		if k, ok = next(); !ok {
			return needMore
		}
	}
	visual := e.Mode == Visual || e.Mode == VisualLine

	// An operator: in Visual mode it acts on the selection at once;
	// otherwise it waits for a motion or text object.
	op := ""
	switch k {
	case "d", "c", "y", ">", "<":
		op = k
	case "g":
		if i < len(keys) && strings.Contains("~uU", keys[i]) && keys[i] != "" {
			op = "g" + keys[i]
			i++
		} else if i >= len(keys) {
			return needMore
		}
	}
	if op != "" {
		c.op = op
		if visual {
			e.visualOp(c)
			return done
		}
		k, ok = next()
		if !ok {
			return needMore
		}
		for ok && isDigit(k) && !(k == "0" && c.count2 == 0) {
			c.count2 = c.count2*10 + int(k[0]-'0')
			if k, ok = next(); !ok {
				return needMore
			}
		}
		// Doubled: the operator on whole lines (dd, yy, >>, g~~, gUU, gUgU).
		last := op[len(op)-1:]
		if k == last || (len(op) == 2 && k == "g" && i < len(keys) && keys[i] == last) {
			if k == "g" {
				i++
			}
			l := e.Win.Cur.Line
			to := min(l+c.n()-1, len(e.Win.Doc.Buf.Lines)-1)
			e.operate(c, Pos{l, 0}, Pos{to, 0}, linewise)
			return done
		}
		if k == "g" && i >= len(keys) {
			return needMore
		}
		// A text object.
		if k == "i" || k == "a" {
			o, ok := next()
			if !ok {
				return needMore
			}
			a, b, lw, found := e.textObject(k+o, c.n())
			if !found {
				return bad
			}
			kind := exclusive
			if lw {
				kind = linewise
			}
			e.operate(c, a, b, kind)
			return done
		}
		// A motion.
		mk, st := e.motionKeys(k, keys[i:])
		if st != done {
			return st
		}
		from := e.Win.Cur
		to, kind, found := e.motion(mk, c.n(), c.count2 > 0 || c.count > 0, op)
		if !found {
			return bad
		}
		e.operate(c, from, to, kind)
		return done
	}

	// A motion on its own: move (extending the selection in Visual mode).
	if mk, st := e.motionKeys(k, keys[i:]); st != bad {
		if st == needMore {
			return needMore
		}
		to, _, found := e.motion(mk, max(c.count, 1), c.count > 0, "")
		if found {
			e.moveTo(to, mk)
		}
		return done
	}
	// A text object in Visual mode extends the selection over it.
	if visual && (k == "i" || k == "a") {
		o, ok := next()
		if !ok {
			return needMore
		}
		if a, b, lw, found := e.textObject(k+o, max(c.count, 1)); found {
			e.Win.Anchor = a
			e.Win.Cur = e.Win.Doc.Buf.Left(b)
			if lw && e.Mode == Visual {
				e.Mode = VisualLine
			}
		}
		return done
	}
	return e.command(c, k, keys[i:])
}

func isDigit(k string) bool { return len(k) == 1 && k[0] >= '0' && k[0] <= '9' }

// motionKeys reads a motion's keys (one, or two for gg, fx, `a), and says
// whether it is one, needs more keys, or isn't a motion.
func (e *Editor) motionKeys(k string, rest []string) (string, int) {
	switch k {
	case "h", "j", "k", "l", "w", "W", "b", "B", "e", "E", "0", "^", "$", "G", "H", "M", "L",
		";", ",", "%", "{", "}", "n", "N", "*", "#", " ", "<BS>",
		"<Left>", "<Right>", "<Up>", "<Down>", "<Home>", "<End>", "<C-Left>", "<C-Right>",
		"<C-Home>", "<C-End>", "<PageUp>", "<PageDown>", "<C-d>", "<C-u>", "<C-f>", "<C-b>", "<CR>", "+", "-", "_", "|":
		if k == " " {
			return "", bad // Space is the leader (see command)
		}
		return k, done
	case "g":
		if len(rest) == 0 {
			return "", needMore
		}
		switch rest[0] {
		case "g", "e", "E", "_", "j", "k", "0", "$":
			return "g" + rest[0], done
		}
		return "", bad
	case "f", "F", "t", "T", "`", "'":
		if len(rest) == 0 {
			return "", needMore
		}
		if named(rest[0]) {
			return "", bad
		}
		return k + rest[0], done
	}
	return "", bad
}

// moveTo moves the cursor for a motion typed on its own, remembering the
// column for j and k to aim for unless it was one of them.
func (e *Editor) moveTo(p Pos, mk string) {
	w := e.Win
	w.Cur = w.Doc.Buf.Clamp(p)
	switch mk {
	case "j", "k", "<Up>", "<Down>", "gj", "gk", "<C-d>", "<C-u>", "<C-f>", "<C-b>", "<PageUp>", "<PageDown>":
	case "$", "<End>":
		w.Want = 1 << 30 // keep to the end of each line
	default:
		w.Want = VisCol(w.Doc.Buf.Lines[w.Cur.Line], w.Cur.Col)
	}
	e.clampNormal()
}

// clampNormal keeps the cursor on a character in Normal mode: Vim's cursor
// sits on characters, not after the last one.
func (e *Editor) clampNormal() {
	if e.Mode != Normal {
		return
	}
	w := e.Win
	w.Cur = w.Doc.Buf.Clamp(w.Cur)
	if n := w.Doc.Buf.LineLen(w.Cur.Line); n > 0 && w.Cur.Col >= n {
		w.Cur.Col = n - 1
	}
}

// ── Motions ──────────────────────────────────────────────────────────────

// motion works out where a motion lands, and how an operator takes it.
// counted says a count was typed (G and gg use it as a line number). op is
// the operator it's for ("" when just moving), which changes w and cw.
func (e *Editor) motion(m string, n int, counted bool, op string) (Pos, mkind, bool) {
	w := e.Win
	b := w.Doc.Buf
	p := w.Cur
	last := len(b.Lines) - 1
	switch m {
	case "h", "<Left>", "<BS>":
		return Pos{p.Line, max(0, p.Col-n)}, exclusive, true
	case "l", "<Right>", " ":
		lim := b.LineLen(p.Line)
		if op == "" {
			lim = max(0, lim-1)
		}
		return Pos{p.Line, min(lim, p.Col+n)}, exclusive, true
	case "j", "<Down>", "gj", "<C-n>":
		l := min(last, p.Line+n)
		return Pos{l, ColAt(b.Lines[l], w.Want)}, linewise, true
	case "k", "<Up>", "gk", "<C-p>":
		l := max(0, p.Line-n)
		return Pos{l, ColAt(b.Lines[l], w.Want)}, linewise, true
	case "+", "<CR>", "_":
		l := min(last, p.Line+n)
		if m == "_" {
			l = min(last, p.Line+n-1)
		}
		return Pos{l, firstNonBlank(b.Lines[l])}, linewise, true
	case "-":
		l := max(0, p.Line-n)
		return Pos{l, firstNonBlank(b.Lines[l])}, linewise, true
	case "0", "<Home>", "g0":
		return Pos{p.Line, 0}, exclusive, true
	case "^":
		return Pos{p.Line, firstNonBlank(b.Lines[p.Line])}, exclusive, true
	case "$", "<End>", "g$":
		l := min(last, p.Line+n-1)
		end := b.LineLen(l)
		if op == "" {
			end = max(0, end-1)
		} else if end > 0 {
			end-- // inclusive: up to and including the last character
		} else {
			return Pos{l, 0}, exclusive, true
		}
		return Pos{l, end}, inclusive, true
	case "g_":
		l := min(last, p.Line+n-1)
		s := []rune(b.Lines[l])
		c := len(s) - 1
		for c > 0 && (s[c] == ' ' || s[c] == '\t') {
			c--
		}
		return Pos{l, max(0, c)}, inclusive, true
	case "|":
		return Pos{p.Line, ColAt(b.Lines[p.Line], n-1)}, exclusive, true
	case "G", "<C-End>":
		l := last
		if counted {
			l = min(last, n-1)
		}
		return Pos{l, firstNonBlank(b.Lines[l])}, linewise, true
	case "gg", "<C-Home>":
		l := 0
		if counted {
			l = min(last, n-1)
		}
		return Pos{l, firstNonBlank(b.Lines[l])}, linewise, true
	case "H", "M", "L":
		var l int
		switch m {
		case "H":
			l = w.Top + n - 1
		case "M":
			l = w.Top + min(w.H, len(b.Lines)-w.Top)/2
		case "L":
			l = min(last, w.Top+w.H-1) - (n - 1)
		}
		l = max(0, min(last, l))
		return Pos{l, firstNonBlank(b.Lines[l])}, linewise, true
	case "<C-d>", "<C-u>", "<C-f>", "<C-b>", "<PageUp>", "<PageDown>":
		step := w.H / 2
		if m == "<C-f>" || m == "<C-b>" || m == "<PageUp>" || m == "<PageDown>" {
			step = max(1, w.H-2)
		}
		if m == "<C-u>" || m == "<C-b>" || m == "<PageUp>" {
			step = -step
		}
		w.Top = max(0, min(last, w.Top+step))
		l := max(0, min(last, p.Line+step))
		return Pos{l, ColAt(b.Lines[l], w.Want)}, linewise, true
	case "w", "W", "<C-Right>":
		big := m == "W"
		// cw on a word changes to its end, as Vim does (it's what's meant).
		if op == "c" && !isBlank(charAt(b, p)) {
			q := p
			for k := 0; k < n; k++ {
				q = wordEnd(b, q, big, k == 0)
			}
			return q, inclusive, true
		}
		q := p
		for k := 0; k < n; k++ {
			q = wordStart(b, q, big)
		}
		// An operator stops at the end of the line the last word ends on,
		// rather than taking the next line's indent with it.
		if op != "" && q.Line > p.Line && q.Col <= firstNonBlank(b.Lines[q.Line]) {
			l := q.Line - 1
			for l > p.Line && strings.TrimSpace(b.Lines[l]) == "" {
				l--
			}
			q = Pos{l, b.LineLen(l)}
		}
		return q, exclusive, true
	case "b", "B", "<C-Left>":
		q := p
		for k := 0; k < n; k++ {
			q = wordBack(b, q, m == "B")
		}
		return q, exclusive, true
	case "e", "E":
		q := p
		for k := 0; k < n; k++ {
			q = wordEnd(b, q, m == "E", false)
		}
		return q, inclusive, true
	case "ge", "gE":
		q := p
		for k := 0; k < n; k++ {
			q = wordEndBack(b, q, m == "gE")
		}
		return q, inclusive, true
	case "}", "{":
		l := p.Line
		dir := 1
		if m == "{" {
			dir = -1
		}
		for k := 0; k < n; k++ {
			// Past any blank lines, then on to the next blank line.
			for l+dir >= 0 && l+dir <= last && blankLine(b.Lines[l+dir]) {
				l += dir
			}
			for l+dir >= 0 && l+dir <= last && !blankLine(b.Lines[l+dir]) {
				l += dir
			}
			l += dir
		}
		if l > last {
			return Pos{last, b.LineLen(last)}, exclusive, true
		}
		if l < 0 {
			return Pos{}, exclusive, true
		}
		return Pos{l, 0}, exclusive, true
	case "%":
		if q, ok := matchBracket(b, p); ok {
			return q, inclusive, true
		}
		return p, exclusive, false
	case ";", ",":
		if e.findKind == "" {
			return p, exclusive, false
		}
		kind := e.findKind
		if m == "," {
			kind = map[string]string{"f": "F", "F": "f", "t": "T", "T": "t"}[kind]
		}
		return e.findOnLine(kind, e.findChar, n, true)
	case "n", "N":
		back := e.searchBack != (m == "N")
		q, ok := e.searchFrom(p, back, n)
		return q, exclusive, ok
	case "*", "#":
		word := wordUnder(b, p)
		if word == "" {
			return p, exclusive, false
		}
		e.Search = `\b` + regexp.QuoteMeta(word) + `\b`
		e.searchBack = m == "#"
		e.Highlight = true
		e.remember("/", e.Search)
		q, ok := e.searchFrom(p, e.searchBack, n)
		return q, exclusive, ok
	}
	switch m[:1] {
	case "f", "F", "t", "T":
		e.findKind, e.findChar = m[:1], m[1:]
		return e.findOnLine(m[:1], m[1:], n, false)
	case "`", "'":
		mark := []rune(m[1:])[0]
		q, ok := w.Doc.Marks[mark]
		if mark == '`' || mark == '\'' {
			q, ok = w.Doc.Marks['\''], true
		}
		if !ok {
			e.say(true, "No mark %c here: m%c sets one.", mark, mark)
			return p, exclusive, false
		}
		q = b.Clamp(q)
		if m[0] == '\'' {
			return Pos{q.Line, firstNonBlank(b.Lines[q.Line])}, linewise, true
		}
		return q, exclusive, true
	}
	return p, exclusive, false
}

// findOnLine is f, F, t and T: the nth ch along the line. again is for ;
// and ,: t and T then skip a match right next to the cursor.
func (e *Editor) findOnLine(kind, ch string, n int, again bool) (Pos, mkind, bool) {
	p := e.Win.Cur
	line := []rune(e.Win.Doc.Buf.Lines[p.Line])
	target := []rune(ch)[0]
	c := p.Col
	forward := kind == "f" || kind == "t"
	if again && (kind == "t" || kind == "T") {
		if forward && c+1 < len(line) && line[c+1] == target {
			c++
		} else if !forward && c-1 >= 0 && line[c-1] == target {
			c--
		}
	}
	for k := 0; k < n; k++ {
		for {
			if forward {
				c++
			} else {
				c--
			}
			if c < 0 || c >= len(line) {
				return p, exclusive, false
			}
			if line[c] == target {
				break
			}
		}
	}
	switch kind {
	case "t":
		c--
	case "T":
		c++
	}
	if forward {
		return Pos{p.Line, c}, inclusive, true
	}
	return Pos{p.Line, c}, exclusive, true
}

// ── Words ────────────────────────────────────────────────────────────────

// Character classes for word motions: blank, a word's letters, other
// marks. For WORDs (big), anything not blank is one class.
func class(r rune, big bool) int {
	switch {
	case r == ' ' || r == '\t' || r == '\n':
		return 0
	case big || wordChar(r):
		return 1
	}
	return 2
}

func isBlank(r rune) bool { return r == ' ' || r == '\t' || r == '\n' }

// charAt is the character at p, or '\n' at a line's end.
func charAt(b *Buffer, p Pos) rune {
	s := []rune(b.Lines[p.Line])
	if p.Col >= len(s) {
		return '\n'
	}
	return s[p.Col]
}

// step moves one character forward or back, through line ends (a line's
// end, column len, counts as a position: the newline). ok is false at the
// ends of the text.
func step(b *Buffer, p Pos, back bool) (Pos, bool) {
	if back {
		switch {
		case p.Col > 0:
			return Pos{p.Line, p.Col - 1}, true
		case p.Line > 0:
			return Pos{p.Line - 1, b.LineLen(p.Line - 1)}, true
		}
		return p, false
	}
	switch {
	case p.Col < b.LineLen(p.Line):
		return Pos{p.Line, p.Col + 1}, true
	case p.Line < len(b.Lines)-1:
		return Pos{p.Line + 1, 0}, true
	}
	return p, false
}

// wordStart is w: the start of the next word. An empty line counts as a
// word.
func wordStart(b *Buffer, p Pos, big bool) Pos {
	c := class(charAt(b, p), big)
	q, ok := p, true
	if c != 0 {
		for ok && class(charAt(b, q), big) == c {
			q, ok = step(b, q, false)
		}
	}
	for ok {
		r := charAt(b, q)
		if r == '\n' {
			if q.Col == 0 && q != p {
				return q // an empty line
			}
			if q, ok = step(b, q, false); !ok {
				break
			}
			if b.LineLen(q.Line) == 0 {
				return q
			}
			continue
		}
		if !isBlank(r) {
			return q
		}
		q, ok = step(b, q, false)
	}
	// Past the last word: the end of the text.
	return b.End()
}

// wordEnd is e: the end of this word or the next. stay (for cw) lets it
// stop at the end of the word the cursor is already in.
func wordEnd(b *Buffer, p Pos, big, stay bool) Pos {
	q, ok := p, true
	if !stay {
		q, ok = step(b, q, false)
	}
	for ok && isBlank(charAt(b, q)) {
		q, ok = step(b, q, false)
	}
	if !ok {
		return b.Left(b.End())
	}
	c := class(charAt(b, q), big)
	for {
		n, ok := step(b, q, false)
		if !ok || class(charAt(b, n), big) != c {
			return q
		}
		q = n
	}
}

// wordBack is b: the start of this word or the one before.
func wordBack(b *Buffer, p Pos, big bool) Pos {
	q, ok := step(b, p, true)
	for ok {
		r := charAt(b, q)
		if r == '\n' && q.Col == 0 && b.LineLen(q.Line) == 0 {
			return q // an empty line
		}
		if !isBlank(r) {
			break
		}
		q, ok = step(b, q, true)
	}
	if !ok {
		return Pos{}
	}
	c := class(charAt(b, q), big)
	for {
		n, ok := step(b, q, true)
		if !ok || class(charAt(b, n), big) != c || n.Line != q.Line {
			return q
		}
		q = n
	}
}

// wordEndBack is ge: the end of the word before.
func wordEndBack(b *Buffer, p Pos, big bool) Pos {
	c := class(charAt(b, p), big)
	q, ok := p, true
	// Back out of the word the cursor's in.
	for ok && c != 0 && class(charAt(b, q), big) == c {
		q, ok = step(b, q, true)
	}
	for ok && isBlank(charAt(b, q)) {
		if q.Col == 0 && b.LineLen(q.Line) == 0 && q.Line != p.Line {
			return q
		}
		q, ok = step(b, q, true)
	}
	if !ok {
		return Pos{}
	}
	return q
}

// wordUnder is the word at (or after, on the line) p, for * and #.
func wordUnder(b *Buffer, p Pos) string {
	s := []rune(b.Lines[p.Line])
	c := p.Col
	for c < len(s) && !wordChar(s[c]) {
		c++
	}
	if c >= len(s) {
		return ""
	}
	a, z := c, c
	for a > 0 && wordChar(s[a-1]) {
		a--
	}
	for z < len(s) && wordChar(s[z]) {
		z++
	}
	return string(s[a:z])
}

func firstNonBlank(s string) int {
	for i, r := range []rune(s) {
		if r != ' ' && r != '\t' {
			return i
		}
	}
	return 0
}

func blankLine(s string) bool { return strings.TrimSpace(s) == "" }

// matchBracket is %: the bracket matching the one at p, or the first one
// after p on the line.
func matchBracket(b *Buffer, p Pos) (Pos, bool) {
	pairs := map[rune]rune{'(': ')', '[': ']', '{': '}', ')': '(', ']': '[', '}': '{'}
	s := []rune(b.Lines[p.Line])
	c := p.Col
	for c < len(s) {
		if _, ok := pairs[s[c]]; ok {
			break
		}
		c++
	}
	if c >= len(s) {
		return p, false
	}
	open := s[c]
	want := pairs[open]
	back := open == ')' || open == ']' || open == '}'
	depth := 0
	q, ok := Pos{p.Line, c}, true
	for ok {
		switch charAt(b, q) {
		case open:
			depth++
		case want:
			depth--
			if depth == 0 {
				return q, true
			}
		}
		q, ok = step(b, q, back)
	}
	return p, false
}

// ── Text objects ─────────────────────────────────────────────────────────

// textObject finds iw, a(, ip and the rest around the cursor: the range
// from a to b (b not included), and whether it's whole lines.
func (e *Editor) textObject(obj string, n int) (Pos, Pos, bool, bool) {
	b := e.Win.Doc.Buf
	p := e.Win.Cur
	inner := obj[0] == 'i'
	switch o := obj[1:]; o {
	case "w", "W":
		big := o == "W"
		s := []rune(b.Lines[p.Line])
		if len(s) == 0 {
			return p, p, false, false
		}
		c := min(p.Col, len(s)-1)
		cl := class(s[c], big)
		a, z := c, c+1
		for a > 0 && class(s[a-1], big) == cl {
			a--
		}
		for z < len(s) && class(s[z], big) == cl {
			z++
		}
		if !inner {
			// aw takes the blanks after the word, or before it if none.
			if z < len(s) && isBlank(s[z]) {
				for z < len(s) && isBlank(s[z]) {
					z++
				}
			} else {
				for a > 0 && isBlank(s[a-1]) {
					a--
				}
			}
		}
		return Pos{p.Line, a}, Pos{p.Line, z}, false, true
	case `"`, "'", "`":
		q := []rune(o)[0]
		s := []rune(b.Lines[p.Line])
		// The quotes around the cursor, or the next pair on the line.
		var at []int
		for i, r := range s {
			if r == q && (i == 0 || s[i-1] != '\\') {
				at = append(at, i)
			}
		}
		for k := 0; k+1 < len(at); k += 2 {
			if p.Col <= at[k+1] {
				a, z := at[k], at[k+1]
				if inner {
					return Pos{p.Line, a + 1}, Pos{p.Line, z}, false, true
				}
				return Pos{p.Line, a}, Pos{p.Line, z + 1}, false, true
			}
		}
		return p, p, false, false
	case "(", ")", "b", "[", "]", "{", "}", "B", "<", ">":
		open := map[string]rune{"(": '(', ")": '(', "b": '(', "[": '[', "]": '[', "{": '{', "}": '{', "B": '{', "<": '<', ">": '<'}[o]
		close := map[rune]rune{'(': ')', '[': ']', '{': '}', '<': '>'}[open]
		a, z, ok := enclosing(b, p, open, close, n)
		if !ok {
			return p, p, false, false
		}
		if !inner {
			return a, b.Right(z), false, true
		}
		start := b.Right(a)
		// A block whose brackets are on their own lines: the lines between.
		if start.Col == b.LineLen(a.Line) && strings.TrimSpace(string([]rune(b.Lines[z.Line])[:z.Col])) == "" && z.Line > a.Line+1 {
			return Pos{a.Line + 1, 0}, Pos{z.Line - 1, 0}, true, true
		}
		return start, z, false, true
	case "p":
		l1, l2 := p.Line, p.Line
		blank := blankLine(b.Lines[p.Line])
		for l1 > 0 && blankLine(b.Lines[l1-1]) == blank {
			l1--
		}
		for l2 < len(b.Lines)-1 && blankLine(b.Lines[l2+1]) == blank {
			l2++
		}
		if !inner {
			for l2 < len(b.Lines)-1 && blankLine(b.Lines[l2+1]) {
				l2++
			}
		}
		return Pos{l1, 0}, Pos{l2, 0}, true, true
	}
	return p, p, false, false
}

// enclosing finds the nth pair of brackets around p.
func enclosing(b *Buffer, p Pos, open, close rune, n int) (Pos, Pos, bool) {
	// On a bracket counts as inside it.
	start := p
	if charAt(b, p) == close {
		start, _ = step(b, p, true)
	}
	depth := 0
	q, ok := start, true
	var a Pos
	found := 0
	for ok {
		switch charAt(b, q) {
		case close:
			if q != start || charAt(b, p) != close {
				depth++
			}
		case open:
			if depth == 0 {
				found++
				if found == n {
					a = q
					goto forward
				}
			} else {
				depth--
			}
		}
		q, ok = step(b, q, true)
	}
	return p, p, false
forward:
	depth = 0
	q, ok = step(b, a, false)
	for ok {
		switch charAt(b, q) {
		case open:
			depth++
		case close:
			if depth == 0 {
				return a, q, true
			}
			depth--
		}
		q, ok = step(b, q, false)
	}
	return p, p, false
}

// ── Operators ────────────────────────────────────────────────────────────

// operate carries out an operator over the text from a to b, taken as kind
// says.
func (e *Editor) operate(c cmd, a, b Pos, kind mkind) {
	w := e.Win
	buf := w.Doc.Buf
	a, b = order(a, b)
	if kind == inclusive {
		b = buf.Right(b)
		if b == a { // the very end of the text
			b = buf.End()
		}
	}
	lines := kind == linewise
	if lines {
		a, b = Pos{a.Line, 0}, Pos{b.Line, buf.LineLen(b.Line)}
	}
	if c.op != "y" {
		e.startChange(c.keys)
		w.Doc.Hist.Save(buf, w.Cur, "")
	}
	text := buf.Slice(a, b)
	if lines {
		text += "\n"
	}
	switch c.op {
	case "y":
		e.setReg(c.reg, Register{text, lines}, true)
		if a.Before(w.Cur) {
			w.Cur = a
		}
		if lines {
			e.say(false, "%d lines copied.", b.Line-a.Line+1)
		}
	case "d":
		e.setReg(c.reg, Register{text, lines}, false)
		e.deleteRange(a, b, lines)
		if lines {
			l := min(a.Line, len(buf.Lines)-1)
			w.Cur = Pos{l, firstNonBlank(buf.Lines[l])}
		} else {
			w.Cur = a
		}
		e.endChange()
	case "c":
		e.setReg(c.reg, Register{text, lines}, false)
		if lines {
			ind := buf.Indent(a.Line)
			buf.Delete(a, b)
			w.Cur = buf.Insert(a, ind)
		} else {
			buf.Delete(a, b)
			w.Cur = a
		}
		e.Mode = Insert
	case ">", "<":
		dir := 1
		if c.op == "<" {
			dir = -1
		}
		for k := 0; k < max(1, c.count2); k++ {
			e.shiftLines(a.Line, b.Line, dir)
		}
		w.Cur = Pos{a.Line, firstNonBlank(buf.Lines[a.Line])}
		e.endChange()
	case "g~", "gu", "gU":
		t := []rune(buf.Slice(a, b))
		for i, r := range t {
			switch {
			case c.op == "gu":
				t[i] = unicode.ToLower(r)
			case c.op == "gU":
				t[i] = unicode.ToUpper(r)
			case unicode.IsUpper(r):
				t[i] = unicode.ToLower(r)
			default:
				t[i] = unicode.ToUpper(r)
			}
		}
		buf.Delete(a, b)
		buf.Insert(a, string(t))
		w.Cur = a
		e.endChange()
	}
	w.Doc.Hist.Break()
	e.clampNormal()
}

// deleteRange deletes from a to b; for whole lines, the lines themselves,
// newlines and all.
func (e *Editor) deleteRange(a, b Pos, lines bool) {
	buf := e.Win.Doc.Buf
	if !lines {
		buf.Delete(a, b)
		return
	}
	last := len(buf.Lines) - 1
	switch {
	case a.Line == 0 && b.Line == last:
		buf.Delete(Pos{}, buf.End())
	case b.Line == last:
		buf.Delete(Pos{a.Line - 1, buf.LineLen(a.Line - 1)}, Pos{b.Line, buf.LineLen(b.Line)})
	default:
		buf.Delete(Pos{a.Line, 0}, Pos{b.Line + 1, 0})
	}
}

// shiftLines indents lines from..to one step in (dir 1) or out (-1).
func (e *Editor) shiftLines(from, to, dir int) {
	d := e.Win.Doc
	unit := e.unit()
	for l := from; l <= to; l++ {
		line := d.Buf.Lines[l]
		var next string
		if dir > 0 {
			if blankLine(line) {
				continue
			}
			next = unit + line
		} else if strings.HasPrefix(line, "\t") {
			next = line[1:]
		} else {
			n := 0
			for n < TabWidth && n < len(line) && line[n] == ' ' {
				n++
			}
			next = line[n:]
		}
		d.Buf.splice(l, l+1, []string{next})
		d.Buf.touched(l)
	}
}

// unit is one step of indent in the current document.
func (e *Editor) unit() string {
	if e.Win.Doc.Tabs {
		return "\t"
	}
	return strings.Repeat(" ", TabWidth)
}

// visualOp is an operator on the Visual selection.
func (e *Editor) visualOp(c cmd) {
	c.keys = nil
	a, b, kind := e.selection()
	e.Mode = Normal
	e.operate(c, a, b, kind)
}

// selection is the Visual selection, as an operator would take it.
func (e *Editor) selection() (Pos, Pos, mkind) {
	a, b := order(e.Win.Anchor, e.Win.Cur)
	if e.Mode == VisualLine {
		return a, b, linewise
	}
	if e.Win.Doc.Buf.LineLen(b.Line) == 0 {
		return a, b, exclusive
	}
	return a, b, inclusive
}

// ── Changes, for "." ─────────────────────────────────────────────────────

// startChange begins recording a change's keys, for "." to repeat. Keys
// typed in Insert mode afterwards are added until Esc ends it.
func (e *Editor) startChange(keys []string) {
	if e.replaying || keys == nil {
		return // replaying already, or a Visual change ("." doesn't redo those)
	}
	e.change = append([]string{}, keys...)
	e.inChange = true
}

// endChange finishes recording: it's now what "." repeats.
func (e *Editor) endChange() {
	if e.replaying || !e.inChange {
		return
	}
	e.lastChange = e.change
	e.inChange = false
}

// repeat is ".": the last change again, with a new count if one's given.
func (e *Editor) repeat(count int) {
	if len(e.lastChange) == 0 {
		return
	}
	keys := e.lastChange
	if count > 0 {
		// The new count replaces the old one.
		i := 0
		if len(keys) > 1 && keys[0] == `"` {
			i = 2
		}
		j := i
		for j < len(keys) && isDigit(keys[j]) && !(keys[j] == "0" && j == i) {
			j++
		}
		keys = append(append(append([]string{}, keys[:i]...), strings.Split(strconv.Itoa(count), "")...), keys[j:]...)
	}
	e.replaying = true
	for _, k := range keys {
		e.Key(k)
	}
	e.replaying = false
}
