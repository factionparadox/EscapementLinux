package recipe

import (
	"crypto/sha256"
	"encoding/hex"
	"errors"
	"fmt"
	"io"
	"io/fs"
	"os"
	"path/filepath"
	"regexp"
	"slices"
	"sort"
	"strings"

	"go.starlark.net/starlark"
	"go.starlark.net/starlarkstruct"
	"go.starlark.net/syntax"
)

// A recipe file looks like this:
//
//	package(
//	    name = "zstd",
//	    version = "1.5.7",
//	    source = "https://github.com/facebook/zstd/releases/download/v1.5.7/zstd-1.5.7.tar.gz",
//	    sha256 = "eb33e51f…",
//	    build = make(args = ["PREFIX=/usr"]),
//	)
//
// One file can declare many packages. The build helpers (configure, meson,
// cmake, make, go_build, unpack, script) each return a build step, which
// package() turns into the shell script that builds the package.

var (
	nameRe   = regexp.MustCompile(`^[a-z0-9][a-z0-9+._-]*$`)
	sha256Re = regexp.MustCompile(`^[0-9a-f]{64}$`)
)

// Set is every recipe that was loaded, by name.
type Set map[string]*Recipe

// LoadDirs reads every *.star file in each directory and the directories
// inside it, except any directory called "pending" (recipes waiting for a
// checksum or a fix, which would otherwise stop everything loading) and
// hidden ones. A package declared under an earlier directory wins over one
// of the same name under a later one, which is how /etc/escapement/recipes
// overrides the recipes that ship with the system. Within one directory
// tree, the same name twice is an error.
func LoadDirs(dirs ...string) (Set, error) {
	set := Set{}
	for _, dir := range dirs {
		var files []string
		err := filepath.WalkDir(dir, func(p string, d fs.DirEntry, err error) error {
			if err != nil {
				if os.IsNotExist(err) && p == dir {
					return filepath.SkipAll // a missing directory just has no recipes
				}
				return err
			}
			if d.IsDir() && p != dir && (d.Name() == "pending" || strings.HasPrefix(d.Name(), ".")) {
				return filepath.SkipDir
			}
			if !d.IsDir() && strings.HasSuffix(p, ".star") {
				files = append(files, p)
			}
			return nil
		})
		if err != nil {
			return nil, err
		}
		sort.Strings(files)
		here := Set{}
		for _, f := range files {
			if err := loadFile(f, here); err != nil {
				return nil, err
			}
		}
		for name, r := range here {
			if _, already := set[name]; !already {
				set[name] = r
			}
		}
	}
	return set, nil
}

// loadFile runs one recipe file, adding what it declares to into.
func loadFile(path string, into Set) error {
	src, err := os.ReadFile(path)
	if err != nil {
		return err
	}
	return LoadSource(path, src, into)
}

// LoadSource runs recipe source code. name is its file path, which also
// anchors local("…") directories.
func LoadSource(name string, src []byte, into Set) error {
	l := &loader{path: name, into: into}
	thread := &starlark.Thread{Name: name, Print: func(*starlark.Thread, string) {}}
	predeclared := starlark.StringDict{
		"package":   starlark.NewBuiltin("package", l.pkg),
		"local":     starlark.NewBuiltin("local", l.local),
		"fetch":     starlark.NewBuiltin("fetch", buildFetch),
		"file":      starlark.NewBuiltin("file", l.file),
		"pkgfile":   starlark.NewBuiltin("pkgfile", buildPkgfile),
		"configure": starlark.NewBuiltin("configure", buildConfigure),
		"meson":     starlark.NewBuiltin("meson", buildMeson),
		"cmake":     starlark.NewBuiltin("cmake", buildCMake),
		"make":      starlark.NewBuiltin("make", buildMake),
		"go_build":  starlark.NewBuiltin("go_build", buildGo),
		"unpack":    starlark.NewBuiltin("unpack", buildUnpack),
		"script":    starlark.NewBuiltin("script", buildScript),
	}
	_, err := starlark.ExecFileOptions(&syntax.FileOptions{}, thread, name, src, predeclared)
	if err != nil {
		var ee *starlark.EvalError
		if errors.As(err, &ee) {
			for i := len(ee.CallStack) - 1; i >= 0; i-- {
				if pos := ee.CallStack[i].Pos; pos.IsValid() && pos.Filename() != "<builtin>" {
					return fmt.Errorf("%s:%d: %s", pos.Filename(), pos.Line, ee.Msg)
				}
			}
			return errors.New(ee.Msg)
		}
		return err
	}
	return nil
}

// loader collects the packages one recipe file declares.
type loader struct {
	path string // the recipe file, for file() and local() paths
	into Set
}

// localSource is what local("dir") returns: a directory to build from.
type localSource struct{ dir string }

func (l localSource) String() string        { return fmt.Sprintf("local(%q)", l.dir) }
func (l localSource) Type() string          { return "local" }
func (l localSource) Freeze()               {}
func (l localSource) Truth() starlark.Bool  { return true }
func (l localSource) Hash() (uint32, error) { return 0, errors.New("local is unhashable") }

// local("dir") names a directory to build from, relative to the recipe file.
func (l *loader) local(t *starlark.Thread, b *starlark.Builtin, args starlark.Tuple, kwargs []starlark.Tuple) (starlark.Value, error) {
	var dir string
	if err := starlark.UnpackPositionalArgs(b.Name(), args, kwargs, 1, &dir); err != nil {
		return nil, err
	}
	if !filepath.IsAbs(dir) {
		dir = filepath.Join(filepath.Dir(l.path), dir)
	}
	return localSource{dir: filepath.Clean(dir)}, nil
}

// package(…) declares one package.
func (l *loader) pkg(t *starlark.Thread, b *starlark.Builtin, args starlark.Tuple, kwargs []starlark.Tuple) (starlark.Value, error) {
	r := &Recipe{Release: 1, Shell: "sh"}
	var source, binary starlark.Value
	var deps, sources, flags *starlark.List
	var build *starlarkstruct.Struct
	if err := starlark.UnpackArgs(b.Name(), args, kwargs,
		"name", &r.Name,
		"version", &r.Version,
		"release?", &r.Release,
		"description?", &r.Description,
		"homepage?", &r.Homepage,
		"source?", &source,
		"binary?", &binary,
		"sources?", &sources,
		"sha256?", &r.SHA256,
		"deps?", &deps,
		"flags?", &flags,
		"build?", &build,
		"post_install?", &r.PostInstall,
		"essential?", &r.Essential,
	); err != nil {
		return nil, err
	}
	pos := t.CallFrame(1).Pos
	r.File = fmt.Sprintf("%s:%d", pos.Filename(), pos.Line)

	if !nameRe.MatchString(r.Name) {
		return nil, fmt.Errorf("package name %q: use lower-case letters, digits and + . _ -", r.Name)
	}
	if r.Version == "" {
		return nil, fmt.Errorf("package %q has no version", r.Name)
	}
	if prev, ok := l.into[r.Name]; ok {
		return nil, fmt.Errorf("package %q is already declared at %s", r.Name, prev.File)
	}

	// Exactly one of source, binary and sources; source may be a URL or
	// local().
	given := 0
	for _, v := range []starlark.Value{source, binary} {
		if v != nil {
			given++
		}
	}
	if sources != nil {
		given++
	}
	switch {
	case given > 1:
		return nil, fmt.Errorf("package %q: give one of source, binary or sources, not several", r.Name)
	case sources != nil:
		r.Kind = KindSource
		for i := 0; i < sources.Len(); i++ {
			st, ok := sources.Index(i).(*starlarkstruct.Struct)
			if !ok {
				return nil, fmt.Errorf("package %q: sources must be fetch(…) or file(…)", r.Name)
			}
			src, err := sourceOf(st)
			if err != nil {
				return nil, fmt.Errorf("package %q: %w", r.Name, err)
			}
			r.Sources = append(r.Sources, src)
		}
		if len(r.Sources) == 0 {
			return nil, fmt.Errorf("package %q: sources is empty", r.Name)
		}
	case binary != nil:
		s, ok := binary.(starlark.String)
		if !ok {
			return nil, fmt.Errorf("package %q: binary must be a URL", r.Name)
		}
		r.Kind, r.URL = KindBinary, string(s)
	case source != nil:
		switch s := source.(type) {
		case starlark.String:
			r.Kind, r.URL = KindSource, string(s)
		case localSource:
			r.Kind, r.Dir = KindLocal, s.dir
			h, err := HashDir(s.dir)
			if err != nil {
				return nil, fmt.Errorf("package %q: %w", r.Name, err)
			}
			r.DirHash = h
		default:
			return nil, fmt.Errorf("package %q: source must be a URL or local(\"dir\")", r.Name)
		}
	default:
		return nil, fmt.Errorf("package %q has neither source nor binary", r.Name)
	}

	// Downloads must carry a checksum. Local sources are hashed instead,
	// and each of sources carries its own.
	if r.Kind != KindLocal && r.Sources == nil && !sha256Re.MatchString(r.SHA256) {
		return nil, fmt.Errorf("package %q: sha256 must be the archive's 64-character SHA-256 (sys hash URL prints it)", r.Name)
	}

	if deps != nil {
		for i := 0; i < deps.Len(); i++ {
			s, ok := deps.Index(i).(starlark.String)
			if !ok {
				return nil, fmt.Errorf("package %q: deps must be package names", r.Name)
			}
			r.Deps = append(r.Deps, string(s))
		}
	}

	if flags != nil {
		for i := 0; i < flags.Len(); i++ {
			s, ok := flags.Index(i).(starlark.String)
			if !ok {
				return nil, fmt.Errorf("package %q: flags must be names", r.Name)
			}
			r.Flags = append(r.Flags, string(s))
		}
	}

	if build == nil {
		return nil, fmt.Errorf("package %q: build = … is missing (for example configure(), or unpack() for a binary)", r.Name)
	}
	v, _ := build.Attr("script")
	r.Script, _ = starlark.AsString(v)
	if v, err := build.Attr("shell"); err == nil {
		r.Shell, _ = starlark.AsString(v)
	}
	if v, err := build.Attr("in_src"); err == nil {
		r.InSrc = bool(v.Truth())
	}
	// A pkgfile() build also understands pkgmk's own flags.
	if _, err := build.Attr("flags"); err == nil {
		for _, f := range pkgfileFlags {
			if !slices.Contains(r.Flags, f) {
				r.Flags = append(r.Flags, f)
			}
		}
	}

	l.into[r.Name] = r
	return starlark.None, nil
}

// HashDir hashes a directory's contents (names, modes and bytes, in sorted
// order), skipping .git so that commits alone don't count as changes.
func HashDir(dir string) (string, error) {
	h := sha256.New()
	err := filepath.WalkDir(dir, func(p string, d fs.DirEntry, err error) error {
		if err != nil {
			return err
		}
		if d.IsDir() && d.Name() == ".git" {
			return filepath.SkipDir
		}
		rel, _ := filepath.Rel(dir, p)
		info, err := d.Info()
		if err != nil {
			return err
		}
		fmt.Fprintf(h, "%s\x00%o\x00", rel, info.Mode())
		if info.Mode().IsRegular() {
			f, err := os.Open(p)
			if err != nil {
				return err
			}
			_, err = io.Copy(h, f)
			f.Close()
			return err
		}
		if info.Mode()&fs.ModeSymlink != 0 {
			target, _ := os.Readlink(p)
			fmt.Fprintf(h, "%s\x00", target)
		}
		return nil
	})
	if err != nil {
		return "", err
	}
	return hex.EncodeToString(h.Sum(nil)), nil
}

// ── build helpers ──────────────────────────────────────────────────────
//
// Each returns a struct with one field, script: the shell commands that
// build the package. They all install under the /usr prefix into $OUT, so
// every package's files land as $OUT/usr/bin, $OUT/usr/lib and so on, and
// profiles can merge them into one /usr.
//
// Variables every build script can use:
//
//	$OUT     the empty directory to install into
//	$JOBS    how many compile jobs to run at once (the number of CPUs)
//	$PREFIX  /usr

func step(script string) *starlarkstruct.Struct {
	return starlarkstruct.FromStringDict(starlark.String("build"), starlark.StringDict{"script": starlark.String(script)})
}

// ── sources ────────────────────────────────────────────────────────────

// fetch(url, sha256 = "…", name = "…"): one download in sources = […].
// name saves it under a different file name, for URLs whose last part
// isn't a useful one (download?id=123).
func buildFetch(t *starlark.Thread, b *starlark.Builtin, args starlark.Tuple, kwargs []starlark.Tuple) (starlark.Value, error) {
	var url, sum, name string
	if err := starlark.UnpackArgs(b.Name(), args, kwargs, "url", &url, "sha256", &sum, "name?", &name); err != nil {
		return nil, err
	}
	if !sha256Re.MatchString(sum) {
		return nil, fmt.Errorf("fetch(%q): sha256 must be the file's 64-character SHA-256 (sys hash URL prints it)", url)
	}
	return starlarkstruct.FromStringDict(starlark.String("fetch"), starlark.StringDict{
		"url": starlark.String(url), "sha256": starlark.String(sum), "name": starlark.String(name),
	}), nil
}

// file("name"): a file kept beside the recipe (a patch, a config), relative
// to the recipe file's directory. Its contents are part of the hash.
func (l *loader) file(t *starlark.Thread, b *starlark.Builtin, args starlark.Tuple, kwargs []starlark.Tuple) (starlark.Value, error) {
	var rel string
	if err := starlark.UnpackPositionalArgs(b.Name(), args, kwargs, 1, &rel); err != nil {
		return nil, err
	}
	p := filepath.Join(filepath.Dir(l.path), rel)
	data, err := os.ReadFile(p)
	if err != nil {
		return nil, fmt.Errorf("file(%q): %w", rel, err)
	}
	h := sha256.Sum256(data)
	return starlarkstruct.FromStringDict(starlark.String("file"), starlark.StringDict{
		"path": starlark.String(p), "hash": starlark.String(hex.EncodeToString(h[:])),
	}), nil
}

// sourceOf turns a fetch(…) or file(…) value into a Source.
func sourceOf(st *starlarkstruct.Struct) (Source, error) {
	get := func(k string) string {
		v, err := st.Attr(k)
		if err != nil {
			return ""
		}
		s, _ := starlark.AsString(v)
		return s
	}
	switch st.Constructor() {
	case starlark.String("fetch"):
		return Source{URL: get("url"), SHA256: get("sha256"), Name: get("name")}, nil
	case starlark.String("file"):
		return Source{Local: get("path"), LocalHash: get("hash")}, nil
	}
	return Source{}, errors.New("sources must be fetch(…) or file(…)")
}

// ── Pkgfile bodies ─────────────────────────────────────────────────────

// pkgfilePreamble gives a build() body translated from a Platinum (CRUX)
// Pkgfile what pkgmk gave it: $PKG and $SRC, the compiler settings Platinum
// built with, and the USE flag helpers. It is part of every such recipe's
// script, so changing it rebuilds them all, as it should.
const pkgfilePreamble = `# ── pkgmk compatibility (from Escapement's pkgfile helper) ──
# $PKG is pkgmk's name for the install directory; $SRC holds the sources.
PKG="$OUT"
export PKG SRC
# Platinum's compiler settings (build.d/config): x86-64-v3, tuned for the
# Framework 13 Pro's Panther Lake, linking only what is needed.
export CFLAGS="-O2 -march=x86-64-v3 -mtune=pantherlake -pipe"
export CXXFLAGS="$CFLAGS"
export LDFLAGS="-Wl,-O1,--as-needed"
export MAKEFLAGS="-j$JOBS"
# USE flags: $USE lists the ones config.star turned on for this package.
use()        { case " $USE " in *" $1 "*) return 0 ;; esac; return 1; }
use_enable() { if use "$1"; then echo "--enable-${2:-$1}"; else echo "--disable-${2:-$1}"; fi; }
use_with()   { if use "$1"; then echo "--with-${2:-$1}"; else echo "--without-${2:-$1}"; fi; }
meson_use()  { if use "$1"; then echo "-D${2:-$1}=enabled"; else echo "-D${2:-$1}=disabled"; fi; }
meson_bool() { if use "$1"; then echo "-D${2:-$1}=true"; else echo "-D${2:-$1}=false"; fi; }
cmake_use()  { if use "$1"; then echo "-D${2}=ON"; else echo "-D${2}=OFF"; fi; }
cd "$SRC"
# ── the Pkgfile ──
`

// pkgfileEpilogue runs the build() the Pkgfile defined, then tidies $PKG
// the way pkgmk did: no info index or libtool archives, documentation and
// translations only if the doc and nls flags are on, and binaries stripped
// unless the Pkgfile set nostrip (firmware, prebuilt programs).
const pkgfileEpilogue = `
# ── run it, and tidy up as pkgmk did ──
if declare -F build >/dev/null; then (cd "$SRC" && build); fi
cd "$PKG"
rm -f usr/share/info/dir
find . \( -name '*.la' -o -name perllocal.pod -o -name .packlist \) -type f -delete 2>/dev/null || true
use doc || rm -rf usr/share/doc usr/share/gtk-doc usr/doc
use nls || [ "$name" = glibc ] || rm -rf usr/share/locale
if [ -z "${nostrip:-}" ] && command -v strip >/dev/null && command -v file >/dev/null; then
	find . -type f \( -perm -u+x -o -name '*.so*' -o -name '*.a' \) -print0 2>/dev/null |
	while IFS= read -r -d '' f; do
		case $(file -bi "$f" 2>/dev/null) in
			*application/x-sharedlib*|*application/x-pie-executable*|*application/x-executable*)
				# strip rewrites the file: keep setuid and the rest of its mode
				m=$(stat -c %a "$f")
				strip --strip-unneeded "$f" 2>/dev/null || true
				chmod "$m" "$f" ;;
			*application/x-archive*)
				strip --strip-debug "$f" 2>/dev/null || true ;;
		esac
	done
fi
find . -depth -type d -empty -delete 2>/dev/null || true
`

// pkgfileFlags are the flags every Pkgfile understands, because pkgmk
// itself acts on them: doc keeps documentation, nls keeps translations.
var pkgfileFlags = []string{"doc", "nls"}

// pkgfile(r"""…"""): the working part of a Pkgfile (its build() function
// and anything it needs, like _commit=…), run by bash with pkgmk's
// variables and helpers. build() is called from $SRC; a body with no
// build() function simply runs there. The text is kept exactly as Platinum
// wrote it, comments and all.
func buildPkgfile(t *starlark.Thread, b *starlark.Builtin, args starlark.Tuple, kwargs []starlark.Tuple) (starlark.Value, error) {
	var body string
	if err := starlark.UnpackPositionalArgs(b.Name(), args, kwargs, 1, &body); err != nil {
		return nil, err
	}
	return starlarkstruct.FromStringDict(starlark.String("build"), starlark.StringDict{
		"script": starlark.String(pkgfilePreamble + strings.TrimLeft(body, "\n") + pkgfileEpilogue),
		"shell":  starlark.String("bash"),
		"in_src": starlark.True,
		"flags":  starlark.True, // carries pkgfileFlags; see pkg()
	}), nil
}

// listArg unpacks an optional list of strings, already shell-quoted and
// joined with spaces for use in a script.
func listArg(l *starlark.List) (string, error) {
	if l == nil {
		return "", nil
	}
	var parts []string
	for i := 0; i < l.Len(); i++ {
		s, ok := l.Index(i).(starlark.String)
		if !ok {
			return "", fmt.Errorf("expected strings, got %s", l.Index(i).Type())
		}
		parts = append(parts, shq(string(s)))
	}
	return strings.Join(parts, " "), nil
}

// dictOptions turns {"k": "v"} into "-Dk=v" options for meson and cmake,
// in sorted order so the script (and so the hash) never changes by itself.
func dictOptions(d *starlark.Dict) (string, error) {
	if d == nil {
		return "", nil
	}
	var parts []string
	for _, item := range d.Items() {
		k, ok1 := item[0].(starlark.String)
		v, ok2 := item[1].(starlark.String)
		if !ok1 || !ok2 {
			return "", errors.New("options must map names to strings")
		}
		parts = append(parts, shq("-D"+string(k)+"="+string(v)))
	}
	sort.Strings(parts)
	return strings.Join(parts, " "), nil
}

// configure(args = […]): the classic ./configure && make && make install.
func buildConfigure(t *starlark.Thread, b *starlark.Builtin, args starlark.Tuple, kwargs []starlark.Tuple) (starlark.Value, error) {
	var extra *starlark.List
	if err := starlark.UnpackArgs(b.Name(), args, kwargs, "args?", &extra); err != nil {
		return nil, err
	}
	a, err := listArg(extra)
	if err != nil {
		return nil, err
	}
	return step(fmt.Sprintf(`./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var %s
make -j"$JOBS"
make DESTDIR="$OUT" install
`, a)), nil
}

// meson(options = {…}): meson setup, then ninja.
func buildMeson(t *starlark.Thread, b *starlark.Builtin, args starlark.Tuple, kwargs []starlark.Tuple) (starlark.Value, error) {
	var opts *starlark.Dict
	if err := starlark.UnpackArgs(b.Name(), args, kwargs, "options?", &opts); err != nil {
		return nil, err
	}
	o, err := dictOptions(opts)
	if err != nil {
		return nil, err
	}
	return step(fmt.Sprintf(`meson setup _build --prefix=/usr --sysconfdir=/etc --localstatedir=/var --buildtype=release %s
ninja -C _build -j"$JOBS"
DESTDIR="$OUT" ninja -C _build install
`, o)), nil
}

// cmake(options = {…}): cmake configure, build and install.
func buildCMake(t *starlark.Thread, b *starlark.Builtin, args starlark.Tuple, kwargs []starlark.Tuple) (starlark.Value, error) {
	var opts *starlark.Dict
	if err := starlark.UnpackArgs(b.Name(), args, kwargs, "options?", &opts); err != nil {
		return nil, err
	}
	o, err := dictOptions(opts)
	if err != nil {
		return nil, err
	}
	return step(fmt.Sprintf(`cmake -S . -B _build -DCMAKE_INSTALL_PREFIX=/usr -DCMAKE_BUILD_TYPE=Release %s
cmake --build _build -j "$JOBS"
DESTDIR="$OUT" cmake --install _build
`, o)), nil
}

// make(args = […]): a plain Makefile, for projects without configure.
func buildMake(t *starlark.Thread, b *starlark.Builtin, args starlark.Tuple, kwargs []starlark.Tuple) (starlark.Value, error) {
	var extra *starlark.List
	if err := starlark.UnpackArgs(b.Name(), args, kwargs, "args?", &extra); err != nil {
		return nil, err
	}
	a, err := listArg(extra)
	if err != nil {
		return nil, err
	}
	return step(fmt.Sprintf(`make -j"$JOBS" PREFIX=/usr %s
make DESTDIR="$OUT" PREFIX=/usr %s install
`, a, a)), nil
}

// go_build(packages = ["./cmd/…"]): Go programs, built static (no C
// library needed at run time) and without local paths baked in.
func buildGo(t *starlark.Thread, b *starlark.Builtin, args starlark.Tuple, kwargs []starlark.Tuple) (starlark.Value, error) {
	var pkgs *starlark.List
	if err := starlark.UnpackArgs(b.Name(), args, kwargs, "packages?", &pkgs); err != nil {
		return nil, err
	}
	p, err := listArg(pkgs)
	if err != nil {
		return nil, err
	}
	if p == "" {
		p = "'./...'"
	}
	return step(fmt.Sprintf(`mkdir -p "$OUT/usr/bin"
CGO_ENABLED=0 go build -trimpath -ldflags='-s -w' -o "$OUT/usr/bin/" %s
`, p)), nil
}

// unpack(to = "lib/firefox", link = {"bin/firefox": "lib/firefox/firefox"}):
// for binary releases. The archive's contents go into /usr/<to> as they
// are (the build script runs inside the unpacked archive, so "." is its
// top level), and each link becomes a symlink under /usr.
func buildUnpack(t *starlark.Thread, b *starlark.Builtin, args starlark.Tuple, kwargs []starlark.Tuple) (starlark.Value, error) {
	var to string
	var links *starlark.Dict
	if err := starlark.UnpackArgs(b.Name(), args, kwargs, "to", &to, "link?", &links); err != nil {
		return nil, err
	}
	if strings.HasPrefix(to, "/") || strings.Contains(to, "..") {
		return nil, fmt.Errorf("unpack: to = %q must be a path inside /usr, like \"lib/firefox\"", to)
	}
	var sb strings.Builder
	fmt.Fprintf(&sb, "mkdir -p \"$OUT/usr/%s\"\n", to)
	fmt.Fprintf(&sb, "cp -a . \"$OUT/usr/%s/\"\n", to)
	if links != nil {
		var keys []string
		targets := map[string]string{}
		for _, item := range links.Items() {
			k, ok1 := item[0].(starlark.String)
			v, ok2 := item[1].(starlark.String)
			if !ok1 || !ok2 {
				return nil, errors.New("unpack: link must map paths to paths")
			}
			keys = append(keys, string(k))
			targets[string(k)] = string(v)
		}
		sort.Strings(keys)
		for _, k := range keys {
			// The link is made relative (../lib/firefox/firefox) so it
			// works wherever the store entry ends up being seen from.
			fmt.Fprintf(&sb, "mkdir -p \"$(dirname \"$OUT/usr/%s\")\"\n", k)
			fmt.Fprintf(&sb, "ln -s \"$(realpath -m --relative-to=\"$(dirname \"$OUT/usr/%s\")\" \"$OUT/usr/%s\")\" \"$OUT/usr/%s\"\n", k, targets[k], k)
		}
	}
	return step(sb.String()), nil
}

// script("…"): shell commands written out by hand, for anything the
// helpers don't cover.
func buildScript(t *starlark.Thread, b *starlark.Builtin, args starlark.Tuple, kwargs []starlark.Tuple) (starlark.Value, error) {
	var s string
	if err := starlark.UnpackPositionalArgs(b.Name(), args, kwargs, 1, &s); err != nil {
		return nil, err
	}
	return step(s + "\n"), nil
}

// shq single-quotes a word for the shell.
func shq(s string) string { return "'" + strings.ReplaceAll(s, "'", `'\''`) + "'" }
