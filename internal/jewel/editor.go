package jewel

// editor.go is the program: it turns keys and the mouse into edits and
// movements, runs the prompts along the bottom (search, replace, go to
// line, "save first?"), and opens and saves the file.

import (
	"bytes"
	"context"
	"errors"
	"fmt"
	"io/fs"
	"os"
	"os/exec"
	"path/filepath"
	"regexp"
	"strconv"
	"strings"
	"syscall"
	"time"
	"unicode"
	"unicode/utf8"

	tea "github.com/charmbracelet/bubbletea"
)

// TabWidth is how many columns a tab takes on screen.
const TabWidth = 4

// selection is the marked block, from a to b (in either order).
//
// It's marked one of two ways. Shift and a movement key (or dragging with
// the mouse) marks as the cursor moves, and the next plain movement lets
// go of it, as in most editors. F3 starts a block that follows the cursor
// until F3 again fixes it; a fixed block stays put while the cursor moves
// on, ready for F5 to copy it, or F6 to move it, to wherever the cursor is,
// as in Midnight Commander.
type selection struct {
	active bool
	live   bool // b follows the cursor
	shift  bool // made with Shift or the mouse: let go on the next plain move
	a, b   Pos
}

// prompt is a question typed into on the bottom line.
type prompt struct {
	label, value string
	done         func(e *Editor, value string) tea.Cmd
}

// confirm is a question answered with a single key.
type confirm struct {
	text string
	keys [][2]string // key, what it does: shown after the question
	on   func(e *Editor, key string) tea.Cmd
}

// Editor is Jewel with one file open.
type Editor struct {
	Path string

	buf  *Buffer
	hl   Highlighter
	hist History
	cur  Pos
	want int // the screen column up and down try to keep to

	top, left int // the first line and screen column showing
	w, h      int

	sel selection

	saved        []string // the lines as last saved: unchanged text is this very slice
	finalNewline bool     // the file ended with a newline, so it will again
	crlf         bool     // the file had Windows line ends, so it will again
	mode         fs.FileMode
	owner        *syscall.Stat_t // who owned the file, kept when root saves it
	readOnly     bool
	tabs         bool // indent with tabs (Go, and files already indented so)

	clip    string // what Ctrl+C, Ctrl+X and Ctrl+K last took
	lastKey string // for Ctrl+K: several in a row collect lines together

	msg     string
	bad     bool     // msg is a problem
	problem *Problem // what the last save's check found
	checks  int      // counts saves, so a slow check's answer for an old save is dropped

	prompt  *prompt
	confirm *confirm
	help    bool
	quit    bool

	search  string // the last thing searched for
	replace string // and what it was replaced with

	dragging bool
}

// LookMsg switches between the light and dark look while running.
type LookMsg struct{ Dark bool }

// checkedMsg carries the answer from checking a saved config.star.
type checkedMsg struct {
	n       int
	problem *Problem
}

// Open reads a file into a new editor. A file that doesn't exist yet is
// fine: it's made on the first save. line, if above 0, is where the cursor
// starts.
func Open(path string, line int) (*Editor, error) {
	e := &Editor{Path: path, mode: 0o644, finalNewline: true, w: 80, h: 24}
	data, err := os.ReadFile(path)
	switch {
	case errors.Is(err, fs.ErrNotExist):
		e.msg = "A new file: it's made when you save (F2)."
	case err != nil:
		return nil, err
	case bytes.IndexByte(data, 0) >= 0:
		return nil, fmt.Errorf("%s looks like a binary file, not text", path)
	}
	if info, err := os.Stat(path); err == nil {
		if info.IsDir() {
			return nil, fmt.Errorf("%s is a folder", path)
		}
		e.mode = info.Mode().Perm()
		e.owner, _ = info.Sys().(*syscall.Stat_t)
		e.readOnly = !writable(path)
	}
	text := string(data)
	if n := strings.Count(text, "\r\n"); n > 0 && n == strings.Count(text, "\n") {
		e.crlf = true
		text = strings.ReplaceAll(text, "\r\n", "\n")
	}
	if len(data) > 0 {
		e.finalNewline = strings.HasSuffix(text, "\n")
		text = strings.TrimSuffix(text, "\n")
	}
	e.buf = NewBuffer(text)
	e.saved = e.buf.Lines
	e.hl.Lang = LangFor(path, e.buf.Lines[0])
	e.tabs = usesTabs(e.hl.Lang, path, e.buf.Lines)
	if line > 0 {
		e.cur = e.buf.Clamp(Pos{Line: line - 1})
	}
	if e.readOnly && e.msg == "" {
		e.msg = "Read-only: to change it, open it with doas jewel."
	}
	return e, nil
}

// writable reports whether the file can be saved by this user.
func writable(path string) bool {
	return syscall.Access(path, 2 /* W_OK */) == nil
}

// usesTabs decides how Tab indents: with a tab in Go and Makefiles, and in
// any file whose lines are mostly indented with tabs already; otherwise
// with four spaces, Starlark's (and Python's) way.
func usesTabs(lang Lang, path string, lines []string) bool {
	if lang == Go || filepath.Base(path) == "Makefile" {
		return true
	}
	tabs, spaces := 0, 0
	for _, l := range lines {
		switch {
		case strings.HasPrefix(l, "\t"):
			tabs++
		case strings.HasPrefix(l, "  "):
			spaces++
		}
	}
	return tabs > spaces
}

// Modified reports whether the text differs from the file as saved. Every
// edit makes a new slice of lines and undo puts back the old one, so the
// text is unchanged exactly when it's the very slice that was saved.
func (e *Editor) Modified() bool {
	a, b := e.buf.Lines, e.saved
	return len(a) != len(b) || (len(a) > 0 && &a[0] != &b[0])
}

// Text is the whole text as it would be saved.
func (e *Editor) Text() string {
	t := e.buf.Text()
	if e.finalNewline {
		t += "\n"
	}
	if e.crlf {
		t = strings.ReplaceAll(t, "\n", "\r\n")
	}
	return t
}

// ── The program ──────────────────────────────────────────────────────────

func (e *Editor) Init() tea.Cmd { return nil }

// Quit reports whether the editor has finished (tests read it).
func (e *Editor) Quit() bool { return e.quit }

func (e *Editor) Update(msg tea.Msg) (tea.Model, tea.Cmd) {
	switch msg := msg.(type) {
	case tea.WindowSizeMsg:
		e.w, e.h = msg.Width, msg.Height
		e.show()
	case LookMsg:
		SetDark(msg.Dark)
	case checkedMsg:
		if msg.n == e.checks {
			e.problem = msg.problem
			e.placeProblem()
			if msg.problem != nil {
				e.say(true, "Saved, but wind found a problem: %s", msg.problem)
			} else {
				e.say(false, "Saved, and wind is happy with it.")
			}
		}
	case tea.MouseMsg:
		return e, e.mouse(msg)
	case tea.KeyMsg:
		cmd := e.key(msg)
		if e.quit {
			return e, tea.Quit
		}
		return e, cmd
	}
	return e, nil
}

// say puts a message on the status line.
func (e *Editor) say(bad bool, format string, a ...any) {
	e.msg, e.bad = fmt.Sprintf(format, a...), bad
}

// key handles one keypress: closing help, answering a question or prompt,
// or editing.
func (e *Editor) key(k tea.KeyMsg) tea.Cmd {
	key := k.String()
	switch {
	case e.help:
		e.help = false
		return nil
	case e.confirm != nil:
		return e.confirmKey(key)
	case e.prompt != nil:
		return e.promptKey(k)
	}
	e.msg, e.bad = "", false
	cmd := e.edit(k)
	e.lastKey = key
	e.show()
	return cmd
}

// edit is a keypress in the text.
func (e *Editor) edit(k tea.KeyMsg) tea.Cmd {
	b := e.buf
	key := k.String()
	shift := strings.Contains(key, "shift+")
	rows := e.rows()

	switch strings.ReplaceAll(key, "shift+", "") {
	// Moving. With Shift, each also marks.
	case "left":
		e.moveTo(b.Left(e.cur), shift, false)
	case "right":
		e.moveTo(b.Right(e.cur), shift, false)
	case "up":
		e.moveTo(e.vertical(-1), shift, true)
	case "down":
		e.moveTo(e.vertical(1), shift, true)
	case "ctrl+left":
		e.moveTo(b.WordLeft(e.cur), shift, false)
	case "ctrl+right":
		e.moveTo(b.WordRight(e.cur), shift, false)
	case "home":
		e.moveTo(b.Home(e.cur), shift, false)
	case "end":
		e.moveTo(Pos{e.cur.Line, b.LineLen(e.cur.Line)}, shift, false)
	case "pgup":
		e.top = max(0, e.top-rows)
		e.moveTo(e.vertical(-rows), shift, true)
	case "pgdown":
		e.top = max(0, min(e.top+rows, len(b.Lines)-rows))
		e.moveTo(e.vertical(rows), shift, true)
	case "ctrl+home":
		e.moveTo(Pos{}, shift, false)
	case "ctrl+end":
		e.moveTo(b.End(), shift, false)
	}
	if isMove(key) {
		return nil
	}

	switch key {
	// Function keys, Midnight Commander's way, and their everyday twins.
	case "f1":
		e.help = true
	case "f2", "ctrl+s":
		return e.save()
	case "f3":
		e.toggleMark()
	case "f4", "ctrl+r":
		e.ask("Replace:", e.search, func(e *Editor, what string) tea.Cmd {
			if what == "" {
				return nil
			}
			e.search = what
			e.ask("Replace "+strconv.Quote(what)+" with:", e.replace, func(e *Editor, with string) tea.Cmd {
				e.replace = with
				e.replaceNext(e.cur, 0)
				return nil
			})
			return nil
		})
	case "f5":
		e.copyBlock(false)
	case "f6":
		e.copyBlock(true)
	case "f7", "ctrl+f":
		e.ask("Search:", e.search, func(e *Editor, what string) tea.Cmd {
			e.search = what
			e.findNext(e.cur)
			return nil
		})
	case "ctrl+g", "f17", "shift+f7":
		if e.search == "" {
			e.say(false, "Nothing searched for yet: F7 to search.")
		} else {
			e.findNext(b.Right(e.cur))
		}
	case "f8":
		if e.sel.active {
			e.deleteSelection()
		} else {
			e.cutLine(false)
		}
	case "f9", "ctrl+l":
		e.ask("Go to line:", "", func(e *Editor, v string) tea.Cmd {
			n, err := strconv.Atoi(strings.TrimSpace(v))
			if err != nil || n < 1 {
				e.say(true, "Not a line number: %s", v)
				return nil
			}
			e.moveTo(Pos{Line: n - 1}, false, false)
			e.cur = e.buf.Clamp(e.cur)
			e.top = max(0, e.cur.Line-e.rows()/2)
			return nil
		})
	case "f10", "ctrl+q":
		e.leave()
	case "esc":
		e.sel = selection{}

	// Undo and the clipboard.
	case "ctrl+z":
		if p, ok := e.hist.Undo(b, e.cur); ok {
			e.cur, e.sel = b.Clamp(p), selection{}
		} else {
			e.say(false, "Nothing to undo.")
		}
	case "ctrl+y":
		if p, ok := e.hist.Redo(b, e.cur); ok {
			e.cur, e.sel = b.Clamp(p), selection{}
		} else {
			e.say(false, "Nothing to redo.")
		}
	case "ctrl+a":
		e.sel = selection{active: true, a: Pos{}, b: b.End()}
		e.cur = b.End()
	case "ctrl+c":
		if t, ok := e.selected(); ok {
			e.copy(t)
			e.say(false, "Copied.")
		} else {
			e.copy(b.Lines[e.cur.Line] + "\n")
			e.say(false, "Copied the line.")
		}
	case "ctrl+x":
		if t, ok := e.selected(); ok {
			e.copy(t)
			e.deleteSelection()
		} else {
			e.cutLine(true)
		}
	case "ctrl+k":
		e.cutLine(true)
	case "ctrl+v":
		e.insert(e.paste(), false)

	// Typing.
	case "enter":
		e.newline()
	case "tab":
		e.indent(1)
	case "shift+tab":
		e.indent(-1)
	case "backspace", "ctrl+h":
		e.backspace()
	case "delete":
		e.deleteForward()
	default:
		if k.Type == tea.KeyRunes && !k.Alt {
			text := string(k.Runes)
			if k.Paste {
				text = strings.ReplaceAll(strings.ReplaceAll(text, "\r\n", "\n"), "\r", "\n")
			}
			e.insert(text, !k.Paste && utf8.RuneCountInString(text) == 1)
		} else if k.Type == tea.KeySpace {
			e.insert(" ", true)
		}
	}
	return nil
}

// isMove reports whether a key is one of the movement keys handled above.
func isMove(key string) bool {
	switch strings.ReplaceAll(key, "shift+", "") {
	case "left", "right", "up", "down", "ctrl+left", "ctrl+right", "home", "end", "pgup", "pgdown", "ctrl+home", "ctrl+end":
		return true
	}
	return false
}

// moveTo moves the cursor, marking as it goes with shift, and keeps the
// marked block's rules (see selection). keepWant is for up and down,
// which aim for the column the cursor was in before, not where it lands.
func (e *Editor) moveTo(p Pos, shift, keepWant bool) {
	switch {
	case shift && !(e.sel.active && e.sel.live):
		e.sel = selection{active: true, live: true, shift: true, a: e.cur}
	case !shift && e.sel.active && e.sel.live && e.sel.shift:
		e.sel = selection{}
	}
	e.cur = e.buf.Clamp(p)
	if e.sel.active && e.sel.live {
		e.sel.b = e.cur
	}
	if !keepWant {
		e.want = visCol(e.buf.Lines[e.cur.Line], e.cur.Col)
	}
	e.hist.Break()
}

// vertical is the position n lines up (negative) or down, as near the
// remembered screen column as the line allows.
func (e *Editor) vertical(n int) Pos {
	l := max(0, min(e.cur.Line+n, len(e.buf.Lines)-1))
	return Pos{l, colAt(e.buf.Lines[l], e.want)}
}

// toggleMark is F3: start a block, fix it, or (once fixed) let it go.
func (e *Editor) toggleMark() {
	switch {
	case !e.sel.active || e.sel.shift:
		e.sel = selection{active: true, live: true, a: e.cur, b: e.cur}
		e.say(false, "Marking: move to the other end, then F3 again.")
	case e.sel.live:
		e.sel.live = false
		e.say(false, "Block marked: F5 copies it here, F6 moves it, F8 deletes it.")
	default:
		e.sel = selection{}
	}
}

// selected is the marked text, if any.
func (e *Editor) selected() (string, bool) {
	if !e.sel.active || e.sel.a == e.sel.b {
		return "", false
	}
	return e.buf.Slice(e.sel.a, e.sel.b), true
}

// atSelection reports whether the cursor is at one end of the marked block,
// so typing should replace it. Typing far away from a fixed block just
// types, and lets the block go.
func (e *Editor) atSelection() bool {
	return e.sel.active && e.sel.a != e.sel.b && (e.cur == e.sel.a || e.cur == e.sel.b)
}

// insert types or pastes text at the cursor, replacing the marked block if
// the cursor is at it. typing (a single character typed) joins the undo
// step of the typing before it.
func (e *Editor) insert(text string, typing bool) {
	if text == "" {
		return
	}
	e.readOnlyNote()
	kind := ""
	if typing && text != "\n" {
		kind = "type"
	}
	if e.atSelection() {
		e.hist.Save(e.buf, e.cur, "")
		a, _ := order(e.sel.a, e.sel.b)
		e.buf.Delete(e.sel.a, e.sel.b)
		e.cur = a
		e.sel = selection{}
	} else {
		e.hist.Save(e.buf, e.cur, kind)
	}
	at := e.cur
	e.cur = e.buf.Insert(e.cur, text)
	e.keepBlock(func(p Pos) Pos { return afterInsert(p, at, e.cur) })
	e.hist.After(e.cur)
	e.want = visCol(e.buf.Lines[e.cur.Line], e.cur.Col)
}

// readOnlyNote says, on the first change, when the file can't be saved.
// Changing it is still allowed (to try something out).
func (e *Editor) readOnlyNote() {
	if e.readOnly && !e.Modified() {
		e.say(true, "Read-only: you can change it here, but not save it. Open it with doas jewel to save.")
	}
}

// newline is Enter: a new line at the same indent as this one, one step
// further in after a line that opens a block (":", "{", "(", "[").
func (e *Editor) newline() {
	ind := e.buf.Indent(e.cur.Line)
	before := strings.TrimRight(string(e.buf.runes(e.cur.Line)[:e.cur.Col]), " \t")
	if before != "" && strings.ContainsAny(before[len(before)-1:], ":{([") {
		ind += e.unit()
	} else if e.hl.Lang == Shell && (strings.HasSuffix(before, " then") || strings.HasSuffix(before, " do") || before == "then" || before == "do") {
		ind += e.unit()
	}
	// The indent stops at the cursor, so Enter in the middle of an indent
	// doesn't double it.
	if c := utf8.RuneCountInString(ind); e.cur.Col < c && strings.TrimSpace(before) == "" {
		ind = string([]rune(ind)[:e.cur.Col])
	}
	e.insert("\n"+ind, false)
}

// unit is one step of indent.
func (e *Editor) unit() string {
	if e.tabs {
		return "\t"
	}
	return strings.Repeat(" ", TabWidth)
}

// indent is Tab and Shift+Tab: in or out by one step, for every line of a
// marked block, or at the cursor.
func (e *Editor) indent(dir int) {
	if dir > 0 && !(e.sel.active && e.sel.a.Line != e.sel.b.Line) {
		if e.tabs {
			e.insert("\t", false)
		} else {
			// Spaces to the next tab stop.
			n := TabWidth - visCol(e.buf.Lines[e.cur.Line], e.cur.Col)%TabWidth
			e.insert(strings.Repeat(" ", n), false)
		}
		return
	}
	from, to := e.cur.Line, e.cur.Line
	if e.sel.active {
		a, b := order(e.sel.a, e.sel.b)
		from, to = a.Line, b.Line
		if b.Col == 0 && b.Line > a.Line {
			to-- // a block ending at a line's start doesn't take that line
		}
	}
	e.hist.Save(e.buf, e.cur, "")
	for l := from; l <= to; l++ {
		line := e.buf.Lines[l]
		var next string
		if dir > 0 {
			if strings.TrimSpace(line) == "" {
				continue
			}
			next = e.unit() + line
		} else {
			switch {
			case strings.HasPrefix(line, "\t"):
				next = line[1:]
			default:
				n := 0
				for n < TabWidth && n < len(line) && line[n] == ' ' {
					n++
				}
				next = line[n:]
			}
		}
		shiftBy := utf8.RuneCountInString(next) - utf8.RuneCountInString(line)
		e.buf.splice(l, l+1, []string{next})
		e.buf.touched(l)
		for _, p := range []*Pos{&e.cur, &e.sel.a, &e.sel.b} {
			if p.Line == l {
				p.Col = max(0, p.Col+shiftBy)
			}
		}
	}
	e.hist.Break()
}

// backspace deletes the character before the cursor (or the marked
// block). In an indent made of spaces, it goes back a whole step.
func (e *Editor) backspace() {
	if e.atSelection() {
		e.deleteSelection()
		return
	}
	if e.cur == (Pos{}) {
		return
	}
	from := e.buf.Left(e.cur)
	before := string(e.buf.runes(e.cur.Line)[:e.cur.Col])
	if e.cur.Col > 0 && strings.Trim(before, " ") == "" && !e.tabs {
		n := (e.cur.Col-1)%TabWidth + 1
		from = Pos{e.cur.Line, e.cur.Col - n}
	}
	e.hist.Save(e.buf, e.cur, "back")
	e.buf.Delete(from, e.cur)
	to := e.cur
	e.keepBlock(func(p Pos) Pos { return afterDelete(p, from, to) })
	e.cur = from
	e.hist.After(e.cur)
	e.want = visCol(e.buf.Lines[e.cur.Line], e.cur.Col)
}

// deleteForward is Delete: the character after the cursor, or the block.
func (e *Editor) deleteForward() {
	if e.atSelection() {
		e.deleteSelection()
		return
	}
	to := e.buf.Right(e.cur)
	if to == e.cur {
		return
	}
	e.hist.Save(e.buf, e.cur, "del")
	e.buf.Delete(e.cur, to)
	from := e.cur
	e.keepBlock(func(p Pos) Pos { return afterDelete(p, from, to) })
	e.hist.After(e.cur)
}

// deleteSelection removes the marked block, wherever the cursor is.
func (e *Editor) deleteSelection() {
	if !e.sel.active {
		return
	}
	a, b := order(e.sel.a, e.sel.b)
	e.hist.Save(e.buf, e.cur, "")
	e.buf.Delete(a, b)
	e.cur = afterDelete(e.cur, a, b)
	e.sel = selection{}
	e.hist.Break()
}

// keepBlock carries a fixed block (F3) through an edit made elsewhere,
// moving its ends with the text by move. Any other kind of block is let
// go, and so is a fixed block the edit cut into.
func (e *Editor) keepBlock(move func(Pos) Pos) {
	if !e.sel.active || e.sel.live || e.sel.shift {
		e.sel = selection{}
		return
	}
	a, b := move(e.sel.a), move(e.sel.b)
	if a == b {
		e.sel = selection{}
		return
	}
	e.sel.a, e.sel.b = a, b
}

// afterInsert is where p ends up once text from at to end is put in.
func afterInsert(p, at, end Pos) Pos {
	switch {
	case p.Before(at):
		return p
	case p.Line == at.Line:
		return Pos{end.Line, end.Col + p.Col - at.Col}
	}
	return Pos{p.Line + end.Line - at.Line, p.Col}
}

// afterDelete is where p ends up once the text from a to b is gone.
func afterDelete(p, a, b Pos) Pos {
	switch {
	case !a.Before(p):
		return p
	case p.Before(b):
		return a
	case p.Line == b.Line:
		return Pos{a.Line, a.Col + p.Col - b.Col}
	}
	return Pos{p.Line - (b.Line - a.Line), p.Col}
}

// cutLine is Ctrl+K (and F8 with nothing marked): the whole line goes, to
// the clipboard when keep is set. Several Ctrl+K in a row collect the
// lines together, so they paste back as one piece.
func (e *Editor) cutLine(keep bool) {
	e.sel = selection{}
	l := e.cur.Line
	text := e.buf.Lines[l] + "\n"
	e.hist.Save(e.buf, e.cur, "")
	if len(e.buf.Lines) == 1 {
		e.buf.splice(0, 1, []string{""})
	} else {
		e.buf.splice(l, l+1, nil)
	}
	e.buf.touched(max(0, l-1))
	e.cur = e.buf.Clamp(Pos{l, 0})
	e.hist.Break()
	if keep {
		if e.lastKey == "ctrl+k" {
			text = e.clip + text
		}
		e.copy(text)
	}
}

// copyBlock is F5 and F6: the marked block copied (or moved) to the cursor,
// and marked again where it now is.
func (e *Editor) copyBlock(move bool) {
	text, ok := e.selected()
	if !ok {
		e.say(false, "Mark a block first: F3 at one end, F3 at the other.")
		return
	}
	a, b := order(e.sel.a, e.sel.b)
	if a.Before(e.cur) && e.cur.Before(b) {
		e.say(true, "The cursor is inside the block: move it to where the block should go.")
		return
	}
	e.hist.Save(e.buf, e.cur, "")
	at := e.cur
	if move {
		e.buf.Delete(a, b)
		at = afterDelete(at, a, b)
	}
	end := e.buf.Insert(at, text)
	e.sel = selection{active: true, a: at, b: end}
	e.cur = at
	e.hist.Break()
}

// ── The clipboard ────────────────────────────────────────────────────────

// copy keeps text for pasting, and hands it to the desktop's clipboard too
// when there is one, so it pastes into other programs.
func (e *Editor) copy(text string) {
	e.clip = text
	if os.Getenv("WAYLAND_DISPLAY") == "" {
		return
	}
	if wl, err := exec.LookPath("wl-copy"); err == nil {
		cmd := exec.Command(wl)
		cmd.Stdin = strings.NewReader(text)
		_ = cmd.Start()
		go cmd.Wait() // wl-copy stays to serve the clipboard; don't leave a zombie
	}
}

// paste is what Ctrl+V puts in: what was copied here, or else whatever's
// on the desktop's clipboard. (Crystal's own Ctrl+Shift+V pastes too.)
func (e *Editor) paste() string {
	if e.clip != "" || os.Getenv("WAYLAND_DISPLAY") == "" {
		return e.clip
	}
	wl, err := exec.LookPath("wl-paste")
	if err != nil {
		return ""
	}
	ctx, cancel := context.WithTimeout(context.Background(), time.Second)
	defer cancel()
	out, err := exec.CommandContext(ctx, wl, "--no-newline").Output()
	if err != nil {
		return ""
	}
	return strings.ReplaceAll(string(out), "\r\n", "\n")
}

// ── Search and replace ───────────────────────────────────────────────────

// fold reports whether a search ignores case: it does unless what's
// searched for has a capital letter in it.
func fold(what string) bool { return strings.ToLower(what) == what }

// findNext finds the search from p on, marks it, and goes to it.
func (e *Editor) findNext(p Pos) bool {
	a, b, ok := e.buf.Find(e.search, p, fold(e.search))
	if !ok {
		e.say(true, "Not found: %s", e.search)
		return false
	}
	if a.Before(p) {
		e.say(false, "Wrapped round to the top.")
	}
	e.sel = selection{active: true, shift: true, live: false, a: a, b: b}
	e.cur = b
	e.want = visCol(e.buf.Lines[b.Line], b.Col)
	e.show()
	return true
}

// replaceNext finds the next match from p and asks whether to replace it.
// done counts replacements so far, for the closing message.
func (e *Editor) replaceNext(p Pos, done int) {
	a, b, ok := e.buf.Find(e.search, p, fold(e.search))
	// Replacing never wraps round: past the end, it's finished.
	if !ok || a.Before(p) {
		e.sel = selection{}
		e.say(false, "Replaced %d.", done)
		return
	}
	e.sel = selection{active: true, a: a, b: b}
	e.cur = b
	e.show()
	e.confirm = &confirm{
		text: "Replace this one?",
		keys: [][2]string{{"y", "yes"}, {"n", "skip"}, {"a", "all the rest"}, {"esc", "stop"}},
		on: func(e *Editor, key string) tea.Cmd {
			switch key {
			case "y":
				end := e.replaceAt(a, b)
				e.replaceNext(end, done+1)
			case "n":
				e.replaceNext(b, done)
			case "a":
				// Everything from here to the end, as one undo step.
				n := done
				at := a
				e.hist.Save(e.buf, e.cur, "")
				for {
					x, y, ok := e.buf.Find(e.search, at, fold(e.search))
					if !ok || x.Before(at) {
						break
					}
					e.buf.Delete(x, y)
					at = e.buf.Insert(x, e.replace)
					n++
				}
				e.hist.Break()
				e.cur, e.sel = e.buf.Clamp(at), selection{}
				e.say(false, "Replaced %d.", n)
			default:
				e.sel = selection{}
				e.say(false, "Replaced %d.", done)
			}
			return nil
		},
	}
}

// replaceAt replaces the text from a to b, as its own undo step, and
// returns where the replacement ends.
func (e *Editor) replaceAt(a, b Pos) Pos {
	e.hist.Save(e.buf, e.cur, "")
	e.buf.Delete(a, b)
	end := e.buf.Insert(a, e.replace)
	e.hist.Break()
	e.cur, e.sel = end, selection{}
	return end
}

// ── Prompts ──────────────────────────────────────────────────────────────

// ask opens a prompt on the bottom line, starting with value.
func (e *Editor) ask(label, value string, done func(*Editor, string) tea.Cmd) {
	e.prompt = &prompt{label: label, value: value, done: done}
}

// promptKey types into the prompt; Enter answers it, Esc gives up.
func (e *Editor) promptKey(k tea.KeyMsg) tea.Cmd {
	p := e.prompt
	switch k.String() {
	case "enter":
		e.prompt = nil
		cmd := p.done(e, p.value)
		e.show()
		return cmd
	case "esc", "ctrl+c", "ctrl+g":
		e.prompt = nil
	case "backspace", "ctrl+h":
		if r := []rune(p.value); len(r) > 0 {
			p.value = string(r[:len(r)-1])
		}
	case "ctrl+u":
		p.value = ""
	default:
		if k.Type == tea.KeyRunes && !k.Alt {
			p.value += string(k.Runes)
		} else if k.Type == tea.KeySpace {
			p.value += " "
		}
	}
	return nil
}

// confirmKey answers a one-key question. Keys it doesn't offer are ignored,
// except that Esc always means the last choice (stay, stop).
func (e *Editor) confirmKey(key string) tea.Cmd {
	c := e.confirm
	key = strings.ToLower(key)
	for _, k := range c.keys {
		if k[0] == key {
			e.confirm = nil
			cmd := c.on(e, key)
			e.show()
			return cmd
		}
	}
	return nil
}

// leave is F10: quit, asking first when there are unsaved changes.
func (e *Editor) leave() {
	if !e.Modified() {
		e.quit = true
		return
	}
	e.confirm = &confirm{
		text: "Save your changes to " + filepath.Base(e.Path) + "?",
		keys: [][2]string{{"y", "save and leave"}, {"n", "leave without saving"}, {"esc", "stay"}},
		on: func(e *Editor, key string) tea.Cmd {
			switch key {
			case "y":
				if e.write() == nil {
					e.quit = true
					return tea.Quit
				}
			case "n":
				e.quit = true
				return tea.Quit
			}
			return nil
		},
	}
}

// ── Saving ───────────────────────────────────────────────────────────────

// save is F2: write the file, then check it. A config.star's full check
// (by wind) runs in the background and reports when it's done.
func (e *Editor) save() tea.Cmd {
	if err := e.write(); err != nil {
		return nil
	}
	e.checks++
	e.problem = Parse(e.hl.Lang, e.Path, e.buf.Text())
	if e.problem != nil {
		e.say(true, "Saved, but there's a problem: %s", e.problem)
		return nil
	}
	e.say(false, "Saved.")
	if !IsConfig(e.Path) {
		return nil
	}
	e.say(false, "Saved. Checking it with wind…")
	n, path := e.checks, e.Path
	return func() tea.Msg { return checkedMsg{n: n, problem: WindCheck(path)} }
}

// quotedRe finds the quoted values in a wind message.
var quotedRe = regexp.MustCompile(`"([^"]+)"`)

// placeProblem finds the line for a problem wind gave no line for. Its
// messages quote what they're about (a package's name, a model's), so the
// first line that has one of those in quotes is the line meant.
func (e *Editor) placeProblem() {
	p := e.problem
	if p == nil || p.Line > 0 {
		return
	}
	for _, m := range quotedRe.FindAllStringSubmatch(p.Msg, -1) {
		for i, l := range e.buf.Lines {
			code, _, _ := strings.Cut(l, "#")
			if strings.Contains(code, `"`+m[1]+`"`) {
				p.Line = i + 1
				return
			}
		}
	}
}

// write saves the text safely: to a new file beside the old, which then
// takes its place, so a full disk or a crash never leaves half a file. The
// old file's permissions (and owner, when root saves someone's file) are
// kept, and a link is followed so the file it points to is what changes.
func (e *Editor) write() error {
	path := e.Path
	if real, err := filepath.EvalSymlinks(path); err == nil {
		path = real
	}
	dir := filepath.Dir(path)
	f, err := os.CreateTemp(dir, ".jewel-*")
	if err != nil {
		e.saveFailed(err)
		return err
	}
	tmp := f.Name()
	_, err = f.WriteString(e.Text())
	if err == nil {
		err = f.Sync()
	}
	if err == nil {
		err = f.Chmod(e.mode)
	}
	if e.owner != nil && os.Geteuid() == 0 {
		_ = f.Chown(int(e.owner.Uid), int(e.owner.Gid))
	}
	if cerr := f.Close(); err == nil {
		err = cerr
	}
	if err == nil {
		err = os.Rename(tmp, path)
	}
	if err != nil {
		os.Remove(tmp)
		e.saveFailed(err)
		return err
	}
	e.saved = e.buf.Lines
	e.readOnly = false
	return nil
}

// saveFailed says why, in words that suggest what to do.
func (e *Editor) saveFailed(err error) {
	if errors.Is(err, fs.ErrPermission) {
		e.say(true, "Not saved: this file needs doas to change. Leave (F10), then: doas jewel %s", e.Path)
		return
	}
	e.say(true, "Not saved: %v", err)
}

// ── The mouse ────────────────────────────────────────────────────────────

// mouse handles clicks, drags and the wheel. A click in the text moves the
// cursor there; dragging marks; the wheel scrolls without moving the
// cursor; a click on the key bar presses that key.
func (e *Editor) mouse(m tea.MouseMsg) tea.Cmd {
	if e.help || e.confirm != nil || e.prompt != nil {
		return nil
	}
	switch m.Button {
	case tea.MouseButtonWheelUp:
		e.top = max(0, e.top-3)
		return nil
	case tea.MouseButtonWheelDown:
		e.top = max(0, min(e.top+3, len(e.buf.Lines)-1))
		return nil
	}
	if m.Y == e.h-1 && m.Action == tea.MouseActionPress && m.Button == tea.MouseButtonLeft {
		for _, seg := range keyBar(e.w) {
			if m.X >= seg.from && m.X < seg.to {
				return e.key(tea.KeyMsg(keyFor(seg.key)))
			}
		}
		return nil
	}
	p, ok := e.at(m.X, m.Y)
	if !ok {
		return nil
	}
	switch {
	case m.Action == tea.MouseActionPress && m.Button == tea.MouseButtonLeft:
		e.sel = selection{}
		e.cur = p
		e.want = visCol(e.buf.Lines[p.Line], p.Col)
		e.dragging = true
		e.hist.Break()
	case m.Action == tea.MouseActionMotion && e.dragging:
		if !e.sel.active {
			e.sel = selection{active: true, live: true, shift: true, a: e.cur}
		}
		e.cur = p
		e.sel.b = p
		e.show()
	case m.Action == tea.MouseActionRelease:
		e.dragging = false
	}
	return nil
}

// at is the text position under a screen cell, if it's in the text.
func (e *Editor) at(x, y int) (Pos, bool) {
	row := y - textTop
	if row < 0 || row >= e.rows() {
		return Pos{}, false
	}
	l := min(e.top+row, len(e.buf.Lines)-1)
	vis := max(0, e.left+x-e.gutterWidth())
	return Pos{l, colAt(e.buf.Lines[l], vis)}, true
}

// fkeys are the function keys, in order, for the key bar to press.
var fkeys = []tea.KeyType{tea.KeyF1, tea.KeyF2, tea.KeyF3, tea.KeyF4, tea.KeyF5,
	tea.KeyF6, tea.KeyF7, tea.KeyF8, tea.KeyF9, tea.KeyF10}

// keyFor turns a key bar entry ("f5") back into the keypress it stands for.
func keyFor(name string) tea.Key {
	n, _ := strconv.Atoi(strings.TrimPrefix(name, "f"))
	return tea.Key{Type: fkeys[max(1, min(n, len(fkeys)))-1]}
}

// ── Screen columns ───────────────────────────────────────────────────────

// visCol is the screen column of character col in a line, with tabs
// taking the line to the next tab stop and wide characters two columns.
func visCol(line string, col int) int {
	v, i := 0, 0
	for _, r := range line {
		if i == col {
			break
		}
		v += cellWidth(r, v)
		i++
	}
	return v
}

// colAt is the character at (or just before) screen column vis.
func colAt(line string, vis int) int {
	v, i := 0, 0
	for _, r := range line {
		w := cellWidth(r, v)
		if v+w > vis {
			// Past the middle of a wide cell counts as after it.
			if vis-v >= (w+1)/2 && w > 1 {
				return i + 1
			}
			return i
		}
		v += w
		i++
	}
	return i
}

// cellWidth is how many columns r takes when it starts at column v.
func cellWidth(r rune, v int) int {
	switch {
	case r == '\t':
		return TabWidth - v%TabWidth
	case r < 32 || r == 0x7f:
		return 1 // shown as a faint ^
	case !unicode.IsPrint(r):
		return 1
	}
	return runeWidth(r)
}
