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
