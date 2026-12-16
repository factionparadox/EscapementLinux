package store

import (
	"archive/tar"
	"bytes"
	"compress/gzip"
	"crypto/sha256"
	"encoding/hex"
	"net/http"
	"net/http/httptest"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"testing"
	"time"

	"github.com/factionparadox/EscapementLinux/internal/recipe"
)

// tarball makes a .tar.gz in memory with one top-level directory, the way
// upstream source releases are laid out.
func tarball(t *testing.T, top string, files map[string]string) []byte {
	t.Helper()
	var buf bytes.Buffer
	gz := gzip.NewWriter(&buf)
	tw := tar.NewWriter(gz)
	tw.WriteHeader(&tar.Header{Name: top + "/", Typeflag: tar.TypeDir, Mode: 0o755})
	for name, body := range files {
		tw.WriteHeader(&tar.Header{Name: top + "/" + name, Typeflag: tar.TypeReg, Mode: 0o755, Size: int64(len(body))})
		tw.Write([]byte(body))
	}
	tw.Close()
	gz.Close()
	return buf.Bytes()
}

func sum(b []byte) string {
	h := sha256.Sum256(b)
	return hex.EncodeToString(h[:])
}

// fixture is a store in a temp dir, a web server serving files, and a
// recipe set loaded from source text.
type fixture struct {
	store *Store
	srv   *httptest.Server
	files map[string][]byte // served at /<name>
}

func newFixture(t *testing.T) *fixture {
	t.Helper()
	if _, err := exec.LookPath("tar"); err != nil {
		t.Skip("tar not installed")
	}
	st, err := Open(t.TempDir())
	if err != nil {
		t.Fatal(err)
	}
	f := &fixture{store: st, files: map[string][]byte{}}
	f.srv = httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		b, ok := f.files[strings.TrimPrefix(r.URL.Path, "/")]
		if !ok {
			http.NotFound(w, r)
			return
		}
		w.Write(b)
	}))
	t.Cleanup(f.srv.Close)
	return f
}

func (f *fixture) recipes(t *testing.T, src string) recipe.Set {
	t.Helper()
	set := recipe.Set{}
	if err := recipe.LoadSource(filepath.Join(t.TempDir(), "r.star"), []byte(src), set); err != nil {
		t.Fatal(err)
	}
	return set
}

// A source package is downloaded, checked, unpacked, built inside its top
// directory, and committed read-only. A second package that depends on it
// finds it on PATH while building.
func TestBuildSourceAndDependency(t *testing.T) {
	f := newFixture(t)
	tgz := tarball(t, "greet-1.0", map[string]string{"greet": "#!/bin/sh\necho hello from greet\n"})
	f.files["greet-1.0.tar.gz"] = tgz

	set := f.recipes(t, `
package(
    name = "greet",
    version = "1.0",
    source = "`+f.srv.URL+`/greet-1.0.tar.gz",
    sha256 = "`+sum(tgz)+`",
    build = script("mkdir -p $OUT/usr/bin && cp greet $OUT/usr/bin/"),
)
package(
    name = "uses-greet",
    version = "2",
    source = "`+f.srv.URL+`/greet-1.0.tar.gz",
    sha256 = "`+sum(tgz)+`",
    deps = ["greet"],
    build = script("mkdir -p $OUT/usr/share && greet > $OUT/usr/share/said"),
)
`)
	order, err := set.Resolve([]string{"uses-greet"})
	if err != nil {
		t.Fatal(err)
	}
	if order[0].Recipe.Name != "greet" || order[1].Recipe.Name != "uses-greet" {
		t.Fatalf("order: %s, %s", order[0].Recipe.Name, order[1].Recipe.Name)
	}
	entries, err := f.store.Realise(order)
	if err != nil {
		t.Fatal(err)
	}
	said, err := os.ReadFile(filepath.Join(f.store.Path(entries["uses-greet"]), "usr/share/said"))
	if err != nil || strings.TrimSpace(string(said)) != "hello from greet" {
		t.Fatalf("dependency wasn't on PATH: %q %v", said, err)
	}
	fi, _ := os.Stat(filepath.Join(f.store.Path(entries["greet"]), "usr/bin/greet"))
	if fi.Mode().Perm()&0o222 != 0 {
		t.Errorf("store file is writable: %v", fi.Mode())
	}
	info, err := f.store.ReadInfo(entries["greet"])
	if err != nil || info.Name != "greet" || info.Hash != order[0].Hash {
		t.Errorf("info = %+v, %v", info, err)
	}

	// Realising again changes nothing and downloads nothing.
	delete(f.files, "greet-1.0.tar.gz")
	if _, err := f.store.Realise(order); err != nil {
		t.Fatalf("second realise: %v", err)
	}
}

func TestChecksumMismatchIsRefused(t *testing.T) {
	f := newFixture(t)
	f.files["x.tar.gz"] = tarball(t, "x", map[string]string{"a": "a"})
	_, err := f.store.Fetch(f.srv.URL+"/x.tar.gz", strings.Repeat("0", 64))
	if err == nil || !strings.Contains(err.Error(), "checksum doesn't match") {
		t.Fatalf("got %v", err)
	}
	left, _ := os.ReadDir(filepath.Join(f.store.Root, ".downloads"))
	if len(left) != 0 {
		t.Error("a refused download was kept")
	}
}

func TestFailedBuildShowsLogAndLeavesNothing(t *testing.T) {
	f := newFixture(t)
	tgz := tarball(t, "bad", map[string]string{"x": "x"})
	f.files["bad.tar.gz"] = tgz
	set := f.recipes(t, `package(name = "bad", version = "1", source = "`+f.srv.URL+`/bad.tar.gz", sha256 = "`+sum(tgz)+`", build = script("echo compiler exploded; exit 1"))`)
	order, _ := set.Resolve([]string{"bad"})
	_, err := f.store.Realise(order)
	if err == nil || !strings.Contains(err.Error(), "compiler exploded") {
		t.Fatalf("got %v", err)
	}
	if f.store.Has(order[0].Name) {
		t.Error("failed build reached the store")
	}
	tmp, _ := os.ReadDir(filepath.Join(f.store.Root, ".tmp"))
	if len(tmp) != 0 {
		t.Errorf("scratch left behind: %v", tmp)
	}
}

func TestLocalPackageAndHashFollowsSource(t *testing.T) {
	f := newFixture(t)
	dir := t.TempDir()
	srcDir := filepath.Join(dir, "src")
	os.MkdirAll(srcDir, 0o755)
	os.WriteFile(filepath.Join(srcDir, "tool"), []byte("#!/bin/sh\necho v1\n"), 0o755)
	recipeFile := filepath.Join(dir, "r.star")
	src := `package(name = "tool", version = "dev", source = local("src"), build = script("mkdir -p $OUT/usr/bin && cp tool $OUT/usr/bin/"))`

	load := func() recipe.Resolved {
		set := recipe.Set{}
		if err := recipe.LoadSource(recipeFile, []byte(src), set); err != nil {
			t.Fatal(err)
		}
		order, err := set.Resolve([]string{"tool"})
		if err != nil {
			t.Fatal(err)
		}
		return order[0]
	}
	first := load()
	if _, err := f.store.Realise([]recipe.Resolved{first}); err != nil {
		t.Fatal(err)
	}
	os.WriteFile(filepath.Join(srcDir, "tool"), []byte("#!/bin/sh\necho v2\n"), 0o755)
	second := load()
	if first.Hash == second.Hash {
		t.Fatal("editing local source didn't change the hash")
	}
}

func TestProfileMergesAndRefusesClashes(t *testing.T) {
	f := newFixture(t)
	mk := func(name string, files map[string]string) string {
		dir, _ := f.store.TempDir(name)
		for p, body := range files {
			os.MkdirAll(filepath.Join(dir, filepath.Dir(p)), 0o755)
			os.WriteFile(filepath.Join(dir, p), []byte(body), 0o755)
		}
		entry := "h-" + name
		if err := f.store.Commit(dir, entry, Info{Name: name}); err != nil {
			t.Fatal(err)
		}
		return entry
	}
	a := mk("a", map[string]string{"usr/bin/a": "A", "usr/share/info/dir": "1", "boot/vmlinuz-7.3": "kernel"})
	b := mk("b", map[string]string{"usr/bin/b": "B", "usr/share/info/dir": "2"})
	c := mk("c", map[string]string{"usr/bin/a": "not A"})

	prof, err := f.store.Profile([]string{b, a}, nil)
	if err != nil {
		t.Fatal(err)
	}
	for _, p := range []string{"usr/bin/a", "usr/bin/b"} {
		if _, err := os.Stat(filepath.Join(f.store.Path(prof), p)); err != nil {
			t.Errorf("profile lacks %s", p)
		}
	}
	again, _ := f.store.Profile([]string{a, b}, nil)
	if again != prof {
		t.Error("same packages gave a different profile")
	}
	boots, err := f.store.BootFiles(prof)
	if err != nil || len(boots) != 1 || !strings.HasSuffix(boots[0], "/boot/vmlinuz-7.3") || !strings.Contains(boots[0], "h-a") {
		t.Errorf("boot files = %v, %v", boots, err)
	}
	if _, err := f.store.Profile([]string{a, c}, nil); err == nil || !strings.Contains(err.Error(), "provide /usr/bin/a") {
		t.Fatalf("clash not caught: %v", err)
	}
}

func TestCacheRoundTrip(t *testing.T) {
	// Build once in one store, export it, then fetch it into a second
	// store from a "cache" web server without building.
	f := newFixture(t)
	tgz := tarball(t, "p-1", map[string]string{"p": "#!/bin/sh\n"})
	f.files["p.tar.gz"] = tgz
	set := f.recipes(t, `package(name = "p", version = "1", source = "`+f.srv.URL+`/p.tar.gz", sha256 = "`+sum(tgz)+`", build = script("mkdir -p $OUT/usr/bin && cp p $OUT/usr/bin/ && ln -s p $OUT/usr/bin/p-link"))`)
	order, _ := set.Resolve([]string{"p"})
	if _, err := f.store.Realise(order); err != nil {
		t.Fatal(err)
	}
	export := t.TempDir()
	if err := f.store.Export([]string{order[0].Name}, export); err != nil {
		t.Fatal(err)
	}
	packed, _ := os.ReadFile(filepath.Join(export, order[0].Name+".tar.gz"))
	f.files["cache/"+order[0].Name+".tar.gz"] = packed
	delete(f.files, "p.tar.gz") // prove it isn't rebuilt from source

	other, _ := Open(t.TempDir())
	other.Caches = []string{f.srv.URL + "/nothing-here", f.srv.URL + "/cache"}
	if _, err := other.Realise(order); err != nil {
		t.Fatal(err)
	}
	if target, err := os.Readlink(filepath.Join(other.Path(order[0].Name), "usr/bin/p-link")); err != nil || target != "p" {
		t.Errorf("symlink lost in the cache: %q %v", target, err)
	}
	info, _ := other.ReadInfo(order[0].Name)
	if !strings.HasPrefix(info.From, "cache ") {
		t.Errorf("from = %q", info.From)
	}
}

func TestUnsafeCacheArchiveRefused(t *testing.T) {
	var buf bytes.Buffer
	gz := gzip.NewWriter(&buf)
	tw := tar.NewWriter(gz)
	tw.WriteHeader(&tar.Header{Name: "../escaped", Typeflag: tar.TypeReg, Mode: 0o644, Size: 1})
	tw.Write([]byte("x"))
	tw.Close()
	gz.Close()
	if err := untarGz(&buf, t.TempDir()); err == nil || !strings.Contains(err.Error(), "unsafe path") {
		t.Fatalf("got %v", err)
	}
}

func TestGarbageCollection(t *testing.T) {
	f := newFixture(t)
	mk := func(name string) string {
		dir, _ := f.store.TempDir(name)
		os.WriteFile(filepath.Join(dir, "f"), []byte(name), 0o644)
		f.store.Commit(dir, name, Info{Name: name})
		return name
	}
	keep, old, shared := mk("keep"), mk("old"), mk("shared")

	if _, err := f.store.Unused(); err == nil {
		t.Fatal("collected with no roots at all")
	}
	f.store.WriteRoot(1, []string{old, shared})
	f.store.WriteRoot(2, []string{keep, shared})
	if g, _ := f.store.Unused(); len(g) != 0 {
		t.Fatalf("unused while all rooted: %v", g)
	}
	f.store.RemoveRoot(1)
	g, err := f.store.Unused()
	if err != nil || len(g) != 1 || g[0].Name != old {
		t.Fatalf("unused = %v, %v", g, err)
	}
	if err := f.store.Collect(g); err != nil {
		t.Fatal(err)
	}
	if f.store.Has(old) || !f.store.Has(keep) || !f.store.Has(shared) {
		t.Error("collected the wrong things")
	}
}

// Opening the store while a build is in progress must not delete the
// build's scratch directory; only old, abandoned scratch goes.
func TestOpenLeavesFreshScratchAlone(t *testing.T) {
	root := t.TempDir()
	s, _ := Open(root)
	fresh, _ := s.TempDir("building")
	old, _ := s.TempDir("abandoned")
	long := time.Now().Add(-72 * time.Hour)
	os.Chtimes(old, long, long)

	if _, err := Open(root); err != nil {
		t.Fatal(err)
	}
	if _, err := os.Stat(fresh); err != nil {
		t.Error("a scratch directory in use was removed")
	}
	if _, err := os.Stat(old); err == nil {
		t.Error("abandoned scratch was kept")
	}
}

// A recipe translated from a Pkgfile: several sources (an archive, a patch
// that isn't one, a file kept beside the recipe), a bash build() body that
// starts in $SRC and cds itself, pkgmk's $PKG and the USE helpers, and a
// post_install hook run in the profile.
func TestPkgfileRecipe(t *testing.T) {
	f := newFixture(t)
	f.store.HostPkgfiles = true // this recipe stays inside $OUT
	f.files["tool-1.0.tar.gz"] = tarball(t, "tool-1.0", map[string]string{"README": "hi"})
	f.files["fix.patch"] = []byte("--- a patch ---\n")

	dir := t.TempDir()
	os.WriteFile(filepath.Join(dir, "extra.conf"), []byte("extra\n"), 0o644)
	src := `package(
    name = "tool",
    version = "1.0",
    release = 2,
    sources = [
        fetch("` + f.srv.URL + `/tool-1.0.tar.gz", sha256 = "` + sum(f.files["tool-1.0.tar.gz"]) + `"),
        fetch("` + f.srv.URL + `/fix.patch", sha256 = "` + sum(f.files["fix.patch"]) + `"),
        file("extra.conf"),
    ],
    flags = ["nls", "x"],
    build = pkgfile(r"""
        cd $name-$version
        test -f ../fix.patch
        install -d $PKG/usr/share/tool
        cat README ../extra.conf > $PKG/usr/share/tool/out
        echo "$(use_enable nls) $(use_with x) release=$release" >> $PKG/usr/share/tool/out
        arr=(a b)   # bash, not sh
        echo ${arr[1]} >> $PKG/usr/share/tool/out
    """),
    post_install = "echo hooked > $PROFILE/usr/share/tool/hooked",
)
`
	os.WriteFile(filepath.Join(dir, "tool.star"), []byte(src), 0o644)
	set, err := recipe.LoadDirs(dir)
	if err != nil {
		t.Fatal(err)
	}
	order, err := set.ResolveWith([]string{"tool"}, func(string) []string { return []string{"nls", "wayland"} })
	if err != nil {
		t.Fatal(err)
	}
	if got := strings.Join(order[0].Use, ","); got != "nls" {
		t.Fatalf("only flags the recipe knows should be on, got %q", got)
	}
	off, _ := set.Resolve([]string{"tool"})
	if off[0].Hash == order[0].Hash {
		t.Fatal("turning a flag on should change the hash")
	}

	entries, err := f.store.Realise(order)
	if err != nil {
		t.Fatal(err)
	}
	out, _ := os.ReadFile(filepath.Join(f.store.Path(entries["tool"]), "usr/share/tool/out"))
	if want := "hiextra\n--enable-nls --without-x release=2\nb\n"; string(out) != want {
		t.Fatalf("build output:\n%q\nwant\n%q", out, want)
	}

	prof, err := f.store.Profile([]string{entries["tool"]}, []Hook{{Package: "tool", Script: order[0].Recipe.PostInstall}})
	if err != nil {
		t.Fatal(err)
	}
	if b, _ := os.ReadFile(filepath.Join(f.store.Path(prof), "usr/share/tool/hooked")); string(b) != "hooked\n" {
		t.Fatalf("post_install didn't run in the profile: %q", b)
	}
}
