package store

import (
	"os"
	"path/filepath"
	"testing"
)

// Copying a local source for a build leaves out what isn't source (an
// image left in the folder, a built wind, .git), and keeps what is:
// files, executable bits and links.
func TestCopyLocal(t *testing.T) {
	from, to := t.TempDir(), t.TempDir()
	put := func(rel, body string, mode os.FileMode) {
		p := filepath.Join(from, rel)
		os.MkdirAll(filepath.Dir(p), 0o755)
		os.WriteFile(p, []byte(body), mode)
	}
	put(".gitignore", "/wind\n/*.iso\n", 0o644)
	put("cmd/wind/main.go", "package main\n", 0o644)
	put("docs/manual", "#!/bin/sh\n", 0o755)
	put("wind", "a binary", 0o755)
	put("escapement.iso", "an image", 0o644)
	put(".git/HEAD", "ref\n", 0o644)
	os.Symlink("docs/manual", filepath.Join(from, "manual"))

	if err := copyLocal(from, to); err != nil {
		t.Fatal(err)
	}
	for _, gone := range []string{"wind", "escapement.iso", ".git"} {
		if _, err := os.Lstat(filepath.Join(to, gone)); err == nil {
			t.Errorf("%s was copied", gone)
		}
	}
	if b, _ := os.ReadFile(filepath.Join(to, "cmd/wind/main.go")); string(b) != "package main\n" {
		t.Error("source wasn't copied")
	}
	if fi, err := os.Stat(filepath.Join(to, "docs/manual")); err != nil || fi.Mode()&0o111 == 0 {
		t.Error("a script lost its executable bit")
	}
	if target, err := os.Readlink(filepath.Join(to, "manual")); err != nil || target != "docs/manual" {
		t.Errorf("link: %q %v", target, err)
	}
}
