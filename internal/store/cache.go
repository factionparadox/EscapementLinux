package store

import (
	"archive/tar"
	"compress/gzip"
	"fmt"
	"io"
	"io/fs"
	"net/http"
	"os"
	"path/filepath"
	"strings"
	"time"

	"github.com/factionparadox/EscapementLinux/internal/recipe"
)

// A binary cache is a plain web directory of store entries, each packed as
// <entry name>.tar.gz. Because an entry's name contains the hash of the
// recipe that made it, fetching <name>.tar.gz gets exactly what building
// that recipe would have made, so the cache can be used instead of
// building, and anyone with the same recipes gets the same packages.
//
// Publishing one needs nothing but files: `wind cache export DIR` writes
// the entries a generation uses into DIR, ready to upload anywhere that
// serves files (a GitHub release, a web server, a USB stick).
//
// Caches are trusted: whatever a listed cache serves under a name is
// installed as that package. Only list caches you control or trust.

// FromCache tries each cache in turn for a prebuilt copy of r, and puts the
// first one found into the store. It reports whether it found one. A cache
// that is down or doesn't have the entry is simply skipped.
func (s *Store) FromCache(r recipe.Resolved) bool {
	for _, base := range s.Caches {
		url := strings.TrimSuffix(base, "/") + "/" + r.Name + ".tar.gz"
		if err := s.fetchEntry(url, r); err == nil {
			s.Log("Fetched %s %s from %s", r.Recipe.Name, r.Recipe.Version, base)
			return true
		}
	}
	return false
}

// fetchEntry downloads and unpacks one cached entry into the store.
func (s *Store) fetchEntry(url string, r recipe.Resolved) error {
	resp, err := httpClient.Get(url)
	if err != nil {
		return err
	}
	defer resp.Body.Close()
	if resp.StatusCode != http.StatusOK {
		return fmt.Errorf("%s: %s", url, resp.Status)
	}
	tmp, err := s.TempDir("cache-" + r.Recipe.Name)
	if err != nil {
		return err
	}
	if err := untarGz(resp.Body, tmp); err != nil {
		_ = makeWritable(tmp)
		_ = os.RemoveAll(tmp)
		return err
	}
	return s.Commit(tmp, r.Name, Info{
		Name: r.Recipe.Name, Version: r.Recipe.Version, Hash: r.Hash, Kind: r.Recipe.Kind,
		From: "cache " + url, Made: time.Now().UTC(),
	})
}

// Export writes each store entry as <name>.tar.gz into dir, for publishing
// as a cache. Entries already exported are skipped.
func (s *Store) Export(names []string, dir string) error {
	if err := os.MkdirAll(dir, 0o755); err != nil {
		return err
	}
	for _, name := range names {
		dst := filepath.Join(dir, name+".tar.gz")
		if _, err := os.Stat(dst); err == nil {
			continue
		}
		s.Log("Packing %s", name)
		if err := tarGz(s.Path(name), dst); err != nil {
			return fmt.Errorf("packing %s: %w", name, err)
		}
	}
	return nil
}

// tarGz packs the contents of src (not src itself) into a .tar.gz at dst.
// Owners are written as 0 (root), since store entries belong to the
// system, not to whoever happened to build them.
func tarGz(src, dst string) error {
	f, err := os.Create(dst + ".new")
	if err != nil {
		return err
	}
	gz := gzip.NewWriter(f)
	tw := tar.NewWriter(gz)
	err = filepath.WalkDir(src, func(p string, d fs.DirEntry, err error) error {
		if err != nil {
			return err
		}
		rel, _ := filepath.Rel(src, p)
		if rel == "." || rel == InfoFile {
			return nil // the info file is rewritten by whoever unpacks it
		}
		info, err := d.Info()
		if err != nil {
			return err
		}
		link := ""
		if info.Mode()&fs.ModeSymlink != 0 {
			if link, err = os.Readlink(p); err != nil {
				return err
			}
		}
		hdr, err := tar.FileInfoHeader(info, link)
		if err != nil {
			return err
		}
		hdr.Name = rel
		hdr.Uid, hdr.Gid, hdr.Uname, hdr.Gname = 0, 0, "", ""
		if err := tw.WriteHeader(hdr); err != nil {
			return err
		}
		if info.Mode().IsRegular() {
			in, err := os.Open(p)
			if err != nil {
				return err
			}
			_, err = io.Copy(tw, in)
			in.Close()
			return err
		}
		return nil
	})
	for _, c := range []io.Closer{tw, gz, f} {
		if cerr := c.Close(); err == nil {
			err = cerr
		}
	}
	if err != nil {
		os.Remove(dst + ".new")
		return err
	}
	return os.Rename(dst+".new", dst)
}

// untarGz unpacks a .tar.gz stream into dir, by the store's unpacking
// rules (see unpack.go).
func untarGz(r io.Reader, dir string) error {
	gz, err := gzip.NewReader(r)
	if err != nil {
		return err
	}
	return untar(gz, dir)
}
