package jewel

import (
	"os"
	"path/filepath"
	"strings"
	"testing"

	tea "github.com/charmbracelet/bubbletea"
	"github.com/charmbracelet/lipgloss"
)

// keys sends keypresses to an editor. Plain words are typed; the names
// bubbletea gives special keys ("enter", "ctrl+z", "shift+right", "f3")
// are pressed.
func keys(e *Editor, ks ...string) {
	special := map[string]tea.KeyType{
		"enter": tea.KeyEnter, "tab": tea.KeyTab, "shift+tab": tea.KeyShiftTab, "backspace": tea.KeyBackspace,
		"delete": tea.KeyDelete, "esc": tea.KeyEsc, "up": tea.KeyUp, "down": tea.KeyDown, "left": tea.KeyLeft,
		"right": tea.KeyRight, "home": tea.KeyHome, "end": tea.KeyEnd, "shift+right": tea.KeyShiftRight,
		"shift+left": tea.KeyShiftLeft, "shift+down": tea.KeyShiftDown, "ctrl+home": tea.KeyCtrlHome, "ctrl+end": tea.KeyCtrlEnd,
		"ctrl+z": tea.KeyCtrlZ, "ctrl+y": tea.KeyCtrlY, "ctrl+c": tea.KeyCtrlC, "ctrl+x": tea.KeyCtrlX,
		"ctrl+v": tea.KeyCtrlV, "ctrl+k": tea.KeyCtrlK, "ctrl+a": tea.KeyCtrlA, "ctrl+s": tea.KeyCtrlS,
		"ctrl+g": tea.KeyCtrlG, "ctrl+right": tea.KeyCtrlRight, "f1": tea.KeyF1, "f2": tea.KeyF2, "f3": tea.KeyF3,
		"f4": tea.KeyF4, "f5": tea.KeyF5, "f6": tea.KeyF6, "f7": tea.KeyF7, "f8": tea.KeyF8, "f9": tea.KeyF9, "f10": tea.KeyF10,
	}
	for _, k := range ks {
		var msg tea.KeyMsg
		if t, ok := special[k]; ok {
			msg = tea.KeyMsg{Type: t}
		} else if k == " " {
			msg = tea.KeyMsg{Type: tea.KeySpace, Runes: []rune(" ")}
		} else {
			// One character at a time, as typing comes.
			for _, r := range k {
				e.Update(tea.KeyMsg{Type: tea.KeyRunes, Runes: []rune{r}})
			}
			continue
		}
		e.Update(msg)
	}
}

// open makes an editor on a temporary file holding text.
func open(t *testing.T, name, text string) *Editor {
	t.Helper()
	path := filepath.Join(t.TempDir(), name)
	if text != "" {
		if err := os.WriteFile(path, []byte(text), 0o640); err != nil {
			t.Fatal(err)
		}
	}
	e, err := Open(path, 0)
	if err != nil {
		t.Fatal(err)
	}
	e.Update(tea.WindowSizeMsg{Width: 80, Height: 24})
	return e
}

func TestBufferEdits(t *testing.T) {
	b := NewBuffer("hello\nworld")
	end := b.Insert(Pos{0, 5}, ", there\nnew")
	if b.Text() != "hello, there\nnew\nworld" || end != (Pos{1, 3}) {
		t.Fatalf("insert: %q end %v", b.Text(), end)
	}
	if got := b.Delete(Pos{0, 5}, Pos{1, 3}); got != ", there\nnew" || b.Text() != "hello\nworld" {
		t.Fatalf("delete took %q, left %q", got, b.Text())
	}
	b = NewBuffer("zoë and 日本")
	b.Insert(Pos{0, 3}, "!")
	if b.Text() != "zoë! and 日本" {
		t.Fatalf("runes: %q", b.Text())
	}
	a, c, ok := b.Find("日本", Pos{}, false)
	if !ok || a != (Pos{0, 9}) || c != (Pos{0, 11}) {
		t.Fatalf("find: %v %v %v", a, c, ok)
	}
}

func TestTypingUndoAndRedo(t *testing.T) {
	e := open(t, "notes.txt", "")
	keys(e, "hello", " ", "world")
	if e.buf.Text() != "hello world" {
		t.Fatalf("typed %q", e.buf.Text())
	}
	keys(e, "enter", "again")
	// Undo takes back the second line's typing, then the newline, then the
	// first line's typing, a run at a time.
	keys(e, "ctrl+z")
	if e.buf.Text() != "hello world\n" {
		t.Fatalf("after one undo: %q", e.buf.Text())
	}
	keys(e, "ctrl+z", "ctrl+z")
	if e.buf.Text() != "" || e.Modified() {
		t.Fatalf("after three undos: %q, modified %v", e.buf.Text(), e.Modified())
	}
	keys(e, "ctrl+y")
	if e.buf.Text() != "hello world" {
		t.Fatalf("redo: %q", e.buf.Text())
	}
}

func TestIndenting(t *testing.T) {
	e := open(t, "config.star", "")
	keys(e, "packages(", "enter", `"go",`, "enter", "backspace", ")")
	want := "packages(\n    \"go\",\n)"
	if e.buf.Text() != want {
		t.Fatalf("got %q, want %q", e.buf.Text(), want)
	}
	// Tab and Shift+Tab on a marked block move every line.
	keys(e, "ctrl+a", "tab")
	if e.buf.Text() != "    packages(\n        \"go\",\n    )" {
		t.Fatalf("indented %q", e.buf.Text())
	}
	keys(e, "shift+tab")
	if e.buf.Text() != want {
		t.Fatalf("unindented %q", e.buf.Text())
	}
	g := open(t, "main.go", "")
	keys(g, "func main() {", "enter", "x")
	if g.buf.Text() != "func main() {\n\tx" {
		t.Fatalf("go indent %q", g.buf.Text())
	}
}

// F3 marks a block that stays while the cursor moves; F5 copies it to the
// cursor, F6 moves it, F8 deletes it.
func TestBlocks(t *testing.T) {
	e := open(t, "a.txt", "one\ntwo\nthree\n")
	keys(e, "f3", "down", "f3") // "one\n"
	keys(e, "down")             // to the start of "three"
	keys(e, "f5")
	if e.buf.Text() != "one\ntwo\none\nthree" {
		t.Fatalf("copied: %q", e.buf.Text())
	}
	keys(e, "ctrl+z", "ctrl+home", "f3", "down", "f3", "down", "down", "end", "enter")
	keys(e, "f6")
	if e.buf.Text() != "two\nthree\none\n" {
		t.Fatalf("moved: %q", e.buf.Text())
	}
	keys(e, "f8")
	if e.buf.Text() != "two\nthree\n" {
		t.Fatalf("deleted: %q", e.buf.Text())
	}
	// The cursor inside the block can't take it.
	keys(e, "ctrl+home", "f3", "down", "down", "f3", "up", "f5")
	if !e.bad || !strings.Contains(e.msg, "inside the block") {
		t.Fatalf("no complaint: %q", e.msg)
	}
}

func TestShiftSelectAndClipboard(t *testing.T) {
	e := open(t, "a.txt", "hello world")
	keys(e, "shift+right", "shift+right", "shift+right", "shift+right", "shift+right", "ctrl+c")
	if e.clip != "hello" {
		t.Fatalf("copied %q", e.clip)
	}
	// Typing with the block at the cursor replaces it.
	keys(e, "HELLO")
	if e.buf.Text() != "HELLO world" {
		t.Fatalf("replaced: %q", e.buf.Text())
	}
	keys(e, "end", "ctrl+v")
	if e.buf.Text() != "HELLO worldhello" {
		t.Fatalf("pasted: %q", e.buf.Text())
	}
	// A plain move lets go of a Shift-made block.
	keys(e, "shift+left", "left")
	if e.sel.active {
		t.Fatal("block kept after a plain move")
	}
	// Ctrl+K twice collects two lines.
	k := open(t, "b.txt", "a\nb\nc")
	keys(k, "ctrl+k", "ctrl+k", "end", "enter", "ctrl+v")
	if k.clip != "a\nb\n" || k.buf.Text() != "c\na\nb\n" {
		t.Fatalf("ctrl+k: %q", k.buf.Text())
	}
}

func TestSearchAndReplace(t *testing.T) {
	e := open(t, "a.txt", "Go go GO\nstop go")
	keys(e, "f7", "go", "enter")
	if e.cur != (Pos{0, 2}) {
		t.Fatalf("first find at %v", e.cur)
	}
	keys(e, "ctrl+g")
	if e.cur != (Pos{0, 5}) {
		t.Fatalf("next at %v", e.cur)
	}
	// A capital makes it match case.
	keys(e, "ctrl+home", "f7", "ctrl+u")
	e.prompt.value = "GO"
	keys(e, "enter")
	if e.cur != (Pos{0, 8}) {
		t.Fatalf("case-sensitive find at %v", e.cur)
	}
	keys(e, "ctrl+home", "f4")
	e.prompt.value = "go"
	keys(e, "enter", "went", "enter", "y", "n", "a")
	if e.buf.Text() != "went go went\nstop went" {
		t.Fatalf("replaced: %q", e.buf.Text())
	}
	keys(e, "ctrl+z")
	if e.buf.Text() != "went go GO\nstop go" {
		t.Fatalf("undo all-the-rest: %q", e.buf.Text())
	}
}

func TestSaving(t *testing.T) {
	e := open(t, "win.txt", "a\r\nb\r\n")
	keys(e, "ctrl+end", "c", "f2")
	b, _ := os.ReadFile(e.Path)
	if string(b) != "a\r\nbc\r\n" {
		t.Fatalf("saved %q", b)
	}
	info, _ := os.Stat(e.Path)
	if info.Mode().Perm() != 0o640 || e.Modified() {
		t.Fatalf("mode %v modified %v", info.Mode().Perm(), e.Modified())
	}
	// No final newline stays that way.
	n := open(t, "n.txt", "x")
	keys(n, "end", "y", "ctrl+s")
	if b, _ := os.ReadFile(n.Path); string(b) != "xy" {
		t.Fatalf("saved %q", b)
	}
	// A new file is made on saving, ending with a newline.
	f := open(t, "new.txt", "")
	keys(f, "hi", "f2")
	if b, _ := os.ReadFile(f.Path); string(b) != "hi\n" {
		t.Fatalf("new file %q", b)
	}
	// A syntax problem is found and its line marked.
	s := open(t, "x.star", "packages(\n")
	keys(s, "f2")
	if s.problem == nil || s.problem.Line == 0 || !s.bad {
		t.Fatalf("problem %+v msg %q", s.problem, s.msg)
	}
}

func TestQuitAsks(t *testing.T) {
	e := open(t, "a.txt", "x")
	keys(e, "y", "f10")
	if e.quit || e.confirm == nil {
		t.Fatal("left without asking")
	}
	keys(e, "esc")
	if e.quit || e.confirm != nil {
		t.Fatal("esc should stay")
	}
	keys(e, "f10", "n")
	if !e.quit {
		t.Fatal("n should leave")
	}
	if b, _ := os.ReadFile(e.Path); string(b) != "x" {
		t.Fatalf("n saved anyway: %q", b)
	}
}

func TestHighlighting(t *testing.T) {
	cls, end := lexLine(Starlark, []rune(`packages("go", True)  # hi`), open0)
	if cls[0] != cCall || cls[9] != cString || cls[15] != cNumber || cls[len(cls)-1] != cComment || end != open0 {
		t.Fatalf("classes %v", cls)
	}
	// A triple-quoted string carries on to the next line.
	_, end = lexLine(Starlark, []rune(`x = """start`), open0)
	cls, end2 := lexLine(Starlark, []rune(`still""" + y`), end)
	if end != openTriple2 || cls[0] != cString || cls[len(cls)-1] != cText || end2 != open0 {
		t.Fatalf("triple: %v %v %v", end, cls, end2)
	}
	// Go raw strings and block comments, too.
	_, end = lexLine(Go, []rune("var s = `raw"), open0)
	if end != openRaw {
		t.Fatalf("raw: %v", end)
	}
	cls, _ = lexLine(Shell, []rune(`echo "$HOME" $1 # note`), open0)
	if cls[0] != cText || cls[5] != cString || cls[13] != cNumber || cls[len(cls)-1] != cComment {
		t.Fatalf("shell %v", cls)
	}
	if LangFor("/etc/escapement/config.star", "") != Starlark || LangFor("run", "#!/bin/sh") != Shell {
		t.Fatal("languages")
	}
}

// The screen fits the window exactly, whatever's on it.
func TestViewSize(t *testing.T) {
	e := open(t, "config.star", "# a comment\npackages(\"go\")\n\tzoë\t日本語\n"+strings.Repeat("x", 200))
	for _, size := range [][2]int{{80, 24}, {40, 10}, {120, 40}} {
		e.Update(tea.WindowSizeMsg{Width: size[0], Height: size[1]})
		keys(e, "ctrl+end")
		v := e.View()
		lines := strings.Split(v, "\n")
		if len(lines) != size[1] {
			t.Fatalf("%v: %d lines", size, len(lines))
		}
		for i, l := range lines {
			if w := widthOf(l); w != size[0] {
				t.Fatalf("%v: line %d is %d wide: %q", size, i, w, l)
			}
		}
		keys(e, "f1")
		if n := len(strings.Split(e.View(), "\n")); n != size[1] {
			t.Fatalf("%v: help is %d lines", size, n)
		}
		keys(e, "esc")
	}
}

// widthOf is a line's width on screen, colour codes aside.
func widthOf(s string) int { return lipgloss.Width(s) }

// wind's "no recipe for package" has no line: Jewel finds the line that
// names the package.
func TestProblemLine(t *testing.T) {
	e := open(t, "config.star", "# audacty mentioned in a note\npackages(\n    \"go\",\n    \"audacty\",\n)\n")
	e.Update(checkedMsg{n: e.checks, problem: &Problem{Msg: `there is no recipe for package "audacty"`}})
	if e.problem == nil || e.problem.Line != 4 || !e.bad {
		t.Fatalf("problem %+v", e.problem)
	}
}

func TestProblemLineQuoted(t *testing.T) {
	e := open(t, "config.star", "system()\ncompanion(enable = True, model = \"companion-3b\")\n")
	e.Update(checkedMsg{n: e.checks, problem: &Problem{Msg: `companion(model = "companion-3b"): there's no such model`}})
	if e.problem.Line != 2 {
		t.Fatalf("line %d", e.problem.Line)
	}
}
