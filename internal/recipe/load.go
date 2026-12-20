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
	nameRe   = regexp.MustCompile(`^[a-z0-9][a-z0-9+._@-]*$`)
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
// tree, the same name twice is an error, unless one of them is a fallback
// (package(…, fallback = True)): a fallback gives way to any other recipe
// of its name, in whichever directory.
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
			// The first directory's wins, but never a fallback over a
			// recipe that isn't one.
			if prev, already := set[name]; !already || (prev.Fallback && !r.Fallback) {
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
		"git":       starlark.NewBuiltin("git", buildGit),
		"pkgbuild":  starlark.NewBuiltin("pkgbuild", buildPkgbuild),
		"pacman":    starlark.NewBuiltin("pacman", buildPacman),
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
	var deps, needs, sources, flags, mirrors *starlark.List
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
		"mirrors?", &mirrors,
		"deps?", &deps,
		"needs?", &needs,
		"flags?", &flags,
		"build?", &build,
		"post_install?", &r.PostInstall,
		"essential?", &r.Essential,
		"fallback?", &r.Fallback,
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
		switch {
		case r.Fallback && !prev.Fallback:
			return starlark.None, nil // the other recipe comes first
		case prev.Fallback && !r.Fallback:
			// This one comes first; it replaces the fallback below.
		default:
			return nil, fmt.Errorf("package %q is already declared at %s", r.Name, prev.File)
		}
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
		return nil, fmt.Errorf("package %q: sha256 must be the archive's 64-character SHA-256 (wind hash URL prints it)", r.Name)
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

	if mirrors != nil {
		for i := 0; i < mirrors.Len(); i++ {
			s, ok := mirrors.Index(i).(starlark.String)
			if !ok {
				return nil, fmt.Errorf("package %q: mirrors must be URLs", r.Name)
			}
			r.Mirrors = append(r.Mirrors, string(s))
		}
	}

	if needs != nil {
		for i := 0; i < needs.Len(); i++ {
			s, ok := needs.Index(i).(starlark.String)
			if !ok {
				return nil, fmt.Errorf("package %q: needs must be package names", r.Name)
			}
			r.Needs = append(r.Needs, string(s))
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
	if v, err := build.Attr("build_root"); err == nil {
		r.BuildRoot = bool(v.Truth())
	}
	if v, err := build.Attr("may_be_empty"); err == nil {
		r.MayBeEmpty = bool(v.Truth())
	}
	if v, err := build.Attr("makepkg"); err == nil {
		r.Makepkg = bool(v.Truth())
	}

	l.into[r.Name] = r
	return starlark.None, nil
}

// HashDir hashes a directory's contents (names, modes and bytes, in sorted
// order), leaving out what isn't source (ignore.go): .git, so that commits
// alone don't count as changes, and what .gitignore lists, such as the
// image a build left in the folder.
func HashDir(dir string) (string, error) {
	h := sha256.New()
	skip := IgnoreFor(dir)
	err := filepath.WalkDir(dir, func(p string, d fs.DirEntry, err error) error {
		if err != nil {
			return err
		}
		rel, _ := filepath.Rel(dir, p)
		if rel != "." && skip(rel, d.IsDir()) {
			if d.IsDir() {
				return filepath.SkipDir
			}
			return nil
		}
		info, err := d.Info()
		if err != nil {
			return err
		}
		// A link to a file counts as that file. A generation's copy of
		// Escapement's source is a profile, a tree of links into the
		// escapement package; it must hash the same as the source tree
		// it was copied from, or a running system would think its own
		// wind needed rebuilding.
		if info.Mode()&fs.ModeSymlink != 0 {
			if fi, err := os.Stat(p); err == nil && fi.Mode().IsRegular() {
				info = fi
			}
		}
		// Only what kind of entry it is and whether it is executable count,
		// not who may write to it: the same source read-only in the store
		// (the copy the escapement package carries) hashes the same as the
		// working copy it came from.
		fmt.Fprintf(h, "%s\x00%v\x00%t\x00", rel, info.Mode().Type(), info.Mode()&0o111 != 0)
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

// fetch(url, sha256 = "…", name = "…", extract = True): one download in
// sources = […]. name saves it under a different file name, for URLs whose
// last part isn't a useful one (download?id=123); extract = False leaves an
// archive packed, for a PKGBUILD's noextract=().
func buildFetch(t *starlark.Thread, b *starlark.Builtin, args starlark.Tuple, kwargs []starlark.Tuple) (starlark.Value, error) {
	var url, sum, name string
	extract := true
	if err := starlark.UnpackArgs(b.Name(), args, kwargs, "url", &url, "sha256", &sum, "name?", &name, "extract?", &extract); err != nil {
		return nil, err
	}
	if !sha256Re.MatchString(sum) {
		return nil, fmt.Errorf("fetch(%q): sha256 must be the file's 64-character SHA-256 (wind hash URL prints it)", url)
	}
	return starlarkstruct.FromStringDict(starlark.String("fetch"), starlark.StringDict{
		"url": starlark.String(url), "sha256": starlark.String(sum), "name": starlark.String(name),
		"extract": starlark.Bool(extract),
	}), nil
}

// git(url, ref = "v1.2", commit = "…"): a repository in sources = […],
// cloned at ref and checked to be exactly commit (its full 40-character
// hash), which is what pins it. Its history isn't kept. With no ref, the
// commit itself is fetched (a PKGBUILD's #commit=). name is the folder it
// lands in, when that isn't the repository's own name (a PKGBUILD's
// "dir::git+…").
func buildGit(t *starlark.Thread, b *starlark.Builtin, args starlark.Tuple, kwargs []starlark.Tuple) (starlark.Value, error) {
	var url, ref, commit, name string
	if err := starlark.UnpackArgs(b.Name(), args, kwargs, "url", &url, "ref?", &ref, "commit", &commit, "name?", &name); err != nil {
		return nil, err
	}
	if !commitRe.MatchString(commit) {
		return nil, fmt.Errorf("git(%q): commit must be the full 40-character commit hash", url)
	}
	return starlarkstruct.FromStringDict(starlark.String("git"), starlark.StringDict{
		"url": starlark.String(url), "ref": starlark.String(ref), "commit": starlark.String(commit),
		"name": starlark.String(name),
	}), nil
}

var commitRe = regexp.MustCompile(`^[0-9a-f]{40}$`)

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
		ex, _ := st.Attr("extract")
		return Source{URL: get("url"), SHA256: get("sha256"), Name: get("name"), NoExtract: ex != nil && !bool(ex.Truth())}, nil
	case starlark.String("file"):
		return Source{Local: get("path"), LocalHash: get("hash")}, nil
	case starlark.String("git"):
		return Source{Git: get("url"), Ref: get("ref"), Commit: get("commit"), Name: get("name")}, nil
	}
	return Source{}, errors.New("sources must be fetch(…), file(…) or git(…)")
}

// ── Arch-format packages ───────────────────────────────────────────────

// pacmanScript installs an Arch-format package (as Artix publishes them)
// that the store has already unpacked into $SRC. The package's files go
// into $OUT as they are; pacman's own records (.PKGINFO, .MTREE, the
// build details and any install script) are left behind, since wind and
// the store do their jobs. The script runs in $SRC itself: a package that
// only has usr/ in it must not be mistaken for an archive with one
// top-level folder.
const pacmanScript = `cd "$SRC"
rm -f .PKGINFO .MTREE .BUILDINFO .INSTALL .CHANGELOG
cp -a . "$OUT"/
`

// pacman(): the build step for a package from Artix's repositories.
// extra is a shell script to run afterwards, in $OUT (the kernel uses it to
// put its image where the boot menu looks).
func buildPacman(t *starlark.Thread, b *starlark.Builtin, args starlark.Tuple, kwargs []starlark.Tuple) (starlark.Value, error) {
	var extra string
	if err := starlark.UnpackArgs(b.Name(), args, kwargs, "extra?", &extra); err != nil {
		return nil, err
	}
	script := pacmanScript
	if extra != "" {
		script += "cd \"$OUT\"\n" + extra + "\n"
	}
	return starlarkstruct.FromStringDict(starlark.String("build"), starlark.StringDict{
		"script":       starlark.String(script),
		"in_src":       starlark.True,
		"may_be_empty": starlark.True,
	}), nil
}

// ── PKGBUILDs ──────────────────────────────────────────────────────────

// makepkgPreamble gives a PKGBUILD what makepkg gives it: $srcdir and
// $pkgdir, Arch's compiler settings (from makepkg.conf), and $CARCH.
// It is part of every such recipe's script, so changing it rebuilds them
// all, as it should.
const makepkgPreamble = `# ── makepkg's setting-up (from Escapement's pkgbuild helper) ──
srcdir="$SRC"
pkgdir="$OUT"
startdir="$SRC"
CARCH=x86_64
export srcdir pkgdir startdir CARCH
# Arch's makepkg.conf, which Artix's own packages are built with
export CFLAGS="-march=x86-64 -mtune=generic -O2 -pipe -fno-plt -fexceptions -Wp,-D_FORTIFY_SOURCE=3 -Wformat -Werror=format-security -fstack-clash-protection -fcf-protection"
export CXXFLAGS="$CFLAGS -Wp,-D_GLIBCXX_ASSERTIONS"
export LDFLAGS="-Wl,-O1 -Wl,--sort-common -Wl,--as-needed -Wl,-z,relro -Wl,-z,now -Wl,-z,pack-relative-relocs"
export MAKEFLAGS="-j$JOBS"
cd "$SRC"
# ── the PKGBUILD, as written ──
`

// makepkgEpilogue runs the PKGBUILD's functions in makepkg's order, each
// starting in $srcdir (check() is skipped, as makepkg --nocheck would),
// then tidies $pkgdir as makepkg's default options do: no libtool
// archives, no static libraries, no info index, and binaries stripped
// unless options=(!strip). For a split PKGBUILD, the recipe names which
// package function to run (pkgbuild(…, package = "package_foo")).
const makepkgEpilogue = `
# ── makepkg's running and tidying up ──
for f in prepare build ${MAKEPKG_PACKAGE:-package}; do
	if declare -F "$f" >/dev/null; then (cd "$srcdir" && "$f"); fi
done
cd "$pkgdir"
rm -f usr/share/info/dir
find . \( -name '*.la' -o -name '*.a' \) -type f -delete 2>/dev/null || true
case " ${options[*]} " in *" !strip "*) nostrip=1 ;; esac
if [ -z "${nostrip:-}" ] && command -v strip >/dev/null && command -v file >/dev/null; then
	find . -type f \( -perm -u+x -o -name '*.so*' \) -print0 2>/dev/null |
	while IFS= read -r -d '' f; do
		case $(file -bi "$f" 2>/dev/null) in
			*application/x-sharedlib*|*application/x-pie-executable*|*application/x-executable*)
				# strip rewrites the file: keep setuid and the rest of its mode
				m=$(stat -c %a "$f")
				strip --strip-unneeded "$f" 2>/dev/null || true
				chmod "$m" "$f" ;;
		esac
	done
fi
`

// pkgbuild(r"""…"""): a PKGBUILD from the AUR (or written in its style),
// kept exactly as written and run as makepkg would run it. Its sources
// are laid out as makepkg lays them out: every file linked into $srcdir,
// and archives unpacked there too unless fetch(…, extract = False).
// PKGBUILDs expect to run inside an Arch-like system, so these recipes
// only build inside an Escapement build root.
//
// One package of a split PKGBUILD (several pkgname=) is built by naming
// its function: pkgbuild(r"""…""", package = "package_foo-cli").
func buildPkgbuild(t *starlark.Thread, b *starlark.Builtin, args starlark.Tuple, kwargs []starlark.Tuple) (starlark.Value, error) {
	var body, pkgFunc string
	if err := starlark.UnpackArgs(b.Name(), args, kwargs, "body", &body, "package?", &pkgFunc); err != nil {
		return nil, err
	}
	preamble := makepkgPreamble
	if pkgFunc != "" {
		if !regexp.MustCompile(`^package_[A-Za-z0-9@._+-]+$`).MatchString(pkgFunc) {
			return nil, fmt.Errorf("pkgbuild: package must name a package_… function, not %q", pkgFunc)
		}
		preamble = strings.Replace(preamble, "cd \"$SRC\"\n", "cd \"$SRC\"\nMAKEPKG_PACKAGE="+pkgFunc+"\n", 1)
	}
	return starlarkstruct.FromStringDict(starlark.String("build"), starlark.StringDict{
		"script":     starlark.String(preamble + strings.TrimLeft(body, "\n") + makepkgEpilogue),
		"shell":      starlark.String("bash"),
		"in_src":     starlark.True,
		"build_root": starlark.True,
		"makepkg":    starlark.True,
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

// script("…", build_root = False): shell commands written out by hand,
// for anything the helpers don't cover.
func buildScript(t *starlark.Thread, b *starlark.Builtin, args starlark.Tuple, kwargs []starlark.Tuple) (starlark.Value, error) {
	var s string
	var root bool
	if err := starlark.UnpackArgs(b.Name(), args, kwargs, "body", &s, "build_root?", &root); err != nil {
		return nil, err
	}
	if !root {
		return step(s + "\n"), nil
	}
	// build_root = True: run sealed in a build root made of the recipe's
	// deps, like a PKGBUILD. Any build that runs the store's own programs
	// (Artix's bash, cmake, gcc from deps = […]) needs it: outside one,
	// they'd load the libraries of whatever machine is doing the building,
	// which on another Linux are a different version.
	return starlarkstruct.FromStringDict(starlark.String("build"), starlark.StringDict{
		"script":     starlark.String(s + "\n"),
		"build_root": starlark.True,
	}), nil
}

// shq single-quotes a word for the shell.
func shq(s string) string { return "'" + strings.ReplaceAll(s, "'", `'\''`) + "'" }
