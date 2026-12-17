package store

import (
	"bytes"
	"crypto/sha256"
	"encoding/hex"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
	"time"

	"github.com/factionparadox/EscapementLinux/internal/recipe"
	"github.com/klauspost/compress/zstd"
)

// Realise makes sure every package of the generation (InProfile) is in
// the store, as order (from recipe.Set.Resolve) lists them. Each is
// already there, or downloaded from a binary cache, or built; and only
// a package that has to be built brings in what it builds with (its deps,
// and what they need to run). So a generation whose zfs-kmod is in the
// cache never downloads gcc. It returns the store entry name of every
// package it dealt with, by package name.
func (s *Store) Realise(order []recipe.Resolved) (map[string]string, error) {
	byName := map[string]recipe.Resolved{}
	for _, r := range order {
		byName[r.Recipe.Name] = r
	}
	paths := map[string]string{}
	done := map[string]bool{}

	// ensure puts one package in the store; ensureRunnable puts it there
	// with everything it needs to run, for a package built with it.
	var ensure, ensureRunnable func(name string) error
	ensure = func(name string) error {
		if done[name] {
			return nil
		}
		done[name] = true
		r, ok := byName[name]
		if !ok {
			return fmt.Errorf("%s isn't in the plan", name)
		}
		paths[name] = r.Name
		if s.Has(r.Name) || s.FromSeed(r.Name) || s.FromCache(r) {
			return nil
		}
		for _, d := range r.Recipe.Deps {
			if err := ensureRunnable(d); err != nil {
				return err
			}
		}
		// What its build root is made of: its deps and everything they
		// need to run, all in the store by now.
		seen := map[string]bool{}
		var collect func(n string)
		collect = func(n string) {
			if seen[n] {
				return
			}
			seen[n] = true
			for _, m := range byName[n].Recipe.Needs {
				collect(m)
			}
		}
		for _, d := range r.Recipe.Deps {
			collect(d)
		}
		var root []string
		for n := range seen {
			root = append(root, paths[n])
		}
		return s.Build(r, paths, root)
	}
	runnable := map[string]bool{}
	ensureRunnable = func(name string) error {
		if runnable[name] {
			return nil
		}
		runnable[name] = true
		if err := ensure(name); err != nil {
			return err
		}
		for _, n := range byName[name].Recipe.Needs {
			if err := ensureRunnable(n); err != nil {
				return err
			}
		}
		return nil
	}

	for _, r := range order {
		if r.InProfile {
			if err := ensure(r.Recipe.Name); err != nil {
				return nil, err
			}
		}
	}
	return paths, nil
}

// Build builds one package from its recipe and puts it in the store.
// depEntries maps each dependency's name to its store entry, all of which
// must already exist.
//
// The build happens in a scratch directory inside the store: the source is
// unpacked into src/, the recipe's script runs there, and whatever it
// installs into $OUT becomes the store entry. The script's output goes to
// /store/.logs/<name>.log, which is pointed to if the build fails.
//
// A recipe that wants a build root (a PKGBUILD) is built inside a jail
// made from root, the store entries of its deps and everything they need
// to run: that is its whole system while it builds, with the network cut
// off. Nothing from the machine is used, so the same recipe builds the
// same way on any machine that can run sys.
func (s *Store) Build(r recipe.Resolved, depEntries map[string]string, root []string) (err error) {
	rec := r.Recipe
	// Some build scripts were written to run inside the system being built
	// for, and reach outside $OUT (an AUR PKGBUILD may, and Platinum's
	// glibc moved gcc's own headers about). Run on someone's working
	// machine, that would change their machine. So those only build inside
	// a build root.
	jailed := rec.BuildRoot && !s.OutsideBuildRoot && !InBuildRoot()
	if jailed && !CanJail() {
		return fmt.Errorf("%s's build script expects to run inside the system it builds for, so it builds in an Escapement build root, and making one needs root", rec.Name)
	}
	if rec.Kind == recipe.KindBinary {
		s.Log("Getting %s %s", rec.Name, rec.Version)
	} else {
		s.Log("Building %s %s", rec.Name, rec.Version)
	}

	work, err := s.TempDir("build-" + rec.Name)
	if err != nil {
		return err
	}
	// Whatever happens, don't leave the scratch directory behind.
	defer func() {
		_ = makeWritable(work)
		_ = os.RemoveAll(work)
	}()
	src := filepath.Join(work, "src")
	out := filepath.Join(work, "out")
	for _, d := range []string{src, out} {
		if err := os.MkdirAll(d, 0o755); err != nil {
			return err
		}
	}

	// ── Get the source ──────────────────────────────────────────────────
	from := rec.URL
	switch rec.Kind {
	case recipe.KindLocal:
		from = rec.Dir
		if err := run(nil, "", "cp", "-a", rec.Dir+"/.", src); err != nil {
			return fmt.Errorf("%s: copying %s: %w", rec.Name, rec.Dir, err)
		}
	case recipe.KindSource:
		if len(rec.Sources) > 0 {
			// Several files, as pkgmk handles them: each archive unpacked
			// into src/, everything else (patches, configs) copied there.
			from = ""
			for _, so := range rec.Sources {
				if err := s.fetchSource(so, src, rec.Makepkg); err != nil {
					return fmt.Errorf("%s: %w", rec.Name, err)
				}
				if from == "" && so.URL != "" {
					from = so.URL // the first download names where it came from
				}
			}
			break
		}
		fallthrough
	default:
		archive, err := s.FetchAny(append([]string{rec.URL}, rec.Mirrors...), rec.SHA256)
		if err != nil {
			return fmt.Errorf("%s: %w", rec.Name, err)
		}
		if err := unpackInto(archive, rec.URL, src); err != nil {
			return fmt.Errorf("%s: unpacking: %w", rec.Name, err)
		}
	}
	// Most archives hold one top-level directory (zstd-1.5.7/…). Build
	// inside it, so recipes can say ./configure rather than guessing it.
	// PKGBUILDs (and Artix packages, laid out from their top) are the
	// exception: they start in src/.
	dir := singleSubdir(src)
	if rec.InSrc {
		dir = src
	}

	// ── Run the build ───────────────────────────────────────────────────
	logPath := filepath.Join(s.Root, ".logs", rec.Name+".log")
	logf, err := os.Create(logPath)
	if err != nil {
		return err
	}
	defer logf.Close()
	fmt.Fprintf(logf, "# %s %s (%s), built %s\n", rec.Name, rec.Version, r.Hash, time.Now().Format(time.RFC3339))

	env := s.buildEnv(out, work, depEntries, rec.Deps)
	// What the recipe knows about itself, for scripts that use it
	// (cd $name-$version), and the USE flags that are on.
	env = append(env,
		"SRC="+src,
		"name="+rec.Name,
		"version="+rec.Version,
		fmt.Sprintf("release=%d", rec.Release),
		"USE="+strings.Join(r.Use, " "),
	)
	shell := rec.Shell
	if shell == "" {
		shell = "sh"
	}
	argv := []string{shell, "-e", "-c", rec.Script}
	// Builds of downloaded sources run with no network, when that's
	// possible (root with util-linux's unshare): a build should only use
	// what its recipe fetched and checked, never reach out for more.
	// Local packages are exempt, since building your own checkout may need
	// to download its Go modules.
	if rec.Kind != recipe.KindLocal && os.Geteuid() == 0 && haveTool("unshare") {
		argv = append([]string{"unshare", "--net", "--"}, argv...)
	}
	if jailed {
		err = s.buildJailed(r, root, src, out, work, dir, logf)
	} else {
		cmd := exec.Command(argv[0], argv[1:]...)
		cmd.Dir = dir
		cmd.Env = env
		cmd.Stdout = logf
		cmd.Stderr = logf
		err = cmd.Run()
	}
	if err != nil {
		return fmt.Errorf("%s didn't build (%v). The end of %s:\n%s", rec.Name, err, logPath, tail(logPath, 15))
	}

	// A build that installs nothing has gone wrong somewhere, even if
	// every command "succeeded".
	if empty(out) && !rec.MayBeEmpty {
		return fmt.Errorf("%s built but installed nothing into $OUT; see %s", rec.Name, logPath)
	}

	var deps []string
	for _, d := range rec.Deps {
		deps = append(deps, depEntries[d])
	}
	return s.Commit(out, r.Name, Info{
		Name: rec.Name, Version: rec.Version, Hash: r.Hash, Kind: rec.Kind,
		From: from, Deps: deps, Made: time.Now().UTC(),
	})
}

// buildJailed runs a recipe's script in its build root. Every path it is
// given (the sources, $OUT, the scratch folder) is inside the store, which
// the jail has at its logical path, so they are only renamed, not copied.
func (s *Store) buildJailed(r recipe.Resolved, root []string, src, out, work, dir string, logf *os.File) error {
	rec := r.Recipe
	s.Log("  (in a build root of %d packages)", len(root))
	profile, err := s.Profile(root, nil)
	if err != nil {
		return fmt.Errorf("making its build root: %w", err)
	}
	shell := "/usr/bin/sh"
	if rec.Shell == "bash" {
		shell = "/usr/bin/bash"
	}
	env := []string{
		"OUT=" + s.InJail(out),
		"SRC=" + s.InJail(src),
		"PREFIX=/usr",
		fmt.Sprintf("JOBS=%d", runtime.NumCPU()),
		"PATH=/usr/local/bin:/usr/bin:/usr/sbin",
		"HOME=" + s.InJail(work),
		"TMPDIR=" + s.InJail(work),
		"LANG=C.UTF-8",
		"SOURCE_DATE_EPOCH=315532800",
		"name=" + rec.Name,
		"version=" + rec.Version,
		fmt.Sprintf("release=%d", rec.Release),
		"USE=" + strings.Join(r.Use, " "),
	}
	return s.RunJailed(Jail{
		Profile: s.LogicalPath(profile),
		Env:     env,
		Dir:     s.InJail(dir),
		Marker:  true,
	}, []string{shell, "-e", "-c", rec.Script}, logf, logf)
}

// BuildRootMarker is the file that marks an Escapement build root: a
// throwaway system made for building packages in, where a build may do as
// it likes outside $OUT.
const BuildRootMarker = "/.escapement-buildroot"

// InBuildRoot reports whether this is running inside a build root.
func InBuildRoot() bool {
	_, err := os.Stat(BuildRootMarker)
	return err == nil
}

// buildEnv is the environment a build script sees. It starts from almost
// nothing (not the person's own environment) so builds don't depend on
// who ran them, then adds each dependency's directories to the search
// paths compilers and pkg-config use.
func (s *Store) buildEnv(out, work string, depEntries map[string]string, deps []string) []string {
	var bins, incs, libs, pcs []string
	for _, d := range deps {
		usr := filepath.Join(s.Path(depEntries[d]), "usr")
		bins = append(bins, filepath.Join(usr, "bin"))
		incs = append(incs, filepath.Join(usr, "include"))
		libs = append(libs, filepath.Join(usr, "lib"))
		pcs = append(pcs, filepath.Join(usr, "lib", "pkgconfig"), filepath.Join(usr, "share", "pkgconfig"))
	}
	// The running system's own tools come after the dependencies.
	bins = append(bins, "/usr/local/bin", "/usr/bin", "/bin", "/usr/sbin", "/sbin")
	env := []string{
		"OUT=" + out,
		"PREFIX=/usr",
		fmt.Sprintf("JOBS=%d", runtime.NumCPU()),
		"PATH=" + strings.Join(bins, ":"),
		"HOME=" + work,
		"TMPDIR=" + work,
		"LANG=C.UTF-8",
		// Go keeps its caches under HOME by default; pin them to the
		// scratch directory so they go when the build does.
		"GOCACHE=" + filepath.Join(work, ".gocache"),
		"GOPATH=" + filepath.Join(work, ".gopath"),
		// Files are stamped with a fixed date, so the same source builds
		// the same bytes (tools that honour SOURCE_DATE_EPOCH, most do).
		"SOURCE_DATE_EPOCH=315532800", // 1 January 1980
	}
	if len(incs) > 0 {
		env = append(env,
			"CPATH="+strings.Join(incs, ":"),
			"LIBRARY_PATH="+strings.Join(libs, ":"),
			"PKG_CONFIG_PATH="+strings.Join(pcs, ":"),
		)
	}
	// Downloads in local builds go through the same proxy as sys itself.
	for _, k := range []string{"HTTPS_PROXY", "HTTP_PROXY", "NO_PROXY", "https_proxy", "http_proxy", "no_proxy", "SSL_CERT_FILE"} {
		if v := os.Getenv(k); v != "" {
			env = append(env, k+"="+v)
		}
	}
	return env
}

// unpackInto puts a downloaded archive's contents into dir. Archives are
// handed to tar, which works out the compression (gz, xz, zst, bz2) by
// itself. Anything that isn't an archive (a single binary or EFI image) is
// copied in under the name it had in the URL.
func unpackInto(archive, url, dir string) error {
	base := filepath.Base(url)
	if i := strings.IndexAny(base, "?#"); i >= 0 {
		base = base[:i]
	}
	// Zstandard archives (every Artix package) are decompressed here
	// rather than by tar, so the machine doing it needn't have the zstd
	// program: tar only has to read the plain archive from its input.
	if strings.HasSuffix(base, ".tar.zst") {
		return untarZstd(archive, dir)
	}
	for _, ext := range []string{".tar", ".tar.gz", ".tgz", ".tar.xz", ".txz", ".tar.zst", ".tar.bz2", ".tbz2", ".tar.lz", ".tar.lzma"} {
		if strings.HasSuffix(base, ext) {
			// --no-same-owner: files belong to whoever builds, not to
			// whatever user IDs the archive's author had.
			return run(nil, "", "tar", "-xf", archive, "-C", dir, "--no-same-owner")
		}
	}
	// Zip files (fonts, mostly): bsdtar reads them as pkgmk did; unzip
	// will do where there's no bsdtar.
	if strings.HasSuffix(base, ".zip") {
		if haveTool("bsdtar") {
			return run(nil, "", "bsdtar", "-xf", archive, "-C", dir)
		}
		return run(nil, "", "unzip", "-q", "-o", archive, "-d", dir)
	}
	return run(nil, "", "cp", archive, filepath.Join(dir, base))
}

// untarZstd unpacks a .tar.zst into dir, decompressing it in Go and
// handing the plain tar stream to tar (which keeps permissions, links and
// the setuid bits that passwd and friends need).
func untarZstd(archive, dir string) error {
	f, err := os.Open(archive)
	if err != nil {
		return err
	}
	defer f.Close()
	zr, err := zstd.NewReader(f)
	if err != nil {
		return err
	}
	defer zr.Close()
	cmd := exec.Command("tar", "-xf", "-", "-C", dir, "--no-same-owner")
	cmd.Stdin = zr
	var buf bytes.Buffer
	cmd.Stdout, cmd.Stderr = &buf, &buf
	if err := cmd.Run(); err != nil {
		return fmt.Errorf("%v: %s", err, strings.TrimSpace(buf.String()))
	}
	return nil
}

// fetchSource puts one of a recipe's sources into src: a download
// (fetched and checked, then unpacked if it's an archive) or a file kept
// beside the recipe (copied, after checking it still matches the hash the
// recipe was loaded with).
//
// makepkg lays sources out differently, and PKGBUILDs rely on it: every
// download is also there under its own name (a PKGBUILD may tar -xf it
// itself), and archives in noextract=() aren't unpacked at all.
func (s *Store) fetchSource(so recipe.Source, src string, makepkg bool) error {
	name := so.FileName()
	if so.Local != "" {
		data, err := os.ReadFile(so.Local)
		if err != nil {
			return err
		}
		if sum := sha256.Sum256(data); hex.EncodeToString(sum[:]) != so.LocalHash {
			return fmt.Errorf("%s changed while building", so.Local)
		}
		return os.WriteFile(filepath.Join(src, name), data, 0o644)
	}
	path, err := s.Fetch(so.URL, so.SHA256)
	if err != nil {
		return err
	}
	if makepkg {
		// A copy, not a link: the download cache is outside the build
		// root, and builds mustn't be able to change it.
		if err := run(nil, "", "cp", path, filepath.Join(src, name)); err != nil {
			return err
		}
		if so.NoExtract || !isArchive(name) {
			return nil
		}
	}
	return unpackInto(path, name, src)
}

// isArchive reports whether a file name is one unpackInto unpacks.
func isArchive(name string) bool {
	for _, ext := range []string{".tar", ".tar.gz", ".tgz", ".tar.xz", ".txz", ".tar.zst", ".tar.bz2", ".tbz2", ".tar.lz", ".tar.lzma", ".zip"} {
		if strings.HasSuffix(name, ext) {
			return true
		}
	}
	return false
}

// singleSubdir returns dir/x if dir contains exactly one entry and it is a
// directory, otherwise dir itself.
func singleSubdir(dir string) string {
	entries, err := os.ReadDir(dir)
	if err == nil && len(entries) == 1 && entries[0].IsDir() {
		return filepath.Join(dir, entries[0].Name())
	}
	return dir
}

// empty reports whether a directory has nothing in it.
func empty(dir string) bool {
	entries, err := os.ReadDir(dir)
	return err != nil || len(entries) == 0
}

// run runs a command quietly, returning its output in the error if it
// fails.
func run(env []string, dir string, argv ...string) error {
	cmd := exec.Command(argv[0], argv[1:]...)
	cmd.Env = env
	cmd.Dir = dir
	var buf bytes.Buffer
	cmd.Stdout, cmd.Stderr = &buf, &buf
	if err := cmd.Run(); err != nil {
		return fmt.Errorf("%v: %s", err, strings.TrimSpace(buf.String()))
	}
	return nil
}

// haveTool reports whether a program is on PATH.
func haveTool(name string) bool {
	_, err := exec.LookPath(name)
	return err == nil
}

// tail returns the last n lines of a file, for showing why a build failed.
func tail(path string, n int) string {
	b, err := os.ReadFile(path)
	if err != nil {
		return ""
	}
	lines := strings.Split(strings.TrimRight(string(b), "\n"), "\n")
	if len(lines) > n {
		lines = lines[len(lines)-n:]
	}
	return "  " + strings.Join(lines, "\n  ")
}

// FromSeed copies an entry from one of the seed stores, if one has it,
// and reports whether it did. A failed copy leaves nothing behind, and the
// entry is then downloaded or built as usual.
func (s *Store) FromSeed(name string) bool {
	for _, seed := range s.Seeds {
		src := filepath.Join(seed, name)
		if _, err := os.Stat(filepath.Join(src, InfoFile)); err != nil {
			continue
		}
		tmp, err := s.TempDir("seed")
		if err != nil {
			return false
		}
		dst := filepath.Join(tmp, name)
		// cp -a keeps links, modes and the read-only permissions as they
		// are; the entry then moves into place in one rename.
		if err := run(nil, "", "cp", "-a", src, dst); err != nil {
			_ = makeWritable(tmp)
			_ = os.RemoveAll(tmp)
			return false
		}
		err = os.Rename(dst, s.Path(name))
		_ = os.RemoveAll(tmp)
		if err == nil {
			s.Log("Copied %s from %s", name, seed)
			return true
		}
	}
	return false
}
