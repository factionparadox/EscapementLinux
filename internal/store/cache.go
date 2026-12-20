package store

import (
	"archive/tar"
	"compress/gzip"
	"crypto/sha256"
	"encoding/hex"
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
// A cache can also be a folder ("/run/media/me/Backup/escapement", or
// file:///…): an archive (storage(archive = …)) is one, kept on a drive.
//
// Beside each entry is <entry name>.tar.gz.sha256, its SHA-256. When a
// cache has it, a download that doesn't match (a damaged drive, a broken
// transfer) is refused and the package is built or fetched another way.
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

// openCached opens a file of a cache: a web address, a folder path or a
// file:// address.
func openCached(url string) (io.ReadCloser, error) {
	if path, ok := localCache(url); ok {
		return os.Open(path)
	}
	resp, err := httpClient.Get(url)
	if err != nil {
		return nil, err
	}
	if resp.StatusCode != http.StatusOK {
		resp.Body.Close()
		return nil, fmt.Errorf("%s: %s", url, resp.Status)
	}
	return resp.Body, nil
}

// localCache says whether a cache address is a folder, and its path.
func localCache(url string) (string, bool) {
	if p, ok := strings.CutPrefix(url, "file://"); ok {
		return p, true
	}
	return url, strings.HasPrefix(url, "/")
}

// fetchEntry downloads and unpacks one cached entry into the store,
// checking it against the cache's SHA-256 for it when there is one.
func (s *Store) fetchEntry(url string, r recipe.Resolved) error {
	want := ""
	if sum, err := openCached(url + ".sha256"); err == nil {
		b, _ := io.ReadAll(io.LimitReader(sum, 200))
		sum.Close()
		if f := strings.Fields(string(b)); len(f) > 0 {
			want = f[0]
		}
	}
	body, err := openCached(url)
	if err != nil {
		return err
	}
	defer body.Close()
	tmp, err := s.TempDir("cache-" + r.Recipe.Name)
	if err != nil {
		return err
	}
	h := sha256.New()
	in := io.TeeReader(body, h)
	err = untarGz(in, tmp)
	if err == nil {
		_, err = io.Copy(io.Discard, in) // the rest, so all of it is hashed
	}
	if err == nil && want != "" && hex.EncodeToString(h.Sum(nil)) != want {
		err = fmt.Errorf("%s doesn't match its SHA-256: damaged, so not used", url)
	}
	if err != nil {
		_ = makeWritable(tmp)
		_ = os.RemoveAll(tmp)
		return err
	}
	return s.Commit(tmp, r.Name, Info{
		Name: r.Recipe.Name, Version: r.Recipe.Version, Hash: r.Hash, Kind: r.Recipe.Kind,
		From: "cache " + url, Made: time.Now().UTC(),
	})
}

// Export writes each store entry as <name>.tar.gz into dir, with its
// SHA-256 beside it, for publishing as a cache or keeping as an archive.
// Entries already there are skipped (an older one without its SHA-256
// gets it now). It returns how many it packed.
func (s *Store) Export(names []string, dir string) (int, error) {
	if err := os.MkdirAll(dir, 0o755); err != nil {
		return 0, err
	}
	packed := 0
	for _, name := range names {
		dst := filepath.Join(dir, name+".tar.gz")
		if _, err := os.Stat(dst); err == nil {
			if _, err := os.Stat(dst + ".sha256"); err != nil {
				if err := writeSum(dst); err != nil {
					return packed, err
				}
			}
			continue
		}
		if !s.Has(name) {
			continue // collected since: nothing to pack
		}
		s.Log("Packing %s", name)
		if err := tarGz(s.Path(name), dst); err != nil {
			return packed, fmt.Errorf("packing %s: %w", name, err)
		}
		if err := writeSum(dst); err != nil {
			return packed, err
		}
		packed++
	}
	return packed, nil
}

// writeSum writes path's SHA-256 beside it, as path.sha256 ("<hex>  <name>",
// the form sha256sum writes and checks).
func writeSum(path string) error {
	f, err := os.Open(path)
	if err != nil {
		return err
	}
	defer f.Close()
	h := sha256.New()
	if _, err := io.Copy(h, f); err != nil {
		return err
	}
	line := hex.EncodeToString(h.Sum(nil)) + "  " + filepath.Base(path) + "\n"
	return os.WriteFile(path+".sha256", []byte(line), 0o644)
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

// UnpackTarGz unpacks a packed store entry (as Export writes them) into
// dir: wind archive restore reads Escapement's own recipes out of one.
func UnpackTarGz(r io.Reader, dir string) error { return untarGz(r, dir) }

// untarGz unpacks a .tar.gz stream into dir, by the store's unpacking
// rules (see unpack.go).
func untarGz(r io.Reader, dir string) error {
	gz, err := gzip.NewReader(r)
	if err != nil {
		return err
	}
	return untar(gz, dir)
}
