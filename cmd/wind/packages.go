package main

import (
	"flag"
	"fmt"
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"time"

	"golang.org/x/term"

	"github.com/factionparadox/EscapementLinux/internal/config"
	"github.com/factionparadox/EscapementLinux/internal/generation"
	"github.com/factionparadox/EscapementLinux/internal/recipe"
	"github.com/factionparadox/EscapementLinux/internal/store"
	"github.com/factionparadox/EscapementLinux/internal/zfsgen"
)

// Where recipes are read from, first match wins: your own recipes in /etc
// override the ones that ship with the system. Those live inside the copy
// of Escapement's source the escapement package carries, so that the
// escapement recipe (local("..")) finds the same source on every system
// and comes to the same hash: a system never has to rebuild wind to know
// it is up to date.
const defaultRecipes = "/etc/escapement/recipes:/usr/share/escapement/src/recipes"

// recipesDefault is defaultRecipes on an Escapement system. Elsewhere
// (another Linux, building the live image from a clone of the source)
// neither folder is there, so it's the source's own recipes/, when wind is
// run from the top of it.
func recipesDefault() string {
	for _, d := range strings.Split(defaultRecipes, ":") {
		if _, err := os.Stat(d); err == nil {
			return defaultRecipes
		}
	}
	if _, err := os.Stat("recipes/escapement.star"); err == nil {
		return "recipes"
	}
	return defaultRecipes
}

// storeFlags are the flags every command that touches packages shares.
type storeFlags struct {
	store   *string
	recipes *string
	seed    *string
}

func addStoreFlags(fs *flag.FlagSet) storeFlags {
	return storeFlags{
		store:   fs.String("store", "/store", "where the package store is"),
		recipes: fs.String("recipes", recipesDefault(), "recipe directories, separated by ':'"),
		seed:    fs.String("seed", "", "other stores to copy packages from before downloading, separated by ':' (the live image's /store)"),
	}
}

// seeds is --seed as a list, leaving out the store itself and any that
// don't exist (the installer always passes /store, which an installer run
// from somewhere other than the live image may not have).
func (f storeFlags) seeds(self string) []string {
	var out []string
	for _, s := range strings.Split(*f.seed, ":") {
		if s == "" || filepath.Clean(s) == filepath.Clean(self) {
			continue
		}
		if fi, err := os.Stat(s); err == nil && fi.IsDir() {
			out = append(out, s)
		}
	}
	return out
}

// packagePlan is what a generation's packages come to: every store entry it
// needs, in build order, and the profile that joins them.
type packagePlan struct {
	order   []recipe.Resolved
	profile string // the profile's store entry name
}

// entries is every store entry the generation uses, profile included: what
// goes in its garbage-collection root. Packages only used to build others
// aren't kept by it (the binary cache is the place to keep those).
func (p packagePlan) entries() []string {
	out := []string{p.profile}
	for _, r := range p.order {
		if r.InProfile {
			out = append(out, r.Name)
		}
	}
	return out
}

// loadRecipes reads the recipe directories (dirs, separated by ':'). When
// config.star says system(systemd_free = True), everything needing
// systemd's code is left out, and why says, for each, the chain of needs
// that leads there; otherwise why is nil. A nil cfg leaves nothing out.
func loadRecipes(dirs string, cfg *config.Config) (set recipe.Set, why map[string]string, err error) {
	set, err = recipe.LoadDirs(strings.Split(dirs, ":")...)
	if err != nil || cfg == nil || !cfg.System.SystemdFree {
		return set, nil, err
	}
	return set.WithoutSystemd()
}

// systemdLeftOut is the explanation for asking for a package that
// system(systemd_free = True) left out.
func systemdLeftOut(name, chain string) error {
	return fmt.Errorf("%s needs systemd (%s), and config.star's system(systemd_free = True) leaves out everything that does", name, chain)
}

// planPackages resolves config.star's packages (plus the essentials and all
// dependencies) against the recipes. It builds nothing.
func planPackages(cfg *config.Config, f storeFlags) (packagePlan, error) {
	set, why, err := loadRecipes(*f.recipes, cfg)
	if err != nil {
		return packagePlan{}, err
	}
	if len(set) == 0 {
		return packagePlan{}, fmt.Errorf("no recipes found in %s", *f.recipes)
	}
	for _, p := range cfg.Packages {
		if chain, out := why[p]; out {
			return packagePlan{}, systemdLeftOut(p, chain)
		}
	}
	wanted := cfg.Packages
	if lp := localePackage(cfg.System.Locale); lp != "" {
		if _, ok := set[lp]; ok {
			wanted = append(append([]string(nil), wanted...), lp)
		}
	}
	// The companion's voice: companion(model = …) names a model package
	// (recipes/companion.star), which brings llama-server with it.
	if m := cfg.Companion.Model; cfg.Companion.Enable && m != "" {
		if _, ok := set[m]; !ok {
			return packagePlan{}, fmt.Errorf("companion(model = %q): there's no such model (they're in recipes/companion.star)", m)
		}
		wanted = append(append([]string(nil), wanted...), m)
	}
	order, err := set.ResolveWith(wanted, cfg.UseFor)
	if err != nil {
		return packagePlan{}, err
	}
	var names []string
	for _, r := range order {
		if r.InProfile {
			names = append(names, r.Name)
		}
	}
	return packagePlan{order: order, profile: store.ProfileName(names)}, nil
}

// openStore opens the store with the config's caches, printing progress.
// logical is where the store will be on the running system.
func openStore(root, logical string, cfg *config.Config, seeds []string) (*store.Store, error) {
	s, err := store.Open(root)
	if err != nil {
		return nil, err
	}
	s.Logical = logical
	// The archive (if its drive is there) first, then config.star's
	// caches (archive.go).
	s.Caches = archiveCaches(cfg)
	s.Seeds = seeds
	s.Log = func(format string, args ...any) { fmt.Printf("  "+format+"\n", args...) }
	// At a terminal, a build shows a line that changes as it goes: how
	// long so far, and what it's doing now (the last line of its log).
	if fd := int(os.Stdout.Fd()); term.IsTerminal(fd) {
		s.Progress = func(elapsed time.Duration, last string) {
			if elapsed == 0 {
				fmt.Print("\r\x1b[K") // finished: clear the line
				return
			}
			width := 80
			if w, _, err := term.GetSize(fd); err == nil && w > 20 {
				width = w
			}
			clock := fmt.Sprintf("    %d:%02d  ", int(elapsed.Minutes()), int(elapsed.Seconds())%60)
			fmt.Print("\r\x1b[K" + clock + fitLine(last, width-len(clock)-1))
		}
	}
	return s, nil
}

// fitLine makes a log line safe to show on one terminal line of at most n
// characters: control characters (colours, carriage returns) out, and cut
// short with … if need be.
func fitLine(s string, n int) string {
	r := []rune(strings.Map(func(c rune) rune {
		if c < 0x20 || c == 0x7f {
			return -1
		}
		return c
	}, s))
	if n < 2 {
		return ""
	}
	if len(r) > n {
		r = append(r[:n-1], '…')
	}
	return string(r)
}

// realise fetches or builds every package in the plan and makes its
// profile. Afterwards everything the generation needs is in the store.
func realise(s *store.Store, p packagePlan) ([]string, error) {
	entries, err := s.Realise(p.order)
	if err != nil {
		return nil, err
	}
	var names []string
	var hooks []store.Hook
	for _, r := range p.order {
		if !r.InProfile {
			continue // only used to build another package
		}
		names = append(names, entries[r.Recipe.Name])
		if r.Recipe.PostInstall != "" {
			hooks = append(hooks, store.Hook{Package: r.Recipe.Name, Script: r.Recipe.PostInstall})
		}
	}
	if _, err := s.Profile(names, hooks); err != nil {
		return nil, err
	}
	return s.BootFiles(p.profile)
}

// ── commands ───────────────────────────────────────────────────────────

// wind packages: every package the config comes to, and whether it is
// already in the store or would be fetched or built.
func cmdPackages(args []string) error {
	fs := flag.NewFlagSet("packages", flag.ExitOnError)
	path := fs.String("config", DefaultConfig, "config file")
	sf := addStoreFlags(fs)
	fs.Parse(args)

	cfg, err := config.Load(*path)
	if err != nil {
		return err
	}
	p, err := planPackages(cfg, sf)
	if err != nil {
		return err
	}
	asked := map[string]bool{}
	for _, n := range cfg.Packages {
		asked[n] = true
	}
	for _, r := range p.order {
		// Prebuilt packages (Artix's, official releases) are only
		// downloaded and unpacked; the rest are built.
		status := "to build"
		if r.Recipe.Kind == recipe.KindBinary {
			status = "to download"
		}
		if _, err := os.Stat(filepath.Join(*sf.store, r.Name)); err == nil {
			status = "in store"
		} else if len(cfg.Storage.Caches) > 0 && r.Recipe.Kind != recipe.KindBinary {
			status = "to fetch or build"
		}
		why := "needed by another"
		switch {
		case asked[r.Recipe.Name]:
			why = "asked for"
		case r.Recipe.Essential:
			why = "essential"
		case !r.InProfile:
			why = "only to build another"
			if status != "in store" {
				status = "if building"
			}
		}
		fmt.Printf("%-24s %-14s %-18s %s\n", r.Recipe.Name, r.Recipe.Version, status, why)
	}
	return nil
}

// wind hash URL: download a file and print its SHA-256, for a recipe.
func cmdHash(args []string) error {
	if len(args) != 1 {
		return fmt.Errorf("hash needs one URL")
	}
	sum, err := store.HashURL(args[0])
	if err != nil {
		return err
	}
	fmt.Println(sum)
	return nil
}

// wind gc: remove store entries no generation uses.
func cmdGC(args []string) error {
	fs := flag.NewFlagSet("gc", flag.ExitOnError)
	root := fs.String("store", "/store", "where the package store is")
	dry := fs.Bool("dry-run", false, "list what would be removed, remove nothing")
	fs.Parse(args)

	s, err := store.Open(*root)
	if err != nil {
		return err
	}
	garbage, err := s.Unused()
	if err != nil {
		return err
	}
	if len(garbage) == 0 {
		fmt.Println("Nothing to remove: every store entry is used by a generation.")
		return nil
	}
	var total int64
	for _, g := range garbage {
		fmt.Printf("  %-60s %s\n", g.Name, size(g.Bytes))
		total += g.Bytes
	}
	if *dry {
		fmt.Printf("\nWould free %s. Dry run: nothing was removed.\n", size(total))
		return nil
	}
	if !confirm(fmt.Sprintf("Remove these %d entries (%s)?", len(garbage), size(total))) {
		return fmt.Errorf("stopped; nothing was removed")
	}
	if err := s.Collect(garbage); err != nil {
		return err
	}
	fmt.Printf("Freed %s.\n", size(total))
	return nil
}

// wind cache export DIR: pack the store entries every generation uses into
// DIR as .tar.gz files, ready to publish as a binary cache.
func cmdCache(args []string) error {
	if len(args) < 2 || args[0] != "export" {
		return fmt.Errorf("usage: wind cache export DIR")
	}
	fs := flag.NewFlagSet("cache export", flag.ExitOnError)
	root := fs.String("store", "/store", "where the package store is")
	fs.Parse(args[2:])

	s, err := store.Open(*root)
	if err != nil {
		return err
	}
	s.Log = func(format string, a ...any) { fmt.Printf("  "+format+"\n", a...) }
	// Profiles are left out: they are only links, and every machine makes
	// its own from the packages.
	var names []string
	entries, _ := os.ReadDir(*root)
	for _, e := range entries {
		if e.IsDir() && !strings.HasPrefix(e.Name(), ".") && !strings.HasSuffix(e.Name(), "-profile") {
			names = append(names, e.Name())
		}
	}
	if _, err := s.Export(names, args[1]); err != nil {
		return err
	}
	fmt.Printf("Packed %d entries into %s. Upload its contents anywhere that serves files,\n", len(names), args[1])
	fmt.Println("then list that address in storage(caches = […]) on the machines that should use it.")
	return nil
}

// wind forget N: delete an old generation, its paired snapshots and its
// claim on the store (wind gc then removes packages only it used).
func cmdForget(args []string) error {
	fs := flag.NewFlagSet("forget", flag.ExitOnError)
	root := fs.String("store", "/store", "where the package store is")
	dry := fs.Bool("dry-run", false, "show what would happen, change nothing")
	fs.Parse(args)
	if fs.NArg() != 1 {
		return fmt.Errorf("forget needs a generation number")
	}
	n, err := strconv.Atoi(fs.Arg(0))
	if err != nil {
		return fmt.Errorf("%q isn't a generation number", fs.Arg(0))
	}
	gens, err := zfsgen.List()
	if err != nil {
		return err
	}
	g, err := zfsgen.Find(gens, n)
	if err != nil {
		return err
	}
	switch {
	case g.Running:
		return fmt.Errorf("generation %d is running; it can't be forgotten", n)
	case g.Default:
		return fmt.Errorf("generation %d is set to start next boot; `wind back` to another first", n)
	}
	if !*dry && !confirm(fmt.Sprintf("Delete generation %d for good?", n)) {
		return fmt.Errorf("stopped; nothing was deleted")
	}
	r := zfsgen.Runner{DryRun: *dry, Out: os.Stdout}
	if err := r.Run(zfsgen.Forget(g), nil); err != nil {
		return err
	}
	if *dry {
		return nil
	}
	s, err := store.Open(*root)
	if err != nil {
		return err
	}
	if err := s.RemoveRoot(n); err != nil {
		return err
	}
	fmt.Printf("Generation %d is gone. `wind gc` removes packages nothing else uses.\n", n)
	return nil
}

// size formats a byte count the way people read disk sizes.
func size(b int64) string {
	switch {
	case b >= 1e9:
		return fmt.Sprintf("%.1f GB", float64(b)/1e9)
	case b >= 1e6:
		return fmt.Sprintf("%.1f MB", float64(b)/1e6)
	case b >= 1e3:
		return fmt.Sprintf("%.0f kB", float64(b)/1e3)
	}
	return fmt.Sprintf("%d B", b)
}

// initBinary is the init program in the store, as a path reachable now,
// for Tree.WithInit; "" if the plan has no escapement package.
func initBinary(st *store.Store, p packagePlan) string {
	for _, r := range p.order {
		if r.Recipe.Name == "escapement" {
			return filepath.Join(st.Path(r.Name), "usr/bin/lark-init")
		}
	}
	return ""
}

// withProfileFiles adds the profile's etc, programs and system accounts to
// a tree (see generation.Tree.WithProfileFiles), reading their names from
// the store.
func withProfileFiles(tree generation.Tree, st *store.Store, p packagePlan) generation.Tree {
	return profileFiles(tree, st.Path(p.profile), st.LogicalPath(p.profile), st.Physical)
}

// profileFiles is withProfileFiles for a profile at any folder: dir is
// where it can be read now, logical is the path the generation's links
// should use, and physical turns a link found inside it (a logical store
// path) into one readable now. Previews use it with the running profile
// standing in for one not yet built.
func profileFiles(tree generation.Tree, dir, logical string, physical func(string) string) generation.Tree {
	names := func(sub string) []string {
		entries, _ := os.ReadDir(filepath.Join(dir, sub))
		var out []string
		for _, e := range entries {
			out = append(out, e.Name())
		}
		return out
	}
	isDir := func(sub string) bool {
		fi, err := os.Stat(filepath.Join(dir, sub))
		return err == nil && fi.IsDir()
	}
	tree = tree.WithProfileFiles(logical, names, isDir, names("usr/bin"))

	// The system accounts the packages declare (dbus, polkitd, …).
	sysusers := map[string]string{}
	accounts := filepath.Join(dir, "usr/lib/sysusers.d")
	for _, n := range names("usr/lib/sysusers.d") {
		// Each is a link into its package, by its logical path.
		path := filepath.Join(accounts, n)
		if target, err := os.Readlink(path); err == nil {
			path = physical(target)
		}
		if b, err := os.ReadFile(path); err == nil {
			sysusers[n] = string(b)
		}
	}
	tree = tree.WithSysusers(sysusers)

	// Services made from a package's systemd unit (service(…, unit = …)):
	// their rc scripts, from the units as the profile has them.
	read := func(rel string) (string, bool) {
		path := filepath.Join(dir, rel)
		if target, err := os.Readlink(path); err == nil && filepath.IsAbs(target) {
			path = physical(target)
		}
		b, err := os.ReadFile(path)
		return string(b), err == nil
	}
	return tree.WithUnits(read, names)
}

// localePackage names the package holding the compiled locale config.star's
// system(locale = …) asks for (recipes/locales.star): "en_GB.UTF-8" is
// "locale-en_gb.utf-8". C and POSIX are built into glibc and need none.
func localePackage(locale string) string {
	switch locale {
	case "", "C", "POSIX", "C.UTF-8", "C.utf8":
		return ""
	}
	return "locale-" + strings.ToLower(locale)
}
