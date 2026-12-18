// Package store keeps built packages in /store, one read-only directory per
// package, named by the hash of its recipe.
//
// Nothing in the store is ever changed after it is made. A new version of a
// package is a new directory beside the old one, so every generation keeps
// exactly the packages it was built with, and going back to an old
// generation needs nothing rebuilt. Entries nobody uses any more are
// removed by garbage collection.
//
// Layout:
//
//	/store/<hash>-<name>-<version>/   one package (its files under usr/, boot/…)
//	/store/<hash>-profile/            one generation's merged view of its packages
//	/store/.downloads/<sha256>        downloaded archives, kept for rebuilds
//	/store/.roots/gen-<N>             the store entries generation N uses
//	/store/.tmp/                      half-made entries; cleared on every run
//
// Files:
//
//	store.go    paths, and putting a finished entry into the store
//	fetch.go    downloading archives and checking their checksums
//	build.go    building a package from its recipe
//	profile.go  merging a generation's packages into one profile
//	cache.go    fetching and publishing prebuilt entries
//	gc.go       removing entries no generation uses
package store

import (
	"encoding/json"
	"io/fs"
	"os"
	"path/filepath"
	"strings"
	"time"
)

// Store is a package store rooted at a directory, normally /store.
type Store struct {
	// Root is where the store is on this machine right now. During an
	// install that is /mnt/store; on a running system it is /store.
	Root string
	// Logical is where the store will be when the system it belongs to is
	// running, always /store in practice. Links a profile makes into the
	// store point here, not at Root, so they still work after the install
	// when /mnt/store has become /store. Empty means the same as Root.
	Logical string
	// Caches are base URLs of binary caches to try before building.
	Caches []string
	// Log receives progress lines for the person: what is being fetched or
	// built. Build output itself goes to a log file per package.
	Log func(format string, args ...any)
	// Progress, if set, is told every second while a package builds: how
	// long it has taken so far, and the last line of its log, so a build
	// that takes an hour (the kernel) doesn't look stuck. It's told once
	// more with a zero duration when the build ends, to clear the line.
	Progress func(elapsed time.Duration, last string)

	// Seeds are other stores (the live image's /store) whose entries are
	// copied rather than downloaded or built. An entry's name is its hash,
	// so a seed's copy is exactly what this store would have made.
	Seeds []string

	// OutsideBuildRoot lets recipes that want a build root (PKGBUILDs)
	// build without one. Only the tests set it, for recipes known to stay
	// inside $OUT.
	OutsideBuildRoot bool
}

// staleAfter is how old a scratch directory in .tmp must be before Open
// treats it as left over from a run that stopped part-way. Builds can run
// for hours, and another wind command (a gc, a second switch) may open the
// store while one is in progress, so only clearly abandoned scratch is
// removed, never anything that might still be in use.
const staleAfter = 48 * time.Hour

// Open returns the store at root, making its housekeeping directories if
// they don't exist and clearing scratch left behind by runs that stopped
// part-way. Commands that only look at the store (previews, diffs) don't
// call Open at all; they read entries directly.
func Open(root string) (*Store, error) {
	for _, d := range []string{".downloads", ".roots", ".logs", ".tmp"} {
		if err := os.MkdirAll(filepath.Join(root, d), 0o755); err != nil {
			return nil, err
		}
	}
	tmp := filepath.Join(root, ".tmp")
	if entries, err := os.ReadDir(tmp); err == nil {
		for _, e := range entries {
			info, err := e.Info()
			if err == nil && time.Since(info.ModTime()) > staleAfter {
				p := filepath.Join(tmp, e.Name())
				_ = makeWritable(p)
				_ = os.RemoveAll(p)
			}
		}
	}
	return &Store{Root: root, Log: func(string, ...any) {}}, nil
}

// Path returns the full path of a store entry by its directory name, as
// reachable on this machine now.
func (s *Store) Path(name string) string { return filepath.Join(s.Root, name) }

// LogicalPath is where an entry will be once its system is running.
func (s *Store) LogicalPath(name string) string {
	if s.Logical == "" {
		return s.Path(name)
	}
	return filepath.Join(s.Logical, name)
}

// Physical turns a logical store path (/store/…) into one reachable now.
func (s *Store) Physical(p string) string { return s.physical(p) }

// physical turns a logical store path back into one reachable now.
func (s *Store) physical(p string) string {
	if s.Logical != "" && (p == s.Logical || strings.HasPrefix(p, s.Logical+"/")) {
		return s.Root + strings.TrimPrefix(p, s.Logical)
	}
	return p
}

// Has reports whether an entry is already in the store.
func (s *Store) Has(name string) bool {
	_, err := os.Stat(s.Path(name))
	return err == nil
}

// TempDir makes a fresh directory to build an entry in. It lives inside
// the store's own filesystem, so the finished entry can be moved into place
// with a rename instead of a copy.
func (s *Store) TempDir(prefix string) (string, error) {
	return os.MkdirTemp(filepath.Join(s.Root, ".tmp"), prefix+"-")
}

// Info is written into every entry as .escapement.json, recording what it
// is and how it was made, for people and for `wind` to read later.
type Info struct {
	Name    string    `json:"name"`
	Version string    `json:"version"`
	Hash    string    `json:"hash"`
	Kind    string    `json:"kind"`
	From    string    `json:"from"` // URL, directory, or "cache <url>"
	Deps    []string  `json:"deps,omitempty"`
	Made    time.Time `json:"made"`
}

// InfoFile is the name of the record inside each entry.
const InfoFile = ".escapement.json"

// Commit moves a finished directory into the store as name, writing its
// Info and making everything in it read-only. The rename is atomic: an
// entry is either completely in the store or not there at all.
func (s *Store) Commit(dir, name string, info Info) error {
	b, _ := json.MarshalIndent(info, "", "  ")
	if err := os.WriteFile(filepath.Join(dir, InfoFile), append(b, '\n'), 0o644); err != nil {
		return err
	}
	if err := makeReadOnly(dir); err != nil {
		return err
	}
	dst := s.Path(name)
	if s.Has(name) {
		// Someone (another run, or the cache) made it meanwhile. Both are
		// built from the same recipe, so keep the one already there.
		_ = makeWritable(dir)
		return os.RemoveAll(dir)
	}
	// The entry's own folder was made by os.MkdirTemp, which makes it
	// private (0700): everyone must be able to reach the programs inside,
	// not just root. It stays writable by root for the rename to work on
	// some filesystems; its contents are already read-only.
	if err := os.Chmod(dir, 0o755); err != nil {
		return err
	}
	return os.Rename(dir, dst)
}

// ReadInfo reads an entry's record.
func (s *Store) ReadInfo(name string) (Info, error) {
	var info Info
	b, err := os.ReadFile(filepath.Join(s.Path(name), InfoFile))
	if err != nil {
		return info, err
	}
	err = json.Unmarshal(b, &info)
	return info, err
}

// makeReadOnly removes every write bit under dir (but not dir itself).
// It is a guard against accidents, not a security boundary: root can still
// write, but nothing will change an entry without meaning to.
func makeReadOnly(dir string) error {
	return filepath.WalkDir(dir, func(p string, d fs.DirEntry, err error) error {
		if err != nil || p == dir || d.Type()&fs.ModeSymlink != 0 {
			return err
		}
		info, err := d.Info()
		if err != nil {
			return err
		}
		return os.Chmod(p, info.Mode().Perm()&^0o222|info.Mode()&(fs.ModeSetuid|fs.ModeSetgid|fs.ModeSticky))
	})
}

// makeWritable gives the owner write permission back throughout dir, so it
// can be deleted. Directories are done before their contents (WalkDir
// visits a directory first), which is what makes their contents removable.
func makeWritable(dir string) error {
	return filepath.WalkDir(dir, func(p string, d fs.DirEntry, err error) error {
		if err != nil {
			return nil // missing or unreadable: nothing to fix
		}
		if d.Type()&fs.ModeSymlink != 0 {
			return nil
		}
		info, err := d.Info()
		if err != nil {
			return nil
		}
		_ = os.Chmod(p, info.Mode().Perm()|0o200)
		return nil
	})
}

// Remove deletes an entry from the store. Only garbage collection calls it.
func (s *Store) Remove(name string) error {
	p := s.Path(name)
	if err := makeWritable(p); err != nil {
		return err
	}
	return os.RemoveAll(p)
}
