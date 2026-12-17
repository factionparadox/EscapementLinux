package store

import (
	"archive/tar"
	"bytes"
	"os"
	"path/filepath"
	"strings"
	"testing"
)

// entry is one tar entry for the tests below.
type entry struct {
	name, link, body string
	typ              byte
	mode             int64
}

func tarOf(t *testing.T, entries []entry) *bytes.Buffer {
	t.Helper()
	var buf bytes.Buffer
	tw := tar.NewWriter(&buf)
	for _, e := range entries {
		mode := e.mode
		if mode == 0 {
			mode = 0o644
		}
		h := &tar.Header{Name: e.name, Typeflag: e.typ, Mode: mode, Linkname: e.link, Size: int64(len(e.body))}
		if e.typ != tar.TypeReg {
			h.Size = 0
		}
		if err := tw.WriteHeader(h); err != nil {
			t.Fatal(err)
		}
		if e.typ == tar.TypeReg {
			tw.Write([]byte(e.body))
		}
	}
	tw.Close()
	return &buf
}

// Links are made as the archive has them, absolute ones included; modes
// (setuid too) and hard links survive.
func TestUntarKeepsLinksAndModes(t *testing.T) {
	dir := t.TempDir()
	err := untar(tarOf(t, []entry{
		{name: "usr/bin/udevadm", body: "x", typ: tar.TypeReg, mode: 0o755},
		{name: "usr/bin/udevd", link: "/usr/bin/udevadm", typ: tar.TypeSymlink},
		{name: "usr/bin/passwd", body: "p", typ: tar.TypeReg, mode: 0o4755},
		{name: "usr/bin/same", link: "usr/bin/udevadm", typ: tar.TypeLink},
	}), dir)
	if err != nil {
		t.Fatal(err)
	}
	if got, _ := os.Readlink(filepath.Join(dir, "usr/bin/udevd")); got != "/usr/bin/udevadm" {
		t.Errorf("udevd links to %q", got)
	}
	fi, _ := os.Stat(filepath.Join(dir, "usr/bin/passwd"))
	if fi.Mode()&os.ModeSetuid == 0 {
		t.Errorf("passwd lost its setuid bit: %v", fi.Mode())
	}
	a, _ := os.Stat(filepath.Join(dir, "usr/bin/udevadm"))
	b, _ := os.Stat(filepath.Join(dir, "usr/bin/same"))
	if !os.SameFile(a, b) {
		t.Error("the hard link isn't the same file")
	}
}

// Nothing gets out: not by .., not by an absolute path, not through a link
// an earlier entry made.
func TestUntarRefusesEscapes(t *testing.T) {
	outside := t.TempDir()
	for name, entries := range map[string][]entry{
		"dot-dot":  {{name: "../evil", body: "x", typ: tar.TypeReg}},
		"absolute": {{name: "/etc/evil", body: "x", typ: tar.TypeReg}},
		"through a link": {
			{name: "sneaky", link: outside, typ: tar.TypeSymlink},
			{name: "sneaky/evil", body: "x", typ: tar.TypeReg},
		},
		"hard link out": {{name: "h", link: "/etc/passwd", typ: tar.TypeLink}},
	} {
		dir := t.TempDir()
		if err := untar(tarOf(t, entries), dir); err == nil {
			t.Errorf("%s: unpacked without complaint", name)
		}
	}
	if _, err := os.Stat(filepath.Join(outside, "evil")); err == nil {
		t.Fatal("a file was written outside the folder")
	}
}

// Every kind of archive the recipes use unpacks.
func TestUnpackFileKinds(t *testing.T) {
	src := t.TempDir()
	plain := tarOf(t, []entry{{name: "a/b", body: "hello", typ: tar.TypeReg}}).Bytes()
	os.WriteFile(filepath.Join(src, "x.tar"), plain, 0o644)
	dir := t.TempDir()
	if err := unpackFile(filepath.Join(src, "x.tar"), "x.tar", dir); err != nil {
		t.Fatal(err)
	}
	if b, _ := os.ReadFile(filepath.Join(dir, "a/b")); string(b) != "hello" {
		t.Errorf("got %q", b)
	}
	// Not an archive: copied in under its name.
	os.WriteFile(filepath.Join(src, "boot.EFI"), []byte("MZ"), 0o644)
	if err := unpackFile(filepath.Join(src, "boot.EFI"), "boot.EFI", dir); err != nil || !strings.Contains(mustRead(t, filepath.Join(dir, "boot.EFI")), "MZ") {
		t.Errorf("non-archive not copied: %v", err)
	}
}

func mustRead(t *testing.T, p string) string {
	b, err := os.ReadFile(p)
	if err != nil {
		t.Fatal(err)
	}
	return string(b)
}
