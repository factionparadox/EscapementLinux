package recipe

import (
	"os"
	"path/filepath"
	"strings"
	"testing"
)

const sha = "eb33e51f49a15e023950cd7825ca74a4a2b43db8354825ac24fc1b7ee09e6fa3"

func load(t *testing.T, src string) (Set, error) {
	t.Helper()
	set := Set{}
	err := LoadSource(filepath.Join(t.TempDir(), "r.star"), []byte(src), set)
	return set, err
}

func TestHelpersWriteScripts(t *testing.T) {
	set, err := load(t, `
package(name = "a", version = "1", source = "https://x/a.tar.gz", sha256 = "`+sha+`", build = configure(args = ["--disable-nls"]))
package(name = "b", version = "1", source = "https://x/b.tar.gz", sha256 = "`+sha+`", build = meson(options = {"x11": "false", "docs": "disabled"}))
package(name = "c", version = "1", binary = "https://x/c.tar.xz", sha256 = "`+sha+`", build = unpack(to = "lib/c", link = {"bin/c": "lib/c/c"}))
package(name = "d", version = "1", source = "https://x/d.tar.gz", sha256 = "`+sha+`", build = go_build(packages = ["./cmd/d"]))
`)
	if err != nil {
		t.Fatal(err)
	}
	checks := map[string][]string{
		"a": {"./configure --prefix=/usr", "'--disable-nls'", `make DESTDIR="$OUT" install`},
		"b": {"meson setup _build", "'-Ddocs=disabled' '-Dx11=false'"},
		"c": {`cp -a . "$OUT/usr/lib/c/"`, "ln -s"},
		"d": {"CGO_ENABLED=0 go build -trimpath", "'./cmd/d'"},
	}
	for name, wants := range checks {
		for _, w := range wants {
			if !strings.Contains(set[name].Script, w) {
				t.Errorf("%s script lacks %q:\n%s", name, w, set[name].Script)
			}
		}
	}
	if set["c"].Kind != KindBinary {
		t.Errorf("c kind = %s", set["c"].Kind)
	}
}

func TestRecipeMistakes(t *testing.T) {
	cases := map[string]string{
		`package(name = "x", version = "1", source = "https://x", build = script("true"))`:                               "sha256 must be",
		`package(name = "x", version = "1", source = "https://x", sha256 = "abc", build = script("true"))`:               "sha256 must be",
		`package(name = "X Y", version = "1", source = "https://x", sha256 = "` + sha + `", build = script("true"))`:     "package name",
		`package(name = "x", version = "1", sha256 = "` + sha + `", build = script("true"))`:                             "neither source nor binary",
		`package(name = "x", version = "1", source = "https://x", sha256 = "` + sha + `")`:                               "build = … is missing",
		`package(name = "x", version = "1", source = "u", binary = "u", sha256 = "` + sha + `", build = script("true"))`: "not several",
		`package(name = "x", version = "1", binary = "u", sha256 = "` + sha + `", build = unpack(to = "../../etc"))`:     "must be a path inside /usr",
		"package(name = \"x\", version = \"1\", source = \"u\", sha256 = \"" + sha + "\", build = script(\"true\"))\n" +
			"package(name = \"x\", version = \"2\", source = \"u\", sha256 = \"" + sha + "\", build = script(\"true\"))": "already declared",
	}
	for src, want := range cases {
		if _, err := load(t, src); err == nil || !strings.Contains(err.Error(), want) {
			t.Errorf("want %q, got %v\n  for %s", want, err, src)
		}
	}
}

func TestResolveOrderEssentialsAndLoops(t *testing.T) {
	set, err := load(t, `
package(name = "libc", version = "1", source = "u", sha256 = "`+sha+`", build = script("true"))
package(name = "init", version = "1", source = "u", sha256 = "`+sha+`", deps = ["libc"], essential = True, build = script("true"))
package(name = "app", version = "1", source = "u", sha256 = "`+sha+`", deps = ["libc"], build = script("true"))
package(name = "unused", version = "1", source = "u", sha256 = "`+sha+`", build = script("true"))
`)
	if err != nil {
		t.Fatal(err)
	}
	order, err := set.Resolve([]string{"app"})
	if err != nil {
		t.Fatal(err)
	}
	var names []string
	for _, r := range order {
		names = append(names, r.Recipe.Name)
	}
	if strings.Join(names, ",") != "libc,app,init" {
		t.Errorf("order = %v", names)
	}
	if _, err := set.Resolve([]string{"ghost"}); err == nil || !strings.Contains(err.Error(), "no recipe for package \"ghost\"") {
		t.Errorf("missing package: %v", err)
	}

	loop, _ := load(t, `
package(name = "a", version = "1", source = "u", sha256 = "`+sha+`", deps = ["b"], build = script("true"))
package(name = "b", version = "1", source = "u", sha256 = "`+sha+`", deps = ["a"], build = script("true"))
`)
	if _, err := loop.Resolve([]string{"a"}); err == nil || !strings.Contains(err.Error(), "loop") {
		t.Errorf("loop: %v", err)
	}
}

// Changing a dependency must change everything that depends on it.
func TestHashFollowsDependencies(t *testing.T) {
	src := func(v string) string {
		return `
package(name = "libc", version = "` + v + `", source = "u", sha256 = "` + sha + `", build = script("true"))
package(name = "app", version = "1", source = "u", sha256 = "` + sha + `", deps = ["libc"], build = script("true"))
`
	}
	s1, _ := load(t, src("1"))
	s2, _ := load(t, src("2"))
	o1, _ := s1.Resolve([]string{"app"})
	o2, _ := s2.Resolve([]string{"app"})
	if o1[1].Hash == o2[1].Hash {
		t.Fatal("app's hash didn't change when libc did")
	}
}

func TestEarlierDirectoryWins(t *testing.T) {
	mine, shipped := t.TempDir(), t.TempDir()
	os.WriteFile(filepath.Join(mine, "x.star"), []byte(`package(name = "x", version = "mine", source = "u", sha256 = "`+sha+`", build = script("true"))`), 0o644)
	os.WriteFile(filepath.Join(shipped, "x.star"), []byte(`package(name = "x", version = "shipped", source = "u", sha256 = "`+sha+`", build = script("true"))`), 0o644)
	set, err := LoadDirs(mine, shipped)
	if err != nil {
		t.Fatal(err)
	}
	if set["x"].Version != "mine" {
		t.Errorf("version = %s", set["x"].Version)
	}
}

// A fallback gives way to any other recipe of its name: in the same tree
// (either order, no clash), and from a later tree too. Between fallbacks,
// the earlier tree's wins as usual.
func TestFallbackGivesWay(t *testing.T) {
	rec := func(version string, fallback bool) string {
		f := ""
		if fallback {
			f = ", fallback = True"
		}
		return `package(name = "x", version = "` + version + `", binary = "u", sha256 = "` + sha + `", build = pacman()` + f + ")\n"
	}
	// One tree, both orders: the files load in name order.
	for _, files := range [][2]string{{"a.star", "b.star"}, {"b.star", "a.star"}} {
		d := t.TempDir()
		os.WriteFile(filepath.Join(d, files[0]), []byte(rec("chosen", false)), 0o644)
		os.WriteFile(filepath.Join(d, files[1]), []byte(rec("ready-built", true)), 0o644)
		set, err := LoadDirs(d)
		if err != nil {
			t.Fatal(err)
		}
		if set["x"].Version != "chosen" {
			t.Errorf("%v: version = %s", files, set["x"].Version)
		}
	}
	// A fallback in an earlier tree gives way to a recipe in a later one.
	mine, shipped := t.TempDir(), t.TempDir()
	os.WriteFile(filepath.Join(mine, "x.star"), []byte(rec("newer ready-built", true)), 0o644)
	os.WriteFile(filepath.Join(shipped, "x.star"), []byte(rec("chosen", false)), 0o644)
	set, err := LoadDirs(mine, shipped)
	if err != nil {
		t.Fatal(err)
	}
	if set["x"].Version != "chosen" {
		t.Errorf("across trees: version = %s", set["x"].Version)
	}
	// Two fallbacks: the earlier tree's, as with any recipe.
	os.WriteFile(filepath.Join(shipped, "x.star"), []byte(rec("older ready-built", true)), 0o644)
	if set, _ = LoadDirs(mine, shipped); set["x"].Version != "newer ready-built" {
		t.Errorf("two fallbacks: version = %s", set["x"].Version)
	}
	// Two fallbacks in one tree still clash.
	d := t.TempDir()
	os.WriteFile(filepath.Join(d, "x.star"), []byte(rec("1", true)+rec("2", true)), 0o644)
	if _, err := LoadDirs(d); err == nil || !strings.Contains(err.Error(), "already declared") {
		t.Errorf("two fallbacks in one tree: %v", err)
	}
}

// Deps are for building only, needs come along into the generation, and
// needs may loop where deps may not.
func TestNeedsAndDeps(t *testing.T) {
	sum := "eb33e51f49a15e023950cd7825ca74a4a2b43db8354825ac24fc1b7ee09e6fa3"
	set, err := load(t, `
package(name = "app", version = "1", source = "u", sha256 = "`+sum+`", deps = ["compiler"], needs = ["lib"], build = script("true"))
package(name = "compiler", version = "1", binary = "u", sha256 = "`+sum+`", needs = ["libc"], build = pacman())
package(name = "lib", version = "1", binary = "u", sha256 = "`+sum+`", needs = ["libc"], build = pacman())
package(name = "libc", version = "1", binary = "u", sha256 = "`+sum+`", needs = ["lib"], build = pacman())
`)
	if err != nil {
		t.Fatal(err)
	}
	order, err := set.Resolve([]string{"app"})
	if err != nil {
		t.Fatal(err)
	}
	in := map[string]bool{}
	for _, r := range order {
		in[r.Recipe.Name] = r.InProfile
	}
	want := map[string]bool{"app": true, "lib": true, "libc": true, "compiler": false}
	for n, w := range want {
		if got, ok := in[n]; !ok || got != w {
			t.Errorf("%s: in generation = %v (resolved: %v), want %v", n, got, ok, w)
		}
	}
}

// Store paths end up in PATH-style lists (rustc puts its own folder on the
// linker's PATH), so a version's epoch colon must not reach the name.
func TestStoreNameHasNoColon(t *testing.T) {
	r := &Recipe{Name: "rust", Version: "1:1.100.1-1"}
	got := StoreName(r, "abc")
	if got != "abc-rust-1_1.100.1-1" {
		t.Fatalf("StoreName = %q, want abc-rust-1_1.100.1-1", got)
	}
}

// Leaving out systemd: its own recipes, and everything needing them, to
// run or to build, however far down; each with the chain that led there.
func TestWithoutSystemd(t *testing.T) {
	rec := func(name string, needs, deps []string) *Recipe {
		return &Recipe{Name: name, Needs: needs, Deps: deps}
	}
	set := Set{
		"systemd-libs":   rec("systemd-libs", nil, nil),
		"systemd-compat": rec("systemd-compat", []string{"systemd-libs"}, nil),
		"electron":       rec("electron", []string{"systemd-libs", "glibc"}, nil),
		"vesktop":        rec("vesktop", []string{"electron"}, nil),
		"daemon":         rec("daemon", []string{"systemd-compat"}, nil),
		"built":          rec("built", nil, []string{"systemd-libs"}),
		"glibc":          rec("glibc", nil, nil),
		"vlc":            rec("vlc", []string{"glibc"}, nil),
	}
	kept, why, err := set.WithoutSystemd()
	if err != nil {
		t.Fatal(err)
	}
	if len(kept) != 2 || kept["glibc"] == nil || kept["vlc"] == nil {
		t.Errorf("kept %d: %v", len(kept), kept)
	}
	if why["vesktop"] != "vesktop → electron → systemd-libs" {
		t.Errorf("why vesktop: %q", why["vesktop"])
	}
	if why["built"] != "built → systemd-libs" {
		t.Errorf("why built: %q", why["built"])
	}
	// An essential one that needs systemd: no generation could be made.
	set["glibc"] = &Recipe{Name: "glibc", Needs: []string{"systemd-libs"}, Essential: true}
	if _, _, err := set.WithoutSystemd(); err == nil {
		t.Error("an essential recipe needing systemd wasn't refused")
	}
}
