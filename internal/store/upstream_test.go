package store

import (
	"os"
	"path/filepath"
	"testing"
)

// Artix's name is left out of a profile: dropped, or renamed with what the
// file does kept. A package Escapement built itself is left as it is.
func TestProfileLeavesOutArtix(t *testing.T) {
	f := newFixture(t)
	mk := func(name, kind string, files map[string]string) string {
		dir, _ := f.store.TempDir(name)
		for p, body := range files {
			os.MkdirAll(filepath.Join(dir, filepath.Dir(p)), 0o755)
			os.WriteFile(filepath.Join(dir, p), []byte(body), 0o644)
		}
		entry := "h-" + name
		if err := f.store.Commit(dir, entry, Info{Name: name, Kind: kind}); err != nil {
			t.Fatal(err)
		}
		return entry
	}
	fsys := mk("filesystem", "binary", map[string]string{
		"usr/lib/os-release":                    "NAME=\"Artix Linux\"\n",
		"etc/artix-release":                     "",
		"usr/share/pixmaps/artixlinux-logo.svg": "<svg/>",
		"usr/lib/sysctl.d/10-artix.conf":        "vm.max_map_count = 1048576\n",
		"usr/lib/sysusers.d/artix.conf":         "# default artix groups\ng games 50 - -\n",
		"etc/debuginfod/artixlinux.urls":        "https://debuginfod.artixlinux.org\n",
		"usr/bin/true":                          "t",
	})
	own := mk("escapement", "local", map[string]string{"usr/lib/os-release": "NAME=\"Escapement\"\n"})

	prof, err := f.store.Profile([]string{fsys, own}, nil)
	if err != nil {
		t.Fatal(err)
	}
	root := f.store.Path(prof)
	read := func(p string) string {
		// Links point at the store's logical path; read through the entry.
		if target, err := os.Readlink(filepath.Join(root, p)); err == nil {
			rel, _ := filepath.Rel(f.store.LogicalPath(""), target)
			b, _ := os.ReadFile(filepath.Join(f.store.Path(""), rel))
			return string(b)
		}
		b, _ := os.ReadFile(filepath.Join(root, p))
		return string(b)
	}
	for _, gone := range []string{"etc/artix-release", "usr/share/pixmaps/artixlinux-logo.svg",
		"etc/debuginfod/artixlinux.urls", "usr/lib/sysctl.d/10-artix.conf", "usr/lib/sysusers.d/artix.conf"} {
		if _, err := os.Lstat(filepath.Join(root, gone)); err == nil {
			t.Errorf("/%s is still there", gone)
		}
	}
	if got := read("usr/lib/os-release"); got != "NAME=\"Escapement\"\n" {
		t.Errorf("os-release = %q", got)
	}
	if got := read("usr/lib/sysctl.d/10-escapement.conf"); got != "vm.max_map_count = 1048576\n" {
		t.Errorf("sysctl = %q", got)
	}
	if got := read("usr/lib/sysusers.d/escapement.conf"); got != "# default escapement groups\ng games 50 - -\n" {
		t.Errorf("sysusers = %q", got)
	}
	if read("usr/bin/true") != "t" {
		t.Error("an ordinary file went missing")
	}
}
