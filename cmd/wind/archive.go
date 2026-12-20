package main

// The archive: keeping every generation rebuildable, for good.
//
// A generation is fixed by what it was made from: config.star, the
// recipes beside it, and the recipes Escapement itself shipped with (in
// the escapement package). Each recipe fixes its package exactly (a
// version and a SHA-256). What it can't fix is the internet: mirrors move
// on, Chaotic-AUR keeps only its newest builds, projects take their
// downloads down. NixOS and Guix answer that with their binary caches,
// which keep everything ever built; the archive is Escapement's, kept
// where you choose (an external drive):
//
//	storage(archive = "/run/media/you/Backup/escapement")
//
// wind switch adds each new generation to it, once made:
//
//	<entry>.tar.gz, .sha256     every package the generation uses, packed
//	                            once (a cache: wind looks here first)
//	generations/N.tar.gz, …     what generation N was made from: config.star,
//	                            the recipes beside it, and the names of its
//	                            packages (escapement's among them)
//
// With the drive unplugged, wind switch says so, and `doas wind archive`
// brings it up to date when it's back. `doas wind archive restore N`
// makes generation N again, on this machine or a new one, from the archive
// alone: nothing is downloaded that the archive has.

import (
	"archive/tar"
	"bufio"
	"compress/gzip"
	"crypto/sha256"
	"encoding/hex"
	"errors"
	"flag"
	"fmt"
	"io"
	"io/fs"
	"os"
	"path/filepath"
	"sort"
	"strconv"
	"strings"
	"time"

	"github.com/factionparadox/EscapementLinux/internal/config"
	"github.com/factionparadox/EscapementLinux/internal/generation"
	"github.com/factionparadox/EscapementLinux/internal/store"
)

// extraCaches are caches added for one run (an archive being restored
// from), looked in before config.star's.
var extraCaches []string

// archiveCaches is the caches a store should use: the extra ones, the
// archive (if its drive is there), then config.star's.
func archiveCaches(cfg *config.Config) []string {
	out := append([]string(nil), extraCaches...)
	if a := cfg.Storage.Archive; a != "" {
		if fi, err := os.Stat(a); err == nil && fi.IsDir() {
			out = append(out, a)
		}
	}
	return append(out, cfg.Storage.Caches...)
}

// archiveReady says whether the archive can be written now: its folder is
// there, or the folder it goes in is (the drive is plugged in), in which
// case it's made.
func archiveReady(dir string) bool {
	if fi, err := os.Stat(dir); err == nil {
		return fi.IsDir()
	}
	if fi, err := os.Stat(filepath.Dir(dir)); err != nil || !fi.IsDir() {
		return false
	}
	return os.MkdirAll(dir, 0o755) == nil
}

// archiveAfterSwitch keeps the generation just made, if config.star asks
// for an archive. It never fails the switch: the generation is made, and
// what's missing from the archive can be added later.
func archiveAfterSwitch(cfg *config.Config, st *store.Store, n int, entries []string, configDir string, tree generation.Tree) {
	dir := cfg.Storage.Archive
	if dir == "" {
		return
	}
	if !archiveReady(dir) {
		fmt.Printf("\nThe archive (%s) isn't there: is its drive plugged in? `doas wind archive` adds generation %d to it when it is.\n", dir, n)
		return
	}
	fmt.Printf("\nKeeping generation %d in the archive (%s):\n", n, dir)
	if err := archiveGeneration(st, dir, n, entries, configDir, tree); err != nil {
		fmt.Printf("  couldn't finish: %v\n  `doas wind archive` tries again.\n", err)
	}
}

// archiveGeneration packs generation n's packages that the archive hasn't
// got, and what it was made from.
func archiveGeneration(st *store.Store, dir string, n int, entries []string, configDir string, tree generation.Tree) error {
	var pkgs []string
	for _, e := range entries {
		if !strings.HasSuffix(e, "-profile") { // profiles are only links: every machine makes its own
			pkgs = append(pkgs, e)
		}
	}
	packed, err := st.Export(pkgs, dir)
	if err != nil {
		return err
	}
	snap := filepath.Join(dir, "generations", strconv.Itoa(n)+".tar.gz")
	if err := writeSnapshot(snap, n, pkgs, escapementEntry(st, pkgs), configDir, tree); err != nil {
		return err
	}
	fmt.Printf("  %d package(s) packed (the other %d were already there), and what it was made from.\n", packed, len(pkgs)-packed)
	return nil
}

// escapementEntry is the escapement package's entry among a generation's:
// it holds the recipes Escapement shipped with, which the generation was
// made from too.
func escapementEntry(st *store.Store, entries []string) string {
	for _, e := range entries {
		if info, err := st.ReadInfo(e); err == nil && info.Name == "escapement" {
			return e
		}
	}
	return ""
}

// snapshotInfo is the "generation" file in a snapshot.
type snapshotInfo struct {
	N          int
	Escapement string // the escapement package's entry
	Made       string
}

// writeSnapshot packs what a generation was made from into path: every
// file in configDir that isn't one the generation writes (config.star,
// the recipes folder, anything else kept beside them), the list of its
// packages, and a "generation" file naming it and its escapement package.
// Hidden folders (wind update's half-made recipes) are left out. A
// snapshot already there is left alone: a generation never changes.
func writeSnapshot(path string, n int, entries []string, escapement, configDir string, tree generation.Tree) error {
	if _, err := os.Stat(path); err == nil {
		return nil
	}
	if err := os.MkdirAll(filepath.Dir(path), 0o755); err != nil {
		return err
	}
	f, err := os.Create(path + ".new")
	if err != nil {
		return err
	}
	h := sha256.New()
	gz := gzip.NewWriter(io.MultiWriter(f, h))
	tw := tar.NewWriter(gz)
	add := func(name string, mode int64, body []byte) error {
		if err := tw.WriteHeader(&tar.Header{Name: name, Mode: mode, Size: int64(len(body)), Typeflag: tar.TypeReg, ModTime: time.Unix(0, 0)}); err != nil {
			return err
		}
		_, err := tw.Write(body)
		return err
	}
	err = add("generation", 0o644, []byte(fmt.Sprintf("generation=%d\nescapement=%s\nmade=%s\n", n, escapement, time.Now().UTC().Format(time.RFC3339))))
	if err == nil {
		err = add("entries", 0o644, []byte(strings.Join(entries, "\n")+"\n"))
	}
	if err == nil {
		err = filepath.WalkDir(configDir, func(p string, d fs.DirEntry, err error) error {
			if err != nil {
				return err
			}
			if d.IsDir() {
				if p != configDir && strings.HasPrefix(d.Name(), ".") {
					return filepath.SkipDir
				}
				return nil
			}
			// The tree names files from the root (etc/escapement/rc.conf).
			fromRoot := strings.TrimPrefix(p, "/")
			if _, managed := tree[fromRoot]; managed || fromRoot == generation.ManifestPath || !d.Type().IsRegular() {
				return nil
			}
			rel, _ := filepath.Rel(configDir, p) // kept as config.star, recipes/…
			info, err := d.Info()
			if err != nil {
				return err
			}
			b, err := os.ReadFile(p)
			if err != nil {
				return err
			}
			return add("files/"+rel, int64(info.Mode().Perm()), b)
		})
	}
	for _, c := range []io.Closer{tw, gz, f} {
		if cerr := c.Close(); err == nil {
			err = cerr
		}
	}
	if err != nil {
		os.Remove(path + ".new")
		return err
	}
	if err := os.Rename(path+".new", path); err != nil {
		return err
	}
	return os.WriteFile(path+".sha256", []byte(hex.EncodeToString(h.Sum(nil))+"  "+filepath.Base(path)+"\n"), 0o644)
}

// snapshot is one read back: its files by their path beside config.star
// ("config.star", "recipes/…"), its info, and its packages.
type snapshot struct {
	info    snapshotInfo
	entries []string
	files   map[string][]byte
	modes   map[string]int64
}

// readSnapshot reads generations/N.tar.gz from an archive, checking it
// against its SHA-256.
func readSnapshot(dir string, n int) (*snapshot, error) {
	path := filepath.Join(dir, "generations", strconv.Itoa(n)+".tar.gz")
	b, err := os.ReadFile(path)
	if err != nil {
		return nil, fmt.Errorf("the archive has no generation %d (%s)", n, path)
	}
	if want, err := os.ReadFile(path + ".sha256"); err == nil {
		sum := sha256.Sum256(b)
		if f := strings.Fields(string(want)); len(f) == 0 || f[0] != hex.EncodeToString(sum[:]) {
			return nil, fmt.Errorf("%s doesn't match its SHA-256: it's damaged", path)
		}
	}
	gz, err := gzip.NewReader(strings.NewReader(string(b)))
	if err != nil {
		return nil, err
	}
	s := &snapshot{files: map[string][]byte{}, modes: map[string]int64{}}
	tr := tar.NewReader(gz)
	for {
		h, err := tr.Next()
		if err == io.EOF {
			break
		}
		if err != nil {
			return nil, err
		}
		body, err := io.ReadAll(tr)
		if err != nil {
			return nil, err
		}
		switch {
		case h.Name == "generation":
			for _, l := range strings.Split(string(body), "\n") {
				k, v, _ := strings.Cut(l, "=")
				switch k {
				case "generation":
					s.info.N, _ = strconv.Atoi(v)
				case "escapement":
					s.info.Escapement = v
				case "made":
					s.info.Made = v
				}
			}
		case h.Name == "entries":
			s.entries = strings.Fields(string(body))
		case strings.HasPrefix(h.Name, "files/"):
			rel := strings.TrimPrefix(h.Name, "files/")
			// Only ever beside config.star: a snapshot can't write elsewhere.
			if filepath.IsAbs(rel) || rel != filepath.Clean(rel) || strings.HasPrefix(rel, "..") {
				return nil, fmt.Errorf("%s holds %s, which isn't beside config.star", path, rel)
			}
			s.files[rel], s.modes[rel] = body, h.Mode
		}
	}
	return s, nil
}

// cmdArchive is `wind archive`: bring the archive up to date (every
// generation's packages, and the running generation's snapshot), list
// what it holds, or restore a generation from it.
//
//	doas wind archive                       add what's missing
//	wind archive list                       the generations it holds
//	doas wind archive restore N [--from DIR]  make generation N again
func cmdArchive(args []string) error {
	if len(args) > 0 && args[0] == "restore" {
		return cmdArchiveRestore(args[1:])
	}
	fs := flag.NewFlagSet("archive", flag.ExitOnError)
	path := fs.String("config", DefaultConfig, "config file")
	root := fs.String("store", "/store", "where the package store is")
	to := fs.String("to", "", "the archive's folder (config.star's storage(archive = …) if not given)")
	list := len(args) > 0 && args[0] == "list"
	if list {
		args = args[1:]
	}
	fs.Parse(args)

	cfg, err := config.Load(*path)
	if err != nil {
		return err
	}
	dir := *to
	if dir == "" {
		dir = cfg.Storage.Archive
	}
	if dir == "" {
		return errors.New("there's no archive: add storage(archive = \"/run/media/you/Backup/escapement\") to config.star, or give --to DIR")
	}
	if list {
		return listArchive(dir)
	}
	if os.Geteuid() != 0 {
		return errors.New("wind archive reads the whole store: run it with doas")
	}
	if !archiveReady(dir) {
		return fmt.Errorf("%s isn't there: is its drive plugged in?", dir)
	}
	st, err := store.Open(*root)
	if err != nil {
		return err
	}
	st.Log = func(format string, a ...any) { fmt.Printf("  "+format+"\n", a...) }

	// Every generation's packages, from the roots each one recorded.
	roots, _ := filepath.Glob(filepath.Join(*root, ".roots", "gen-*"))
	sort.Strings(roots)
	var all []string
	seen := map[string]bool{}
	for _, r := range roots {
		b, err := os.ReadFile(r)
		if err != nil || strings.HasSuffix(r, ".new") {
			continue
		}
		for _, e := range strings.Fields(string(b)) {
			if !seen[e] && !strings.HasSuffix(e, "-profile") {
				seen[e] = true
				all = append(all, e)
			}
		}
	}
	fmt.Printf("Bringing %s up to date (%d generation(s), %d package(s)):\n", dir, len(roots), len(all))
	packed, err := st.Export(all, dir)
	if err != nil {
		return err
	}
	fmt.Printf("  %d package(s) packed; the rest were there already.\n", packed)

	// What the running generation was made from: the one whose config and
	// recipes are here to read. Earlier generations' snapshots were made
	// when they were (wind switch), or can't be now.
	cur, m := current()
	if m.Generation > 0 {
		var entries []string
		if b, err := os.ReadFile(filepath.Join(*root, ".roots", fmt.Sprintf("gen-%d", m.Generation))); err == nil {
			for _, e := range strings.Fields(string(b)) {
				if !strings.HasSuffix(e, "-profile") {
					entries = append(entries, e)
				}
			}
		}
		snap := filepath.Join(dir, "generations", strconv.Itoa(m.Generation)+".tar.gz")
		if _, err := os.Stat(snap); err != nil {
			if err := writeSnapshot(snap, m.Generation, entries, escapementEntry(st, entries), filepath.Dir(*path), cur); err != nil {
				return err
			}
			fmt.Printf("  Generation %d's config and recipes kept.\n", m.Generation)
		}
	}
	return listArchive(dir)
}

// listArchive prints the generations an archive can make again.
func listArchive(dir string) error {
	snaps, _ := filepath.Glob(filepath.Join(dir, "generations", "*.tar.gz"))
	var ns []int
	for _, s := range snaps {
		if n, err := strconv.Atoi(strings.TrimSuffix(filepath.Base(s), ".tar.gz")); err == nil {
			ns = append(ns, n)
		}
	}
	sort.Ints(ns)
	if len(ns) == 0 {
		fmt.Printf("%s holds no generations yet.\n", dir)
		return nil
	}
	fmt.Printf("\n%s can make again:\n", dir)
	for _, n := range ns {
		s, err := readSnapshot(dir, n)
		if err != nil {
			fmt.Printf("  %4d  %v\n", n, err)
			continue
		}
		missing := 0
		for _, e := range s.entries {
			if _, err := os.Stat(filepath.Join(dir, e+".tar.gz")); err != nil {
				missing++
			}
		}
		state := "complete"
		if missing > 0 {
			state = fmt.Sprintf("%d package(s) missing (`doas wind archive` adds them while the generation's still here)", missing)
		}
		fmt.Printf("  %4d  made %s, %d packages: %s\n", n, s.info.Made, len(s.entries), state)
	}
	return nil
}

// cmdArchiveRestore makes generation N again from an archive: its config
// and recipes are put back beside config.star (what's there now is kept
// in a hidden folder beside them), the recipes Escapement shipped with
// then are taken from its escapement package, and a new generation is
// made from them, every package coming from the archive.
func cmdArchiveRestore(args []string) error {
	fs := flag.NewFlagSet("archive restore", flag.ExitOnError)
	path := fs.String("config", DefaultConfig, "config file")
	from := fs.String("from", "", "the archive's folder (config.star's storage(archive = …) if not given)")
	root := fs.String("store", "/store", "where the package store is")
	yes := fs.Bool("y", false, "don't ask")
	// The generation's number may come before or after the flags.
	var rest []string
	for len(args) > 0 {
		fs.Parse(args)
		if fs.NArg() == 0 {
			break
		}
		rest = append(rest, fs.Arg(0))
		args = fs.Args()[1:]
	}
	if len(rest) != 1 {
		return errors.New("which generation? doas wind archive restore N [--from DIR]")
	}
	n, err := strconv.Atoi(rest[0])
	if err != nil {
		return fmt.Errorf("%q isn't a generation's number", rest[0])
	}
	if os.Geteuid() != 0 {
		return errors.New("restoring changes the system: run it with doas")
	}
	dir := *from
	if dir == "" {
		if cfg, err := config.Load(*path); err == nil {
			dir = cfg.Storage.Archive
		}
	}
	if dir == "" {
		return errors.New("from which archive? doas wind archive restore N --from /run/media/you/Backup/escapement")
	}
	snap, err := readSnapshot(dir, n)
	if err != nil {
		return err
	}
	if snap.info.Escapement == "" {
		return fmt.Errorf("generation %d's snapshot doesn't name its escapement package", n)
	}

	// The recipes Escapement shipped with then: inside its escapement
	// package, unpacked from the archive.
	tmp, err := os.MkdirTemp("", "escapement-restore-")
	if err != nil {
		return err
	}
	defer os.RemoveAll(tmp)
	pkg, err := os.Open(filepath.Join(dir, snap.info.Escapement+".tar.gz"))
	if err != nil {
		return fmt.Errorf("the archive hasn't got generation %d's escapement package: %w", n, err)
	}
	err = store.UnpackTarGz(bufio.NewReader(pkg), tmp)
	pkg.Close()
	if err != nil {
		return err
	}
	shipped := filepath.Join(tmp, "usr/share/escapement/src/recipes")
	if _, err := os.Stat(shipped); err != nil {
		return fmt.Errorf("generation %d's escapement package has no recipes in it", n)
	}

	configDir := filepath.Dir(*path)
	var names []string
	for rel := range snap.files {
		names = append(names, filepath.Join(configDir, rel))
	}
	sort.Strings(names)
	fmt.Printf("Generation %d, made %s, from %s: %d packages.\n\nIts config and recipes go back in %s:\n", n, snap.info.Made, dir, len(snap.entries), configDir)
	for _, name := range names {
		fmt.Println("  " + name)
	}
	keep := filepath.Join(configDir, ".before-restore-"+time.Now().Format("2006-01-02-150405"))
	fmt.Printf("\nWhat's there now is kept in %s.\n\n", keep)
	if !*yes && !confirm(fmt.Sprintf("Put generation %d's config back, and make it again?", n)) {
		return errStopped
	}

	// Move what's there aside: config.star, the recipes and anything else
	// a person keeps there, not what generations write.
	cur, _ := current()
	entries, _ := os.ReadDir(configDir)
	if err := os.MkdirAll(keep, 0o755); err != nil {
		return err
	}
	for _, e := range entries {
		rel := strings.TrimPrefix(filepath.Join(configDir, e.Name()), "/")
		if strings.HasPrefix(e.Name(), ".") || isManaged(cur, rel) {
			continue
		}
		if err := os.Rename(filepath.Join(configDir, e.Name()), filepath.Join(keep, e.Name())); err != nil {
			return err
		}
	}
	for rel, body := range snap.files {
		p := filepath.Join(configDir, rel)
		if err := os.MkdirAll(filepath.Dir(p), 0o755); err != nil {
			return err
		}
		if err := os.WriteFile(p, body, os.FileMode(snap.modes[rel])&0o777); err != nil {
			return err
		}
	}

	// Then the generation, from those recipes and Escapement's then, with
	// the archive as the first place to get every package.
	extraCaches = []string{dir}
	return cmdSwitch([]string{"-y", "--config", *path, "--store", *root,
		"--recipes", filepath.Join(configDir, "recipes") + ":" + shipped})
}

// isManaged reports whether a path (or anything under it) is one the
// generation writes, so isn't a person's to move.
func isManaged(t generation.Tree, rel string) bool {
	if _, ok := t[rel]; ok {
		return true
	}
	for p := range t {
		if strings.HasPrefix(p, rel+"/") {
			return true
		}
	}
	return false
}
