package recipe

import (
	"sort"
	"testing"
)

// TestShippedRecipes loads every recipe in the repository's recipes/
// folder (the ones translated from Platinum included, pending/ excluded)
// and resolves all of them together. That catches a recipe that doesn't
// load, a dependency on a package nobody provides, and dependency loops.
func TestShippedRecipes(t *testing.T) {
	set, err := LoadDirs("../../recipes")
	if err != nil {
		t.Fatal(err)
	}
	var names []string
	for n := range set {
		names = append(names, n)
	}
	sort.Strings(names)
	order, err := set.Resolve(names)
	if err != nil {
		t.Fatal(err)
	}
	if len(order) != len(names) {
		t.Fatalf("resolved %d packages from %d recipes", len(order), len(names))
	}
	t.Logf("%d recipes load and resolve", len(names))
}
