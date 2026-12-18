package store

import (
	"crypto/sha256"
	"encoding/hex"
	"fmt"
	"io/fs"
	"os"
	"path/filepath"
	"regexp"
	"sort"
	"strings"
	"time"
)

// A profile is one generation's view of its packages: a single tree where
// every package's files appear together, as symlinks into the packages'
// own store entries. A generation's /usr points at its profile's usr, so
// /usr/bin holds exactly the programs that generation's config asked for.
//
// Profiles live in the store like packages, named by a hash of the entries
// they contain, so two generations with the same packages share one.

// harmlessClashes are files many packages install the same copy of, or
// that are indexes rebuilt from the others. When two packages both have
// one, the first is kept rather than refusing to build the profile.
var harmlessClashes = map[string]bool{
	"usr/share/info/dir":                       true, // the info index
	"usr/lib/charset.alias":                    true, // gnulib's locale table
	"usr/share/icons/hicolor/icon-theme.cache": true,
}

// profileFormat is the version of how profiles are made.
const profileFormat = "profile 3"

// ProfileName is the entry name of the profile holding the given entries,
// worked out without building it (for dry runs and diffs).
func ProfileName(entries []string) string {
	sorted := append([]string(nil), entries...)
	sort.Strings(sorted)
	// The way profiles are made is part of their name, so a change to it
	// (version 2: Python's interpreter copied, not linked; version 3:
	// Artix's name left out, upstream.go) makes new
	// profiles rather than finding old ones made the old way.
	h := sha256.Sum256([]byte(profileFormat + "\n" + strings.Join(sorted, "\n")))
	return hex.EncodeToString(h[:])[:32] + "-profile"
}

// Profile builds (or finds) the profile holding the given store entries and
// returns its entry name. Two packages providing the same file is an error
// naming both, since quietly picking one would make which program you get
// depend on the order packages happened to be listed in.
//
// Once the links are made, the caches that span packages are built inside
// it (see caches.go), and then each package's post_install hook runs.
// Problems there are reported through Log but don't stop the profile.
func (s *Store) Profile(entries []string, hooks []Hook) (string, error) {
	sorted := append([]string(nil), entries...)
	sort.Strings(sorted)
	name := ProfileName(sorted)
	if s.Has(name) || s.FromSeed(name) {
		return name, nil
	}

	tmp, err := s.TempDir("profile")
	if err != nil {
		return "", err
	}
	owner := map[string]string{} // path in the profile → entry that provides it

	for _, e := range sorted {
		root := s.Path(e)
		// Downloaded binary packages lose Artix's name (upstream.go).
		info, _ := s.ReadInfo(e)
		binary := info.Kind == "binary"
		err := filepath.WalkDir(root, func(p string, d fs.DirEntry, err error) error {
			if err != nil {
				return err
			}
			rel, _ := filepath.Rel(root, p)
			if rel == "." || rel == InfoFile {
				return nil
			}
			if binary && !d.IsDir() {
				to, comments, keep := upstreamRename(rel)
				if !keep {
					return nil
				}
				if to != rel || comments {
					if prev, ok := owner[to]; ok {
						return fmt.Errorf("both %s and %s provide /%s", prev, e, to)
					}
					owner[to] = e
					dst := filepath.Join(tmp, to)
					if comments {
						return copyRewritingComments(p, dst)
					}
					return os.Symlink(filepath.Join(s.LogicalPath(e), rel), dst)
				}
			}
			dst := filepath.Join(tmp, rel)
			// Directories are made for real, so several packages can put
			// files into the same one (usr/bin, usr/lib, …).
			if d.IsDir() {
				return os.MkdirAll(dst, 0o755)
			}
			if prev, ok := owner[rel]; ok {
				if harmlessClashes[rel] {
					return nil
				}
				return fmt.Errorf("both %s and %s provide /%s", prev, e, rel)
			}
			owner[rel] = e
			// python and python3 link to python3.N beside them: kept as
			// that same relative link, they reach the profile's copy.
			if d.Type()&fs.ModeSymlink != 0 && pythonLink.MatchString(rel) {
				if target, err := os.Readlink(p); err == nil && !filepath.IsAbs(target) {
					return os.Symlink(target, dst)
				}
			}
			if copiedIntoProfile(rel) {
				return copyFile(p, dst)
			}
			// Everything else becomes a link to the file in its package,
			// by its logical path, so the link is right on the running
			// system even if the store is mounted elsewhere now.
			return os.Symlink(filepath.Join(s.LogicalPath(e), rel), dst)
		})
		if err != nil {
			_ = os.RemoveAll(tmp)
			return "", err
		}
	}

	for _, w := range s.buildCaches(tmp, hooks) {
		s.Log("warning: %s", w)
	}

	info := Info{Name: "profile", Version: fmt.Sprint(len(sorted), " packages"), Kind: "profile", Deps: sorted, Made: time.Now().UTC()}
	if err := s.Commit(tmp, name, info); err != nil {
		return "", err
	}
	return name, nil
}

// BootFiles returns the kernel and initramfs images a profile has (any
// file in its boot/ directory), as full paths. The boot menu reads
// these from inside each generation's own /boot, so they are copied into
// the boot environment rather than linked: it can't follow a link out to
// /store when it looks at a generation before booting it.
func (s *Store) BootFiles(profile string) ([]string, error) {
	dir := filepath.Join(s.Path(profile), "boot")
	entries, err := os.ReadDir(dir)
	if os.IsNotExist(err) {
		return nil, nil
	}
	if err != nil {
		return nil, err
	}
	var out []string
	for _, e := range entries {
		if !e.IsDir() {
			// The kernel is a link to the file in its package, by logical
			// path: turn that into a path reachable now. The initramfs was
			// made in the profile itself, so it is a real file.
			p := filepath.Join(dir, e.Name())
			if target, err := os.Readlink(p); err == nil {
				p = s.physical(target)
			}
			out = append(out, p)
		}
	}
	sort.Strings(out)
	return out, nil
}

// pythonLink matches the names Python is run by (usr/bin/python,
// python3), links to the interpreter.
var pythonLink = regexp.MustCompile(`^usr/bin/python3?$`)

// pythonBinary matches Python's interpreter (usr/bin/python3.14).
var pythonBinary = regexp.MustCompile(`^usr/bin/python3\.[0-9]+$`)

// copiedIntoProfile reports whether a file is copied into a profile rather
// than linked. Python finds its library folder (and so every package's
// modules, in lib/python3.N/site-packages) from where its executable
// really is: through a link it would find python's own store entry and
// none of the other packages' modules. A copy in the profile finds the
// profile's merged folder. It's a small program; the interpreter itself is
// libpython, which stays a link.
func copiedIntoProfile(rel string) bool { return pythonBinary.MatchString(rel) }

// copyFile copies a file with its permissions.
func copyFile(from, to string) error {
	data, err := os.ReadFile(from)
	if err != nil {
		return err
	}
	st, err := os.Stat(from)
	if err != nil {
		return err
	}
	return os.WriteFile(to, data, st.Mode().Perm())
}
