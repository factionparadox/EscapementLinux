package main

import (
	"flag"
	"fmt"
	"sort"
	"strings"

	"github.com/factionparadox/EscapementLinux/internal/config"
	"github.com/factionparadox/EscapementLinux/internal/recipe"
)

// cmdSearch finds packages by name or description: `wind search pdf`.
// Names that match come first (an exact match at the top), then
// descriptions; each says how it arrives (ready-made, built from the AUR, or
// Escapement's own recipes), and ● marks ones config.star already lists.
// Adding one is a line in packages(…) and a switch.
func cmdSearch(args []string) error {
	fs := flag.NewFlagSet("search", flag.ExitOnError)
	path := fs.String("config", DefaultConfig, "config file (to mark what it lists)")
	all := fs.Bool("all", false, "show every match, not the first 40")
	sf := addStoreFlags(fs)
	fs.Parse(args)
	if fs.NArg() == 0 {
		return fmt.Errorf("search: for what? e.g. wind search \"video player\"")
	}
	words := strings.Fields(strings.ToLower(strings.Join(fs.Args(), " ")))

	listed := map[string]bool{}
	cfg, err := config.Load(*path)
	if err == nil {
		for _, p := range cfg.Packages {
			listed[p] = true
		}
	} else {
		cfg = nil // no config to go by: every recipe is searched
	}
	set, leftOut, err := loadRecipes(*sf.recipes, cfg)
	if err != nil {
		return err
	}

	// A match's score: 3 for the exact name, 2 for every word in the name,
	// 1 for every word in the name or description.
	type hit struct {
		r     *recipe.Recipe
		score int
	}
	var hits []hit
	for _, r := range set {
		name, desc := strings.ToLower(r.Name), strings.ToLower(r.Description)
		inName, inEither := true, true
		for _, w := range words {
			if !strings.Contains(name, w) {
				inName = false
			}
			if !strings.Contains(name, w) && !strings.Contains(desc, w) {
				inEither = false
			}
		}
		switch {
		case name == strings.Join(words, " ") || name == strings.Join(words, "-"):
			hits = append(hits, hit{r, 3})
		case inName:
			hits = append(hits, hit{r, 2})
		case inEither:
			hits = append(hits, hit{r, 1})
		}
	}
	sort.Slice(hits, func(i, j int) bool {
		if hits[i].score != hits[j].score {
			return hits[i].score > hits[j].score
		}
		// Shorter names first: "vlc" before "vlc-plugin-…".
		if len(hits[i].r.Name) != len(hits[j].r.Name) {
			return len(hits[i].r.Name) < len(hits[j].r.Name)
		}
		return hits[i].r.Name < hits[j].r.Name
	})
	if len(hits) == 0 {
		fmt.Printf("Nothing called or about %q. The AUR may have it: doas aur2star NAME (manual 5).\n", strings.Join(words, " "))
		if hidden := countMatches(leftOut, words); hidden > 0 {
			fmt.Printf("(%d match but need systemd, which system(systemd_free = True) leaves out.)\n", hidden)
		}
		return nil
	}
	shown := hits
	if !*all && len(shown) > 40 {
		shown = shown[:40]
	}
	for _, h := range shown {
		mark := " "
		if listed[h.r.Name] {
			mark = "●"
		}
		fmt.Printf("%s %-34s %-16s %-7s %s\n", mark, h.r.Name, trimTo(h.r.Version, 16), origin(h.r), trimTo(h.r.Description, 60))
	}
	if len(shown) < len(hits) {
		fmt.Printf("\n…and %d more (--all shows them).\n", len(hits)-len(shown))
	}
	fmt.Println("\nTo add one: packages(\"NAME\") in config.star, then wind switch. ● is already there.")
	if hidden := countMatches(leftOut, words); hidden > 0 {
		fmt.Printf("(%d more match but need systemd, which system(systemd_free = True) leaves out.)\n", hidden)
	}
	return nil
}

// countMatches counts the names left out that the search words are all
// in: what system(systemd_free = True) is hiding from a search.
func countMatches(leftOut map[string]string, words []string) int {
	n := 0
	for name := range leftOut {
		all := true
		for _, w := range words {
			if !strings.Contains(strings.ToLower(name), w) {
				all = false
				break
			}
		}
		if all {
			n++
		}
	}
	return n
}

// origin says how a package arrives: "ready" (a ready-made binary,
// downloaded and unpacked), "AUR" (built on this machine from the AUR's
// recipe, which takes longer), or "own" (Escapement's own recipe).
func origin(r *recipe.Recipe) string {
	switch {
	case r.Kind == recipe.KindBinary:
		return "ready"
	case r.Shell == "bash" && strings.Contains(r.Script, "makepkg"):
		return "AUR"
	}
	return "own"
}

// trimTo shortens s to n characters, with … if cut.
func trimTo(s string, n int) string {
	r := []rune(s)
	if len(r) <= n {
		return s
	}
	return string(r[:n-1]) + "…"
}
