package main

import (
	"os"
	"path/filepath"
	"sort"
	"strings"
	"testing"

	"github.com/factionparadox/EscapementLinux/internal/generation"
)

// A snapshot keeps what a person keeps beside config.star (config.star,
// the recipes, other files) and nothing a generation writes there or
// wind update leaves half-made; it reads back exactly, and only if its
// SHA-256 matches.
func TestSnapshotRoundTrip(t *testing.T) {
	cfgDir := filepath.Join(t.TempDir(), "etc", "escapement")
	write := func(rel, body string) {
		p := filepath.Join(cfgDir, rel)
		os.MkdirAll(filepath.Dir(p), 0o755)
		os.WriteFile(p, []byte(body), 0o644)
	}
	write("config.star", "system(hostname = \"framework\")\n")
	write("recipes/aur/x.star", "package(…)\n")
	write("recipes/binary/world.star", "artix(…)\n")
	write("recipes/.binary-new/world.star", "half-made\n")
	write("wallpaper.jpg", "jpeg")
	write("rc.conf", "generated\n")
	write("services/dbus", "generated\n")
	tree := generation.Tree{
		strings.TrimPrefix(filepath.Join(cfgDir, "rc.conf"), "/"):       {Contents: "generated\n"},
		strings.TrimPrefix(filepath.Join(cfgDir, "services/dbus"), "/"): {Contents: "generated\n"},
	}

	archive := t.TempDir()
	path := filepath.Join(archive, "generations", "7.tar.gz")
	if err := writeSnapshot(path, 7, []string{"aaa-glibc-2.42", "bbb-escapement-dev"}, "bbb-escapement-dev", cfgDir, tree); err != nil {
		t.Fatal(err)
	}
	s, err := readSnapshot(archive, 7)
	if err != nil {
		t.Fatal(err)
	}
	var got []string
	for rel := range s.files {
		got = append(got, rel)
	}
	sort.Strings(got)
	if strings.Join(got, " ") != "config.star recipes/aur/x.star recipes/binary/world.star wallpaper.jpg" {
		t.Errorf("files: %q", got)
	}
	if s.info.N != 7 || s.info.Escapement != "bbb-escapement-dev" || len(s.entries) != 2 {
		t.Errorf("info %+v entries %q", s.info, s.entries)
	}

	// Damaged: refused.
	b, _ := os.ReadFile(path)
	b[len(b)-10] ^= 0xff
	os.WriteFile(path, b, 0o644)
	if _, err := readSnapshot(archive, 7); err == nil || !strings.Contains(err.Error(), "SHA-256") {
		t.Errorf("damaged snapshot: %v", err)
	}
}

// What a generation writes beside config.star isn't a person's to move.
func TestIsManaged(t *testing.T) {
	tree := generation.Tree{"etc/escapement/services/dbus": {}, "etc/escapement/rc.conf": {}}
	for rel, want := range map[string]bool{
		"etc/escapement/services": true, "etc/escapement/rc.conf": true,
		"etc/escapement/recipes": false, "etc/escapement/config.star": false,
	} {
		if isManaged(tree, rel) != want {
			t.Errorf("%s: %v", rel, !want)
		}
	}
}
