package store

import (
	"bytes"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
	"time"

	"github.com/factionparadox/EscapementLinux/internal/recipe"
)

// Realise makes sure every package in order is in the store, fetching it
// from a cache or building it as needed. order must have dependencies
// before the packages that need them, which is what recipe.Set.Resolve
// returns. It returns each package's store entry name, by package name.
func (s *Store) Realise(order []recipe.Resolved) (map[string]string, error) {
	paths := map[string]string{}
	for _, r := range order {
		paths[r.Recipe.Name] = r.Name
		if s.Has(r.Name) {
			continue
		}
		if s.FromCache(r) {
			continue
		}
		if err := s.Build(r, paths); err != nil {
			return nil, err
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
func (s *Store) Build(r recipe.Resolved, depEntries map[string]string) (err error) {
	rec := r.Recipe
	s.Log("Building %s %s", rec.Name, rec.Version)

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
	default:
		archive, err := s.Fetch(rec.URL, rec.SHA256)
		if err != nil {
			return fmt.Errorf("%s: %w", rec.Name, err)
		}
		if err := unpackInto(archive, rec.URL, src); err != nil {
			return fmt.Errorf("%s: unpacking: %w", rec.Name, err)
		}
	}
	// Most archives hold one top-level directory (zstd-1.5.7/…). Build
	// inside it, so recipes can say ./configure rather than guessing it.
	dir := singleSubdir(src)

	// ── Run the build ───────────────────────────────────────────────────
	logPath := filepath.Join(s.Root, ".logs", rec.Name+".log")
	logf, err := os.Create(logPath)
	if err != nil {
		return err
	}
	defer logf.Close()
	fmt.Fprintf(logf, "# %s %s (%s), built %s\n", rec.Name, rec.Version, r.Hash, time.Now().Format(time.RFC3339))

	env := s.buildEnv(out, work, depEntries, rec.Deps)
	argv := []string{"sh", "-e", "-c", rec.Script}
	// Builds of downloaded sources run with no network, when that's
	// possible (root with util-linux's unshare): a build should only use
	// what its recipe fetched and checked, never reach out for more.
	// Local packages are exempt, since building your own checkout may need
	// to download its Go modules.
	if rec.Kind != recipe.KindLocal && os.Geteuid() == 0 && haveTool("unshare") {
		argv = append([]string{"unshare", "--net", "--"}, argv...)
	}
	cmd := exec.Command(argv[0], argv[1:]...)
	cmd.Dir = dir
	cmd.Env = env
	cmd.Stdout = logf
	cmd.Stderr = logf
	if err := cmd.Run(); err != nil {
		return fmt.Errorf("%s didn't build (%v). The end of %s:\n%s", rec.Name, err, logPath, tail(logPath, 15))
	}

	// A build that installs nothing has gone wrong somewhere, even if
	// every command "succeeded".
	if empty(out) {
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
	for _, ext := range []string{".tar", ".tar.gz", ".tgz", ".tar.xz", ".txz", ".tar.zst", ".tar.bz2", ".tbz2"} {
		if strings.HasSuffix(base, ext) {
			// --no-same-owner: files belong to whoever builds, not to
			// whatever user IDs the archive's author had.
			return run(nil, "", "tar", "-xf", archive, "-C", dir, "--no-same-owner")
		}
	}
	return run(nil, "", "cp", archive, filepath.Join(dir, base))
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
