package store

import (
	"crypto/sha256"
	"encoding/hex"
	"errors"
	"fmt"
	"io"
	"net/http"
	"os"
	"path"
	"path/filepath"
	"strings"
	"time"
)

// httpClient is used for every download. The timeout is per connection
// stage rather than for the whole transfer, so a slow but working download
// of a large archive isn't cut off.
var httpClient = &http.Client{
	Transport: &http.Transport{
		Proxy:                 http.ProxyFromEnvironment,
		TLSHandshakeTimeout:   30 * time.Second,
		ResponseHeaderTimeout: 60 * time.Second,
	},
}

// Fetch makes sure the archive at url, with checksum sha, is in the
// download cache, and returns its path there. Downloads are checked against
// the checksum before they're kept; one that doesn't match is deleted and
// refused, whatever the server says.
func (s *Store) Fetch(url, sha string) (string, error) {
	dst := filepath.Join(s.Root, ".downloads", sha)
	if _, err := os.Stat(dst); err == nil {
		return dst, nil // already have it, and it was checked on the way in
	}
	// The file's name is what's worth showing; where it came from only
	// matters if it fails, and the error says.
	s.Log("Downloading %s", path.Base(url))
	got, tmp, err := download(url, filepath.Join(s.Root, ".tmp"))
	if err != nil {
		return "", err
	}
	if got != sha {
		os.Remove(tmp)
		return "", fmt.Errorf("%s: checksum doesn't match the recipe\n  expected %s\n  got      %s", url, sha, got)
	}
	if err := os.Rename(tmp, dst); err != nil {
		os.Remove(tmp)
		return "", err
	}
	return dst, nil
}

// FetchAny is Fetch trying each URL in turn until one works: the recipe's
// own, then its mirrors. A wrong checksum is not tried elsewhere: it means
// the recipe and the file disagree, not that the server is down.
func (s *Store) FetchAny(urls []string, sha string) (string, error) {
	var errs []string
	for _, u := range urls {
		path, err := s.Fetch(u, sha)
		if err == nil {
			return path, nil
		}
		if strings.Contains(err.Error(), "checksum doesn't match") {
			return "", err
		}
		errs = append(errs, err.Error())
	}
	return "", errors.New(strings.Join(errs, "; "))
}

// download saves url into a new file in dir and returns its SHA-256 and
// path. The hash is worked out while the bytes arrive, so a large archive
// is only read once.
func download(url, dir string) (sum, path string, err error) {
	resp, err := httpClient.Get(url)
	if err != nil {
		return "", "", err
	}
	defer resp.Body.Close()
	if resp.StatusCode != http.StatusOK {
		return "", "", fmt.Errorf("%s: %s", url, resp.Status)
	}
	f, err := os.CreateTemp(dir, "download-")
	if err != nil {
		return "", "", err
	}
	h := sha256.New()
	_, err = io.Copy(io.MultiWriter(f, h), resp.Body)
	if cerr := f.Close(); err == nil {
		err = cerr
	}
	if err != nil {
		os.Remove(f.Name())
		return "", "", fmt.Errorf("%s: %w", url, err)
	}
	return hex.EncodeToString(h.Sum(nil)), f.Name(), nil
}

// HashURL downloads url and returns its SHA-256, for writing recipes:
// `wind hash URL` prints what goes in a recipe's sha256 field. The file is
// thrown away afterwards.
func HashURL(url string) (string, error) {
	sum, path, err := download(url, os.TempDir())
	if err != nil {
		return "", err
	}
	os.Remove(path)
	return sum, nil
}
