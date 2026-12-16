// Package generation turns a Config into the files of one generation, and
// compares generations with each other.
//
// A generation's boot environment is small: it holds /etc (everything
// config.star decides) and the bare directories a Linux root needs. Programs
// live in the shared package store, which every generation points into.
//
// Rendering is pure: the same config always gives byte-for-byte the same
// files, so two generations can be compared, and "nothing changed" can be
// detected by comparing hashes.
//
// Files:
//
//	tree.go    the Tree type, hashing, writing a tree to disk, reading one back
//	render.go  Config → Tree: hostname, users, services, desktop settings…
//	accounts.go  passwd, group and shadow
//	diff.go    what changed between two trees, in readable lines
package generation

import (
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"io/fs"
	"os"
	"path/filepath"
	"sort"
	"strings"
)

// File is one file (or symlink) in a generation.
type File struct {
	Contents string `json:"-"`
	Mode     uint32 `json:"mode"`
	// Link, when set, makes this a symlink pointing at Link, and Contents
	// is ignored.
	Link string `json:"link,omitempty"`
	// Secret files (like /etc/shadow) never have their contents printed,
	// not even in a diff.
	Secret bool `json:"secret,omitempty"`
}

// Tree is every file a generation manages, keyed by path relative to the
// root without a leading slash, e.g. "etc/hostname".
type Tree map[string]File

// ManifestPath is where each generation records what it is. It is written
// last, and it is how a later sys knows which files a generation manages
// (so it never touches a file it didn't make).
const ManifestPath = "etc/escapement/generation.json"

// Manifest describes a generation. It is stored at ManifestPath inside the
// generation itself.
type Manifest struct {
	Generation int      `json:"generation"`
	Created    string   `json:"created"` // RFC 3339, UTC
	Hash       string   `json:"hash"`    // see Tree.Hash
	Packages   []string `json:"packages"`
	// Files lists every managed path with its mode and link, so the tree
	// can be read back exactly.
	Files map[string]File `json:"files"`
}

// Dirs are the directories every Escapement root has, with their modes.
// They're created empty; what goes in them comes from elsewhere (the kernel
// for proc and sys, ZFS for var, home and store, and so on).
var Dirs = map[string]os.FileMode{
	"boot":  0o755,
	"dev":   0o755,
	"etc":   0o755,
	"home":  0o755,
	"proc":  0o555,
	"root":  0o700, // root's home: private
	"run":   0o755,
	"store": 0o755,
	"sys":   0o555,
	// Sticky: anyone can create files, but only a file's owner can delete
	// it. Go spells the sticky bit os.ModeSticky; a plain 0o1777 would
	// silently drop it, since Go's FileMode doesn't use the Unix octal bit.
	"tmp": os.ModeSticky | 0o777,
	"var": 0o755,
}

// Paths returns the tree's paths in sorted order. Everything that walks a
// tree goes through this, so output is always in the same order.
func (t Tree) Paths() []string {
	ps := make([]string, 0, len(t))
	for p := range t {
		if p != ManifestPath {
			ps = append(ps, p)
		}
	}
	sort.Strings(ps)
	return ps
}

// Hash is a fingerprint of the whole tree: the same files with the same
// contents, modes and links always give the same hash. The manifest itself
// is left out, since it contains the hash and the creation time.
func (t Tree) Hash() string {
	h := sha256.New()
	for _, p := range t.Paths() {
		f := t[p]
		// Each field is length-prefixed so that no combination of names and
		// contents can be mistaken for a different one.
		fmt.Fprintf(h, "%d:%s|%o|%d:%s|%d:", len(p), p, f.Mode, len(f.Link), f.Link, len(f.Contents))
		h.Write([]byte(f.Contents))
	}
	return hex.EncodeToString(h.Sum(nil))
}

// WithManifest returns a copy of the tree with its manifest added.
func (t Tree) WithManifest(gen int, created string, packages []string) Tree {
	out := Tree{}
	files := map[string]File{}
	for p, f := range t {
		out[p] = f
		files[p] = File{Mode: f.Mode, Link: f.Link, Secret: f.Secret}
	}
	m := Manifest{
		Generation: gen,
		Created:    created,
		Hash:       t.Hash(),
		Packages:   packages,
		Files:      files,
	}
	b, _ := json.MarshalIndent(m, "", "  ")
	out[ManifestPath] = File{Contents: string(b) + "\n", Mode: 0o644}
	return out
}

// Write puts the tree into the directory root: the standard directories
// first, then every file. Each file is written to a temporary name and
// renamed into place, so a crash mid-write never leaves half a file.
func (t Tree) Write(root string) error {
	for d, mode := range Dirs {
		p := filepath.Join(root, d)
		if err := os.MkdirAll(p, mode); err != nil {
			return err
		}
		// MkdirAll applies the umask; set the exact mode afterwards so
		// /tmp really is 1777 and /root really is 0700.
		if err := os.Chmod(p, mode); err != nil {
			return err
		}
	}
	paths := t.Paths()
	if _, ok := t[ManifestPath]; ok {
		paths = append(paths, ManifestPath) // the manifest goes last
	}
	for _, rel := range paths {
		f := t[rel]
		dst := filepath.Join(root, rel)
		if err := os.MkdirAll(filepath.Dir(dst), 0o755); err != nil {
			return err
		}
		tmp := dst + ".escapement-new"
		_ = os.Remove(tmp)
		if f.Link != "" {
			if err := os.Symlink(f.Link, tmp); err != nil {
				return err
			}
		} else {
			if err := os.WriteFile(tmp, []byte(f.Contents), fs.FileMode(f.Mode)); err != nil {
				return err
			}
			// WriteFile's mode is also masked by the umask.
			if err := os.Chmod(tmp, fs.FileMode(f.Mode)); err != nil {
				return err
			}
		}
		if err := os.Rename(tmp, dst); err != nil {
			return err
		}
	}
	return nil
}

// Read loads the tree a generation manages from the directory root, using
// its manifest to know which files are managed. It returns the manifest
// too. A root with no manifest (not built by sys) is an error.
func Read(root string) (Tree, *Manifest, error) {
	b, err := os.ReadFile(filepath.Join(root, ManifestPath))
	if err != nil {
		return nil, nil, fmt.Errorf("no generation manifest under %s: %w", root, err)
	}
	var m Manifest
	if err := json.Unmarshal(b, &m); err != nil {
		return nil, nil, fmt.Errorf("reading %s: %w", ManifestPath, err)
	}
	t := Tree{}
	for p, meta := range m.Files {
		// A manifest is data on disk; never let it point outside root.
		if strings.HasPrefix(p, "/") || strings.Contains(p, "..") {
			return nil, nil, fmt.Errorf("manifest lists an unsafe path %q", p)
		}
		full := filepath.Join(root, p)
		f := File{Mode: meta.Mode, Secret: meta.Secret}
		if meta.Link != "" {
			if f.Link, err = os.Readlink(full); err != nil {
				return nil, nil, err
			}
		} else {
			c, err := os.ReadFile(full)
			if err != nil {
				return nil, nil, err
			}
			f.Contents = string(c)
		}
		t[p] = f
	}
	return t, &m, nil
}
