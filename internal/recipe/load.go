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
	nameRe   = regexp.MustCompile(`^[a-z0-9][a-z0-9+._-]*$`)
	sha256Re = regexp.MustCompile(`^[0-9a-f]{64}$`)
)

// Set is every recipe that was loaded, by name.
type Set map[string]*Recipe

// LoadDirs reads every *.star file in each directory. A package declared in
// an earlier directory wins over one of the same name in a later directory,
// which is how /etc/escapement/recipes overrides the recipes that ship with
// the system. Within one directory, the same name twice is an error.
func LoadDirs(dirs ...string) (Set, error) {
	set := Set{}
	for _, dir := range dirs {
		files, err := filepath.Glob(filepath.Join(dir, "*.star"))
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
	l := &loader{file: name, into: into}
	thread := &starlark.Thread{Name: name, Print: func(*starlark.Thread, string) {}}
	predeclared := starlark.StringDict{
		"package":   starlark.NewBuiltin("package", l.pkg),
		"local":     starlark.NewBuiltin("local", l.local),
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

type loader struct {
	file string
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
		dir = filepath.Join(filepath.Dir(l.file), dir)
	}
	return localSource{dir: filepath.Clean(dir)}, nil
}

// package(…) declares one package.
func (l *loader) pkg(t *starlark.Thread, b *starlark.Builtin, args starlark.Tuple, kwargs []starlark.Tuple) (starlark.Value, error) {
	r := &Recipe{}
	var source, binary starlark.Value
	var deps *starlark.List
	var build *starlarkstruct.Struct
	if err := starlark.UnpackArgs(b.Name(), args, kwargs,
		"name", &r.Name,
		"version", &r.Version,
		"source?", &source,
		"binary?", &binary,
		"sha256?", &r.SHA256,
		"deps?", &deps,
		"build?", &build,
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

	// Exactly one of source and binary, and source may be a URL or local().
	switch {
	case source != nil && binary != nil:
		return nil, fmt.Errorf("package %q: give source or binary, not both", r.Name)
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

	// Downloads must carry a checksum. Local sources are hashed instead.
	if r.Kind != KindLocal && !sha256Re.MatchString(r.SHA256) {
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

	if build == nil {
		return nil, fmt.Errorf("package %q: build = … is missing (for example configure(), or unpack() for a binary)", r.Name)
	}
	v, _ := build.Attr("script")
	sc, _ := starlark.AsString(v)
	r.Script = sc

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
