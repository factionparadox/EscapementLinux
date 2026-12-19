package jewel

// insert.go is Insert mode: typing, the keys most editors share (the
// arrows, Home, End, Ctrl+Backspace), indenting as you go, and completion:
// from a language server for Go, from Escapement's packages inside a
// config.star's packages(…), and otherwise from the words already in the
// open files.

import (
	"context"
	"os/exec"
	"sort"
	"strings"
	"time"
	"unicode/utf8"
)

// Completion is the list of suggestions shown under the cursor.
type Completion struct {
	Items []CompItem
	Sel   int
	From  Pos // where the word being completed starts
	all   []CompItem
	src   string // "lsp", "packages" or "words"
}

// CompItem is one suggestion.
type CompItem struct {
	Label, Detail string
	Text          string // what goes in (Label if empty)
}

// insertKey takes a key in Insert mode.
func (e *Editor) insertKey(k string) {
	w := e.Win
	b := w.Doc.Buf
	if e.inChange {
		e.change = append(e.change, k)
	}
	if e.Completion != nil && e.completionKey(k) {
		return
	}
	switch k {
	case "<Esc>", "<C-c>", "<C-[>":
		e.Completion = nil
		e.Mode = Normal
		w.Doc.Hist.Break()
		e.endChange()
		// Vim's cursor steps back onto the last character typed.
		if w.Cur.Col > 0 {
			w.Cur.Col--
		}
		e.clampNormal()
		w.Want = VisCol(b.Lines[w.Cur.Line], w.Cur.Col)
		return
	case "<CR>":
		e.newline()
	case "<Tab>":
		if e.Win.Doc.Tabs {
			e.insertText("\t")
		} else {
			e.insertText(strings.Repeat(" ", TabWidth-VisCol(b.Lines[w.Cur.Line], w.Cur.Col)%TabWidth))
		}
	case "<S-Tab>":
		w.Doc.Hist.Save(b, w.Cur, "")
		before := b.LineLen(w.Cur.Line)
		e.shiftLines(w.Cur.Line, w.Cur.Line, -1)
		w.Cur.Col = max(0, w.Cur.Col-(before-b.LineLen(w.Cur.Line)))
	case "<BS>", "<C-h>":
		e.backspace()
	case "<Del>":
		if to := b.Right(w.Cur); to != w.Cur {
			w.Doc.Hist.Save(b, w.Cur, "del")
			b.Delete(w.Cur, to)
			w.Doc.Hist.After(w.Cur)
		}
	case "<C-w>", "<C-BS>":
		from := b.WordLeft(w.Cur)
		if from != w.Cur {
			w.Doc.Hist.Save(b, w.Cur, "")
			b.Delete(from, w.Cur)
			w.Cur = from
		}
	case "<C-u>":
		from := Pos{w.Cur.Line, firstNonBlank(b.Lines[w.Cur.Line])}
		if w.Cur.Col <= from.Col {
			from.Col = 0
		}
		w.Doc.Hist.Save(b, w.Cur, "")
		b.Delete(from, w.Cur)
		w.Cur = from
	case "<Left>":
		w.Cur = b.Left(w.Cur)
	case "<Right>":
		w.Cur = b.Right(w.Cur)
	case "<Up>", "<Down>":
		d := 1
		if k == "<Up>" {
			d = -1
		}
		l := max(0, min(len(b.Lines)-1, w.Cur.Line+d))
		w.Cur = Pos{l, ColAt(b.Lines[l], w.Want)}
		w.Doc.Hist.Break()
		return
	case "<Home>":
		w.Cur = b.Home(w.Cur)
	case "<End>":
		w.Cur.Col = b.LineLen(w.Cur.Line)
	case "<C-Left>":
		w.Cur = b.WordLeft(w.Cur)
	case "<C-Right>":
		w.Cur = b.WordRight(w.Cur)
	case "<C-Home>":
		w.Cur = Pos{}
	case "<C-End>":
		w.Cur = b.End()
	case "<PageUp>", "<PageDown>":
		d := max(1, w.H-2)
		if k == "<PageUp>" {
			d = -d
		}
		l := max(0, min(len(b.Lines)-1, w.Cur.Line+d))
		w.Top = max(0, min(len(b.Lines)-1, w.Top+d))
		w.Cur = Pos{l, ColAt(b.Lines[l], w.Want)}
	case "<C-z>":
		if p, ok := w.Doc.Hist.Undo(b, w.Cur); ok {
			w.Cur = b.Clamp(p)
		}
	case "<C-y>":
		if p, ok := w.Doc.Hist.Redo(b, w.Cur); ok {
			w.Cur = b.Clamp(p)
		}
	case "<C-v>":
		if r := e.getReg('+'); r.Text != "" {
			e.insertText(r.Text)
		}
	case "<C-r>":
		// Ctrl+R then a register's name: its text, as Vim does. The name
		// comes as the next key, so wait for it.
		e.pending = []string{"<C-r>"}
		return
	case "<C-Space>", "<C-n>", "<C-p>":
		e.complete(true)
		return
	default:
		if len(e.pending) == 1 && e.pending[0] == "<C-r>" {
			e.pending = nil
			if !named(k) {
				e.insertText(e.getReg([]rune(k)[0]).Text)
			}
			return
		}
		if named(k) {
			return
		}
		e.insertText(k)
		// Typing a "." in Go asks the language server what can follow;
		// in a config.star's packages(…), three letters ask wind.
		if k == "." && w.Doc.HL.Lang == Go {
			e.complete(false)
		} else if wordChar([]rune(k)[0]) && e.Completion == nil && e.inPackages() && len([]rune(e.wordBefore())) >= 2 {
			e.complete(false)
		}
		return
	}
	w.Doc.Hist.Break()
	w.Want = VisCol(b.Lines[w.Cur.Line], w.Cur.Col)
}

// insertText types text at the cursor. Runs of typing join one undo step.
func (e *Editor) insertText(text string) {
	w := e.Win
	b := w.Doc.Buf
	kind := ""
	if utf8.RuneCountInString(text) == 1 && text != "\n" {
		kind = "type"
	}
	w.Doc.Hist.Save(b, w.Cur, kind)
	w.Cur = b.Insert(w.Cur, text)
	w.Doc.Hist.After(w.Cur)
	w.Want = VisCol(b.Lines[w.Cur.Line], w.Cur.Col)
	if e.Completion != nil {
		e.refineCompletion()
	}
}

// newline is Enter: a new line at the same indent, one step further in
// after a line that opens a block (":", "{", "(", "[", then, do).
func (e *Editor) newline() {
	w := e.Win
	b := w.Doc.Buf
	ind := e.indentFor(w.Cur.Line, true)
	before := string([]rune(b.Lines[w.Cur.Line])[:w.Cur.Col])
	if strings.TrimSpace(before) == "" {
		ind = before // Enter inside an indent doesn't double it
	}
	// Enter between brackets ("(|)") opens them onto three lines.
	after := []rune(b.Lines[w.Cur.Line])[w.Cur.Col:]
	t := strings.TrimRight(before, " \t")
	if t != "" && len(after) > 0 && strings.ContainsRune(")]}", after[0]) && strings.ContainsAny(t[len(t)-1:], "([{") {
		outer := b.Indent(w.Cur.Line)
		inner := outer + e.unit()
		w.Doc.Hist.Save(b, w.Cur, "")
		end := b.Insert(w.Cur, "\n"+inner+"\n"+outer)
		w.Cur = Pos{end.Line - 1, lineLen(inner)}
		w.Doc.Hist.Break()
		return
	}
	e.insertText("\n" + ind)
	w.Doc.Hist.Break()
}

// indentFor is the indent for a new line after (or before) line l: the
// same as l's, one step more after a line that opens a block.
func (e *Editor) indentFor(l int, below bool) string {
	b := e.Win.Doc.Buf
	ind := b.Indent(l)
	if !below {
		return ind
	}
	line := strings.TrimRight(b.Lines[l], " \t")
	if c, _, ok := strings.Cut(line, "#"); ok && e.Win.Doc.HL.Lang != Go {
		line = strings.TrimRight(c, " \t")
	}
	if line == "" {
		return ind
	}
	if strings.ContainsAny(line[len(line)-1:], ":{([") ||
		(e.Win.Doc.HL.Lang == Shell && (strings.HasSuffix(line, " then") || strings.HasSuffix(line, " do") || line == "then" || line == "do")) {
		ind += e.unit()
	}
	return ind
}

// backspace deletes back a character, or in an indent of spaces a whole
// step, or a pair of brackets typed together.
func (e *Editor) backspace() {
	w := e.Win
	b := w.Doc.Buf
	if w.Cur == (Pos{}) {
		return
	}
	from := b.Left(w.Cur)
	before := string([]rune(b.Lines[w.Cur.Line])[:w.Cur.Col])
	if w.Cur.Col > 0 && strings.Trim(before, " ") == "" && !w.Doc.Tabs {
		from = Pos{w.Cur.Line, w.Cur.Col - ((w.Cur.Col-1)%TabWidth + 1)}
	}
	w.Doc.Hist.Save(b, w.Cur, "back")
	b.Delete(from, w.Cur)
	w.Cur = from
	w.Doc.Hist.After(w.Cur)
	if e.Completion != nil {
		if w.Cur.Before(e.Completion.From) || w.Cur == e.Completion.From {
			e.Completion = nil
		} else {
			e.refineCompletion()
		}
	}
}

// ── Completion ───────────────────────────────────────────────────────────

// wordBefore is the part of a word just before the cursor.
func (e *Editor) wordBefore() string {
	s := []rune(e.Win.Doc.Buf.Lines[e.Win.Cur.Line])[:e.Win.Cur.Col]
	i := len(s)
	for i > 0 && (wordChar(s[i-1]) || s[i-1] == '-') {
		i--
	}
	return string(s[i:])
}

// inPackages reports whether the cursor is inside a quoted name in a
// config.star's packages(…), where completion offers package names.
func (e *Editor) inPackages() bool {
	d := e.Win.Doc
	if !IsConfig(d.Path) {
		return false
	}
	// Look back from the cursor for an unclosed packages( or carry(.
	text := d.Buf.Slice(Pos{max(0, e.Win.Cur.Line-50), 0}, e.Win.Cur)
	i := max(strings.LastIndex(text, "packages("), strings.LastIndex(text, "carry("))
	if i < 0 || strings.Contains(text[i:], ")") {
		return false
	}
	return strings.Count(text[i:], `"`)%2 == 1
}

// complete opens the suggestions for the word before the cursor. asked is
// set when the person asked (Ctrl+Space), so "nothing" is said out loud.
func (e *Editor) complete(asked bool) {
	w := e.Win
	word := e.wordBefore()
	from := Pos{w.Cur.Line, w.Cur.Col - lineLen(word)}
	switch {
	case w.Doc.HL.Lang == Go && e.serverFor(w.Doc) != nil:
		e.lspComplete(w.Doc, from)
	case e.inPackages():
		e.packageComplete(word, from)
	default:
		items := e.bufferWords(word)
		if len(items) == 0 {
			if asked {
				e.say(false, "No suggestions here.")
			}
			return
		}
		e.showCompletion(items, from, "words")
	}
}

// showCompletion opens the list (if there's anything to show).
func (e *Editor) showCompletion(items []CompItem, from Pos, src string) {
	if e.Mode != Insert {
		return
	}
	e.Completion = &Completion{all: items, From: from, src: src}
	e.refineCompletion()
}

// refineCompletion narrows the list to what matches the word typed so far.
func (e *Editor) refineCompletion() {
	c := e.Completion
	w := e.Win
	if w.Cur.Line != c.From.Line || w.Cur.Col < c.From.Col {
		e.Completion = nil
		return
	}
	typed := strings.ToLower(string([]rune(w.Doc.Buf.Lines[w.Cur.Line])[c.From.Col:w.Cur.Col]))
	c.Items = c.Items[:0]
	for _, it := range c.all {
		if strings.HasPrefix(strings.ToLower(it.Label), typed) {
			c.Items = append(c.Items, it)
		}
	}
	// Then anything containing it, after those that start with it.
	for _, it := range c.all {
		l := strings.ToLower(it.Label)
		if typed != "" && !strings.HasPrefix(l, typed) && strings.Contains(l, typed) {
			c.Items = append(c.Items, it)
		}
	}
	if len(c.Items) == 0 || (len(c.Items) == 1 && strings.EqualFold(c.Items[0].Label, typed)) {
		e.Completion = nil
		return
	}
	c.Sel = min(c.Sel, len(c.Items)-1)
}

// completionKey handles a key while the list is open; false lets the key
// through to typing.
func (e *Editor) completionKey(k string) bool {
	c := e.Completion
	switch k {
	case "<Down>", "<C-n>":
		c.Sel = (c.Sel + 1) % len(c.Items)
	case "<Up>", "<C-p>":
		c.Sel = (c.Sel - 1 + len(c.Items)) % len(c.Items)
	case "<Tab>", "<CR>":
		e.acceptCompletion()
	case "<Esc>":
		e.Completion = nil
	default:
		return false
	}
	return true
}

// acceptCompletion puts the chosen suggestion in place of the word typed.
func (e *Editor) acceptCompletion() {
	c := e.Completion
	e.Completion = nil
	it := c.Items[c.Sel]
	text := it.Text
	if text == "" {
		text = it.Label
	}
	w := e.Win
	w.Doc.Hist.Save(w.Doc.Buf, w.Cur, "")
	w.Doc.Buf.Delete(c.From, w.Cur)
	w.Cur = w.Doc.Buf.Insert(c.From, text)
	w.Doc.Hist.Break()
}

// bufferWords are the words in the open files starting with prefix (or,
// with no prefix, none: an empty list isn't worth showing).
func (e *Editor) bufferWords(prefix string) []CompItem {
	if prefix == "" {
		return nil
	}
	seen := map[string]bool{prefix: true}
	var out []CompItem
	lp := strings.ToLower(prefix)
	for _, d := range e.Docs {
		for _, l := range d.Buf.Lines {
			for _, f := range strings.FieldsFunc(l, func(r rune) bool { return !wordChar(r) }) {
				if len(f) > len(prefix) && strings.HasPrefix(strings.ToLower(f), lp) && !seen[f] {
					seen[f] = true
					out = append(out, CompItem{Label: f})
				}
			}
		}
	}
	sort.Slice(out, func(i, j int) bool { return out[i].Label < out[j].Label })
	if len(out) > 200 {
		out = out[:200]
	}
	return out
}

// packageComplete asks wind for the packages whose names start with word,
// in the background, and shows them when it answers.
func (e *Editor) packageComplete(word string, from Pos) {
	wind, err := exec.LookPath("wind")
	if err != nil || word == "" {
		return
	}
	go func() {
		ctx, cancel := context.WithTimeout(context.Background(), 4*time.Second)
		defer cancel()
		out, err := exec.CommandContext(ctx, wind, "search", "--all", word).Output()
		if err != nil {
			return
		}
		var items []CompItem
		for _, line := range strings.Split(string(out), "\n") {
			f := strings.Fields(line)
			if len(f) > 0 && f[0] == "●" {
				f = f[1:]
			}
			if len(f) < 3 || !strings.HasPrefix(f[0], strings.ToLower(word)) {
				continue
			}
			// name, version, origin, then the description.
			items = append(items, CompItem{Label: f[0], Detail: strings.Join(f[3:], " ")})
		}
		e.Post(func(e *Editor) {
			if len(items) > 0 && e.Win.Cur.Line == from.Line {
				e.showCompletion(items, from, "packages")
			}
		})
	}()
}
