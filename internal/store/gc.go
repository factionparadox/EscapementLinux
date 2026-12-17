package store

import (
	"fmt"
	"io/fs"
	"os"
	"path/filepath"
	"sort"
	"strings"
)

// Roots: every generation records which store entries it uses in
// /store/.roots/gen-<N>, one name per line. An entry listed in any root is
// in use and is never removed. wind writes a generation's root when it makes
// the generation, and deletes it when the generation is forgotten.

// WriteRoot records the store entries generation n uses.
func (s *Store) WriteRoot(n int, entries []string) error {
	sorted := append([]string(nil), entries...)
	sort.Strings(sorted)
	path := filepath.Join(s.Root, ".roots", fmt.Sprintf("gen-%d", n))
	tmp := path + ".new"
	if err := os.WriteFile(tmp, []byte(strings.Join(sorted, "\n")+"\n"), 0o644); err != nil {
		return err
	}
	return os.Rename(tmp, path)
}

// RemoveRoot forgets generation n's root, letting its entries be collected
// if no other generation uses them.
func (s *Store) RemoveRoot(n int) error {
	err := os.Remove(filepath.Join(s.Root, ".roots", fmt.Sprintf("gen-%d", n)))
	if os.IsNotExist(err) {
		return nil
	}
	return err
}

// inUse returns every entry named in any root.
func (s *Store) inUse() (map[string]bool, error) {
	files, err := filepath.Glob(filepath.Join(s.Root, ".roots", "gen-*"))
	if err != nil {
		return nil, err
	}
	used := map[string]bool{}
	for _, f := range files {
		if strings.HasSuffix(f, ".new") {
			continue
		}
		b, err := os.ReadFile(f)
		if err != nil {
			return nil, err
		}
		for _, line := range strings.Split(string(b), "\n") {
			if line = strings.TrimSpace(line); line != "" {
				used[line] = true
			}
		}
	}
	return used, nil
}

// Garbage is a store entry no generation uses, and its size.
type Garbage struct {
	Name  string
	Bytes int64
}

// Unused lists store entries that no generation's root mentions. It finds;
// it doesn't remove: Collect does that, so `wind gc --dry-run` can show the
// list first.
func (s *Store) Unused() ([]Garbage, error) {
	used, err := s.inUse()
	if err != nil {
		return nil, err
	}
	// With no roots at all, every entry would look unused. That only
	// happens on a broken or half-installed system, where deleting the
	// whole store is the worst possible response, so refuse.
	if len(used) == 0 {
		return nil, fmt.Errorf("no generation roots found in %s/.roots; not collecting anything", s.Root)
	}
	entries, err := os.ReadDir(s.Root)
	if err != nil {
		return nil, err
	}
	var out []Garbage
	for _, e := range entries {
		// Dot-directories are the store's own housekeeping.
		if !e.IsDir() || strings.HasPrefix(e.Name(), ".") || used[e.Name()] {
			continue
		}
		out = append(out, Garbage{Name: e.Name(), Bytes: dirSize(s.Path(e.Name()))})
	}
	return out, nil
}

// Collect removes the given unused entries.
func (s *Store) Collect(garbage []Garbage) error {
	for _, g := range garbage {
		if err := s.Remove(g.Name); err != nil {
			return fmt.Errorf("removing %s: %w", g.Name, err)
		}
	}
	return nil
}

// dirSize adds up the sizes of the regular files under dir.
func dirSize(dir string) int64 {
	var n int64
	_ = filepath.WalkDir(dir, func(p string, d fs.DirEntry, err error) error {
		if err == nil && d.Type().IsRegular() {
			if info, err := d.Info(); err == nil {
				n += info.Size()
			}
		}
		return nil
	})
	return n
}
