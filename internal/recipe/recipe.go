// Package recipe reads package recipes: Starlark files saying where a
// package comes from and how to build it.
//
// There are three kinds of package:
//
//	source   built from an upstream source archive (most of the system)
//	binary   an upstream release unpacked as it is (Firefox, Steam, …)
//	local    built from a directory on this machine (Escapement itself)
//
// Every recipe has a hash covering everything that could change what it
// produces: its name, version, source and checksum, how it is built, and
// the hashes of its dependencies. The hash names its place in the store,
// so a changed recipe always builds a new store entry and never overwrites
// one that a generation is using.
//
// Files:
//
//	recipe.go  the Recipe type and its hash
//	load.go    reading recipe files: package() and the build helpers
//	resolve.go turning a list of names into the full set, dependencies first
package recipe

import (
	"crypto/sha256"
	"encoding/hex"
	"fmt"
	"sort"
	"strings"
)

// Kinds of package.
const (
	KindSource = "source"
	KindBinary = "binary"
	KindLocal  = "local"
)

// Recipe is one package's recipe.
type Recipe struct {
	Name    string
	Version string
	// Release counts rebuilds of the same version (a changed build script,
	// a new patch). It is part of the hash, so bumping it forces a rebuild.
	Release int
	Kind    string // KindSource, KindBinary or KindLocal

	Description string // one line: what the package is
	Homepage    string // where it comes from

	// URL is the archive to download, for source and binary packages.
	URL string
	// SHA256 is the archive's checksum. A download that doesn't match is
	// refused, so a compromised mirror can't slip in something else.
	SHA256 string
	// Sources, when set, replace URL: every file the build needs (the main
	// archive, patches, extra data), each downloaded and checked, or a
	// file kept beside the recipe. Archives are unpacked into $SRC and
	// anything else is copied there, the way CRUX's pkgmk does it.
	Sources []Source

	// Dir is the directory to build from, for local packages.
	Dir string
	// DirHash is a hash of Dir's contents, worked out when the recipe is
	// loaded, so editing the source changes the package's hash.
	DirHash string

	// Deps are packages needed to build this one and to run it. They are
	// on PATH (and the compiler's search paths) while it builds, and are
	// always put in the same profile as it.
	Deps []string

	// Script is the shell script that builds the package. It runs in the
	// unpacked source with $OUT set to an empty directory that the
	// package's files must be installed into (as $OUT/usr/bin/…, etc.).
	Script string
	// Shell runs Script: "sh" normally, "bash" for build bodies translated
	// from Pkgfiles, which use bash features (arrays, {a,b} expansion).
	Shell string
	// InSrc starts the script in $SRC itself rather than inside the single
	// directory an archive unpacks to. Pkgfile bodies expect this: they
	// begin with their own "cd foo-$version".
	InSrc bool

	// Flags are the optional features (USE flags) the recipe understands,
	// like "nls" or "wayland". config.star turns them on with use(…); the
	// build script asks with use, use_enable and the other helpers.
	Flags []string

	// PostInstall runs after a generation's profile is put together, with
	// $PROFILE set to it, to rebuild caches that span packages (GLib
	// schemas, the icon cache, the MIME database). A failure is reported
	// but doesn't stop the generation: these caches only make things
	// faster or tidier, and can be rebuilt.
	PostInstall string

	// Essential packages are in every generation whether config.star lists
	// them or not: the init, the shell, ZFS, the boot menu.
	Essential bool

	// File is where the recipe was declared, for error messages.
	File string
}

// Source is one file a build needs: a download with its checksum, or a
// file kept beside the recipe (Local, with LocalHash of its contents).
type Source struct {
	URL       string
	SHA256    string
	Name      string // the file name to save it as; "" means the URL's own
	Local     string // full path of a file beside the recipe
	LocalHash string
}

// FileName is the name the source is saved under in $SRC.
func (s Source) FileName() string {
	switch {
	case s.Name != "":
		return s.Name
	case s.Local != "":
		return baseName(s.Local)
	}
	return baseName(s.URL)
}

// Hash returns the recipe's hash, given its dependencies' hashes and the
// USE flags turned on for it. It is the first 32 hex characters of a
// SHA-256 over every field that can change what is built.
func (r *Recipe) Hash(depHashes map[string]string, use []string) string {
	h := sha256.New()
	// Each field is labelled and newline-terminated so no two different
	// recipes can produce the same input.
	fmt.Fprintf(h, "name=%s\nversion=%s\nrelease=%d\nkind=%s\nurl=%s\nsha256=%s\ndirhash=%s\nshell=%s\ninsrc=%t\n",
		r.Name, r.Version, r.Release, r.Kind, r.URL, r.SHA256, r.DirHash, r.Shell, r.InSrc)
	for _, s := range r.Sources {
		fmt.Fprintf(h, "source=%s|%s|%s|%s\n", s.URL, s.SHA256, s.FileName(), s.LocalHash)
	}
	deps := append([]string(nil), r.Deps...)
	sort.Strings(deps)
	for _, d := range deps {
		fmt.Fprintf(h, "dep=%s:%s\n", d, depHashes[d])
	}
	// Only flags that are on change the build; listing a flag the build
	// ignores, or turning on one it doesn't understand, changes nothing.
	for _, f := range use {
		fmt.Fprintf(h, "use=%s\n", f)
	}
	fmt.Fprintf(h, "script=%d\n%s", len(r.Script), r.Script)
	fmt.Fprintf(h, "post_install=%d\n%s", len(r.PostInstall), r.PostInstall)
	return hex.EncodeToString(h.Sum(nil))[:32]
}

// baseName is the last part of a path or URL, without any ?query.
func baseName(s string) string {
	if i := strings.IndexAny(s, "?#"); i >= 0 {
		s = s[:i]
	}
	if i := strings.LastIndexByte(s, '/'); i >= 0 {
		s = s[i+1:]
	}
	return s
}

// StoreName is the directory name of the recipe's store entry:
// <hash>-<name>-<version>. The name and version are only there so a person
// reading /store can tell what is what; the hash alone identifies it.
func StoreName(r *Recipe, hash string) string {
	return fmt.Sprintf("%s-%s-%s", hash, r.Name, safeVersion(r.Version))
}

// safeVersion keeps a version usable in a file name.
func safeVersion(v string) string {
	return strings.Map(func(c rune) rune {
		if c == '/' || c == ' ' {
			return '_'
		}
		return c
	}, v)
}
