package scrape

import (
	"context"
	"os"
	"path/filepath"
	"strings"
	"testing"
	"time"
)

func write(t *testing.T, path, text string) {
	t.Helper()
	os.MkdirAll(filepath.Dir(path), 0o755)
	if err := os.WriteFile(path, []byte(text), 0o644); err != nil {
		t.Fatal(err)
	}
}

func names(eggs []Egg) string {
	var n []string
	for _, e := range eggs {
		n = append(n, e.Name)
	}
	return strings.Join(n, ",")
}

// Nests come first; numbers sort as numbers; hidden eggs only when asked.
func TestRead(t *testing.T) {
	d := t.TempDir()
	for _, f := range []string{"Chapter 10.md", "chapter 2.md", "Chapter 1.md", ".hidden", "b.png"} {
		write(t, filepath.Join(d, f), "x")
	}
	os.Mkdir(filepath.Join(d, "Notes"), 0o755)
	os.Mkdir(filepath.Join(d, "archive"), 0o755)
	eggs, err := Read(d, false)
	if err != nil {
		t.Fatal(err)
	}
	if got := names(eggs); got != "archive,Notes,b.png,Chapter 1.md,chapter 2.md,Chapter 10.md" {
		t.Errorf("order: %s", got)
	}
	if eggs[2].Kind != "Image" || eggs[0].Kind != "Nest" || eggs[0].Size != 0 {
		t.Errorf("kinds: %+v %+v", eggs[0], eggs[2])
	}
	all, _ := Read(d, true)
	if len(all) != len(eggs)+1 {
		t.Error("hidden egg not listed when asked for")
	}
	if Count(eggs) != "2 nests · 4 eggs" {
		t.Errorf("count: %s", Count(eggs))
	}
}

func TestWords(t *testing.T) {
	for n, want := range map[int64]string{0: "0 B", 999: "999 B", 1500: "1.5 KB", 4200000: "4.2 MB", 42000000: "42 MB", 3e9: "3 GB"} {
		if got := HumanSize(n); got != want {
			t.Errorf("%d: %s, want %s", n, got, want)
		}
	}
	now := time.Date(2026, 12, 18, 10, 0, 0, 0, time.Local)
	for d, want := range map[time.Time]string{
		now.Add(-time.Hour):                           "09:00",
		now.AddDate(0, 0, -1):                         "Yesterday",
		now.AddDate(0, 0, -3):                         "Tuesday",
		now.AddDate(0, -2, 0):                         "18 October",
		time.Date(2024, 3, 3, 0, 0, 0, 0, time.Local): "3 March 2024",
	} {
		if got := When(d, now); got != want {
			t.Errorf("%v: %q, want %q", d, got, want)
		}
	}
}

// Carrying never replaces: a clash gets "(2)". Moving within a disk
// renames; nothing goes inside itself.
func TestCarryAndMove(t *testing.T) {
	d := t.TempDir()
	write(t, filepath.Join(d, "a/one.txt"), "1")
	write(t, filepath.Join(d, "a/sub/two.txt"), "22")
	write(t, filepath.Join(d, "b/one.txt"), "old")
	var last Progress
	got, err := Carry(context.Background(), []string{filepath.Join(d, "a/one.txt"), filepath.Join(d, "a/sub")}, filepath.Join(d, "b"), func(p Progress) { last = p })
	if err != nil {
		t.Fatal(err)
	}
	if filepath.Base(got[0]) != "one (2).txt" || last.Done != 3 || last.Total != 3 {
		t.Errorf("carried to %v, progress %+v", got, last)
	}
	if b, _ := os.ReadFile(filepath.Join(d, "b/sub/two.txt")); string(b) != "22" {
		t.Error("the nest's egg wasn't carried")
	}
	if _, err := Carry(context.Background(), []string{filepath.Join(d, "a")}, filepath.Join(d, "a/sub"), nil); err == nil {
		t.Error("a nest went inside itself")
	}
	if _, err := Move(context.Background(), []string{filepath.Join(d, "b/sub")}, filepath.Join(d, "a"), nil); err != nil {
		t.Fatal(err)
	}
	if _, err := os.Stat(filepath.Join(d, "a/sub (2)/two.txt")); err != nil {
		t.Error("moved nest isn't there under a new name")
	}
	if _, err := Rename(filepath.Join(d, "a/one.txt"), "sub"); err == nil {
		t.Error("renamed over a nest")
	}
	if p, err := NewNest(filepath.Join(d, "a"), "sub"); err != nil || filepath.Base(p) != "sub (3)" {
		t.Errorf("new nest %s %v", p, err)
	}
}

// Thrown into Shells with a note of where from, and put back there.
func TestShells(t *testing.T) {
	d := t.TempDir()
	t.Setenv("XDG_DATA_HOME", filepath.Join(d, "data"))
	egg := filepath.Join(d, "home/Draft one.md")
	write(t, egg, "words")
	if err := Throw(context.Background(), []string{egg}, nil); err != nil {
		t.Fatal(err)
	}
	if _, err := os.Stat(egg); err == nil {
		t.Fatal("still there after throwing")
	}
	note, _ := os.ReadFile(filepath.Join(d, "data/Trash/info/Draft one.md.trashinfo"))
	if !strings.Contains(string(note), "Path="+filepath.Join(d, "home")+"/Draft%20one.md") {
		t.Errorf("note: %s", note)
	}
	sh := Shells()
	if len(sh) != 1 || sh[0].From != egg {
		t.Fatalf("shells: %+v", sh)
	}
	if got, err := PutBack(context.Background(), sh[0], nil); err != nil || got != egg {
		t.Fatalf("put back to %s: %v", got, err)
	}
	if len(Shells()) != 0 {
		t.Error("still in Shells")
	}
	write(t, egg, "again")
	Throw(context.Background(), []string{egg}, nil)
	if err := EmptyShells(); err != nil || len(Shells()) != 0 {
		t.Errorf("emptying: %v", err)
	}
}

// A file's kind comes from shared-mime-info; its app from mimeapps.list,
// else from what installed apps say they open.
func TestOpenWith(t *testing.T) {
	d := t.TempDir()
	t.Setenv("XDG_DATA_HOME", filepath.Join(d, "data"))
	t.Setenv("XDG_CONFIG_HOME", filepath.Join(d, "config"))
	globs = nil
	write(t, filepath.Join(d, "data/mime/globs2"), "50:application/pdf:*.pdf\n50:image/png:*.png\n55:application/x-compressed-tar:*.tar.gz\n50:application/gzip:*.gz\n")
	write(t, filepath.Join(d, "data/applications/viewer.desktop"), "[Desktop Entry]\nType=Application\nName=Viewer\nExec=viewer %U\nMimeType=application/pdf;image/png;\n")
	write(t, filepath.Join(d, "data/applications/paper.desktop"), "[Desktop Entry]\nType=Application\nName=Paper\nNoDisplay=true\nExec=paper --open %f\nMimeType=application/pdf;\n")
	write(t, filepath.Join(d, "config/mimeapps.list"), "[Default Applications]\napplication/pdf=paper.desktop\n")
	if MimeType("x.tar.gz") != "application/x-compressed-tar" || MimeType("A.PNG") != "image/png" {
		t.Errorf("types: %s %s", MimeType("x.tar.gz"), MimeType("A.PNG"))
	}
	if argv, app := OpenWith("/h/essay.pdf"); app != "Paper" || strings.Join(argv, " ") != "paper --open /h/essay.pdf" {
		t.Errorf("pdf: %s %q", app, argv)
	}
	if _, app := OpenWith("/h/a.png"); app != "Viewer" {
		t.Errorf("png: %s", app)
	}
}
