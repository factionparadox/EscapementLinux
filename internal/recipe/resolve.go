package recipe

import (
	"fmt"
	"sort"
	"strings"
)

// Resolved is one package ready to be realised: its recipe, its hash and
// its store entry's directory name.
type Resolved struct {
	Recipe *Recipe
	Hash   string
	Name   string   // the store entry's directory name
	Use    []string // the USE flags on for this build
}

// Resolve takes the packages config.star asked for, adds every essential
// package and every dependency, and returns them all in build order: each
// package after everything it depends on, so building in this order always
// has a package's dependencies ready first.
func (s Set) Resolve(wanted []string) ([]Resolved, error) {
	return s.ResolveWith(wanted, nil)
}

// ResolveWith is Resolve with USE flags: use(name) says which flags
// config.star turned on for a package (nil means none). Only flags the
// recipe lists in flags = […] are passed on to its build.
func (s Set) ResolveWith(wanted []string, use func(pkg string) []string) ([]Resolved, error) {
	// Start from what was asked for plus the essentials, sorted so that the
	// order (and so any error message) is always the same.
	roots := append([]string(nil), wanted...)
	var essentials []string
	for name, r := range s {
		if r.Essential {
			essentials = append(essentials, name)
		}
	}
	sort.Strings(essentials)
	roots = append(roots, essentials...)

	const (
		unvisited = iota
		visiting
		done
	)
	state := map[string]int{}
	hashes := map[string]string{}
	var order []Resolved

	var visit func(name string, path []string) error
	visit = func(name string, path []string) error {
		switch state[name] {
		case done:
			return nil
		case visiting:
			return fmt.Errorf("packages depend on each other in a loop: %s → %s", strings.Join(path, " → "), name)
		}
		r, ok := s[name]
		if !ok {
			if len(path) == 0 {
				return fmt.Errorf("there is no recipe for package %q", name)
			}
			return fmt.Errorf("package %q needs %q, which has no recipe", path[len(path)-1], name)
		}
		state[name] = visiting
		for _, d := range r.Deps {
			if err := visit(d, append(path, name)); err != nil {
				return err
			}
		}
		state[name] = done
		// Dependencies are all done, so their hashes are known: this
		// package's hash can now include them.
		var on []string
		if use != nil {
			asked := map[string]bool{}
			for _, f := range use(name) {
				asked[f] = true
			}
			for _, f := range r.Flags {
				if asked[f] {
					on = append(on, f)
				}
			}
			sort.Strings(on)
		}
		h := r.Hash(hashes, on)
		hashes[name] = h
		order = append(order, Resolved{Recipe: r, Hash: h, Name: StoreName(r, h), Use: on})
		return nil
	}
	for _, name := range roots {
		if err := visit(name, nil); err != nil {
			return nil, err
		}
	}
	return order, nil
}
