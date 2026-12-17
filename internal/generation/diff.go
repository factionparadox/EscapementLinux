package generation

import (
	"fmt"
	"slices"
	"sort"
	"strings"
)

// Change is one file that differs between two generations.
type Change struct {
	Path string
	Kind string // "added", "removed" or "changed"
	// Lines shows the change: unchanged context is left out, removed lines
	// start with "- ", added lines with "+ ". Secret files get a single
	// line saying they changed, with no contents.
	Lines []string
}

// Diff lists what changed from old to new, in path order.
func Diff(old, new Tree) []Change {
	paths := map[string]bool{}
	for p := range old {
		paths[p] = true
	}
	for p := range new {
		paths[p] = true
	}
	delete(paths, ManifestPath) // always differs (time, hash); not a real change

	var sorted []string
	for p := range paths {
		sorted = append(sorted, p)
	}
	sort.Strings(sorted)

	var out []Change
	for _, p := range sorted {
		o, inOld := old[p]
		n, inNew := new[p]
		switch {
		case !inOld:
			out = append(out, Change{Path: p, Kind: "added", Lines: show(n, "+ ")})
		case !inNew:
			out = append(out, Change{Path: p, Kind: "removed", Lines: show(o, "- ")})
		case o.Link != n.Link || o.CopyFrom != n.CopyFrom || o.Contents != n.Contents || o.Mode != n.Mode:
			c := Change{Path: p, Kind: "changed"}
			switch {
			case o.Secret || n.Secret:
				c.Lines = []string{"  (contents hidden)"}
			case o.Link != "" || n.Link != "":
				c.Lines = []string{"- → " + o.Link, "+ → " + n.Link}
			case o.CopyFrom != "" || n.CopyFrom != "":
				c.Lines = []string{"- copy of " + o.CopyFrom, "+ copy of " + n.CopyFrom}
			default:
				c.Lines = lineDiff(o.Contents, n.Contents)
			}
			if o.Mode != n.Mode {
				c.Lines = append(c.Lines, fmt.Sprintf("  mode %o → %o", o.Mode, n.Mode))
			}
			out = append(out, c)
		}
	}
	return out
}

// show lists a whole file's lines with a prefix, for added or removed
// files (or just its link target, or nothing for a secret file).
func show(f File, prefix string) []string {
	switch {
	case f.Secret:
		return []string{"  (contents hidden)"}
	case f.Link != "":
		return []string{prefix + "→ " + f.Link}
	case f.CopyFrom != "":
		return []string{prefix + "copy of " + f.CopyFrom}
	}
	var out []string
	for _, l := range splitLines(f.Contents) {
		out = append(out, prefix+l)
	}
	return out
}

// lineDiff compares two texts line by line and returns only the lines that
// were removed ("- ") or added ("+ "), in order. It uses the classic
// longest-common-subsequence table, which is quadratic but more than fast
// enough for config files of a few hundred lines.
func lineDiff(a, b string) []string {
	x, y := splitLines(a), splitLines(b)
	// lcs[i][j] is the length of the longest common subsequence of x[i:]
	// and y[j:]. Filled from the end backwards.
	lcs := make([][]int, len(x)+1)
	for i := range lcs {
		lcs[i] = make([]int, len(y)+1)
	}
	for i := len(x) - 1; i >= 0; i-- {
		for j := len(y) - 1; j >= 0; j-- {
			if x[i] == y[j] {
				lcs[i][j] = lcs[i+1][j+1] + 1
			} else {
				lcs[i][j] = max(lcs[i+1][j], lcs[i][j+1])
			}
		}
	}
	// Walk the table from the start: equal lines are skipped, and at each
	// difference take whichever side keeps the longest common run.
	var out []string
	i, j := 0, 0
	for i < len(x) && j < len(y) {
		switch {
		case x[i] == y[j]:
			i++
			j++
		case lcs[i+1][j] >= lcs[i][j+1]:
			out = append(out, "- "+x[i])
			i++
		default:
			out = append(out, "+ "+y[j])
			j++
		}
	}
	for ; i < len(x); i++ {
		out = append(out, "- "+x[i])
	}
	for ; j < len(y); j++ {
		out = append(out, "+ "+y[j])
	}
	return out
}

// splitLines splits text into lines without a trailing empty one.
func splitLines(s string) []string {
	return strings.Split(strings.TrimSuffix(s, "\n"), "\n")
}

// PackageChanges lists packages added and removed between two generations,
// for the one-line summary each generation carries.
func PackageChanges(old, new []string) (added, removed []string) {
	for _, p := range new {
		if !slices.Contains(old, p) {
			added = append(added, p)
		}
	}
	for _, p := range old {
		if !slices.Contains(new, p) {
			removed = append(removed, p)
		}
	}
	return added, removed
}

// Summary is a one-line description of a generation compared with the one
// before it, e.g. "+steam, −vesktop, 3 files changed". It is stored on the
// boot environment so the boot menu and `wind list` can show it.
func Summary(changes []Change, oldPkgs, newPkgs []string) string {
	added, removed := PackageChanges(oldPkgs, newPkgs)
	var parts []string
	for _, p := range added {
		parts = append(parts, "+"+p)
	}
	for _, p := range removed {
		parts = append(parts, "−"+p)
	}
	switch n := len(changes); {
	case n == 1:
		parts = append(parts, "1 file changed")
	case n > 1:
		parts = append(parts, fmt.Sprintf("%d files changed", n))
	}
	if len(parts) == 0 {
		return "no changes"
	}
	return strings.Join(parts, ", ")
}
