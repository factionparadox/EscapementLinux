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
//	sysusers.go  system accounts from the packages' sysusers.d files
//	units.go   rc scripts made from the packages' systemd units
package generation

import (
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"io"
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
	// CopyFrom, when set, makes this a copy of that file (a kernel or
	// initramfs from the store) and Contents is ignored. Store files never
	// change, so the source path stands in for the contents when hashing
	// and comparing, and the large file is only read when it is written.
	CopyFrom string `json:"copy_from,omitempty"`
	// Secret files (like /etc/shadow) never have their contents printed,
	// not even in a diff.
	Secret bool `json:"secret,omitempty"`
}

// Tree is every file a generation manages, keyed by path relative to the
// root without a leading slash, e.g. "etc/hostname".
type Tree map[string]File

// ManifestPath is where each generation records what it is. It is written
// last, and it is how a later wind knows which files a generation manages
// (so it never touches a file it didn't make).
const ManifestPath = "etc/escapement/generation.json"

// Manifest describes a generation. It is stored at ManifestPath inside the
// generation itself.
type Manifest struct {
	Generation int `json:"generation"`
	// Parent is the generation this one grew from (the one running when
	// it was made); 0 for the first, or one made from outside a running
	// generation. Kept here as well as on the dataset (zfsgen.PropParent)
	// so the tree survives the dataset's properties being lost.
	Parent   int      `json:"parent,omitempty"`
	Created  string   `json:"created"` // RFC 3339, UTC
	Hash     string   `json:"hash"`    // see Tree.Hash
	Packages []string `json:"packages"`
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
	"mnt":   0o755, // for mounting something by hand (an old generation, a disk)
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
		fmt.Fprintf(h, "%d:%s|%o|%d:%s|%d:%s|%d:", len(p), p, f.Mode, len(f.Link), f.Link, len(f.CopyFrom), f.CopyFrom, len(f.Contents))
		h.Write([]byte(f.Contents))
	}
	return hex.EncodeToString(h.Sum(nil))
}

// WithManifest returns a copy of the tree with its manifest added.
func (t Tree) WithManifest(gen, parent int, created string, packages []string) Tree {
	out := Tree{}
	files := map[string]File{}
	for p, f := range t {
		out[p] = f
		files[p] = File{Mode: f.Mode, Link: f.Link, CopyFrom: f.CopyFrom, Secret: f.Secret}
	}
	m := Manifest{
		Generation: gen,
		Parent:     parent,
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
		} else if f.CopyFrom != "" {
			if err := copyFile(f.CopyFrom, tmp, fs.FileMode(f.Mode)); err != nil {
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
// too. A root with no manifest (not built by wind) is an error.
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
		f := File{Mode: meta.Mode, Secret: meta.Secret, CopyFrom: meta.CopyFrom}
		if meta.CopyFrom != "" {
			// Copied from the store: the manifest's record of where from is
			// the file's identity, so there's no need to read it.
			t[p] = f
			continue
		}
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

// copyFile copies src to dst with the given mode.
func copyFile(src, dst string, mode fs.FileMode) error {
	in, err := os.Open(src)
	if err != nil {
		return err
	}
	defer in.Close()
	out, err := os.OpenFile(dst, os.O_CREATE|os.O_WRONLY|os.O_TRUNC, mode)
	if err != nil {
		return err
	}
	if _, err := io.Copy(out, in); err != nil {
		out.Close()
		return err
	}
	return out.Close()
}

// WithProfile returns a copy of the tree joined up to a profile in the
// store: /profile points at it, /usr at its usr, and /bin, /lib and /lib64
// at the matching directories under /usr, so programs, libraries and the
// dynamic loader are found at their usual paths. bootFiles (kernels and
// initramfs images, from the store) are copied into /boot, where the boot
// menu looks for them.
// WithInit puts a real copy of the init at /sbin/lark-init, from bin (a
// path reachable now), and makes /sbin/init a link to it beside it, in
// place of the link to /usr/bin/lark-init. The initramfs checks that the
// new root has an /sbin/init it can run before it hands over, and it does
// so before the new root's /usr (a link into /store) can be followed: a
// link out to the store would fail that check, but one to a file in the
// same folder passes. The kernel then runs the file under its own name,
// so process 1 is lark-init to ps, top and fastfetch, not "init". The init
// is one static Go program, so a copy runs anywhere.
func (t Tree) WithInit(bin string) Tree {
	if bin == "" {
		return t
	}
	out := Tree{}
	for p, f := range t {
		out[p] = f
	}
	out["sbin/lark-init"] = File{Mode: 0o755, CopyFrom: bin}
	out["sbin/init"] = File{Mode: 0o777, Link: "lark-init"}
	return out
}

// WithProfileFiles fills in what a generation takes from its profile
// beyond /usr, given the names in the profile's etc/ and usr/bin/:
//
//   - /etc/NAME, for every NAME the generation doesn't write itself, is a
//     link into the profile's etc (/etc/pam.d, /etc/login.defs,
//     /etc/dracut.conf.d, …): the packages' own settings, as they ship;
//   - /sbin/NAME, for every program in /usr/bin, is a link to it. Arch
//     (and so Artix) keeps everything in /usr/bin and makes /sbin a link,
//     but /sbin has to be a real folder here (see WithInit), so it gets a
//     link per program instead: /sbin/modprobe, which the kernel runs to
//     load a module, /sbin/mount.vfat and the rest all work.
//
// Anything the generation writes itself (etc/hostname, sbin/init, your
// own files from /etc/escapement/etc) wins. Where it writes something
// inside a folder the packages also fill (a file of yours in
// /etc/sysctl.d), that folder is made for real and the packages' files in
// it are linked one by one beside yours, so neither hides the other.
//
// list gives the names in one of the profile's folders ("etc",
// "etc/sysctl.d"); entries that are folders in the profile are told by
// isDir.
func (t Tree) WithProfileFiles(profile string, list func(sub string) []string, isDir func(sub string) bool, binNames []string) Tree {
	out := Tree{}
	for p, f := range t {
		out[p] = f
	}
	// inside reports whether the tree writes something under p/.
	inside := func(p string) bool {
		for q := range out {
			if strings.HasPrefix(q, p+"/") {
				return true
			}
		}
		return false
	}
	has := func(p string) bool { _, ok := out[p]; return ok }
	var link func(sub string)
	link = func(sub string) {
		for _, n := range list(sub) {
			p := sub + "/" + n
			switch {
			case has(p):
				// The generation writes this itself.
			case inside(p) && isDir(p):
				link(p) // merge: the packages' files beside the generation's
			case inside(p):
				// A file in the profile where the generation has a folder:
				// the generation's folder wins.
			default:
				out[p] = File{Mode: 0o777, Link: profile + "/" + p}
			}
		}
	}
	link("etc")
	for _, n := range binNames {
		if p := "sbin/" + n; !has(p) && !inside(p) {
			out[p] = File{Mode: 0o777, Link: "/usr/bin/" + n}
		}
	}
	return out
}

func (t Tree) WithProfile(profile string, bootFiles []string) Tree {
	out := Tree{}
	for p, f := range t {
		out[p] = f
	}
	out["profile"] = File{Mode: 0o777, Link: profile}
	out["usr"] = File{Mode: 0o777, Link: "profile/usr"}
	out["bin"] = File{Mode: 0o777, Link: "usr/bin"}
	out["lib"] = File{Mode: 0o777, Link: "usr/lib"}
	// x86-64 programs look for their loader at /lib64/ld-linux-x86-64.so.2.
	out["lib64"] = File{Mode: 0o777, Link: "usr/lib"}
	for _, b := range bootFiles {
		out["boot/"+filepath.Base(b)] = File{Mode: 0o644, CopyFrom: b}
	}
	return out
}
