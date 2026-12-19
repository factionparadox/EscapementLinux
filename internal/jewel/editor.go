package jewel

// editor.go is Jewel itself, apart from how it's drawn: the open documents,
// the panes, the mode, the registers, and the handling of every key. Both
// front ends (the native Titanium window, and the terminal) feed it keys
// and draw the Screen it describes (screen.go).
//
// Editing is Neovim's: modes, motions and operators (vim.go), : commands
// (ex.go). It starts the easy way, though: ready to type, with the bottom
// bar saying how to save and leave, and Ctrl+S, Ctrl+Q and Ctrl+Z work in
// every mode.
//
// Keys are strings: a character typed is itself ("a", "é", ":"), and the
// rest are named as Vim writes them: <Esc>, <CR>, <Tab>, <S-Tab>, <BS>,
// <Del>, <Up>, <Down>, <Left>, <Right>, <Home>, <End>, <PageUp>,
// <PageDown>, <C-a> … <C-z>, <C-Space>, <C-Left>, <F1> … and so on.

import (
	"fmt"
	"os"
	"path/filepath"
	"strings"
	"time"
)

// Mode is what keys do.
type Mode int

const (
	Normal Mode = iota
	Insert
	Visual     // characters
	VisualLine // whole lines
	Command    // typing a : command or a / search
)

// Name is shown in the bottom bar.
func (m Mode) Name() string {
	return [...]string{"NORMAL", "INSERT", "VISUAL", "VISUAL LINE", "COMMAND"}[m]
}

// Register is what's kept in a register: text, and whether it's whole
// lines (which paste as lines, above or below, not into the middle).
type Register struct {
	Text  string
	Lines bool
}

// Clipboard is the desktop's clipboard, when there is one. The front end
// provides it; without one, registers stay inside Jewel.
type Clipboard interface {
	Copy(text string)
	Paste() (string, bool)
}

// Editor is Jewel.
type Editor struct {
	Docs []*Doc
	root *node
	Win  *Window // the pane with the cursor

	Mode Mode
	W, H int // the grid's size in cells, panes only (see Resize)

	// Normal and Visual modes: the keys of a command not yet complete
	// ("d2", "ci"), with the register and count typed before it.
	pending []string

	regs map[rune]Register
	Clip Clipboard

	// The last change, as the keys that made it, for "." to replay; and
	// the keys of the change in progress.
	lastChange []string
	change     []string
	inChange   bool
	replaying  bool

	// Macros: q{a-z} records keys into a register, @{a-z} plays them.
	recording rune
	recorded  []string
	lastMacro rune

	// f, F, t, T remember what they looked for, for ; and ,.
	findKind string
	findChar string

	// The command line (: and / and ?).
	cmd       *LineEdit
	cmdKind   string // ":", "/", "?"
	cmdHist   map[string][]string
	histAt    int
	cmdBefore Pos // where the cursor was, for an incremental search to return to

	// Searching: what for, which way, and whether matches are lit; and
	// the search being typed, lit as it's typed.
	preview    string
	Search     string
	searchBack bool
	Highlight  bool

	// The message in the bottom bar, and whether it's a problem.
	Msg    string
	MsgBad bool

	// A question answered with one key (leaving with unsaved changes).
	Ask *Question

	// The palette (Space), completion and hover popups.
	Palette    *Palette
	Completion *Completion
	Hover      *Hover

	// Options (:set).
	Number, Relative bool

	// The language servers (lsp.go), by the folder they serve.
	servers map[string]*server

	// Post runs f on the editor's own loop, from any goroutine: how
	// language servers and checks report back. The front end sets it.
	Post func(f func(*Editor))

	// Notice tells the companion about something worth a remark (see
	// notice.go). The front end sets it; nil means no companion.
	Notice func(event, detail string)

	Quit bool

	// When editing began this time round, and when the companion last
	// heard about it, for "you've been at this a while".
	since, noticed time.Time
}

// Question is a one-key question in the bottom bar.
type Question struct {
	Text string
	Keys [][2]string // key, what it does
	on   func(e *Editor, key string)
}

// New opens Jewel on the given files (none: an empty new document). It
// starts the easy way: in Insert mode, ready to type.
func New(paths []string, line int) (*Editor, error) {
	e := &Editor{
		regs:    map[rune]Register{},
		cmdHist: map[string][]string{},
		Number:  true,
		servers: map[string]*server{},
		Post:    func(f func(*Editor)) {},
		since:   time.Now(),
	}
	for _, p := range paths {
		d, err := OpenDoc(p)
		if err != nil {
			return nil, err
		}
		e.Docs = append(e.Docs, d)
	}
	if len(e.Docs) == 0 {
		e.Docs = append(e.Docs, NewScratch())
	}
	e.Win = &Window{Doc: e.Docs[0], Wrap: true}
	e.root = &node{win: e.Win}
	if line > 0 {
		e.Win.Cur = e.Win.Doc.Buf.Clamp(Pos{Line: line - 1})
	}
	e.Mode = Insert
	d := e.Win.Doc
	switch {
	case d.ReadOnly:
		e.Mode = Normal
		e.say(false, "Read-only: you can look and change things, but saving needs doas (doas jewel %s).", d.Path)
	case d.New && d.Path != "":
		e.say(false, "A new file: it's made when you save (Ctrl+S).")
	}
	e.Resize(80, 22)
	return e, nil
}

// Start connects the language servers for the open documents. The front
// end calls it once Post works.
func (e *Editor) Start() {
	for _, d := range e.Docs {
		e.lspOpen(d)
	}
}

// Resize sets the grid the panes share, in cells.
func (e *Editor) Resize(w, h int) {
	e.W, e.H = max(10, w), max(3, h)
	e.root.layout(0, 0, e.W, e.H)
	for _, w := range e.root.leaves() {
		w.Show()
	}
}

// Windows is every pane, in order.
func (e *Editor) Windows() []*Window { return e.root.leaves() }

// Rules is where the rules between side-by-side panes are.
func (e *Editor) Rules() [][3]int {
	var out [][3]int
	e.root.rules(&out)
	return out
}

// say puts a message in the bottom bar.
func (e *Editor) say(bad bool, format string, a ...any) {
	e.Msg, e.MsgBad = fmt.Sprintf(format, a...), bad
}

// Key handles one keypress, whatever mode Jewel is in.
func (e *Editor) Key(k string) {
	if e.recording != 0 && !e.replaying {
		e.recorded = append(e.recorded, k)
	}
	if e.Ask != nil {
		e.answer(k)
		return
	}
	// Leaving, saving and the palette work the same in every mode: the
	// easy way in, for anyone who doesn't know Vim's keys.
	switch k {
	case "<C-s>":
		if e.Mode != Command {
			e.save(e.Win.Doc, "")
			return
		}
	case "<C-q>":
		e.leave(false)
		return
	case "<C-p>":
		if e.Mode != Command {
			e.openPalette("files")
			return
		}
	case "<F1>":
		e.openPalette("help")
		return
	}
	if e.Palette != nil {
		e.paletteKey(k)
		return
	}
	if e.Hover != nil {
		e.Hover = nil
		if k == "<Esc>" {
			return
		}
	}
	if e.Mode != Insert && !(e.Mode == Command && e.cmdKind != ":") {
		e.Msg = ""
	}
	switch e.Mode {
	case Insert:
		e.insertKey(k)
	case Command:
		e.commandKey(k)
	default:
		e.normalKey(k)
	}
	e.Win.Show()
	e.lspSync(e.Win.Doc)
	e.tick()
}

// Paste puts text in as typed: from a terminal's bracketed paste, or the
// clipboard. In Normal mode it pastes after the cursor, like p.
func (e *Editor) Paste(text string) {
	text = strings.ReplaceAll(strings.ReplaceAll(text, "\r\n", "\n"), "\r", "\n")
	switch {
	case e.Palette != nil:
		e.Palette.Query += strings.ReplaceAll(text, "\n", " ")
		e.Palette.refilter()
	case e.Mode == Command:
		e.cmd.Insert(strings.ReplaceAll(text, "\n", " "))
	case e.Mode == Insert:
		e.insertText(text)
	default:
		e.put(Register{Text: text}, true, 1)
	}
	e.Win.Show()
}

// tick notes editing time, and tells the companion after a long stretch.
func (e *Editor) tick() {
	now := time.Now()
	if now.Sub(e.noticed) > 5*time.Minute && now.Sub(e.since) > 45*time.Minute {
		e.noticed = now
		e.notice("long", e.Win.Doc.Name())
	}
}

// answer takes the key for an open question. Esc is always the last
// choice (stay, stop).
func (e *Editor) answer(k string) {
	q := e.Ask
	if k == "<Esc>" || k == "<C-c>" {
		k = q.Keys[len(q.Keys)-1][0]
	}
	k = strings.ToLower(k)
	for _, opt := range q.Keys {
		if opt[0] == k {
			e.Ask = nil
			q.on(e, k)
			return
		}
	}
}

// ── Documents and panes ──────────────────────────────────────────────────

// open shows a file in the current pane, opening it if it isn't already.
func (e *Editor) open(path string) error {
	abs, _ := filepath.Abs(path)
	for _, d := range e.Docs {
		if d.Path == abs {
			e.show(d)
			return nil
		}
	}
	d, err := OpenDoc(path)
	if err != nil {
		return err
	}
	e.Docs = append(e.Docs, d)
	e.show(d)
	e.lspOpen(d)
	if d.New {
		e.say(false, "%s is new: it's made when you save.", d.Name())
	}
	return nil
}

// show puts a document in the current pane.
func (e *Editor) show(d *Doc) {
	if e.Win.Doc == d {
		return
	}
	// Remember where this pane was in the old document, for coming back.
	e.Win.Doc.Marks['"'] = e.Win.Cur
	e.Win.Doc = d
	e.Win.Cur = d.Buf.Clamp(d.Marks['"'])
	e.Win.Top, e.Win.Left = 0, 0
	e.Win.Show()
}

// splitWin opens a new pane on the same document, beside or below.
func (e *Editor) splitWin(across bool) {
	nw := &Window{Doc: e.Win.Doc, Cur: e.Win.Cur, Want: e.Win.Want, Top: e.Win.Top, Wrap: e.Win.Wrap}
	e.root.split(e.Win, nw, across)
	e.Win = nw
	e.Resize(e.W, e.H)
}

// closeWin closes the current pane; the last one can't be closed this way
// (that's leaving).
func (e *Editor) closeWin() bool {
	ws := e.Windows()
	if len(ws) == 1 {
		return false
	}
	i := indexWin(ws, e.Win)
	e.root.remove(e.Win)
	ws = e.Windows()
	// The pane before it takes the cursor (or the first, if it was first).
	e.Win = ws[max(0, min(i-1, len(ws)-1))]
	e.Resize(e.W, e.H)
	return true
}

func indexWin(ws []*Window, w *Window) int {
	for i, x := range ws {
		if x == w {
			return i
		}
	}
	return 0
}

// focusDir moves to the pane in a direction (h, j, k, l): the nearest
// whose edge is next to this one's.
func (e *Editor) focusDir(dir string) {
	cur := e.Win
	cx, cy := cur.X+cur.W/2, cur.Y+cur.H/2
	var best *Window
	bestD := 1 << 30
	for _, w := range e.Windows() {
		if w == cur {
			continue
		}
		ok := false
		switch dir {
		case "h":
			ok = w.X+w.W <= cur.X && w.Y <= cy && cy <= w.Y+w.H
		case "l":
			ok = w.X >= cur.X+cur.W && w.Y <= cy && cy <= w.Y+w.H
		case "k":
			ok = w.Y+w.H < cur.Y && w.X <= cx && cx <= w.X+w.W
		case "j":
			ok = w.Y > cur.Y+cur.H && w.X <= cx && cx <= w.X+w.W
		}
		if !ok {
			continue
		}
		d := abs(w.X-cur.X) + abs(w.Y-cur.Y)
		if d < bestD {
			best, bestD = w, d
		}
	}
	if best != nil {
		e.Win = best
	}
}

func abs(n int) int {
	if n < 0 {
		return -n
	}
	return n
}

// cycleDoc shows the next (or previous) open document in this pane.
func (e *Editor) cycleDoc(step int) {
	for i, d := range e.Docs {
		if d == e.Win.Doc {
			e.show(e.Docs[(i+step+len(e.Docs))%len(e.Docs)])
			return
		}
	}
}

// dropDoc closes a document, unless it has unsaved changes and force is
// off. Panes showing it show another; the last document closed leaves an
// empty new one.
func (e *Editor) dropDoc(d *Doc, force bool) error {
	if d.Modified() && !force {
		return fmt.Errorf("%s has unsaved changes: save it first, or :bd! to drop them", d.Name())
	}
	for i, x := range e.Docs {
		if x == d {
			e.Docs = append(e.Docs[:i], e.Docs[i+1:]...)
			break
		}
	}
	if len(e.Docs) == 0 {
		e.Docs = append(e.Docs, NewScratch())
	}
	for _, w := range e.Windows() {
		if w.Doc == d {
			w.Doc = e.Docs[0]
			w.Cur, w.Top, w.Left = w.Doc.Buf.Clamp(w.Doc.Marks['"']), 0, 0
		}
	}
	e.lspClose(d)
	return nil
}

// ── Saving and leaving ───────────────────────────────────────────────────

// save writes a document (to a new name, when as is given), then checks
// it: in-process for Starlark and Go, and with wind for a config.star.
func (e *Editor) save(d *Doc, as string) bool {
	if as != "" {
		abs, _ := filepath.Abs(as)
		d.Path = abs
		d.HL = Highlighter{Lang: LangFor(abs, d.Buf.Lines[0])}
		d.Buf.dirtyFrom = 0
	}
	if d.Path == "" {
		e.say(true, "No file name yet: :w name.txt saves it as name.txt")
		return false
	}
	e.formatOnSave(d)
	if err := d.Write(); err != nil {
		e.say(true, "%v", err)
		return false
	}
	had := len(d.Checked) > 0
	d.Checked = nil
	if p := Parse(d.HL.Lang, d.Path, d.Buf.Text()); p != nil {
		d.Checked = []Diag{lineDiag(d, p.Line, p.Msg, "syntax")}
		e.say(true, "Saved, but there's a problem on line %d: %s", p.Line, p.Msg)
		e.notice("problem", fmt.Sprint(p.Line))
		return true
	}
	e.lspSaved(d)
	if !IsConfig(d.Path) {
		e.say(false, "Saved %s.", d.Name())
		if had {
			e.notice("fixed", d.Name())
		}
		return true
	}
	e.say(false, "Saved. Checking it with wind…")
	path := d.Path
	go func() {
		p := WindCheck(path)
		e.Post(func(e *Editor) { e.windChecked(d, p, had) })
	}()
	return true
}

// windChecked shows what wind check said about a saved config.star.
func (e *Editor) windChecked(d *Doc, p *Problem, had bool) {
	if p == nil {
		e.say(false, "Saved, and wind is happy with it. doas wind switch makes it the system.")
		if had {
			e.notice("fixed", d.Name())
		} else {
			e.notice("wind-happy", d.Name())
		}
		return
	}
	line := p.Line
	if line == 0 {
		line = lineOfQuoted(d.Buf.Lines, p.Msg)
	}
	d.Checked = []Diag{lineDiag(d, line, p.Msg, "wind")}
	if line > 0 {
		e.say(true, "Saved, but wind found a problem on line %d: %s", line, p.Msg)
	} else {
		e.say(true, "Saved, but wind found a problem: %s", p.Msg)
	}
	e.notice("problem", fmt.Sprint(line))
}

// lineDiag is a problem covering a whole line (numbered from 1), for checks
// that say which line but not where in it.
func lineDiag(d *Doc, line int, msg, source string) Diag {
	l := max(0, min(line-1, len(d.Buf.Lines)-1))
	return Diag{Line: l, Col: firstNonBlank(d.Buf.Lines[l]), EndLine: l, EndCol: max(1, d.Buf.LineLen(l)),
		Severity: 1, Msg: msg, Source: source}
}

// leave quits, asking first if anything has unsaved changes (Ctrl+Q, :q
// in the last pane). force leaves anyway (:q!).
func (e *Editor) leave(force bool) {
	var unsaved []*Doc
	for _, d := range e.Docs {
		if d.Modified() {
			unsaved = append(unsaved, d)
		}
	}
	if force || len(unsaved) == 0 {
		e.quit()
		return
	}
	what := unsaved[0].Name()
	if len(unsaved) > 1 {
		what = fmt.Sprintf("%d files", len(unsaved))
	}
	e.Ask = &Question{
		Text: "Save your changes to " + what + "?",
		Keys: [][2]string{{"y", "save and leave"}, {"n", "leave without saving"}, {"esc", "stay"}},
		on: func(e *Editor, k string) {
			switch k {
			case "y":
				for _, d := range unsaved {
					if !e.save(d, "") {
						return
					}
				}
				e.quit()
			case "n":
				e.quit()
			}
		},
	}
}

// quit stops the language servers and finishes.
func (e *Editor) quit() {
	for _, s := range e.servers {
		s.stop()
	}
	e.Quit = true
}

// ── Little helpers ───────────────────────────────────────────────────────

// home is the user's home folder, for showing paths as ~/….
var home, _ = os.UserHomeDir()

// ShortPath shows a path with the home folder as ~.
func ShortPath(p string) string {
	if home != "" && home != "/" && strings.HasPrefix(p, home+"/") {
		return "~" + strings.TrimPrefix(p, home)
	}
	return p
}
