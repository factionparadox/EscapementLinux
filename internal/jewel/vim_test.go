package jewel

import (
	"os"
	"path/filepath"
	"strings"
	"testing"
)

// feed types keys written as Vim writes them: "dw", "ihello<Esc>", "<C-w>v".
func feed(e *Editor, keys string) {
	for len(keys) > 0 {
		if keys[0] == '<' {
			if i := strings.IndexByte(keys, '>'); i > 1 {
				e.Key(keys[:i+1])
				keys = keys[i+1:]
				continue
			}
		}
		r := []rune(keys)[0]
		e.Key(string(r))
		keys = keys[len(string(r)):]
	}
}

// ed opens an editor on a temporary file with text in it, in Normal mode
// at the top.
func ed(t *testing.T, name, text string) *Editor {
	t.Helper()
	path := filepath.Join(t.TempDir(), name)
	if text != "" {
		os.WriteFile(path, []byte(text), 0o644)
	}
	e, err := New([]string{path}, 0)
	if err != nil {
		t.Fatal(err)
	}
	e.Resize(80, 24)
	e.Key("<Esc>")
	e.Win.Cur = Pos{}
	return e
}

func text(e *Editor) string { return e.Win.Doc.Buf.Text() }

// check runs keys on text and compares the result and where the cursor is.
func check(t *testing.T, start, keys, want string, cur Pos) {
	t.Helper()
	e := ed(t, "a.txt", start)
	feed(e, keys)
	if got := text(e); got != want {
		t.Errorf("%q on %q: got %q, want %q", keys, start, got, want)
	}
	if cur.Line >= 0 && e.Win.Cur != cur {
		t.Errorf("%q on %q: cursor %v, want %v", keys, start, e.Win.Cur, cur)
	}
}

var anyPos = Pos{-1, -1}

func TestStartsReadyToType(t *testing.T) {
	path := filepath.Join(t.TempDir(), "new.txt")
	e, _ := New([]string{path}, 0)
	if e.Mode != Insert {
		t.Fatal("not in Insert mode at the start")
	}
	feed(e, "hello<C-s>")
	b, _ := os.ReadFile(path)
	if string(b) != "hello\n" || e.Mode != Insert {
		t.Fatalf("Ctrl+S in Insert: %q, mode %v", b, e.Mode)
	}
	feed(e, "<C-q>")
	if !e.Quit {
		t.Fatal("Ctrl+Q didn't leave a saved file")
	}
}

func TestMotions(t *testing.T) {
	cases := []struct {
		text, keys string
		want       Pos
	}{
		{"one two three", "w", Pos{0, 4}},
		{"one two three", "2w", Pos{0, 8}},
		{"one two three", "$b", Pos{0, 8}},
		{"one two three", "e", Pos{0, 2}},
		{"one two three", "ee", Pos{0, 6}},
		{"foo.bar baz", "w", Pos{0, 3}},
		{"foo.bar baz", "W", Pos{0, 8}},
		{"one\n\ntwo", "w", Pos{1, 0}},
		{"one\n\ntwo", "ww", Pos{2, 0}},
		{"  indented", "$^", Pos{0, 2}},
		{"abc", "$", Pos{0, 2}},
		{"a\nb\nc\nd", "G", Pos{3, 0}},
		{"a\nb\nc\nd", "3G", Pos{2, 0}},
		{"a\nb\nc\nd", "Ggg", Pos{0, 0}},
		{"call(a, b)", "fb", Pos{0, 8}},
		{"call(a, b)", "t,", Pos{0, 5}},
		{"call(a, b)", "f,;", Pos{0, 6}},
		{"call(a, (b))", "f(%", Pos{0, 11}},
		{"a\nb\n\nc\nd", "}", Pos{2, 0}},
		{"a\nb\n\nc\nd", "}}", Pos{4, 0}},
		{"one two", "w0", Pos{0, 0}},
		{"long line\nab", "$j", Pos{1, 1}},
	}
	for _, c := range cases {
		e := ed(t, "a.txt", c.text)
		feed(e, c.keys)
		if e.Win.Cur != c.want {
			t.Errorf("%q on %q: at %v, want %v", c.keys, c.text, e.Win.Cur, c.want)
		}
	}
}

func TestOperators(t *testing.T) {
	check(t, "one two three", "dw", "two three", Pos{0, 0})
	check(t, "one two three", "d2w", "three", anyPos)
	check(t, "one two three", "wcwTWO<Esc>", "one TWO three", Pos{0, 6})
	check(t, "one two three", "de", " two three", anyPos)
	check(t, "one two three", "d$", "", anyPos)
	check(t, "one two three", "wD", "one ", anyPos)
	check(t, "one two three", "wC!<Esc>", "one !", anyPos)
	check(t, "a\nb\nc", "dd", "b\nc", Pos{0, 0})
	check(t, "a\nb\nc", "jdd", "a\nc", Pos{1, 0})
	check(t, "a\nb\nc", "Gdd", "a\nb", Pos{1, 0})
	check(t, "a\nb\nc", "2dd", "c", anyPos)
	check(t, "a\nb\nc", "dj", "c", anyPos)
	check(t, "a\nb\nc", "jdk", "c", anyPos)
	check(t, "a\nb\nc", "dG", "", anyPos)
	check(t, "a\nb\nc", "yyp", "a\na\nb\nc", Pos{1, 0})
	check(t, "a\nb\nc", "yyjP", "a\na\nb\nc", Pos{1, 0})
	check(t, "abc", "xp", "bac", Pos{0, 1})
	check(t, "abc", "2x", "c", anyPos)
	check(t, "abc", "$X", "ac", anyPos)
	check(t, "hello world", "ywP", "hello hello world", anyPos)
	check(t, "word", ">>", "    word", anyPos)
	check(t, "    word", "<<", "word", anyPos)
	check(t, "Hello", "g~w", "hELLO", anyPos)
	check(t, "Hello", "gUU", "HELLO", anyPos)
	check(t, "a\nb", "J", "a b", Pos{0, 1})
	check(t, "  a\n   b", "J", "  a b", anyPos)
	check(t, "abc", "rx", "xbc", Pos{0, 0})
	check(t, "abc", "~~", "ABc", Pos{0, 2})
	check(t, "x = 41", "<C-a>", "x = 42", Pos{0, 5})
	check(t, "x = 10", "5<C-x>", "x = 5", anyPos)
	check(t, "one two", "wiand <Esc>", "one and two", Pos{0, 7})
	check(t, "one", "Atwo<Esc>", "onetwo", anyPos)
	check(t, "  one", "$I>", "  >one", anyPos)
	check(t, "one", "otwo<Esc>", "one\ntwo", Pos{1, 2})
	check(t, "one", "Otwo<Esc>", "two\none", Pos{0, 2})
	check(t, "a b c", "s!<Esc>", "! b c", anyPos)
	check(t, "a\nb", "Sx<Esc>", "x\nb", anyPos)
}

func TestTextObjects(t *testing.T) {
	check(t, "say hello there", "wdiw", "say  there", anyPos)
	check(t, "say hello there", "wdaw", "say there", anyPos)
	check(t, `x = "hello world"`, `fwci"bye<Esc>`, `x = "bye"`, anyPos)
	check(t, `x = "hello"`, `da"`, `x = `, anyPos)
	check(t, "f(a, (b), c)", "fbdi(", "f(a, (), c)", anyPos)
	check(t, "f(a, (b), c)", "fbd2i(", "f()", anyPos)
	check(t, "f(a, b)", "fada(", "f", anyPos)
	check(t, "x = [1, 2]", "f1ci[9<Esc>", "x = [9]", anyPos)
	check(t, "packages(\n    \"a\",\n    \"b\",\n)", "jdi(", "packages(\n)", anyPos)
	check(t, "one\ntwo\n\nthree", "dap", "three", anyPos)
	check(t, "one\ntwo\n\nthree", "yipGp", "one\ntwo\n\nthree\none\ntwo", anyPos)
}

func TestVisual(t *testing.T) {
	check(t, "one two three", "vwd", "wo three", anyPos)
	check(t, "one two three", "veyP", "oneone two three", anyPos)
	check(t, "a\nb\nc", "Vjd", "c", anyPos)
	check(t, "a\nb\nc", "Vj>", "    a\n    b\nc", anyPos)
	check(t, "hello", "vllU", "HELlo", anyPos)
	check(t, "one two", "wviwcX<Esc>", "one X", anyPos)
	check(t, "a\nb\nc", "VjJ", "a b\nc", anyPos)
	check(t, "abc", "vlrx", "xxc", anyPos)
	check(t, "one two", "yiwwviwp", "one one", anyPos)
}

func TestUndoRedoRepeat(t *testing.T) {
	check(t, "a b c d", "dwu", "a b c d", anyPos)
	check(t, "a b c d", "dwu<C-r>", "b c d", anyPos)
	check(t, "a b c d", "dw..", "d", anyPos)
	check(t, "a\nb\nc\nd", "dd2.", "d", anyPos)
	check(t, "x x x", "cwy<Esc>w.w.", "y y y", anyPos)
	check(t, "a\nb", "A;<Esc>j.", "a;\nb;", anyPos)
	// Ctrl+Z undoes in Insert mode too, a run of typing at a time.
	e := ed(t, "a.txt", "")
	feed(e, "ione two<C-z>")
	if text(e) != "" {
		t.Errorf("Ctrl+Z in Insert left %q", text(e))
	}
}

func TestRegistersAndMacros(t *testing.T) {
	check(t, "one\ntwo", `"ayyj"ap`, "one\ntwo\none", anyPos)
	check(t, "one two", `"adw"_dw"aP`, "one ", anyPos)
	check(t, "a\nb\nc", "qaA!<Esc>jq2@a", "a!\nb!\nc!", anyPos)
	check(t, "1\n2\n3", "qa<C-a>jq@a@@", "2\n3\n4", anyPos)
	check(t, "one two", "wmagg`ax", "one wo", anyPos)
}

func TestSearchAndSubstitute(t *testing.T) {
	e := ed(t, "a.txt", "go Go GO\nstop go")
	feed(e, "/go<CR>")
	if e.Win.Cur != (Pos{0, 3}) {
		t.Errorf("/go at %v", e.Win.Cur)
	}
	feed(e, "n")
	if e.Win.Cur != (Pos{0, 6}) {
		t.Errorf("n at %v", e.Win.Cur)
	}
	feed(e, "N")
	if e.Win.Cur != (Pos{0, 3}) {
		t.Errorf("N at %v", e.Win.Cur)
	}
	feed(e, "/GO<CR>") // a capital matches case
	if e.Win.Cur != (Pos{0, 6}) {
		t.Errorf("/GO at %v", e.Win.Cur)
	}
	check(t, "foo bar\nfoo foo", ":%s/foo/x/g<CR>", "x bar\nx x", anyPos)
	check(t, "foo foo", ":s/foo/x/<CR>", "x foo", anyPos)
	check(t, "a=1\nb=2", `:%s/(\w)=(\d)/\2=\1/<CR>`, "1=a\n2=b", anyPos)
	check(t, "a\nb\nc\nd", ":2,3d<CR>", "a\nd", anyPos)
	check(t, "price", ":s/price/$5/<CR>", "$5", anyPos)
	check(t, "one\ntwo\nthree", "Vj:s/o/0/g<CR>", "0ne\ntw0\nthree", anyPos)
	check(t, "word other word", "*x", "word other ord", anyPos)
	check(t, "a\nb\nc", ":3<CR>x", "a\nb\n", anyPos)
}

func TestInsertEditing(t *testing.T) {
	e := ed(t, "config.star", "")
	feed(e, "ipackages(<CR>\"go\",<CR><BS>)<Esc>")
	if text(e) != "packages(\n    \"go\",\n)" {
		t.Errorf("indenting: %q", text(e))
	}
	g := ed(t, "main.go", "")
	feed(g, "ifunc main() {<CR>x")
	if text(g) != "func main() {\n\tx\n}" && text(g) != "func main() {\n\tx" {
		t.Errorf("go: %q", text(g))
	}
	// Enter between brackets opens them out.
	b := ed(t, "a.star", "f()")
	feed(b, "f(a<CR>")
	if text(b) != "f(\n    \n)" {
		t.Errorf("brackets: %q", text(b))
	}
	// Ctrl+W deletes a word back.
	w := ed(t, "a.txt", "")
	feed(w, "ione two<C-w>")
	if text(w) != "one " {
		t.Errorf("ctrl+w: %q", text(w))
	}
}

func TestPanesAndFiles(t *testing.T) {
	dir := t.TempDir()
	a, b := filepath.Join(dir, "a.txt"), filepath.Join(dir, "b.txt")
	os.WriteFile(a, []byte("alpha\n"), 0o644)
	os.WriteFile(b, []byte("beta\n"), 0o644)
	e, _ := New([]string{a}, 0)
	e.Resize(100, 30)
	feed(e, "<Esc>:vs "+b+"<CR>")
	ws := e.Windows()
	if len(ws) != 2 || e.Win.Doc.Name() != "b.txt" || ws[0].Doc.Name() != "a.txt" {
		t.Fatalf("vs: %d panes, focused %s", len(ws), e.Win.Doc.Name())
	}
	if ws[0].W+ws[1].W+1 != 100 || ws[1].X != ws[0].W+1 {
		t.Fatalf("widths %d %d at %d", ws[0].W, ws[1].W, ws[1].X)
	}
	feed(e, "<C-w>h")
	if e.Win != ws[0] {
		t.Fatal("Ctrl+W h didn't move left")
	}
	feed(e, ":sp<CR>")
	if len(e.Windows()) != 3 {
		t.Fatal("sp")
	}
	feed(e, ":q<CR>:q<CR>")
	if len(e.Windows()) != 1 || e.Quit {
		t.Fatalf("closing panes: %d, quit %v", len(e.Windows()), e.Quit)
	}
	before := e.Win.Doc.Name()
	feed(e, ":bn<CR>")
	if e.Win.Doc.Name() == before {
		t.Fatalf("bn stayed on %s", before)
	}
	feed(e, ":b b.txt<CR>")
	if e.Win.Doc.Name() != "b.txt" {
		t.Fatalf(":b b.txt: %s", e.Win.Doc.Name())
	}
	feed(e, "x:q<CR>")
	if e.Quit || !e.MsgBad {
		t.Fatal(":q with unsaved changes should refuse")
	}
	feed(e, "<C-q>")
	if e.Ask == nil {
		t.Fatal("Ctrl+Q with unsaved changes should ask")
	}
	feed(e, "<Esc>")
	if e.Quit || e.Ask != nil {
		t.Fatal("Esc should stay")
	}
	feed(e, ":wq<CR>")
	if !e.Quit {
		t.Fatal(":wq")
	}
	if got, _ := os.ReadFile(b); string(got) != "eta\n" {
		t.Fatalf("saved %q", got)
	}
}

func TestPalette(t *testing.T) {
	dir := t.TempDir()
	os.MkdirAll(filepath.Join(dir, "internal", "jewel"), 0o755)
	os.WriteFile(filepath.Join(dir, "go.mod"), []byte("module x\n"), 0o644)
	os.WriteFile(filepath.Join(dir, "internal", "jewel", "editor.go"), []byte("package jewel\n"), 0o644)
	os.WriteFile(filepath.Join(dir, "README.md"), []byte("hi\n"), 0o644)
	e, _ := New([]string{filepath.Join(dir, "README.md")}, 0)
	feed(e, "<Esc> f")
	if e.Palette == nil || e.Palette.Kind != "files" {
		t.Fatal("Space f didn't open the file palette")
	}
	feed(e, "edgo")
	if len(e.Palette.Shown) == 0 || e.Palette.Shown[0].Label != "internal/jewel/editor.go" {
		t.Fatalf("fuzzy: %+v", e.Palette.Shown)
	}
	feed(e, "<CR>")
	if e.Win.Doc.Name() != "editor.go" || e.Palette != nil {
		t.Fatal("Enter didn't open it")
	}
	if s, _, ok := fuzzy("rdm", "README.md", true); !ok || s <= 0 {
		t.Fatal("fuzzy rdm")
	}
	if _, _, ok := fuzzy("xyz", "README.md", true); ok {
		t.Fatal("fuzzy matched nothing")
	}
}

func TestCompletionFromWords(t *testing.T) {
	e := ed(t, "a.txt", "configuration confused")
	feed(e, "A conf<C-Space>")
	if e.Completion == nil || len(e.Completion.Items) != 2 {
		t.Fatalf("completion: %+v", e.Completion)
	}
	feed(e, "i<Tab>")
	if text(e) != "configuration confused configuration" {
		t.Fatalf("accepted: %q", text(e))
	}
}

func TestScreen(t *testing.T) {
	e := ed(t, "config.star", "packages(\"go\")\n\tzoë\t日本\n"+strings.Repeat("x", 300))
	feed(e, ":vs<CR>")
	s := e.Screen()
	if len(s.Panes) != 2 || len(s.Rules) != 1 {
		t.Fatalf("panes %d rules %d", len(s.Panes), len(s.Rules))
	}
	for _, p := range s.Panes {
		if len(p.Rows) != p.H {
			t.Fatalf("rows %d, height %d", len(p.Rows), p.H)
		}
		for _, r := range p.Rows {
			if len(r.Cells) != p.W-p.Gutter {
				t.Fatalf("a row of %d cells in %d", len(r.Cells), p.W-p.Gutter)
			}
		}
	}
	if s.Panes[1].CurRow != 0 || s.Panes[1].Rows[0].Cells[0].Flags&FCursor == 0 {
		t.Fatal("no cursor where it should be")
	}
	if s.Panes[1].Rows[0].Cells[0].Class != cCall {
		t.Fatal("not coloured")
	}
}

func TestWrapping(t *testing.T) {
	segs := WrapLine("the quick brown fox jumps", 10)
	var got []string
	for _, s := range segs {
		got = append(got, string([]rune("the quick brown fox jumps")[s.From:s.To]))
	}
	if strings.Join(got, "|") != "the quick |brown fox |jumps" {
		t.Fatalf("wrapped as %q", got)
	}
	if len(WrapLine("", 10)) != 1 || len(WrapLine(strings.Repeat("x", 25), 10)) != 3 {
		t.Fatal("empty or unbroken lines")
	}
	// Long wrapped lines: the cursor stays on screen going down, and the
	// screen is exactly the pane's height.
	long := strings.Repeat("word ", 40)
	e := ed(t, "a.txt", strings.Repeat(long+"\n", 30))
	e.Resize(40, 12)
	for i := 0; i < 20; i++ {
		feed(e, "j")
		s := e.Screen()
		p := s.Panes[0]
		if len(p.Rows) != p.H || p.CurRow < 0 || p.CurRow >= p.H {
			t.Fatalf("after %d j: %d rows of %d, cursor row %d", i+1, len(p.Rows), p.H, p.CurRow)
		}
	}
	// A click on a wrapped row lands on that row's text.
	e.Win.Top, e.Win.Cur = 0, Pos{}
	e.Mouse(Press, e.Win.GutterWidth()+2, 1)
	if e.Win.Cur.Line != 0 || e.Win.Cur.Col < 30 {
		t.Fatalf("click on the second row of a wrapped line: %v", e.Win.Cur)
	}
}
