// Command wind builds and switches Escapement generations from config.star.
//
// It is named for winding a watch, which is what gives a movement its
// power, and for what the skylark flies on. `wind back` returns to an
// earlier generation.
//
//	wind check              is the config valid?
//	wind diff               what would the next generation change?
//	wind build [DIR]        write the next generation's files into DIR to look at
//	wind switch             make the next generation and boot into it next time
//	wind list               every generation, with the default and running ones marked
//	wind current            the running generation number and package count
//	wind back [N]           boot generation N (default: the one before) next time
//	  --with-state         …and bring back /var as it was in generation N
//	wind forget N           delete an old generation for good
//
// Packages:
//
//	wind packages           every package the config comes to, and its status
//	wind gc                 remove store entries no generation uses
//	wind hash URL           print a download's SHA-256, for writing a recipe
//	wind cache export DIR   pack the store's entries for publishing as a cache
//	wind iso                build the live image (from live/config.star)
//
// Used by the installer and the init, rarely by hand:
//
//	wind install --root DIR --config FILE   write generation 1 into a new system
//	wind boot install --esp DIR             put the boot menu on the EFI partition
//	wind boot restore-state                 carry out a pending `back --with-state`
//
// Every command that changes anything takes --dry-run, which prints what it
// would do instead.
package main

import (
	"errors"
	"flag"
	"fmt"
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"time"

	"github.com/factionparadox/EscapementLinux/internal/config"
	"github.com/factionparadox/EscapementLinux/internal/generation"
	"github.com/factionparadox/EscapementLinux/internal/store"
	"github.com/factionparadox/EscapementLinux/internal/zfsgen"
)

// DefaultConfig is where a running system keeps its config.
const DefaultConfig = "/etc/escapement/config.star"

func main() {
	if len(os.Args) < 2 {
		usage()
		os.Exit(2)
	}
	cmd, args := os.Args[1], os.Args[2:]

	var err error
	switch cmd {
	case "check":
		err = cmdCheck(args)
	case "diff":
		err = cmdDiff(args)
	case "build":
		err = cmdBuild(args)
	case "switch":
		err = cmdSwitch(args)
	case "list":
		err = cmdList(args)
	case "back":
		err = cmdBack(args)
	case "forget":
		err = cmdForget(args)
	case "current":
		err = cmdCurrent(args)
	case "packages":
		err = cmdPackages(args)
	case "gc":
		err = cmdGC(args)
	case "hash":
		err = cmdHash(args)
	case "cache":
		err = cmdCache(args)
	case "install":
		err = cmdInstall(args)
	case "boot":
		err = cmdBoot(args)
	case "iso":
		err = cmdISO(args)
	case "help", "-h", "--help":
		usage()
		return
	default:
		fmt.Fprintf(os.Stderr, "wind: no command %q\n\n", cmd)
		usage()
		os.Exit(2)
	}
	if err != nil {
		fmt.Fprintln(os.Stderr, "wind:", err)
		os.Exit(1)
	}
}

func usage() {
	fmt.Fprint(os.Stderr, `Usage: wind COMMAND

  check            check config.star for mistakes
  diff             show what the next generation would change
  build [DIR]      write the next generation's files into DIR to inspect
  switch           make the next generation; it starts at the next boot
  list             list generations
  back [N]         start generation N at the next boot (default: the previous one)
                   --with-state  also bring back /var as it was then
  forget N         delete an old generation for good
  current          the running generation and how many packages it has

  packages         list the packages the config comes to
  gc               remove packages no generation uses
  hash URL         print a download's SHA-256, for writing a recipe
  cache export DIR pack the store for publishing as a binary cache
  iso              build the live image that installs Escapement
                   (--config live/config.star --out escapement.iso)

Common flags: --config FILE (default /etc/escapement/config.star), --dry-run,
              --store DIR (default /store), --recipes DIRS
`)
}

// ── shared steps ───────────────────────────────────────────────────────

// load reads the config and renders it, the first half of most commands.
func load(path string, now time.Time) (*config.Config, generation.Tree, error) {
	cfg, err := config.Load(path)
	if err != nil {
		return nil, nil, err
	}
	tree, err := generation.Render(cfg, now)
	if err != nil {
		return nil, nil, err
	}
	return cfg, tree, nil
}

// current reads the running generation's files from /. If / wasn't built
// by wind (say, in the installer's live system) it returns an empty tree,
// so everything shows as added.
func current() (generation.Tree, *generation.Manifest) {
	t, m, err := generation.Read("/")
	if err != nil {
		return generation.Tree{}, &generation.Manifest{}
	}
	return t, m
}

// printChanges prints a diff in the style of the time view: path, then the
// lines that changed, indented beneath it.
func printChanges(changes []generation.Change) {
	if len(changes) == 0 {
		fmt.Println("No changes.")
		return
	}
	for _, c := range changes {
		mark := map[string]string{"added": "+", "removed": "−", "changed": "~"}[c.Kind]
		fmt.Printf("%s /%s\n", mark, c.Path)
		for _, l := range c.Lines {
			fmt.Printf("    %s\n", l)
		}
	}
}

// confirm asks a yes/no question and reads a single key. Escapement never
// makes anyone type "yes" in full; one keypress, y or n, is the rule.
func confirm(question string) bool {
	fmt.Printf("%s [y/n] ", question)
	restore := rawMode()
	defer restore()
	b := make([]byte, 1)
	for {
		if _, err := os.Stdin.Read(b); err != nil {
			fmt.Println()
			return false
		}
		switch b[0] {
		case 'y', 'Y':
			restore()
			fmt.Println("y")
			return true
		case 'n', 'N', 3, 27: // n, ctrl+c or esc all mean no
			restore()
			fmt.Println("n")
			return false
		}
	}
}

// ── commands ───────────────────────────────────────────────────────────

func cmdCheck(args []string) error {
	fs := flag.NewFlagSet("check", flag.ExitOnError)
	path := fs.String("config", DefaultConfig, "config file")

	sf := addStoreFlags(fs)
	fs.Parse(args)

	cfg, tree, err := load(*path, time.Now())
	if err != nil {
		return err
	}
	// Check the packages too, when recipes are available: a typo in a
	// package name is better caught now than halfway through a switch.
	if p, err := planPackages(cfg, sf); err == nil {
		fmt.Printf("%s is fine, and its packages come to %d with dependencies.\n", *path, len(p.order))
	} else if strings.HasPrefix(err.Error(), "no recipes found") {
		fmt.Printf("%s is fine. (No recipes here, so packages weren't checked.)\n", *path)
	} else {
		return err
	}
	fmt.Printf("  %s · %d user(s) · %d package(s) · %d service(s) · %d timer(s) · %d files\n",
		cfg.System.Hostname, len(cfg.Users), len(cfg.Packages), len(cfg.Services), len(cfg.Timers), len(tree))
	return nil
}

func cmdDiff(args []string) error {
	fs := flag.NewFlagSet("diff", flag.ExitOnError)
	path := fs.String("config", DefaultConfig, "config file")
	sf := addStoreFlags(fs)
	fs.Parse(args)

	cfg, next, err := load(*path, time.Now())
	if err != nil {
		return err
	}
	if p, err := planPackages(cfg, sf); err == nil {
		next = withPlannedProfile(next, p, *sf.store)
	}
	cur, m := current()
	printChanges(generation.Diff(cur, next))
	added, removed := generation.PackageChanges(m.Packages, cfg.Packages)
	for _, p := range added {
		fmt.Printf("+ package %s\n", p)
	}
	for _, p := range removed {
		fmt.Printf("− package %s\n", p)
	}
	return nil
}

func cmdBuild(args []string) error {
	fs := flag.NewFlagSet("build", flag.ExitOnError)
	path := fs.String("config", DefaultConfig, "config file")
	sf := addStoreFlags(fs)
	fs.Parse(args)
	out := "/run/escapement/next"
	if fs.NArg() > 0 {
		out = fs.Arg(0)
	}

	now := time.Now()
	cfg, tree, err := load(*path, now)
	if err != nil {
		return err
	}
	if p, err := planPackages(cfg, sf); err == nil {
		tree = withPlannedProfile(tree, p, *sf.store)
	}
	// The number here is only a preview; switch assigns the real one.
	tree = tree.WithManifest(0, now.UTC().Format(time.RFC3339), cfg.Packages)
	if err := tree.Write(out); err != nil {
		return err
	}
	fmt.Printf("Wrote the next generation's %d files into %s to look at.\n", len(tree), out)
	fmt.Println("Nothing on the system changed. `wind switch` makes it for real.")
	return nil
}

func cmdSwitch(args []string) error {
	fs := flag.NewFlagSet("switch", flag.ExitOnError)
	path := fs.String("config", DefaultConfig, "config file")
	dry := fs.Bool("dry-run", false, "show what would happen, change nothing")
	yes := fs.Bool("y", false, "don't ask before switching")
	sf := addStoreFlags(fs)
	fs.Parse(args)

	now := time.Now()
	cfg, tree, err := load(*path, now)
	if err != nil {
		return err
	}
	plan, err := planPackages(cfg, sf)
	if err != nil {
		return err
	}
	// The diff shown before asking uses the profile the packages will make.
	// Its kernel files are only known for certain once it exists, so they
	// are filled in again after building.
	tree = withPlannedProfile(tree, plan, *sf.store)
	missing := 0
	for _, r := range plan.order {
		if _, err := os.Stat(filepath.Join(*sf.store, r.Name)); err != nil {
			missing++
		}
	}

	gens, err := zfsgen.List()
	if err != nil && !*dry {
		return err
	}
	n := zfsgen.Next(gens)

	cur, m := current()
	changes := generation.Diff(cur, tree)
	if len(changes) == 0 && generation.Summary(nil, m.Packages, cfg.Packages) == "no changes" {
		fmt.Println("Nothing has changed since the running generation; not making a new one.")
		return nil
	}
	summary := generation.Summary(changes, m.Packages, cfg.Packages)

	fmt.Printf("Generation %d: %s\n\n", n, summary)
	printChanges(changes)
	fmt.Println()
	if missing > 0 {
		fmt.Printf("%d package(s) will be fetched or built first.\n\n", missing)
	}

	if !*dry && !*yes && !confirm(fmt.Sprintf("Make generation %d?", n)) {
		return errors.New("stopped; nothing was changed")
	}

	var st *store.Store
	if !*dry {
		// Packages first: if a build fails, nothing about generations has
		// changed yet.
		if st, err = openStore(*sf.store, "/store", cfg, sf.seeds(*sf.store)); err != nil {
			return err
		}
		boot, err := realise(st, plan)
		if err != nil {
			return err
		}
		tree = withProfileFiles(tree.WithProfile(st.LogicalPath(plan.profile), boot).WithInit(initBinary(st, plan)), st, plan)
		// Claim the store entries before the generation exists, so a
		// garbage collection running meanwhile can't remove them.
		if err := st.WriteRoot(n, plan.entries()); err != nil {
			return err
		}
	}

	tree = tree.WithManifest(n, now.UTC().Format(time.RFC3339), cfg.Packages)
	actions, cleanup := zfsgen.Switch(n, tree, summary, now)
	r := zfsgen.Runner{DryRun: *dry, Out: os.Stdout}
	if err := r.Run(actions, cleanup); err != nil {
		if st != nil {
			_ = st.RemoveRoot(n) // the generation was never made
		}
		return err
	}
	if *dry {
		fmt.Println("\nDry run: nothing was changed.")
		return nil
	}
	fmt.Printf("\nGeneration %d is ready and will start at the next boot.\n", n)
	fmt.Printf("If anything is wrong, `wind back` returns to generation %d.\n", n-1)
	return nil
}

func cmdList(args []string) error {
	gens, err := zfsgen.List()
	if err != nil {
		return err
	}
	if len(gens) == 0 {
		fmt.Println("No generations found.")
		return nil
	}
	for _, g := range gens {
		mark := " "
		switch {
		case g.Running && g.Default:
			mark = "●" // running now, and will start next time
		case g.Running:
			mark = "○" // running now, but another is set to start next
		case g.Default:
			mark = "→" // will start at the next boot
		}
		when := g.Created
		if t, err := time.Parse(time.RFC3339, g.Created); err == nil {
			when = t.Local().Format("Mon 2 Jan 2006 15:04")
		}
		fmt.Printf("%s %4d  %-22s %s\n", mark, g.N, when, g.Summary)
	}
	fmt.Println("\n● running and default   ○ running   → starts at the next boot")
	return nil
}

func cmdBack(args []string) error {
	fs := flag.NewFlagSet("back", flag.ExitOnError)
	withState := fs.Bool("with-state", false, "also bring back /var as it was in that generation")
	dry := fs.Bool("dry-run", false, "show what would happen, change nothing")
	fs.Parse(args)

	gens, err := zfsgen.List()
	if err != nil {
		return err
	}

	// With no number, go back one from the generation that's running.
	var target zfsgen.Gen
	if fs.NArg() > 0 {
		n, err := strconv.Atoi(fs.Arg(0))
		if err != nil {
			return fmt.Errorf("%q isn't a generation number", fs.Arg(0))
		}
		if target, err = zfsgen.Find(gens, n); err != nil {
			return err
		}
	} else {
		running := -1
		for i, g := range gens {
			if g.Running {
				running = i
			}
		}
		if running <= 0 {
			return errors.New("there's no earlier generation to go back to")
		}
		target = gens[running-1]
	}

	r := zfsgen.Runner{DryRun: *dry, Out: os.Stdout}
	if err := r.Run(zfsgen.Back(target, *withState), nil); err != nil {
		return err
	}
	if *dry {
		fmt.Println("\nDry run: nothing was changed.")
		return nil
	}
	fmt.Printf("\nGeneration %d will start at the next boot.\n", target.N)
	if *withState {
		fmt.Println("/var will be restored to how it was then; today's state is kept, not deleted.")
	}
	return nil
}

func cmdInstall(args []string) error {
	fs := flag.NewFlagSet("install", flag.ExitOnError)
	root := fs.String("root", "", "where the new system is mounted")
	path := fs.String("config", "", "the new system's config.star")
	dry := fs.Bool("dry-run", false, "show what would happen, change nothing")
	// The installer's live system carries the recipes; --store isn't
	// used, since the store is always the new system's own.
	sf := addStoreFlags(fs)
	fs.Parse(args)
	if *root == "" || *path == "" {
		return errors.New("install needs --root and --config")
	}

	now := time.Now()
	cfg, tree, err := load(*path, now)
	if err != nil {
		return err
	}
	plan, err := planPackages(cfg, sf)
	if err != nil {
		return err
	}
	if *dry {
		tree = withPlannedProfile(tree, plan, "")
	} else {
		// The new system's store is mounted under its root during install,
		// but will be at /store once it boots.
		st, err := openStore(filepath.Join(*root, "store"), "/store", cfg, sf.seeds(filepath.Join(*root, "store")))
		if err != nil {
			return err
		}
		boot, err := realise(st, plan)
		if err != nil {
			return err
		}
		tree = withProfileFiles(tree.WithProfile(st.LogicalPath(plan.profile), boot).WithInit(initBinary(st, plan)), st, plan)
		if err := st.WriteRoot(1, plan.entries()); err != nil {
			return err
		}
	}
	tree = tree.WithManifest(1, now.UTC().Format(time.RFC3339), cfg.Packages)
	r := zfsgen.Runner{DryRun: *dry, Out: os.Stdout}
	return r.Run(zfsgen.Install(*root, tree, now), nil)
}

func cmdBoot(args []string) error {
	if len(args) == 0 {
		return errors.New("boot needs a command: install or restore-state")
	}
	switch args[0] {
	case "install":
		return bootInstall(args[1:])
	case "restore-state":
		return bootRestoreState(args[1:])
	}
	return fmt.Errorf("boot has no command %q", args[0])
}

// bootRestoreState carries out a `wind back --with-state` request. The init
// runs it early in boot, before /var is mounted. With no request pending
// it does nothing, so it is safe to run on every boot.
func bootRestoreState(args []string) error {
	fs := flag.NewFlagSet("restore-state", flag.ExitOnError)
	dry := fs.Bool("dry-run", false, "show what would happen, change nothing")
	fs.Parse(args)

	want, err := zfsgen.PendingRestore()
	if err != nil {
		return err
	}
	if want == "" {
		return nil
	}
	n, err := strconv.Atoi(strings.TrimPrefix(want, "gen-"))
	if err != nil {
		return fmt.Errorf("rpool/var asks for a restore from %q, which isn't a generation", want)
	}
	fmt.Printf("Restoring /var to its state in generation %d.\n", n)
	r := zfsgen.Runner{DryRun: *dry, Out: os.Stdout}
	return r.Run(zfsgen.RestoreState(n, time.Now()), nil)
}

// withPlannedProfile joins a tree to the profile its packages will make,
// for previews and diffs. If that profile is already in the store (at
// storeRoot), its kernel files are included too; otherwise they can only
// be known once it has been built.
func withPlannedProfile(tree generation.Tree, p packagePlan, storeRoot string) generation.Tree {
	var boot []string
	if storeRoot != "" {
		// Only reading, so the store isn't opened (which would create its
		// housekeeping directories): a plain Store value is enough to look.
		s := &store.Store{Root: storeRoot, Logical: "/store"}
		if s.Has(p.profile) {
			boot, _ = s.BootFiles(p.profile)
		}
	}
	return tree.WithProfile("/store/"+p.profile, boot)
}
