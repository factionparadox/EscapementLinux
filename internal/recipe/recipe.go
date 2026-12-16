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
	Kind    string // KindSource, KindBinary or KindLocal

	// URL is the archive to download, for source and binary packages.
	URL string
	// SHA256 is the archive's checksum. A download that doesn't match is
	// refused, so a compromised mirror can't slip in something else.
	SHA256 string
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

	// Essential packages are in every generation whether config.star lists
	// them or not: the init, the shell, ZFS, the boot menu.
	Essential bool

	// File is where the recipe was declared, for error messages.
	File string
}

// Hash returns the recipe's hash, given its dependencies' hashes. It is
// the first 32 hex characters of a SHA-256 over every field that can
// change what is built.
func (r *Recipe) Hash(depHashes map[string]string) string {
	h := sha256.New()
	// Each field is labelled and newline-terminated so no two different
	// recipes can produce the same input.
	fmt.Fprintf(h, "name=%s\nversion=%s\nkind=%s\nurl=%s\nsha256=%s\ndirhash=%s\n",
		r.Name, r.Version, r.Kind, r.URL, r.SHA256, r.DirHash)
	deps := append([]string(nil), r.Deps...)
	sort.Strings(deps)
	for _, d := range deps {
		fmt.Fprintf(h, "dep=%s:%s\n", d, depHashes[d])
	}
	fmt.Fprintf(h, "script=%d\n%s", len(r.Script), r.Script)
	return hex.EncodeToString(h.Sum(nil))[:32]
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
