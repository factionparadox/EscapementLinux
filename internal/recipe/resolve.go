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
	Name   string // the store entry's directory name
}

// Resolve takes the packages config.star asked for, adds every essential
// package and every dependency, and returns them all in build order: each
// package after everything it depends on, so building in this order always
// has a package's dependencies ready first.
func (s Set) Resolve(wanted []string) ([]Resolved, error) {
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
		h := r.Hash(hashes)
		hashes[name] = h
		order = append(order, Resolved{Recipe: r, Hash: h, Name: StoreName(r, h)})
		return nil
	}
	for _, name := range roots {
		if err := visit(name, nil); err != nil {
			return nil, err
		}
	}
	return order, nil
}
