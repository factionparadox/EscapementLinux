package jewel

// doc.go is a file open in Jewel: its text, its undo history, its
// colouring, the problems found in it, and reading and saving it.

import (
	"bytes"
	"errors"
	"fmt"
	"io/fs"
	"os"
	"path/filepath"
	"strings"
	"syscall"
)

// Diag is a problem with the text, from checking it on saving or from a
// language server: where it is (lines and columns from 0, columns in
// characters), how bad, and what's wrong.
type Diag struct {
	Line, Col, EndLine, EndCol int
	Severity                   int // 1 error, 2 warning, 3 information, 4 hint (as LSP numbers them)
	Msg, Source                string
}

// Doc is one file open in Jewel. Several panes may show the same Doc.
type Doc struct {
	Path string
	Buf  *Buffer
	Hist History
	HL   Highlighter

	saved        []string // the lines as last saved (see Modified)
	finalNewline bool     // the file ended with a newline, so it will again
	crlf         bool     // it had Windows line ends, so it will again
	mode         fs.FileMode
	owner        *syscall.Stat_t // who owned it, kept when root saves it
	ReadOnly     bool
	Tabs         bool // Tab indents with a tab (Go, and files already so)
	New          bool // didn't exist when opened

	// Problems: those found when last saved (Starlark, Go, wind check),
	// and those a language server sent. Shown together.
	Checked []Diag
	LSP     []Diag

	// Marks set with m{a-z}.
	Marks map[rune]Pos

	// version counts changes, for the language server.
	version int
	sent    []string // the lines the language server last saw
}

// OpenDoc reads a file. One that doesn't exist yet is fine: it's made on
// the first save.
func OpenDoc(path string) (*Doc, error) {
	if abs, err := filepath.Abs(path); err == nil {
		path = abs
	}
	d := &Doc{Path: path, mode: 0o644, finalNewline: true, Marks: map[rune]Pos{}}
	data, err := os.ReadFile(path)
	switch {
	case errors.Is(err, fs.ErrNotExist):
		d.New = true
	case err != nil:
		return nil, err
	case bytes.IndexByte(data, 0) >= 0:
		return nil, fmt.Errorf("%s looks like a binary file, not text", path)
	}
	if info, err := os.Stat(path); err == nil {
		if info.IsDir() {
			return nil, fmt.Errorf("%s is a folder", path)
		}
		d.mode = info.Mode().Perm()
		d.owner, _ = info.Sys().(*syscall.Stat_t)
		d.ReadOnly = syscall.Access(path, 2 /* W_OK */) != nil
	}
	text := string(data)
	if n := strings.Count(text, "\r\n"); n > 0 && n == strings.Count(text, "\n") {
		d.crlf = true
		text = strings.ReplaceAll(text, "\r\n", "\n")
	}
	if len(data) > 0 {
		d.finalNewline = strings.HasSuffix(text, "\n")
		text = strings.TrimSuffix(text, "\n")
	}
	d.Buf = NewBuffer(text)
	d.saved = d.Buf.Lines
	d.HL.Lang = LangFor(path, d.Buf.Lines[0])
	d.Tabs = usesTabs(d.HL.Lang, path, d.Buf.Lines)
	return d, nil
}

// NewScratch is an unnamed, empty document (:enew).
func NewScratch() *Doc {
	d := &Doc{Buf: NewBuffer(""), finalNewline: true, mode: 0o644, New: true, Marks: map[rune]Pos{}}
	d.saved = d.Buf.Lines
	return d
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

// Name is how the document is shown: its file name, or [new].
func (d *Doc) Name() string {
	if d.Path == "" {
		return "[new]"
	}
	return filepath.Base(d.Path)
}

// Modified reports whether the text differs from the file as saved. Every
// edit makes a new slice of lines and undo puts back the old one, so the
// text is unchanged exactly when it's the very slice that was saved.
func (d *Doc) Modified() bool {
	a, b := d.Buf.Lines, d.saved
	return len(a) != len(b) || (len(a) > 0 && &a[0] != &b[0])
}

// Diags is every problem with the text, in line order.
func (d *Doc) Diags() []Diag {
	out := append(append([]Diag{}, d.Checked...), d.LSP...)
	for i := 1; i < len(out); i++ {
		for j := i; j > 0 && out[j].Line < out[j-1].Line; j-- {
			out[j], out[j-1] = out[j-1], out[j]
		}
	}
	return out
}

// DiagAt is the worst problem on a line, if any.
func (d *Doc) DiagAt(line int) (Diag, bool) {
	var best Diag
	found := false
	for _, x := range d.Diags() {
		if x.Line == line && (!found || x.Severity < best.Severity) {
			best, found = x, true
		}
	}
	return best, found
}

// FileText is the whole text as it would be saved.
func (d *Doc) FileText() string {
	t := d.Buf.Text()
	if d.finalNewline {
		t += "\n"
	}
	if d.crlf {
		t = strings.ReplaceAll(t, "\n", "\r\n")
	}
	return t
}

// Write saves the text safely: to a new file beside the old, which then
// takes its place, so a full disk or a crash never leaves half a file.
// The old file's permissions (and owner, when root saves someone's file)
// are kept, and a link is followed so the file it points to changes.
func (d *Doc) Write() error {
	if d.Path == "" {
		return errors.New("no file name: save it with :w name")
	}
	path := d.Path
	if real, err := filepath.EvalSymlinks(path); err == nil {
		path = real
	}
	f, err := os.CreateTemp(filepath.Dir(path), ".jewel-*")
	if err != nil {
		return saveErr(err, d.Path)
	}
	tmp := f.Name()
	_, err = f.WriteString(d.FileText())
	if err == nil {
		err = f.Sync()
	}
	if err == nil {
		err = f.Chmod(d.mode)
	}
	if d.owner != nil && os.Geteuid() == 0 {
		_ = f.Chown(int(d.owner.Uid), int(d.owner.Gid))
	}
	if cerr := f.Close(); err == nil {
		err = cerr
	}
	if err == nil {
		err = os.Rename(tmp, path)
	}
	if err != nil {
		os.Remove(tmp)
		return saveErr(err, d.Path)
	}
	d.saved = d.Buf.Lines
	d.ReadOnly, d.New = false, false
	return nil
}

// saveErr words a failed save so it says what to do.
func saveErr(err error, path string) error {
	if errors.Is(err, fs.ErrPermission) {
		return fmt.Errorf("not saved: %s needs doas to change (doas jewel %s)", filepath.Base(path), path)
	}
	return fmt.Errorf("not saved: %v", err)
}

// Reload reads the file again, dropping unsaved changes (:e!).
func (d *Doc) Reload() error {
	n, err := OpenDoc(d.Path)
	if err != nil {
		return err
	}
	d.Hist.Save(d.Buf, Pos{}, "")
	d.Buf.Lines = n.Buf.Lines
	d.Buf.dirtyFrom = 0
	d.saved = d.Buf.Lines
	d.finalNewline, d.crlf, d.mode, d.ReadOnly = n.finalNewline, n.crlf, n.mode, n.ReadOnly
	return nil
}
