package store

// links.go: links between store entries, and the ones that lead nowhere.
//
// A profile is made of links into the packages it holds. Packages
// themselves should hold none: a link from one package into another's
// entry breaks as soon as the other isn't there. That's how the first
// installs from the live image failed. Escapement's kernel package was
// made with cp -a from its build root, where every file is a link, so it
// held only links into kernel-build, a package that's only for building
// and is never on the image: no Wi-Fi driver, and no FAT driver to mount
// the boot partition with.
//
// So a build's links into the store are replaced by the files they lead to
// (copyBorrowed), and BrokenLinks finds any that lead nowhere, which wind
// iso checks before packing an image and the installer checks before it
// touches the disk.

import (
	"fmt"
	"io"
	"io/fs"
	"os"
	"path/filepath"
	"strings"
)

// logicalRoot is where links say the store is.
func (s *Store) logicalRoot() string {
	if s.Logical != "" {
		return s.Logical
	}
	return s.Root
}

// copyBorrowed replaces every link in dir (a finished build) that leads
// into the store with a copy of what it leads to, and says how many. Links
// within the package, or to paths of the running system, are left alone.
func (s *Store) copyBorrowed(dir string) (int, error) {
	prefix := s.logicalRoot() + "/"
	n := 0
	err := filepath.WalkDir(dir, func(p string, d fs.DirEntry, err error) error {
		if err != nil || d.Type()&fs.ModeSymlink == 0 {
			return err
		}
		// Follow store links to the end: a link in one package may lead
		// to a link in another.
		at, moved := p, false
		for hops := 0; ; hops++ {
			target, err := os.Readlink(at)
			if err != nil {
				break // not a link: the end
			}
			switch {
			case strings.HasPrefix(target, prefix):
				at, moved = s.physical(target), true
			case moved && !filepath.IsAbs(target):
				at = filepath.Join(filepath.Dir(at), target)
			default:
				if moved {
					return fmt.Errorf("%s leads out of the store, to %s", p, target)
				}
				return nil // not into the store: the package's own business
			}
			if hops > 40 {
				return fmt.Errorf("%s is a link that goes round in circles", p)
			}
		}
		if !moved {
			return nil
		}
		fi, err := os.Lstat(at)
		if err != nil {
			return fmt.Errorf("%s leads to %s, which isn't there", p, at)
		}
		if !fi.Mode().IsRegular() {
			return fmt.Errorf("%s leads to %s, which isn't a file: the package would depend on another's folder", p, at)
		}
		if err := os.Remove(p); err != nil {
			return err
		}
		n++
		return copyWhole(at, p, fi)
	})
	return n, err
}

// copyWhole copies a file with its permissions and time.
func copyWhole(from, to string, fi os.FileInfo) error {
	in, err := os.Open(from)
	if err != nil {
		return err
	}
	defer in.Close()
	out, err := os.OpenFile(to, os.O_CREATE|os.O_EXCL|os.O_WRONLY, fi.Mode().Perm()|0o200)
	if err != nil {
		return err
	}
	if _, err := io.Copy(out, in); err != nil {
		out.Close()
		return err
	}
	if err := out.Close(); err != nil {
		return err
	}
	if err := os.Chmod(to, fi.Mode().Perm()); err != nil {
		return err
	}
	return os.Chtimes(to, fi.ModTime(), fi.ModTime())
}

// BrokenLinks looks through a store at root, whose links call it logical
// (/store), for links into the store that lead nowhere. Each is given as
// "path → target". A whole store has none.
func BrokenLinks(root, logical string) ([]string, error) {
	prefix := strings.TrimSuffix(logical, "/") + "/"
	var broken []string
	err := filepath.WalkDir(root, func(p string, d fs.DirEntry, err error) error {
		if err != nil {
			return err
		}
		// The store's own workings (.tmp, .logs, .roots) aren't packages.
		if d.IsDir() && filepath.Dir(p) == filepath.Clean(root) && strings.HasPrefix(d.Name(), ".") {
			return filepath.SkipDir
		}
		if d.Type()&fs.ModeSymlink == 0 {
			return nil
		}
		target, err := os.Readlink(p)
		if err != nil {
			return err
		}
		rel, into := strings.CutPrefix(target, prefix)
		if !into {
			return nil
		}
		if _, err := os.Lstat(filepath.Join(root, rel)); err != nil {
			name, _ := filepath.Rel(root, p)
			broken = append(broken, name+" → "+target)
		}
		return nil
	})
	return broken, err
}
