package main

import (
	"os"
	"path/filepath"
	"testing"

	"github.com/factionparadox/EscapementLinux/internal/generation"
)

// A switch makes a fresh dataset, so the config has to be written into
// each generation or it's gone after the first switch.
func TestConfigTravelsWithTheGeneration(t *testing.T) {
	root := t.TempDir()
	dir := filepath.Join(root, "etc", "escapement")
	os.MkdirAll(dir, 0o755)
	os.WriteFile(filepath.Join(dir, "config.star"), []byte("system()\n"), 0o644)
	os.WriteFile(filepath.Join(dir, "laptop.star"), []byte("# loaded\n"), 0o644)
	os.WriteFile(filepath.Join(dir, "rc.conf"), []byte("x\n"), 0o644) // not a .star file

	tree, err := withConfigFiles(generation.Tree{}, filepath.Join(dir, "config.star"))
	if err != nil {
		t.Fatal(err)
	}
	if tree["etc/escapement/config.star"].Contents != "system()\n" || tree["etc/escapement/laptop.star"].Contents != "# loaded\n" {
		t.Fatalf("config not carried: %v", tree)
	}
	if _, ok := tree["etc/escapement/rc.conf"]; ok {
		t.Error("only .star files are the config")
	}

	// The live image's own config stays out of the generation.
	live := filepath.Join(root, "live")
	os.MkdirAll(live, 0o755)
	os.WriteFile(filepath.Join(live, "config.star"), []byte("live\n"), 0o644)
	tree, _ = withConfigFiles(generation.Tree{}, filepath.Join(live, "config.star"))
	if len(tree) != 0 {
		t.Errorf("live config copied: %v", tree)
	}
}

// Links that only moved to the new profile are counted, not listed.
func TestQuietRetargets(t *testing.T) {
	changes := []generation.Change{
		{Path: "etc/pam.d", Kind: "changed", Lines: []string{"- → /store/aaa-profile/etc/pam.d", "+ → /store/bbb-profile/etc/pam.d"}},
		{Path: "etc/hostname", Kind: "changed", Lines: []string{"- engine", "+ engine2"}},
		{Path: "etc/foo", Kind: "changed", Lines: []string{"- → /store/aaa-profile/etc/foo", "+ → /store/bbb-profile/etc/bar"}},
	}
	kept, moved := quietRetargets(changes)
	if moved != 1 || len(kept) != 2 || kept[0].Path != "etc/hostname" {
		t.Fatalf("kept %v, moved %d", kept, moved)
	}
}
