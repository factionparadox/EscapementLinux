package jewel

// ex.go is the command line: typing a : command or a / search on the
// bottom bar, and carrying out the commands.
//
//	:w [name]  :w!  :wa  :q  :q!  :qa  :wq  :x  :e name  :e!  :enew
//	:sp [name]  :vs [name]  :new  :vnew  :close  :only
//	:bn  :bp  :b name-or-number  :bd  :ls
//	:N (go to line N)  :[range]s/find/replace/[gi]  :[range]d  :[range]y
//	:[range]> and <  :noh  :set number/relativenumber (no… to turn off)
//	:help
//
// Ranges: N, N,M, ., $, %, '<,'> (the last Visual selection), .+N.
// Searches use Go's regular expressions; lower case ignores case unless
// there's a capital in it.

import (
	"fmt"
	"os"
	"path/filepath"
	"regexp"
	"sort"
	"strconv"
	"strings"
	"unicode"
)

// LineEdit is a line of text being typed, with its cursor.
type LineEdit struct {
	Text []rune
	Cur  int
}

// Insert types s at the cursor.
func (l *LineEdit) Insert(s string) {
	r := []rune(s)
	l.Text = append(l.Text[:l.Cur], append(r, l.Text[l.Cur:]...)...)
	l.Cur += len(r)
}

// String is the text.
func (l *LineEdit) String() string { return string(l.Text) }

// key edits the line; false means the key isn't an editing key.
func (l *LineEdit) key(k string) bool {
	switch k {
	case "<BS>", "<C-h>":
		if l.Cur > 0 {
			l.Text = append(l.Text[:l.Cur-1], l.Text[l.Cur:]...)
			l.Cur--
		}
	case "<Del>":
		if l.Cur < len(l.Text) {
			l.Text = append(l.Text[:l.Cur], l.Text[l.Cur+1:]...)
		}
	case "<Left>":
		l.Cur = max(0, l.Cur-1)
	case "<Right>":
		l.Cur = min(len(l.Text), l.Cur+1)
	case "<Home>", "<C-b>":
		l.Cur = 0
	case "<End>", "<C-e>":
		l.Cur = len(l.Text)
	case "<C-u>":
		l.Text, l.Cur = l.Text[l.Cur:], 0
	case "<C-w>":
		i := l.Cur
		for i > 0 && l.Text[i-1] == ' ' {
			i--
		}
		for i > 0 && l.Text[i-1] != ' ' && l.Text[i-1] != '/' {
			i--
		}
		l.Text = append(l.Text[:i], l.Text[l.Cur:]...)
		l.Cur = i
	default:
		if named(k) {
			return false
		}
		l.Insert(k)
	}
	return true
}

// openCmd starts typing a command (kind ":") or a search ("/" or "?").
func (e *Editor) openCmd(kind, text string) {
	e.cmd = &LineEdit{}
	e.cmd.Insert(text)
	e.cmdKind = kind
	e.cmdBefore = e.Win.Cur
	e.histAt = len(e.cmdHist[kind])
	e.Mode = Command
	e.Msg = ""
}

// CmdLine is what the bottom bar shows while typing a command: the kind
// (":", "/", "?"), the text, and where the cursor is in it.
func (e *Editor) CmdLine() (kind, text string, cur int) {
	if e.cmd == nil {
		return "", "", 0
	}
	return e.cmdKind, e.cmd.String(), e.cmd.Cur
}

// commandKey takes a key while typing a command or search.
func (e *Editor) commandKey(k string) {
	l := e.cmd
	switch k {
	case "<Esc>", "<C-c>":
		e.closeCmd()
		e.Win.Cur = e.cmdBefore
		return
	case "<CR>":
		text, kind := l.String(), e.cmdKind
		e.closeCmd()
		e.remember(kind, text)
		if kind == ":" {
			e.ex(text)
		} else {
			e.search(text, kind == "?")
		}
		return
	case "<BS>":
		if len(l.Text) == 0 {
			e.closeCmd()
			e.Win.Cur = e.cmdBefore
			return
		}
	case "<Up>", "<Down>":
		h := e.cmdHist[e.cmdKind]
		if k == "<Up>" && e.histAt > 0 {
			e.histAt--
		} else if k == "<Down>" && e.histAt < len(h) {
			e.histAt++
		}
		e.cmd = &LineEdit{}
		if e.histAt < len(h) {
			e.cmd.Insert(h[e.histAt])
		}
		return
	case "<Tab>":
		if e.cmdKind == ":" {
			e.completeCmd()
		}
		return
	case "<C-r>":
		return // registers in the command line: not yet
	}
	l.key(k)
	// Searching as you type: the cursor goes to the first match.
	if e.cmdKind != ":" {
		e.Win.Cur = e.cmdBefore
		if l.String() != "" {
			old := e.Search
			e.Search = l.String()
			if p, ok := e.searchFrom(e.cmdBefore, e.cmdKind == "?", 1); ok {
				e.Win.Cur = p
			}
			e.Highlight = true
			e.Search = old
			e.preview = l.String()
		}
	}
}

// closeCmd leaves the command line, back to Normal mode.
func (e *Editor) closeCmd() {
	e.cmd = nil
	e.preview = ""
	e.Mode = Normal
	e.clampNormal()
}

// remember keeps a command or search for Up to bring back.
func (e *Editor) remember(kind, text string) {
	if text == "" {
		return
	}
	h := e.cmdHist[kind]
	if len(h) > 0 && h[len(h)-1] == text {
		return
	}
	e.cmdHist[kind] = append(h, text)
}

// completeCmd is Tab on the command line: a command's name, or a file
// name after :e, :w, :sp or :vs.
func (e *Editor) completeCmd() {
	text := e.cmd.String()
	name, arg, hasArg := strings.Cut(text, " ")
	if !hasArg {
		for _, c := range exNames {
			if strings.HasPrefix(c, name) && c != name {
				e.cmd = &LineEdit{}
				e.cmd.Insert(c)
				return
			}
		}
		return
	}
	switch name {
	case "e", "edit", "w", "write", "sp", "split", "vs", "vsplit", "new", "vnew", "r", "read":
	default:
		return
	}
	dir, base := filepath.Split(arg)
	look := dir
	if look == "" {
		look = "."
	}
	if strings.HasPrefix(look, "~/") {
		look = home + look[1:]
	}
	entries, err := os.ReadDir(look)
	if err != nil {
		return
	}
	var matches []string
	for _, en := range entries {
		if strings.HasPrefix(en.Name(), base) && (base != "" || !strings.HasPrefix(en.Name(), ".")) {
			n := en.Name()
			if en.IsDir() {
				n += "/"
			}
			matches = append(matches, n)
		}
	}
	if len(matches) == 0 {
		return
	}
	sort.Strings(matches)
	// As much as all the matches share.
	common := matches[0]
	for _, m := range matches[1:] {
		for !strings.HasPrefix(m, common) {
			common = common[:len(common)-1]
		}
	}
	e.cmd = &LineEdit{}
	e.cmd.Insert(name + " " + dir + common)
	if len(matches) > 1 {
		e.say(false, "%s", strings.Join(matches, "  "))
	}
}

// exNames are the commands Tab completes, longest names first where two
// share a start, so the full name is offered.
var exNames = []string{"write", "wall", "wq", "wqall", "quit", "qall", "xit", "edit", "enew", "split", "vsplit",
	"new", "vnew", "close", "only", "bnext", "bprevious", "buffer", "bdelete", "buffers", "ls",
	"substitute", "nohlsearch", "set", "help", "delete", "yank", "sort"}

// ── Running commands ─────────────────────────────────────────────────────

// exRe reads a command: a range, a name, a "!" and the rest.
var exRe = regexp.MustCompile(`^\s*((?:[.$%]|'[<>a-z]|\d+|[+-]\d*)(?:\s*,\s*(?:[.$]|'[<>a-z]|\d+|[+-]\d*)(?:[+-]\d+)?)?(?:[+-]\d+)?)?\s*([a-zA-Z]+|[<>&!]|)(!?)\s*(.*)$`)

// ex carries out a : command.
func (e *Editor) ex(text string) {
	m := exRe.FindStringSubmatch(text)
	if m == nil {
		e.say(true, "Not a command I know: %s", text)
		return
	}
	rng, name, bang, arg := m[1], m[2], m[3] == "!", strings.TrimSpace(m[4])
	w := e.Win
	b := w.Doc.Buf
	// A substitute's own punctuation counts as its separator: :s/a/b/.
	if name == "s" || name == "substitute" {
		name = "s"
		arg = strings.TrimSpace(m[3] + m[4])
	}
	from, to, err := e.lineRange(rng)
	if err != nil {
		e.say(true, "%v", err)
		return
	}
	// A line number alone: go there.
	if name == "" && arg == "" {
		if rng != "" {
			w.Cur = Pos{to, firstNonBlank(b.Lines[to])}
			e.clampNormal()
		}
		return
	}
	d := w.Doc
	switch name {
	case "w", "write":
		if arg != "" && !bang {
			if _, err := os.Stat(arg); err == nil {
				e.say(true, "%s exists already: :w! %s replaces it", arg, arg)
				return
			}
		}
		e.save(d, arg)
	case "wa", "wall":
		for _, x := range e.Docs {
			if x.Modified() {
				e.save(x, "")
			}
		}
	case "q", "quit", "clo", "close":
		if len(e.Windows()) > 1 {
			e.closeWin()
			return
		}
		if name == "clo" || name == "close" {
			e.say(true, "It's the last pane: :q leaves Jewel.")
			return
		}
		e.quitCmd(bang)
	case "qa", "qall", "quita", "quitall":
		e.quitCmd(bang)
	case "wq", "x", "xit", "exit":
		if (name == "wq" || d.Modified()) && !e.save(d, arg) {
			return
		}
		if len(e.Windows()) > 1 {
			e.closeWin()
			return
		}
		e.quitCmd(false)
	case "wqa", "wqall", "xa", "xall":
		for _, x := range e.Docs {
			if x.Modified() && !e.save(x, "") {
				return
			}
		}
		e.quit()
	case "e", "edit":
		switch {
		case arg == "" && bang:
			if err := d.Reload(); err != nil {
				e.say(true, "%v", err)
			}
			w.Cur = b.Clamp(w.Cur)
		case arg == "":
			e.say(false, "%s", ShortPath(d.Path))
		default:
			if err := e.open(expand(arg)); err != nil {
				e.say(true, "%v", err)
			}
		}
	case "ene", "enew":
		nd := NewScratch()
		e.Docs = append(e.Docs, nd)
		e.show(nd)
	case "sp", "split", "new", "vs", "vsplit", "vnew", "vne":
		e.splitWin(strings.HasPrefix(name, "v"))
		switch {
		case arg != "":
			if err := e.open(expand(arg)); err != nil {
				e.say(true, "%v", err)
			}
		case name == "new" || strings.HasPrefix(name, "vne"):
			nd := NewScratch()
			e.Docs = append(e.Docs, nd)
			e.show(nd)
		}
	case "on", "only":
		e.root = &node{win: w}
		e.Resize(e.W, e.H)
	case "bn", "bnext":
		e.cycleDoc(1)
	case "bp", "bprevious", "bprev", "bN":
		e.cycleDoc(-1)
	case "b", "buffer":
		if n, err := strconv.Atoi(arg); err == nil && n >= 1 && n <= len(e.Docs) {
			e.show(e.Docs[n-1])
			return
		}
		for _, x := range e.Docs {
			if strings.Contains(x.Path, arg) {
				e.show(x)
				return
			}
		}
		e.say(true, "No open file matches %q", arg)
	case "bd", "bdelete", "bw":
		if err := e.dropDoc(d, bang); err != nil {
			e.say(true, "%v", err)
		}
	case "ls", "buffers", "files":
		e.openPalette("buffers")
	case "s":
		e.substitute(from, to, arg)
	case "d", "delete", "y", "yank", ">", "<":
		c := cmd{op: map[string]string{"d": "d", "delete": "d", "y": "y", "yank": "y", ">": ">", "<": "<"}[name]}
		if len(arg) == 1 && unicode.IsLetter(rune(arg[0])) {
			c.reg = rune(arg[0])
		}
		e.operate(c, Pos{from, 0}, Pos{to, 0}, linewise)
	case "noh", "nohlsearch":
		e.Highlight = false
	case "set", "se":
		e.set(arg)
	case "sort", "sor":
		lines := append([]string{}, b.Lines[from:to+1]...)
		if rng == "" {
			lines = append([]string{}, b.Lines...)
			from, to = 0, len(b.Lines)-1
		}
		sort.Strings(lines)
		d.Hist.Save(b, w.Cur, "")
		b.splice(from, to+1, lines)
		b.touched(from)
	case "h", "help":
		e.openPalette("help")
	case "noti":
		// :noti event — let the companion know something (for testing).
		e.notice(arg, "")
	default:
		e.say(true, "Not a command I know: %s (F1 shows them all)", name)
	}
}

// quitCmd leaves, refusing when there are unsaved changes unless bang.
func (e *Editor) quitCmd(bang bool) {
	if !bang {
		for _, d := range e.Docs {
			if d.Modified() {
				e.say(true, "%s has unsaved changes: :w saves, :q! leaves without saving", d.Name())
				return
			}
		}
	}
	e.quit()
}

// expand turns ~/ into the home folder.
func expand(p string) string {
	if strings.HasPrefix(p, "~/") {
		return home + p[1:]
	}
	return p
}

// set is :set.
func (e *Editor) set(arg string) {
	for _, opt := range strings.Fields(arg) {
		on := !strings.HasPrefix(opt, "no")
		switch strings.TrimPrefix(opt, "no") {
		case "nu", "number":
			e.Number = on
		case "rnu", "relativenumber":
			e.Relative = on
		case "et", "expandtab":
			e.Win.Doc.Tabs = !on
		case "wrap":
			for _, w := range e.Windows() {
				w.Wrap = on
				w.Left = 0
			}
		default:
			e.say(true, "Jewel has no option %q (number, relativenumber, wrap, expandtab)", opt)
		}
	}
}

// lineRange reads a range ("5", "3,7", "%", "'<,'>", ".,$", ".+2") as
// line indexes from 0. No range is the cursor's line.
func (e *Editor) lineRange(r string) (int, int, error) {
	w := e.Win
	last := len(w.Doc.Buf.Lines) - 1
	if r == "" {
		return w.Cur.Line, w.Cur.Line, nil
	}
	if r == "%" {
		return 0, last, nil
	}
	one := func(s string) (int, error) {
		s = strings.TrimSpace(s)
		base := w.Cur.Line
		rest := s
		switch {
		case strings.HasPrefix(s, "."):
			rest = s[1:]
		case strings.HasPrefix(s, "$"):
			base, rest = last, s[1:]
		case strings.HasPrefix(s, "'"):
			if len(s) < 2 {
				return 0, fmt.Errorf("a mark needs a name")
			}
			p, ok := w.Doc.Marks[rune(s[1])]
			if !ok {
				return 0, fmt.Errorf("no mark %c", s[1])
			}
			base, rest = p.Line, s[2:]
		default:
			i := 0
			for i < len(s) && s[i] >= '0' && s[i] <= '9' {
				i++
			}
			if i > 0 {
				n, _ := strconv.Atoi(s[:i])
				base, rest = n-1, s[i:]
			}
		}
		if rest != "" {
			d := 1
			if len(rest) > 1 {
				d, _ = strconv.Atoi(rest[1:])
			}
			if rest[0] == '-' {
				d = -d
			}
			base += d
		}
		return max(0, min(last, base)), nil
	}
	a, b, two := strings.Cut(r, ",")
	from, err := one(a)
	if err != nil {
		return 0, 0, err
	}
	to := from
	if two {
		if to, err = one(b); err != nil {
			return 0, 0, err
		}
	}
	if to < from {
		from, to = to, from
	}
	return from, to, nil
}

// ── Search ───────────────────────────────────────────────────────────────

// compile makes a search's regular expression: case is ignored unless the
// search has a capital in it. A search that isn't valid as a regular
// expression is looked for as plain text.
func compile(s string) *regexp.Regexp {
	flags := ""
	if !strings.ContainsFunc(strings.ReplaceAll(s, `\b`, ""), unicode.IsUpper) {
		flags = "(?i)"
	}
	re, err := regexp.Compile(flags + s)
	if err != nil {
		re = regexp.MustCompile(flags + regexp.QuoteMeta(s))
	}
	return re
}

// search is / or ? with Enter: find it and go there.
func (e *Editor) search(s string, back bool) {
	if s == "" {
		s = e.Search
	}
	if s == "" {
		return
	}
	e.Search, e.searchBack, e.Highlight = s, back, true
	if p, ok := e.searchFrom(e.cmdBefore, back, 1); ok {
		e.Win.Doc.Marks['\''] = e.cmdBefore
		e.Win.Cur = p
	}
	e.clampNormal()
}

// searchFrom finds the nth match after (or before) p, wrapping round the
// ends of the text, and says when it wrapped or found nothing.
func (e *Editor) searchFrom(p Pos, back bool, n int) (Pos, bool) {
	if e.Search == "" {
		e.say(true, "Nothing searched for yet: / to search.")
		return p, false
	}
	re := compile(e.Search)
	b := e.Win.Doc.Buf
	at := p
	wrapped := false
	for k := 0; k < n; k++ {
		q, w, ok := findRe(b, re, at, back)
		if !ok {
			e.say(true, "Not found: %s", e.Search)
			return p, false
		}
		wrapped = wrapped || w
		at = q
	}
	if wrapped {
		if back {
			e.say(false, "Reached the top, carried on from the bottom.")
		} else {
			e.say(false, "Reached the end, carried on from the top.")
		}
	}
	return at, true
}

// findRe finds the next match of re strictly after p (before it, going
// back), and whether it had to wrap round to find it.
func findRe(b *Buffer, re *regexp.Regexp, p Pos, back bool) (Pos, bool, bool) {
	n := len(b.Lines)
	for k := 0; k <= n; k++ {
		var l int
		if back {
			l = ((p.Line-k)%n + n) % n
		} else {
			l = (p.Line + k) % n
		}
		line := b.Lines[l]
		ms := re.FindAllStringIndex(line, -1)
		if back {
			for i := len(ms) - 1; i >= 0; i-- {
				c := lineLen(line[:ms[i][0]])
				if k > 0 || c < p.Col {
					return Pos{l, c}, k > 0 && l > p.Line, true
				}
			}
		} else {
			for _, m := range ms {
				c := lineLen(line[:m[0]])
				if k > 0 || c > p.Col {
					return Pos{l, c}, k > 0 && l < p.Line, true
				}
			}
		}
	}
	return p, false, false
}

// Matches is where the search matches on a line, as column ranges, for
// lighting them up.
func (e *Editor) Matches(d *Doc, line int) [][2]int {
	s := e.Search
	if e.preview != "" {
		s = e.preview
	}
	if (!e.Highlight && e.preview == "") || s == "" {
		return nil
	}
	l := d.Buf.Lines[line]
	var out [][2]int
	for _, m := range compile(s).FindAllStringIndex(l, -1) {
		if m[1] > m[0] {
			out = append(out, [2]int{lineLen(l[:m[0]]), lineLen(l[:m[1]])})
		}
	}
	return out
}

// substitute is :s/find/replace/flags over lines from..to. \1 and & in the
// replacement are what the brackets and the whole match found.
func (e *Editor) substitute(from, to int, arg string) {
	if arg == "" {
		e.say(true, "Substitute needs /find/replace/: :s/old/new/g")
		return
	}
	sep := string([]rune(arg)[0])
	parts := splitUnescaped(arg[len(sep):], sep)
	if len(parts) < 2 {
		parts = append(parts, "")
	}
	find, repl := parts[0], parts[1]
	flags := ""
	if len(parts) > 2 {
		flags = parts[2]
	}
	if find == "" {
		find = e.Search
	}
	re := compile(find)
	if strings.Contains(flags, "i") && !strings.HasPrefix(re.String(), "(?i)") {
		re = regexp.MustCompile("(?i)" + re.String())
	}
	// Vim's \1 and & become Go's ${1} and ${0}; a $ meant literally is $$.
	var r strings.Builder
	for i := 0; i < len(repl); i++ {
		switch c := repl[i]; {
		case c == '\\' && i+1 < len(repl):
			i++
			if repl[i] >= '0' && repl[i] <= '9' {
				r.WriteString("${" + string(repl[i]) + "}")
			} else if repl[i] == 'n' {
				r.WriteString("\n")
			} else {
				r.WriteByte(repl[i])
			}
		case c == '&':
			r.WriteString("${0}")
		case c == '$':
			r.WriteString("$$")
		default:
			r.WriteByte(c)
		}
	}
	w := e.Win
	b := w.Doc.Buf
	count, lines := 0, 0
	w.Doc.Hist.Save(b, w.Cur, "")
	out := append([]string{}, b.Lines[from:to+1]...)
	var rebuilt []string
	for _, l := range out {
		n := 0
		var res string
		if strings.Contains(flags, "g") {
			n = len(re.FindAllStringIndex(l, -1))
			res = re.ReplaceAllString(l, r.String())
		} else if m := re.FindStringSubmatchIndex(l); m != nil {
			n = 1
			res = l[:m[0]] + string(re.ExpandString(nil, r.String(), l, m)) + l[m[1]:]
		} else {
			res = l
		}
		if n > 0 {
			count += n
			lines++
		}
		rebuilt = append(rebuilt, strings.Split(res, "\n")...)
	}
	if count == 0 {
		w.Doc.Hist.Undo(b, w.Cur)
		e.say(true, "Not found: %s", find)
		return
	}
	b.splice(from, to+1, rebuilt)
	b.touched(from)
	w.Doc.Hist.Break()
	w.Cur = Pos{min(to, len(b.Lines)-1), 0}
	e.Search, e.Highlight = find, false
	e.say(false, "%d replaced on %d lines.", count, lines)
}

// splitUnescaped splits s at each sep not after a backslash, keeping
// other backslashes (they mean things to the regular expression).
func splitUnescaped(s, sep string) []string {
	var parts []string
	var cur strings.Builder
	for i := 0; i < len(s); i++ {
		if s[i] == '\\' && i+1 < len(s) && string(s[i+1]) == sep {
			cur.WriteString(sep)
			i++
			continue
		}
		if string(s[i]) == sep {
			parts = append(parts, cur.String())
			cur.Reset()
			continue
		}
		cur.WriteByte(s[i])
	}
	return append(parts, cur.String())
}
