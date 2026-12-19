package jewel

import (
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"testing"
	"time"
)

// With gopls installed: problems arrive as you type, "fmt." offers
// fmt's functions, gd goes to a definition, and saving lays Go out as
// gofmt does.
func TestGopls(t *testing.T) {
	if _, err := exec.LookPath("gopls"); err != nil {
		t.Skip("no gopls")
	}
	dir := t.TempDir()
	os.WriteFile(filepath.Join(dir, "go.mod"), []byte("module x\n\ngo 1.22\n"), 0o644)
	main := filepath.Join(dir, "main.go")
	os.WriteFile(main, []byte("package main\n\nimport \"fmt\"\n\nfunc helper() int { return 1 }\n\nfunc main() {\n\tfmt.Println(helper())\n}\n"), 0o644)

	posted := make(chan func(*Editor), 100)
	e, err := New([]string{main}, 0)
	if err != nil {
		t.Fatal(err)
	}
	e.Post = func(f func(*Editor)) { posted <- f }
	e.Resize(100, 30)
	e.Start()
	defer e.quit()
	// pump runs what the servers posted until cond holds, or gives up.
	pump := func(what string, cond func() bool) {
		t.Helper()
		deadline := time.After(30 * time.Second)
		for !cond() {
			select {
			case f := <-posted:
				f(e)
			case <-deadline:
				t.Fatalf("timed out waiting for %s", what)
			}
		}
	}
	feed(e, "<Esc>")

	// A mistake: calling something that isn't there.
	feed(e, "7GA<CR>nosuch()<Esc>")
	pump("a problem", func() bool { return len(e.Win.Doc.LSP) > 0 })
	if d := e.Win.Doc.LSP[0]; d.Line != 7 || !strings.Contains(d.Msg, "nosuch") {
		t.Fatalf("problem %+v", d)
	}
	feed(e, "dd")
	pump("the problem gone", func() bool { return len(e.Win.Doc.LSP) == 0 })

	// Completion after "fmt.".
	feed(e, "Ofmt.")
	pump("suggestions", func() bool { return e.Completion != nil })
	found := false
	for _, it := range e.Completion.Items {
		found = found || it.Label == "Println"
	}
	if !found {
		t.Fatalf("no Println among %d suggestions", len(e.Completion.Items))
	}
	feed(e, "<Esc><Esc>dd")

	// gd on helper() goes to its definition on line 5.
	feed(e, "gg/helper()<CR>n")
	if e.Win.Cur.Line != 7 {
		t.Fatalf("search for helper() at %v", e.Win.Cur)
	}
	feed(e, "gd")
	pump("the definition", func() bool { return e.Win.Cur.Line == 4 })

	// Saving formats: bad spacing comes out as gofmt's.
	feed(e, "Go<Esc>ccvar   x=1<Esc>")
	feed(e, ":w<CR>")
	b, _ := os.ReadFile(main)
	if !strings.Contains(string(b), "var x = 1") {
		t.Fatalf("not formatted:\n%s", b)
	}
}
