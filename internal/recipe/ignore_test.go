package recipe

import (
	"os"
	"path/filepath"
	"testing"
)

// What a checkout's .gitignore lists isn't source: the image a build left
// at the top, the wind built there, test snapshots. Nor is .git. Leaving
// them out of a local source keeps its fingerprint the source's alone.
func TestLocalSourceLeavesOutBuildOutputs(t *testing.T) {
	dir := t.TempDir()
	put := func(rel, body string) {
		p := filepath.Join(dir, rel)
		os.MkdirAll(filepath.Dir(p), 0o755)
		os.WriteFile(p, []byte(body), 0o644)
	}
	put(".gitignore", "# outputs\ninternal/tui/testdata/\n/wind\n/*.iso\n*.o\n!keep.o\n")
	put("cmd/wind/main.go", "package main\n")
	put("recipes/escapement.star", "package()\n")
	put("docs/manual", "#!/bin/sh\n")
	put("internal/tui/model.go", "package tui\n") // its folders exist in any checkout
	before, err := HashDir(dir)
	if err != nil {
		t.Fatal(err)
	}

	// Building makes all of these; none may change the fingerprint.
	put("wind", "a binary")
	put("escapement.iso", "an image")
	put("internal/tui/testdata/1-welcome.txt", "a snapshot")
	put("internal/x.o", "an object")
	put(".git/HEAD", "ref: refs/heads/main\n")
	after, _ := HashDir(dir)
	if after != before {
		t.Fatal("build outputs changed the source's fingerprint")
	}

	skip := IgnoreFor(dir)
	for rel, want := range map[string]bool{
		"wind": true, "escapement.iso": true, "internal/tui/testdata": true, "internal/x.o": true, ".git": true,
		"cmd/wind": false, "cmd/wind/main.go": false, "docs/escapement.iso": false, "recipes": false,
	} {
		isDir := rel == "internal/tui/testdata" || rel == ".git" || rel == "cmd/wind" || rel == "recipes"
		if got := skip(rel, isDir); got != want {
			t.Errorf("skip(%q) = %v, want %v", rel, got, want)
		}
	}

	// A real source change still changes it.
	put("cmd/wind/main.go", "package main // changed\n")
	if changed, _ := HashDir(dir); changed == before {
		t.Fatal("a source change didn't change the fingerprint")
	}
}
