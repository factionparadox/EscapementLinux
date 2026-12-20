package recipe

// systemd.go: leaving out everything that needs systemd.
//
// Escapement runs no systemd, but some packages from Arch and Chaotic-AUR
// were built for it. Two recipes let them run: systemd-libs (systemd's
// library alone, cut down) and systemd-compat (its commands, answered by
// lark-init); lib32-systemd is the 32-bit library. For anyone who wants
// no systemd code on the machine at all, system(systemd_free = True) in
// config.star leaves those out, and with them every package that needs
// them, however indirectly. What's left needs nothing of systemd's.

import (
	"fmt"
	"sort"
	"strings"
)

// SystemdRecipes are the recipes that bring systemd's code: its library
// and the stand-in for its commands.
var SystemdRecipes = []string{"systemd-libs", "lib32-systemd", "systemd-compat"}

// WithoutSystemd is the set less every recipe that needs systemd's code:
// SystemdRecipes, and every recipe needing one (to run, or to build), and
// every recipe needing one of those, and so on. why says, for each left
// out, the chain that leads to systemd ("vesktop → electron → systemd-libs").
// An essential recipe can't be left out: if one needs systemd, that's an
// error, since no generation could be made.
func (s Set) WithoutSystemd() (kept Set, why map[string]string, err error) {
	// Who needs whom, turned round: for each recipe, those that need it.
	neededBy := map[string][]string{}
	for name, r := range s {
		for _, n := range append(append([]string(nil), r.Needs...), r.Deps...) {
			neededBy[n] = append(neededBy[n], name)
		}
	}
	why = map[string]string{}
	var queue []string
	for _, n := range SystemdRecipes {
		if _, ok := s[n]; ok {
			why[n] = n
			queue = append(queue, n)
		}
	}
	// Outwards from systemd's own, breadth first, so each chain is the
	// shortest.
	for len(queue) > 0 {
		n := queue[0]
		queue = queue[1:]
		users := neededBy[n]
		sort.Strings(users)
		for _, u := range users {
			if _, done := why[u]; done {
				continue
			}
			why[u] = u + " → " + why[n]
			queue = append(queue, u)
		}
	}
	kept = Set{}
	var essential []string
	for name, r := range s {
		if _, out := why[name]; !out {
			kept[name] = r
		} else if r.Essential {
			essential = append(essential, why[name])
		}
	}
	if len(essential) > 0 {
		sort.Strings(essential)
		return nil, nil, fmt.Errorf("these are in every generation, but need systemd: %s", strings.Join(essential, "; "))
	}
	return kept, why, nil
}
