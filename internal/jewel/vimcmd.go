package jewel

// vimcmd.go is Normal mode's commands that aren't an operator and a motion:
// x, p, u, ., i and its kin, J, r, ~, the window commands (Ctrl+W), macros
// (q, @), marks (m), the leader (Space), and Visual mode's own (o, J, p, r).

import (
	"fmt"
	"regexp"
	"strconv"
	"strings"
	"unicode"
)

// command carries out a command that isn't an operator with a motion. k is
// its first key, rest the keys after it.
func (e *Editor) command(c cmd, k string, rest []string) int {
	w := e.Win
	b := w.Doc.Buf
	n := max(c.count, 1)
	visual := e.Mode == Visual || e.Mode == VisualLine
	need := func() (string, int) {
		if len(rest) == 0 {
			return "", needMore
		}
		return rest[0], done
	}

	if visual {
		switch k {
		case "o":
			w.Anchor, w.Cur = w.Cur, w.Anchor
			return done
		case "v", "V":
			want := Visual
			if k == "V" {
				want = VisualLine
			}
			if e.Mode == want {
				e.leaveVisual()
			} else {
				e.Mode = want
			}
			return done
		case "x", "<Del>":
			c.op = "d"
			e.visualOp(c)
			return done
		case "s":
			c.op = "c"
			e.visualOp(c)
			return done
		case "~", "u", "U":
			c.op = map[string]string{"~": "g~", "u": "gu", "U": "gU"}[k]
			e.visualOp(c)
			return done
		case "J":
			a, z, _ := e.selection()
			e.leaveVisual()
			w.Cur = a
			e.join(max(2, z.Line-a.Line+1), true)
			return done
		case "p", "P":
			// The selection is replaced by the register (which keeps what
			// it had: the selection goes nowhere).
			reg := e.getReg(c.reg)
			a, z, kind := e.selection()
			e.leaveVisual()
			c.op, c.reg = "d", '_'
			e.operate(c, a, z, kind)
			if kind == linewise {
				if !reg.Lines {
					reg = Register{reg.Text + "\n", true}
				}
				e.put(reg, a.Line > w.Cur.Line, 1)
			} else {
				w.Cur = a
				e.put(reg, false, 1)
			}
			return done
		case "r":
			ch, st := need()
			if st != done {
				return st
			}
			a, z, kind := e.selection()
			e.leaveVisual()
			if kind == inclusive {
				z = b.Right(z)
			}
			if kind == linewise {
				a, z = Pos{a.Line, 0}, Pos{z.Line, b.LineLen(z.Line)}
			}
			w.Doc.Hist.Save(b, w.Cur, "")
			t := []rune(b.Slice(a, z))
			for i, r := range t {
				if r != '\n' {
					t[i] = []rune(ch)[0]
				}
			}
			b.Delete(a, z)
			b.Insert(a, string(t))
			w.Cur = a
			return done
		case ":":
			e.leaveVisual()
			e.openCmd(":", "'<,'>")
			return done
		case "<C-c>", "<C-y>":
			a, z, kind := e.selection()
			c.op, c.reg = "y", '+'
			e.leaveVisual()
			e.operate(c, a, z, kind)
			return done
		}
	}

	switch k {
	case "x", "<Del>", "X":
		if b.LineLen(w.Cur.Line) == 0 {
			return done
		}
		c.op = "d"
		if k == "X" {
			if w.Cur.Col == 0 {
				return done
			}
			e.operate(c, Pos{w.Cur.Line, max(0, w.Cur.Col-n)}, w.Cur, exclusive)
		} else {
			e.operate(c, w.Cur, Pos{w.Cur.Line, min(b.LineLen(w.Cur.Line), w.Cur.Col+n)}, exclusive)
		}
	case "s":
		c.op = "c"
		end := Pos{w.Cur.Line, min(b.LineLen(w.Cur.Line), w.Cur.Col+n)}
		e.operate(c, w.Cur, end, exclusive)
	case "S":
		c.op = "c"
		e.operate(c, w.Cur, Pos{min(w.Cur.Line+n-1, len(b.Lines)-1), 0}, linewise)
	case "D", "C":
		c.op = strings.ToLower(k)
		l := min(w.Cur.Line+n-1, len(b.Lines)-1)
		e.operate(c, w.Cur, Pos{l, b.LineLen(l)}, exclusive)
	case "Y":
		c.op = "y"
		e.operate(c, w.Cur, Pos{min(w.Cur.Line+n-1, len(b.Lines)-1), 0}, linewise)
	case "p", "P":
		e.startChange(c.keys)
		e.put(e.getReg(c.reg), k == "p", n)
		e.endChange()
	case "u", "<C-z>":
		for i := 0; i < n; i++ {
			p, ok := w.Doc.Hist.Undo(b, w.Cur)
			if !ok {
				e.say(false, "Nothing to undo.")
				break
			}
			w.Cur = b.Clamp(p)
		}
		e.clampNormal()
	case "<C-r>":
		for i := 0; i < n; i++ {
			p, ok := w.Doc.Hist.Redo(b, w.Cur)
			if !ok {
				e.say(false, "Nothing to redo.")
				break
			}
			w.Cur = b.Clamp(p)
		}
		e.clampNormal()
	case ".":
		e.repeat(c.count)
	case "i", "a", "I", "A", "o", "O", "<Insert>":
		e.startChange(c.keys)
		w.Doc.Hist.Break()
		switch k {
		case "a":
			if b.LineLen(w.Cur.Line) > 0 {
				w.Cur.Col++
			}
		case "I":
			w.Cur.Col = firstNonBlank(b.Lines[w.Cur.Line])
		case "A":
			w.Cur.Col = b.LineLen(w.Cur.Line)
		case "o", "O":
			w.Doc.Hist.Save(b, w.Cur, "")
			ind := e.indentFor(w.Cur.Line, k == "o")
			if k == "o" {
				w.Cur = b.Insert(Pos{w.Cur.Line, b.LineLen(w.Cur.Line)}, "\n"+ind)
			} else {
				b.Insert(Pos{w.Cur.Line, 0}, ind+"\n")
				w.Cur = Pos{w.Cur.Line, lineLen(ind)}
			}
		}
		e.Mode = Insert
	case "v", "V":
		w.Anchor = w.Cur
		e.Mode = Visual
		if k == "V" {
			e.Mode = VisualLine
		}
	case ":":
		if c.count > 0 {
			e.openCmd(":", fmt.Sprintf(".,.+%d", c.count-1))
		} else {
			e.openCmd(":", "")
		}
	case "/", "?":
		e.openCmd(k, "")
	case "J":
		e.startChange(c.keys)
		e.join(max(2, n), true)
		e.endChange()
	case "~":
		e.startChange(c.keys)
		end := Pos{w.Cur.Line, min(b.LineLen(w.Cur.Line), w.Cur.Col+n)}
		c.op = "g~"
		cur := end
		e.operate(c, w.Cur, end, exclusive)
		w.Cur = cur
		e.clampNormal()
	case "r":
		ch, st := need()
		if st != done {
			return st
		}
		if w.Cur.Col+n > b.LineLen(w.Cur.Line) {
			return bad
		}
		e.startChange(c.keys)
		w.Doc.Hist.Save(b, w.Cur, "")
		end := Pos{w.Cur.Line, w.Cur.Col + n}
		b.Delete(w.Cur, end)
		if ch == "<CR>" {
			w.Cur = b.Insert(w.Cur, "\n")
		} else if !named(ch) {
			b.Insert(w.Cur, strings.Repeat(ch, n))
			w.Cur = Pos{w.Cur.Line, w.Cur.Col + n - 1}
		}
		e.endChange()
	case "<C-a>", "<C-x>":
		e.startChange(c.keys)
		if k == "<C-x>" {
			n = -n
		}
		e.increment(n)
		e.endChange()
	case "q":
		if e.recording != 0 {
			// The q that stops it is recorded too: leave it out.
			keys := e.recorded[:max(0, len(e.recorded)-1)]
			e.regs[e.recording] = Register{Text: strings.Join(keys, "\x00")}
			e.say(false, "Recorded into %c: @%c plays it.", e.recording, e.recording)
			e.recording = 0
			return done
		}
		r, st := need()
		if st != done {
			return st
		}
		if len(r) != 1 || !unicode.IsLetter([]rune(r)[0]) {
			return bad
		}
		e.recording, e.recorded = []rune(r)[0], nil
	case "@":
		r, st := need()
		if st != done {
			return st
		}
		reg := []rune(r)[0]
		if reg == '@' {
			reg = e.lastMacro
		}
		if reg == 0 {
			return bad
		}
		e.lastMacro = reg
		keys := strings.Split(e.regs[reg].Text, "\x00")
		e.replaying = true
		for i := 0; i < n; i++ {
			for _, key := range keys {
				if key != "" {
					e.Key(key)
				}
			}
		}
		e.replaying = false
	case "m":
		r, st := need()
		if st != done {
			return st
		}
		w.Doc.Marks[[]rune(r)[0]] = w.Cur
	case "Z":
		r, st := need()
		if st != done {
			return st
		}
		switch r {
		case "Z":
			if w.Doc.Modified() && !e.save(w.Doc, "") {
				return done
			}
			e.closeOrLeave(false)
		case "Q":
			e.closeOrLeave(true)
		}
	case "z":
		r, st := need()
		if st != done {
			return st
		}
		switch r {
		case "z", ".":
			w.Top = max(0, w.Cur.Line-w.H/2)
		case "t", "<CR>":
			w.Top = w.Cur.Line
		case "b", "-":
			w.Top = max(0, w.Cur.Line-w.H+1)
		}
	case "<C-e>":
		w.Top = min(w.Top+n, len(b.Lines)-1)
		if w.Cur.Line < w.Top {
			w.Cur.Line = w.Top
		}
	case "<C-y>":
		w.Top = max(0, w.Top-n)
		if w.Cur.Line > w.Top+w.H-1 {
			w.Cur.Line = w.Top + w.H - 1
		}
	case "<C-w>":
		r, st := need()
		if st != done {
			return st
		}
		e.windowCmd(r)
	case "<C-g>":
		e.say(false, "%s · %d lines · line %d", ShortPath(w.Doc.Path), len(b.Lines), w.Cur.Line+1)
	case "g":
		r, st := need()
		if st != done {
			return st
		}
		switch r {
		case "d":
			e.definition()
		case "t":
			e.cycleDoc(1)
		case "T":
			e.cycleDoc(-1)
		case "f":
			e.openUnder()
		case "J":
			e.join(max(2, n), false)
		case "v":
			if a, ok := w.Doc.Marks['<']; ok {
				w.Anchor, w.Cur = a, w.Doc.Marks['>']
				e.Mode = Visual
			}
		default:
			return bad
		}
	case "K":
		e.hover()
	case " ":
		r, st := need()
		if st != done {
			return st
		}
		e.leader(r)
	default:
		return bad
	}
	return done
}

// leaveVisual goes back to Normal mode, remembering the selection for gv
// and for '<,'> in a : command.
func (e *Editor) leaveVisual() {
	a, z := order(e.Win.Anchor, e.Win.Cur)
	e.Win.Doc.Marks['<'], e.Win.Doc.Marks['>'] = a, z
	e.Mode = Normal
}

// leader is Space followed by a key: Jewel's palette and quick commands.
func (e *Editor) leader(k string) {
	switch k {
	case "f", " ":
		e.openPalette("files")
	case "b":
		e.openPalette("buffers")
	case "c", ":":
		e.openPalette("commands")
	case "?", "h":
		e.openPalette("help")
	case "w":
		e.save(e.Win.Doc, "")
	case "q":
		e.closeOrLeave(false)
	case "/":
		e.openPalette("lines")
	case "d":
		e.openPalette("problems")
	}
}

// LeaderHint is what the bottom bar shows after Space, before the next key.
const LeaderHint = "f files · b open files · c commands · / lines · d problems · w save · q close · ? help"

// windowCmd is Ctrl+W and a key: moving among panes, splitting, closing.
func (e *Editor) windowCmd(k string) {
	// Ctrl+W Ctrl+H is the same as Ctrl+W h, and so on.
	if strings.HasPrefix(k, "<C-") {
		k = strings.TrimSuffix(strings.TrimPrefix(k, "<C-"), ">")
	}
	switch k {
	case "h", "<Left>":
		e.focusDir("h")
	case "j", "<Down>":
		e.focusDir("j")
	case "k", "<Up>":
		e.focusDir("k")
	case "l", "<Right>":
		e.focusDir("l")
	case "w", "W":
		ws := e.Windows()
		i := indexWin(ws, e.Win)
		step := 1
		if k == "W" {
			step = len(ws) - 1
		}
		e.Win = ws[(i+step)%len(ws)]
	case "s", "S":
		e.splitWin(false)
	case "v":
		e.splitWin(true)
	case "q", "c":
		e.closeOrLeave(false)
	case "o":
		e.root = &node{win: e.Win}
		e.Resize(e.W, e.H)
	case "=":
		e.Resize(e.W, e.H)
	}
}

// closeOrLeave closes this pane, or leaves Jewel if it's the last.
func (e *Editor) closeOrLeave(force bool) {
	if len(e.Windows()) > 1 {
		e.closeWin()
		return
	}
	e.leave(force)
}

// join is J: n lines into one, with a space between (none with gJ), and the
// next lines' indents taken out.
func (e *Editor) join(n int, spaced bool) {
	w := e.Win
	b := w.Doc.Buf
	w.Doc.Hist.Save(b, w.Cur, "")
	for k := 1; k < n && w.Cur.Line < len(b.Lines)-1; k++ {
		l := w.Cur.Line
		head := strings.TrimRight(b.Lines[l], " \t")
		tail := b.Lines[l+1]
		if spaced {
			tail = strings.TrimLeft(tail, " \t")
		}
		sep := ""
		if spaced && head != "" && tail != "" && !strings.HasPrefix(tail, ")") {
			sep = " "
		}
		b.splice(l, l+2, []string{head + sep + tail})
		b.touched(l)
		w.Cur = Pos{l, lineLen(head)}
	}
	w.Doc.Hist.Break()
}

// increment is Ctrl+A and Ctrl+X: the number at or after the cursor on the
// line, plus n.
var numberRe = regexp.MustCompile(`-?\d+`)

func (e *Editor) increment(n int) {
	w := e.Win
	b := w.Doc.Buf
	line := b.Lines[w.Cur.Line]
	runes := []rune(line)
	for _, m := range numberRe.FindAllStringIndex(line, -1) {
		start, end := lineLen(line[:m[0]]), lineLen(line[:m[1]])
		if end <= w.Cur.Col {
			continue
		}
		v, err := strconv.Atoi(line[m[0]:m[1]])
		if err != nil {
			return
		}
		s := strconv.Itoa(v + n)
		w.Doc.Hist.Save(b, w.Cur, "")
		b.splice(w.Cur.Line, w.Cur.Line+1, []string{string(runes[:start]) + s + string(runes[end:])})
		b.touched(w.Cur.Line)
		w.Cur.Col = start + lineLen(s) - 1
		return
	}
}

// openUnder is gf: open the file named under the cursor.
func (e *Editor) openUnder() {
	s := []rune(e.Win.Doc.Buf.Lines[e.Win.Cur.Line])
	c := min(e.Win.Cur.Col, max(0, len(s)-1))
	ok := func(r rune) bool { return wordChar(r) || strings.ContainsRune("/.-~+", r) }
	a, z := c, c
	for a > 0 && ok(s[a-1]) {
		a--
	}
	for z < len(s) && ok(s[z]) {
		z++
	}
	name := string(s[a:z])
	if name == "" {
		return
	}
	if strings.HasPrefix(name, "~/") {
		name = home + name[1:]
	}
	if err := e.open(name); err != nil {
		e.say(true, "%v", err)
	}
}

// ── Registers ────────────────────────────────────────────────────────────

// setReg keeps text in a register: the one named, or the unnamed one.
// Copies also go to register 0 and deletions shift through 1 to 9, as in
// Vim, and anything bigger than a character goes on the desktop's
// clipboard too, so it pastes into other programs.
func (e *Editor) setReg(name rune, r Register, yank bool) {
	switch {
	case name == '_':
		return
	case name >= 'A' && name <= 'Z':
		l := unicode.ToLower(name)
		old := e.regs[l]
		e.regs[l] = Register{old.Text + r.Text, old.Lines || r.Lines}
	case name != 0 && name != '"' && name != '+' && name != '*':
		e.regs[name] = r
	}
	e.regs['"'] = r
	if yank {
		e.regs['0'] = r
	} else {
		for i := '9'; i > '1'; i-- {
			e.regs[i] = e.regs[i-1]
		}
		e.regs['1'] = r
	}
	if e.Clip != nil && (yank || lineLen(r.Text) > 1 || name == '+' || name == '*') {
		e.Clip.Copy(r.Text)
		e.regs['+'] = r
	}
}

// getReg is a register's contents. The unnamed one is the desktop's
// clipboard when something else has been copied there since.
func (e *Editor) getReg(name rune) Register {
	if name == 0 {
		name = '"'
	}
	if (name == '"' || name == '+' || name == '*') && e.Clip != nil {
		if t, ok := e.Clip.Paste(); ok && t != "" && t != e.regs['+'].Text {
			r := Register{Text: t, Lines: strings.HasSuffix(t, "\n")}
			e.regs['+'] = r
			return r
		}
		if name != '"' {
			return e.regs['+']
		}
	}
	return e.regs[unicode.ToLower(name)]
}

// put is p and P: a register after or before the cursor, n times. Whole
// lines go below or above the cursor's line.
func (e *Editor) put(r Register, after bool, n int) {
	if r.Text == "" {
		e.say(false, "Nothing to paste.")
		return
	}
	w := e.Win
	b := w.Doc.Buf
	w.Doc.Hist.Save(b, w.Cur, "")
	text := strings.Repeat(r.Text, n)
	if r.Lines {
		text = strings.TrimSuffix(text, "\n")
		l := w.Cur.Line
		if after {
			b.Insert(Pos{l, b.LineLen(l)}, "\n"+text)
			l++
		} else {
			b.Insert(Pos{l, 0}, text+"\n")
		}
		w.Cur = Pos{l, firstNonBlank(b.Lines[l])}
	} else {
		at := w.Cur
		if after && b.LineLen(at.Line) > 0 {
			at.Col++
		}
		end := b.Insert(at, text)
		if strings.Contains(text, "\n") {
			w.Cur = at
		} else {
			w.Cur = b.Left(end)
		}
	}
	w.Doc.Hist.Break()
	e.clampNormal()
}
