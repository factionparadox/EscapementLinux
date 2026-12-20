package main

import (
	"errors"
	"flag"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"sort"
	"strings"
	"text/tabwriter"
	"time"

	"github.com/factionparadox/EscapementLinux/internal/recipe"
)

// wind update: newer versions of everything.
//
// A package's version is fixed by its recipe, so updating means newer
// recipes. The ready-made packages' come from Artix's package indexes,
// and Arch's multilib's and Chaotic-AUR's after them, through artix2star
// (installed as /usr/lib/escapement/lists), written to
// /etc/escapement/recipes/binary (those from beyond Artix in its more/
// folder), which wind reads before the recipes Escapement shipped with; the AUR recipes that aur2star wrote are
// brought up to date the same way. Then the changes to this system's
// packages are listed, and a new generation can be made with them. The
// running generation is untouched either way, and every generation carries
// the recipes it was made from, so `wind back` goes back to the old
// versions too.
//
//	doas wind update          fetch, show what's newer, ask to switch
//	doas wind update -y       …and switch without asking

func cmdUpdate(args []string) error {
	fs := flag.NewFlagSet("update", flag.ExitOnError)
	path := fs.String("config", DefaultConfig, "config file")
	yes := fs.Bool("y", false, "make the new generation without asking")
	sf := addStoreFlags(fs)
	fs.Parse(args)
	if os.Geteuid() != 0 {
		return errors.New("wind update writes to /etc/escapement: run it with doas")
	}
	// The system's own recipes live beside config.star: /etc/escapement/recipes.
	etcRecipes := filepath.Join(filepath.Dir(*path), "recipes")
	// The tool that reads the package lists: the escapement package keeps
	// it out of everyone's way in /usr/lib/escapement; in a development
	// tree it may be on PATH.
	lists := "/usr/lib/escapement/lists"
	if _, err := os.Stat(lists); err != nil {
		if lists, err = exec.LookPath("artix2star"); err != nil {
			return errors.New("the package-list reader isn't installed (it comes with the escapement package)")
		}
	}

	// The old recipes, as the config resolves against them now.
	cfg, _, err := load(*path, time.Now())
	if err != nil {
		return err
	}
	before, err := planPackages(cfg, sf)
	if err != nil {
		return err
	}

	// 1. Artix's latest, written somewhere hidden (LoadDirs skips folders
	// starting with a dot) and only put in place once it's all there: a
	// dropped connection leaves the old recipes as they were.
	fmt.Println("Reading the package lists")
	fresh := filepath.Join(etcRecipes, ".binary-new")
	os.RemoveAll(fresh)
	defer os.RemoveAll(fresh)
	// Quietly: its own account of what it read is only worth seeing if it
	// failed.
	freshMore := filepath.Join(fresh, "more")
	if out, err := exec.Command(lists, "-out", fresh, "-more-out", freshMore).CombinedOutput(); err != nil {
		os.Stderr.Write(out)
		return fmt.Errorf("reading the package lists: %w", err)
	}
	// A repository beyond Artix that couldn't be read this time (its
	// servers down) has no recipes file in the fresh set: keep the one
	// from last time, so what it supplies doesn't vanish.
	keepMore(filepath.Join(etcRecipes, "binary", "more"), freshMore)

	// What the config comes to with them: the new Artix recipes first,
	// then everything else as before.
	newDirs := fresh + ":" + *sf.recipes
	after, err := planPackages(cfg, storeFlags{store: sf.store, recipes: &newDirs, seed: sf.seed})
	if err != nil {
		return fmt.Errorf("the config doesn't resolve with the newest packages, so nothing was changed: %w", err)
	}

	// 2. Put them in place.
	dest := filepath.Join(etcRecipes, "binary")
	old := filepath.Join(etcRecipes, ".binary-old")
	os.RemoveAll(old)
	if err := os.MkdirAll(etcRecipes, 0o755); err != nil {
		return err
	}
	if _, err := os.Stat(dest); err == nil {
		if err := os.Rename(dest, old); err != nil {
			return err
		}
	}
	if err := os.Rename(fresh, dest); err != nil {
		os.Rename(old, dest) // put the old ones back
		return err
	}
	os.RemoveAll(old)

	// 3. The AUR recipes aur2star wrote, if there are any. It reads the
	// Artix recipes just written to match their dependencies.
	if aur, _ := filepath.Glob(filepath.Join(etcRecipes, "aur", "*.star")); len(aur) > 0 {
		if a, err := exec.LookPath("aur2star"); err == nil {
			fmt.Printf("Bringing %d AUR recipes up to date\n", len(aur))
			if err := run(a, "-out", filepath.Join(etcRecipes, "aur"),
				"-arch-out", filepath.Join(etcRecipes, "arch"), "-recipes", *sf.recipes); err != nil {
				// Artix's are in place; say so and carry on with those.
				fmt.Fprintf(os.Stderr, "aur2star: %v (the AUR recipes are as they were)\n", err)
			}
			if after, err = planPackages(cfg, sf); err != nil {
				return err
			}
		}
	}

	// 4. What changed for this system.
	changes := versionChanges(before.order, after.order)
	if len(changes) == 0 {
		fmt.Println("Everything is up to date.")
		return nil
	}
	fmt.Printf("\n%d of this system's packages have changed:\n\n", len(changes))
	tw := tabwriter.NewWriter(os.Stdout, 0, 0, 3, ' ', 0)
	for _, c := range changes {
		fmt.Fprintf(tw, "  %s\t%s\t→ %s\n", c.name, orDash(c.from), orDash(c.to))
	}
	tw.Flush()
	fmt.Println()

	if !*yes && !confirm("Make a generation with them now?") {
		fmt.Println("The new recipes are in place; the next `doas wind switch` uses them.")
		return nil
	}
	return cmdSwitch([]string{"-y", "--config", *path, "--store", *sf.store, "--recipes", *sf.recipes})
}

// versionChange is one package whose version differs between two plans.
type versionChange struct{ name, from, to string }

// versionChanges compares the packages two plans put in the generation:
// versions that changed, packages new to it ("" from), and packages it no
// longer has ("" to), sorted by name.
func versionChanges(before, after []recipe.Resolved) []versionChange {
	versions := func(order []recipe.Resolved) map[string]string {
		m := map[string]string{}
		for _, r := range order {
			if r.InProfile {
				m[r.Recipe.Name] = r.Recipe.Version
			}
		}
		return m
	}
	a, b := versions(before), versions(after)
	var out []versionChange
	for name, v := range a {
		if b[name] != v {
			out = append(out, versionChange{name, v, b[name]})
		}
	}
	for name, v := range b {
		if _, ok := a[name]; !ok {
			out = append(out, versionChange{name, "", v})
		}
	}
	sort.Slice(out, func(i, j int) bool { return out[i].name < out[j].name })
	return out
}

// orDash shows a missing version as "—" (new, or gone).
func orDash(v string) string {
	if v == "" {
		return "—"
	}
	return v
}

// keepMore copies into fresh each recipes file from old that fresh lacks:
// those of repositories beyond Artix that couldn't be read this time.
func keepMore(old, fresh string) {
	files, _ := filepath.Glob(filepath.Join(old, "*.star"))
	for _, f := range files {
		to := filepath.Join(fresh, filepath.Base(f))
		if _, err := os.Stat(to); err == nil {
			continue
		}
		if b, err := os.ReadFile(f); err == nil && os.WriteFile(to, b, 0o644) == nil {
			fmt.Printf("%s couldn't be read; its recipes are as they were\n", strings.TrimSuffix(filepath.Base(f), ".star"))
		}
	}
}
