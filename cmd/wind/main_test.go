package main

import (
	"os"
	"path/filepath"
	"testing"

	"github.com/factionparadox/EscapementLinux/internal/generation"
	"github.com/factionparadox/EscapementLinux/internal/recipe"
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

	os.WriteFile(filepath.Join(dir, "notes.txt"), []byte("why\n"), 0o644)
	os.WriteFile(filepath.Join(dir, ".config.star.swp"), []byte("editor's\n"), 0o644)
	// What wind writes itself is already in the tree, and stays wind's.
	rendered := func() generation.Tree {
		return generation.Tree{"etc/escapement/rc.conf": {Contents: "wind's\n"}, "etc/hostname": {Contents: "talos\n"}}
	}
	tree, err := withConfigFiles(rendered(), filepath.Join(dir, "config.star"))
	if err != nil {
		t.Fatal(err)
	}
	if tree["etc/escapement/config.star"].Contents != "system()\n" || tree["etc/escapement/laptop.star"].Contents != "# loaded\n" {
		t.Fatalf("config not carried: %v", tree)
	}
	if tree["etc/escapement/notes.txt"].Contents != "why\n" {
		t.Error("other files in the folder don't travel")
	}
	if tree["etc/escapement/rc.conf"].Contents != "wind's\n" {
		t.Error("an old rc.conf replaced the one wind wrote")
	}
	if _, ok := tree["etc/escapement/.config.star.swp"]; ok {
		t.Error("a hidden file travelled")
	}

	// etc/ inside it goes into /etc, beside or in place of the packages'.
	os.MkdirAll(filepath.Join(dir, "etc", "sysctl.d"), 0o755)
	os.WriteFile(filepath.Join(dir, "etc", "hosts"), []byte("127.0.0.1 localhost printer\n"), 0o644)
	os.WriteFile(filepath.Join(dir, "etc", "sysctl.d", "99-mine.conf"), []byte("vm.swappiness = 10\n"), 0o644)
	tree, err = withConfigFiles(rendered(), filepath.Join(dir, "config.star"))
	if err != nil {
		t.Fatal(err)
	}
	if tree["etc/hosts"].Contents != "127.0.0.1 localhost printer\n" || tree["etc/sysctl.d/99-mine.conf"].Contents != "vm.swappiness = 10\n" {
		t.Fatal("/etc/escapement/etc wasn't put into /etc")
	}
	// …but not over what config.star decides.
	os.WriteFile(filepath.Join(dir, "etc", "hostname"), []byte("other\n"), 0o644)
	if _, err := withConfigFiles(rendered(), filepath.Join(dir, "config.star")); err == nil {
		t.Fatal("replaced /etc/hostname, which config.star sets")
	}
	os.Remove(filepath.Join(dir, "etc", "hostname"))

	// The system's own recipes travel too, every file in every folder,
	// or aur2star's are lost at the next switch.
	os.MkdirAll(filepath.Join(dir, "recipes", "aur"), 0o755)
	os.WriteFile(filepath.Join(dir, "recipes", "aur", "ani-cli.star"), []byte("package()\n"), 0o644)
	os.WriteFile(filepath.Join(dir, "recipes", "PROVIDES"), []byte("sh bash\n"), 0o644)
	tree, err = withConfigFiles(generation.Tree{}, filepath.Join(dir, "config.star"))
	if err != nil {
		t.Fatal(err)
	}
	if tree["etc/escapement/recipes/aur/ani-cli.star"].Contents != "package()\n" || tree["etc/escapement/recipes/PROVIDES"].Contents == "" {
		t.Fatalf("recipes not carried: %v", tree)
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

// wind update lists what changed for the system's own packages only.
func TestVersionChanges(t *testing.T) {
	r := func(name, v string, in bool) recipe.Resolved {
		return recipe.Resolved{Recipe: &recipe.Recipe{Name: name, Version: v}, InProfile: in}
	}
	before := []recipe.Resolved{r("firefox", "133.0-1", true), r("mpv", "0.39-1", true), r("gcc", "14-1", false), r("old", "1-1", true)}
	after := []recipe.Resolved{r("firefox", "134.0-1", true), r("mpv", "0.39-1", true), r("gcc", "15-1", false), r("libnew", "2-1", true)}
	got := versionChanges(before, after)
	want := []versionChange{{"firefox", "133.0-1", "134.0-1"}, {"libnew", "", "2-1"}, {"old", "1-1", ""}}
	if len(got) != len(want) {
		t.Fatalf("got %v", got)
	}
	for i := range want {
		if got[i] != want[i] {
			t.Errorf("%d: got %v, want %v", i, got[i], want[i])
		}
	}
}
