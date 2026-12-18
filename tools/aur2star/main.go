// aur2star writes Escapement recipes for packages from the AUR, keeping
// each one's PKGBUILD exactly as its maintainer wrote it.
//
//	go run ./tools/aur2star vesktop-bin zfs-utils
//
// Run from the top of the repository, recipes go into recipes/aur and
// recipes/arch, for everyone. Run anywhere else on an installed system
// (doas aur2star NAME), they go into /etc/escapement/recipes, beside
// config.star, for that system alone. With no names it brings every
// package already in the aur folder up to date with the AUR.
//
// For each package it downloads the AUR's snapshot (the PKGBUILD and the
// files beside it), asks bash what the PKGBUILD says, and writes
// recipes/aur/<name>.star:
//
//   - name, version (epoch:pkgver-pkgrel), description and homepage;
//   - sources: each download with its SHA-256 (taken from sha256sums, or
//     worked out by downloading it where the PKGBUILD only gives b2sums or
//     SKIP), and the snapshot's own files, copied to recipes/aur/<name>/;
//   - deps: what it needs to build (depends, makedepends, and the base and
//     base-devel groups every makepkg build assumes are installed), and
//     needs: what it needs to run (depends);
//   - build = pkgbuild(r"""…"""): the PKGBUILD itself, which runs as
//     makepkg would run it, inside an Escapement build root.
//
// Signatures (.asc, .sig) are left out: the SHA-256 already pins exactly
// which file is used.
//
// It adapts to what the AUR throws at it:
//
//   - Sources from git (git+https://…#tag=v1, #branch=, #commit=, or none)
//     become git(…) sources pinned to the commit they name right now, so
//     a -git package builds the same thing until aur2star runs again.
//   - Dependencies are matched by name, then by what Artix packages provide
//     (recipes/artix/PROVIDES: Arch's dbus-python is Artix's python-dbus),
//     then on the AUR itself, where whatever's found is translated too
//     (-deps=false stops that). Only names found nowhere are left out.
//   - One package of a split PKGBUILD (several pkgname=) runs its own
//     package_<name>() function, with its own dependencies (from the AUR's
//     records, which know them per package).
//   - A PKGBUILD containing three double quotes in a row is put in
//     triple single quotes instead.
//   - A package that isn't on the AUR at all, but is in Arch's own
//     repositories without being in Artix's (Proton VPN, which moved from
//     the AUR into Arch's extra), comes from Arch as a ready-built package,
//     like Artix's, checked by SHA-256: recipes/arch/<name>.star. Not if it
//     needs systemd: Escapement has none.
//
// What it can't do it says, and writes nothing for that package: sources
// from svn, hg, bzr or fossil, and a PKGBUILD containing both kinds of
// triple quotes. A recipe containing the line "# edited by hand" is never
// overwritten.
package main

import (
	"archive/tar"
	"bufio"
	"compress/gzip"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"flag"
	"fmt"
	"io"
	"net/http"
	"net/url"
	"os"
	"os/exec"
	"path/filepath"
	"regexp"
	"sort"
	"strconv"
	"strings"
	"time"

	"github.com/factionparadox/EscapementLinux/internal/recipe"
)

// handEdited marks a recipe someone has fixed by hand, which aur2star then
// never overwrites.
const handEdited = "# edited by hand"

var client = &http.Client{Timeout: 30 * time.Minute}

func main() {
	// In the source (a recipes/ folder here), recipes go into it, for
	// everyone. On an installed system they go beside config.star, in
	// /etc/escapement/recipes, which wind reads and every generation
	// carries; the system's own recipes are matched against.
	outDef, archDef, recipesDef := "recipes/aur", "recipes/arch", "recipes"
	if _, err := os.Stat("recipes/artix"); err != nil {
		outDef, archDef = "/etc/escapement/recipes/aur", "/etc/escapement/recipes/arch"
		// /etc first, as wind reads them: wind update's newer Artix
		// recipes there win over the ones Escapement shipped with.
		recipesDef = "/etc/escapement/recipes:/usr/share/escapement/src/recipes"
	}
	out := flag.String("out", outDef, "where to write the recipes")
	recipes := flag.String("recipes", recipesDef, "the recipes dependencies are matched against, separated by ':'")
	withDeps := flag.Bool("deps", true, "translate dependencies found only on the AUR (or Arch) too")
	archOut := flag.String("arch-out", archDef, "where recipes for Arch's own packages go")
	flag.Parse()

	names := flag.Args()
	if len(names) == 0 {
		// Bring every existing AUR recipe up to date.
		files, _ := filepath.Glob(filepath.Join(*out, "*.star"))
		for _, f := range files {
			names = append(names, strings.TrimSuffix(filepath.Base(f), ".star"))
		}
		if len(names) == 0 {
			fatal(errors.New("name the AUR packages to translate, e.g. go run ./tools/aur2star vesktop-bin"))
		}
	}

	// Every package name Escapement already has a recipe for (Artix's and
	// our own), to match dependencies against.
	dirs := strings.Split(*recipes, ":")
	var have []string
	for _, d := range dirs {
		if _, err := os.Stat(d); err == nil {
			have = append(have, d)
		}
	}
	if len(have) == 0 {
		fatal(fmt.Errorf("none of %s is there to match dependencies against", *recipes))
	}
	known, err := recipe.LoadDirs(have...)
	if err != nil {
		fatal(err)
	}
	// PROVIDES from the first folder that has one: the newest Artix recipes.
	var provides map[string]string
	// (binary/ is where wind update puts them on an installed system;
	// artix/ is the source tree's folder.)
find:
	for _, d := range have {
		for _, sub := range []string{"binary", "artix"} {
			if p := filepath.Join(d, sub, "PROVIDES"); fileExists(p) {
				provides = readProvides(p)
				break find
			}
		}
	}
	m := &matcher{known: known, provides: provides}

	// The packages asked for, then any AUR dependencies they turn up, each
	// once.
	failed := 0
	queued := map[string]bool{}
	for _, n := range names {
		queued[n] = true
	}
	for len(names) > 0 {
		name := names[0]
		names = names[1:]
		if b, err := os.ReadFile(filepath.Join(*out, name+".star")); err == nil && strings.Contains(string(b), handEdited) {
			fmt.Printf("%s: edited by hand, left alone\n", name)
			continue
		}
		fromAUR, err := translate(name, *out, m)
		if errors.Is(err, errNotOnAUR) {
			fromAUR, err = fromArch(name, *archOut, m)
		}
		if err != nil {
			fmt.Printf("%s: %v\n", name, err)
			failed++
			continue
		}
		m.known[name] = nil // now it has a recipe
		for _, d := range fromAUR {
			if !queued[d] && *withDeps {
				queued[d] = true
				names = append(names, d)
			}
		}
	}
	if failed > 0 {
		os.Exit(1)
	}
}

// PKGBUILD is what bash says a PKGBUILD sets, with x86_64's own arrays
// (source_x86_64, sha256sums_x86_64, …) already added to the general ones.
type PKGBUILD struct {
	Names       []string
	Version     string // epoch:pkgver-pkgrel
	Description string
	URL         string
	Depends     []string
	MakeDepends []string
	Sources     []string
	SHA256      []string
	NoExtract   []string
}

// dumpScript sources a PKGBUILD as makepkg would on x86_64 and prints
// what it set, one "key value" per line.
const dumpScript = `
cd "$1" || exit 1
CARCH=x86_64
source ./PKGBUILD >/dev/null || exit 1
p() { local k=$1; shift; for v in "$@"; do printf '%s %s\n' "$k" "$v"; done; }
p name "${pkgname[@]}"
printf 'version %s\n' "${epoch:+$epoch:}$pkgver-$pkgrel"
printf 'desc %s\n' "$pkgdesc"
printf 'url %s\n' "$url"
p depends "${depends[@]}" "${depends_x86_64[@]}"
p makedepends "${makedepends[@]}" "${makedepends_x86_64[@]}"
p source "${source[@]}" "${source_x86_64[@]}"
# A checksum for every source, in the same order; "none" where the
# PKGBUILD gives no sha256sums at all (only b2sums, say).
n=$(( ${#source[@]} + ${#source_x86_64[@]} ))
sums=("${sha256sums[@]}" "${sha256sums_x86_64[@]}")
for ((i = 0; i < n; i++)); do printf 'sha256 %s\n' "${sums[i]:-none}"; done
p noextract "${noextract[@]}"
`

// translate writes one package's recipe, and returns the dependencies it
// found only on the AUR (to be translated next).
func translate(name, out string, m *matcher) ([]string, error) {
	// ── The AUR's record and snapshot ──────────────────────────────────
	// The record says which PKGBUILD (package base) the package comes
	// from, and its dependencies, per package even in a split PKGBUILD.
	info, err := aurInfo(name)
	if err != nil {
		return nil, err
	}
	work, err := os.MkdirTemp("", "aur2star-")
	if err != nil {
		return nil, err
	}
	defer os.RemoveAll(work)
	if err := fetchSnapshot(info.PackageBase, work); err != nil {
		return nil, err
	}
	dir := filepath.Join(work, info.PackageBase)
	text, err := os.ReadFile(filepath.Join(dir, "PKGBUILD"))
	if err != nil {
		return nil, fmt.Errorf("the snapshot has no PKGBUILD: %w", err)
	}

	pb, err := readPKGBUILD(dir)
	if err != nil {
		return nil, err
	}
	// A split PKGBUILD: this package is built by its own function.
	pkgFunc := ""
	if len(pb.Names) > 1 {
		pkgFunc = "package_" + name
		if !regexp.MustCompile(`(?m)^\s*(function\s+)?` + regexp.QuoteMeta(pkgFunc) + `\s*\(`).Match(text) {
			return nil, fmt.Errorf("a split PKGBUILD (%s) with no %s() function", strings.Join(pb.Names, ", "), pkgFunc)
		}
		pb.Depends, pb.MakeDepends = info.Depends, info.MakeDepends
	}

	// ── Sources ────────────────────────────────────────────────────────
	type src struct {
		url, name, sum, local string
		noExtract             bool
		git                   *gitPin
	}
	pinnedHead := "" // a -git package's commit, for its version
	noExtract := map[string]bool{}
	for _, n := range pb.NoExtract {
		noExtract[n] = true
	}
	var sources []src
	for i, s := range pb.Sources {
		fname, url := s, ""
		if a, b, ok := strings.Cut(s, "::"); ok {
			fname, url = a, b
		} else if strings.Contains(s, "://") {
			url = s
			fname = s[strings.LastIndex(s, "/")+1:]
		}
		sum := "none"
		if i < len(pb.SHA256) {
			sum = pb.SHA256[i]
		}
		// A GitHub tag's tarball with no checksum (SKIP): GitHub doesn't
		// promise those stay byte-for-byte the same, so the tag's commit
		// is pinned with git instead, in the folder the tarball unpacks to.
		if sum == "SKIP" || sum == "none" {
			if m := githubArchive.FindStringSubmatch(url); m != nil {
				pin, err := pinGit("git+https://github.com/" + m[1] + "/" + m[2] + ".git#tag=" + m[3])
				if err != nil {
					return nil, err
				}
				pin.dir = m[2] + "-" + strings.TrimPrefix(m[3], "v")
				sources = append(sources, src{git: pin})
				continue
			}
		}
		switch {
		case strings.HasPrefix(url, "git+") || strings.HasPrefix(url, "git://"):
			pin, err := pinGit(s)
			if err != nil {
				return nil, err
			}
			if pin.ref == "" || pin.floating {
				pinnedHead = pin.commit[:7]
			}
			sources = append(sources, src{git: pin})
		case isVCS(url):
			return nil, fmt.Errorf("source %s comes from version control other than git; write this recipe by hand", url)
		case url == "":
			// A file from the snapshot, copied beside the recipe.
			sources = append(sources, src{local: fname, name: fname})
		case sum == "SKIP" && isSignature(fname):
			continue // the checksum pins the file; its signature adds nothing here
		default:
			if sum == "SKIP" || sum == "none" {
				fmt.Printf("%s: working out the SHA-256 of %s\n", name, url)
				if sum, err = hashURL(url); err != nil {
					return nil, fmt.Errorf("downloading %s: %w", url, err)
				}
			}
			sources = append(sources, src{url: url, name: fname, sum: sum, noExtract: noExtract[fname]})
		}
	}

	// ── Dependencies ───────────────────────────────────────────────────
	// Each name is a recipe's, or something an Artix package provides, or
	// a package on the AUR (translated after this one), or nowhere.
	var missing, fromAUR, renamed, inits []string
	match := func(list []string) []string {
		var got []string
		seen := map[string]bool{}
		for _, d := range list {
			n := d
			if i := strings.IndexAny(n, "<>="); i >= 0 {
				n = n[:i]
			}
			if seen[n] {
				continue
			}
			seen[n] = true
			if initRe.MatchString(n) {
				inits = appendOnce(inits, n)
				continue
			}
			r, how := m.resolve(n)
			switch how {
			case "missing":
				missing = appendOnce(missing, n)
				continue
			case "aur":
				fromAUR = appendOnce(fromAUR, r)
			case "provides":
				renamed = appendOnce(renamed, n+" → "+r)
			}
			if !contains(got, r) {
				got = append(got, r)
			}
		}
		return got
	}
	needs := match(pb.Depends)
	deps := match(append(append([]string{"base", "base-devel"}, pb.MakeDepends...), pb.Depends...))
	// git sources need git to fetch them; that's wind's, not the build's.

	// ── Write ──────────────────────────────────────────────────────────
	if err := os.MkdirAll(out, 0o755); err != nil {
		return nil, err
	}
	os.RemoveAll(filepath.Join(out, name)) // files from an earlier version
	var b strings.Builder
	fmt.Fprintf(&b, "# %s, from the AUR: https://aur.archlinux.org/packages/%s\n", name, name)
	b.WriteString("#\n# Written by tools/aur2star (go run ./tools/aur2star); the PKGBUILD is\n")
	b.WriteString("# the AUR's, unchanged. Add the line \"# edited by hand\" to keep your own\n")
	b.WriteString("# changes when aur2star runs again.\n")
	if len(pb.Names) > 1 {
		fmt.Fprintf(&b, "#\n# One package of the split PKGBUILD %s (%s); this builds %s().\n", info.PackageBase, strings.Join(pb.Names, ", "), pkgFunc)
	}
	if pinnedHead != "" {
		fmt.Fprintf(&b, "#\n# Its git source follows a branch; it's pinned to the commit the branch was\n# at when this was written (%s). Running aur2star again moves it on.\n", pinnedHead)
	}
	if len(renamed) > 0 {
		fmt.Fprintf(&b, "#\n# Arch's names, as Artix's packages provide them: %s\n", strings.Join(renamed, ", "))
	}
	if len(fromAUR) > 0 {
		fmt.Fprintf(&b, "#\n# Needs recipes written alongside this one (from the AUR or Arch): %s\n", strings.Join(fromAUR, ", "))
	}
	if len(inits) > 0 {
		fmt.Fprintf(&b, "#\n# Left out, as Escapement has its own init: %s\n", strings.Join(inits, ", "))
	}
	if len(missing) > 0 {
		fmt.Fprintf(&b, "#\n# Left out of deps and needs, found neither in Artix nor on the AUR: %s\n", strings.Join(missing, ", "))
	}
	version := info.Version
	if version == "" {
		version = pb.Version
	}
	if pinnedHead != "" {
		version += "+g" + pinnedHead
	}
	b.WriteString("\npackage(\n")
	fmt.Fprintf(&b, "    name = %s,\n    version = %s,\n", q(name), q(version))
	if info.Description != "" {
		fmt.Fprintf(&b, "    description = %s,\n", q(info.Description))
	} else if pb.Description != "" {
		fmt.Fprintf(&b, "    description = %s,\n", q(pb.Description))
	}
	if pb.URL != "" {
		fmt.Fprintf(&b, "    homepage = %s,\n", q(pb.URL))
	}
	b.WriteString("    sources = [\n")
	for _, s := range sources {
		if g := s.git; g != nil {
			fmt.Fprintf(&b, "        git(\n            %s,\n", q(g.url))
			if g.ref != "" {
				fmt.Fprintf(&b, "            ref = %s,\n", q(g.ref))
			}
			fmt.Fprintf(&b, "            commit = %s,\n", q(g.commit))
			if g.dir != "" {
				fmt.Fprintf(&b, "            name = %s,\n", q(g.dir))
			}
			b.WriteString("        ),\n")
			continue
		}
		if s.local != "" {
			data, err := os.ReadFile(filepath.Join(dir, s.local))
			if err != nil {
				return nil, fmt.Errorf("%s isn't in the snapshot", s.local)
			}
			dst := filepath.Join(out, name, s.local)
			if err := os.MkdirAll(filepath.Dir(dst), 0o755); err != nil {
				return nil, err
			}
			if err := os.WriteFile(dst, data, 0o644); err != nil {
				return nil, err
			}
			fmt.Fprintf(&b, "        file(%s),\n", q(name+"/"+s.local))
			continue
		}
		fmt.Fprintf(&b, "        fetch(\n            %s,\n            sha256 = %s,\n", q(s.url), q(s.sum))
		if s.name != s.url[strings.LastIndex(s.url, "/")+1:] {
			fmt.Fprintf(&b, "            name = %s,\n", q(s.name))
		}
		if s.noExtract {
			b.WriteString("            extract = False,\n")
		}
		b.WriteString("        ),\n")
	}
	b.WriteString("    ],\n")
	fmt.Fprintf(&b, "    deps = %s,\n", list(deps))
	if len(needs) > 0 {
		fmt.Fprintf(&b, "    needs = %s,\n", list(needs))
	}
	// The PKGBUILD as a raw string, in whichever quotes it doesn't contain.
	body := strings.TrimRight(string(text), "\n")
	quote := `"""`
	if strings.Contains(body, quote) {
		quote = "'''"
		if strings.Contains(body, quote) {
			return nil, errors.New(`the PKGBUILD contains both """ and ''', so it can't sit in a Starlark string; write this recipe by hand`)
		}
	}
	b.WriteString("    build = pkgbuild(\n        r" + quote + "\n" + body + "\n" + quote + ",\n")
	if pkgFunc != "" {
		fmt.Fprintf(&b, "        package = %s,\n", q(pkgFunc))
	}
	b.WriteString("    ),\n)\n")
	if err := os.WriteFile(filepath.Join(out, name+".star"), []byte(b.String()), 0o644); err != nil {
		return nil, err
	}
	fmt.Printf("%s %s: written", name, version)
	if len(fromAUR) > 0 {
		fmt.Printf(" (writing recipes for %s too)", strings.Join(fromAUR, ", "))
	}
	if len(missing) > 0 {
		fmt.Printf(" (found nowhere: %s)", strings.Join(missing, ", "))
	}
	fmt.Println()
	return fromAUR, nil
}

// ── Matching dependencies ──────────────────────────────────────────────

// matcher finds the recipe that answers to a dependency's name.
type matcher struct {
	known    recipe.Set        // every recipe, by name
	provides map[string]string // Artix: provided name → package
	aur      map[string]string // AUR lookups made: name → package ("" for none)
}

// resolve finds a dependency: its own recipe ("known"), the Artix package
// providing it ("provides"), a package on the AUR ("aur"), or "missing".
func (m *matcher) resolve(n string) (string, string) {
	if _, ok := m.known[n]; ok {
		return n, "known"
	}
	if p, ok := m.provides[n]; ok {
		if _, ok := m.known[p]; ok {
			return p, "provides"
		}
	}
	// Then, in this order: an AUR package of that name; Arch's own
	// package of that name (what Artix doesn't carry); and last, an AUR
	// package that only provides it (a variant: -git, -bin, -openrc …).
	if rs, err := aurQuery("info?arg[]=" + url.QueryEscape(n)); err == nil && len(rs) > 0 {
		return n, "aur"
	}
	if a, err := archInfo(n); err == nil && !needsSystemd(a) {
		return n, "aur" // translated next, from Arch
	}
	if p := aurProvider(n); p != "" {
		if _, ok := m.known[p]; ok {
			return p, "known" // an AUR recipe already here
		}
		return p, "aur"
	}
	return n, "missing"
}

// readProvides reads recipes/artix/PROVIDES (see tools/artix2star).
func readProvides(path string) map[string]string {
	out := map[string]string{}
	f, err := os.Open(path)
	if err != nil {
		fmt.Printf("(no %s: dependencies are matched by name only)\n", path)
		return out
	}
	defer f.Close()
	sc := bufio.NewScanner(f)
	for sc.Scan() {
		line := sc.Text()
		if strings.HasPrefix(line, "#") {
			continue
		}
		if a, b, ok := strings.Cut(line, " "); ok {
			out[a] = b
		}
	}
	return out
}

func appendOnce(list []string, s string) []string {
	if contains(list, s) {
		return list
	}
	return append(list, s)
}

func contains(list []string, s string) bool {
	for _, x := range list {
		if x == s {
			return true
		}
	}
	return false
}

// ── The AUR's records ──────────────────────────────────────────────────

// aurRecord is what the AUR's RPC interface says of a package.
type aurRecord struct {
	Name        string
	PackageBase string
	Version     string
	Description string
	Depends     []string
	MakeDepends []string
	NumVotes    int
}

// aurQuery asks the AUR's RPC interface (version 5).
func aurQuery(path string) ([]aurRecord, error) {
	resp, err := client.Get("https://aur.archlinux.org/rpc/v5/" + path)
	if err != nil {
		return nil, err
	}
	defer resp.Body.Close()
	var r struct {
		Results []aurRecord
		Error   string
	}
	if err := json.NewDecoder(resp.Body).Decode(&r); err != nil {
		return nil, err
	}
	if r.Error != "" {
		return nil, errors.New(r.Error)
	}
	return r.Results, nil
}

// aurInfo is a package's record.
func aurInfo(name string) (aurRecord, error) {
	rs, err := aurQuery("info?arg[]=" + url.QueryEscape(name))
	if err != nil {
		return aurRecord{}, fmt.Errorf("asking the AUR: %w", err)
	}
	if len(rs) == 0 {
		return aurRecord{}, fmt.Errorf("%w %q", errNotOnAUR, name)
	}
	return rs[0], nil
}

// errNotOnAUR is a package the AUR doesn't have (Arch may).
var errNotOnAUR = errors.New("the AUR has no package")

// aurProvider finds the most-voted AUR package providing a name. "" if
// none.
func aurProvider(n string) string {
	rs, err := aurQuery("search/" + url.PathEscape(n) + "?by=provides")
	if err != nil || len(rs) == 0 {
		return ""
	}
	sort.Slice(rs, func(i, j int) bool { return rs[i].NumVotes > rs[j].NumVotes })
	return rs[0].Name
}

// ── git sources ────────────────────────────────────────────────────────

// gitPin is a PKGBUILD's git source pinned to a commit.
type gitPin struct {
	url      string // without git+ and the #fragment
	ref      string // the tag or branch cloned ("" to fetch the commit itself)
	commit   string
	dir      string // the folder it goes in, if the PKGBUILD names one
	floating bool   // a branch: the commit is where it was when pinned
}

// initRe matches other inits and the packages tying things to them
// (dbus-openrc, elogind-runit, …), as tools/artix2star leaves them out:
// Escapement has its own init, lark-init.
var initRe = regexp.MustCompile(`(-(openrc|runit|s6|dinit|66|suite66)$)|^(openrc|runit|s6|dinit|66|suite66|s6-rc|svc-manager|systemd|systemd-libs)$|^(init|logind|svc)-`)

// githubArchive matches a GitHub tag's tarball: owner, repository, tag.
var githubArchive = regexp.MustCompile(`^https://github\.com/([^/]+)/([^/]+)/archive/(?:refs/tags/)?([^/]+)\.tar\.gz$`)

// vcsFragment is a git source's #tag=, #branch= or #commit=.
var vcsFragment = regexp.MustCompile(`^(tag|branch|commit)=(.+)$`)

// pinGit turns a PKGBUILD source ("[dir::]git+URL[#tag=…|#branch=…|
// #commit=…]") into a pinned git source, asking the repository (git
// ls-remote) which commit its tag or branch is.
func pinGit(s string) (*gitPin, error) {
	p := &gitPin{}
	if a, b, ok := strings.Cut(s, "::"); ok {
		p.dir, s = a, b
	}
	s = strings.TrimPrefix(s, "git+")
	s, frag, _ := strings.Cut(s, "#")
	if i := strings.Index(s, "?"); i >= 0 {
		s = s[:i] // ?signed: the commit pins it
	}
	p.url = s
	if i := strings.Index(frag, "?"); i >= 0 {
		frag = frag[:i]
	}
	if p.dir == strings.TrimSuffix(s[strings.LastIndex(s, "/")+1:], ".git") {
		p.dir = "" // the folder it would get anyway
	}
	kind, value := "", ""
	if m := vcsFragment.FindStringSubmatch(frag); m != nil {
		kind, value = m[1], m[2]
	}
	switch kind {
	case "commit":
		if !regexp.MustCompile(`^[0-9a-f]{40}$`).MatchString(value) {
			return nil, fmt.Errorf("%s: #commit=%s isn't a full commit hash", s, value)
		}
		p.commit = value
		return p, nil
	case "tag":
		refs, err := lsRemote(s, "refs/tags/"+value, "refs/tags/"+value+"^{}")
		if err != nil {
			return nil, err
		}
		// An annotated tag's own commit is the ^{} line.
		c := refs["refs/tags/"+value+"^{}"]
		if c == "" {
			c = refs["refs/tags/"+value]
		}
		if c == "" {
			return nil, fmt.Errorf("%s has no tag %s", s, value)
		}
		p.ref, p.commit = value, c
	case "branch":
		refs, err := lsRemote(s, "refs/heads/"+value)
		if err != nil {
			return nil, err
		}
		if p.commit = refs["refs/heads/"+value]; p.commit == "" {
			return nil, fmt.Errorf("%s has no branch %s", s, value)
		}
		p.ref, p.floating = value, true
	default:
		// No fragment: the default branch, where it is now.
		out, err := gitCmd("ls-remote", "--symref", s, "HEAD").Output()
		if err != nil {
			return nil, fmt.Errorf("asking %s for its default branch: %v", s, err)
		}
		for _, line := range strings.Split(string(out), "\n") {
			if rest, ok := strings.CutPrefix(line, "ref: refs/heads/"); ok {
				p.ref, _, _ = strings.Cut(rest, "\t")
			} else if c, ref, ok := strings.Cut(line, "\t"); ok && ref == "HEAD" {
				p.commit = c
			}
		}
		if p.commit == "" {
			return nil, fmt.Errorf("%s gave no commit for HEAD", s)
		}
		p.floating = true
	}
	return p, nil
}

// lsRemote asks a repository which commits some refs are at.
func lsRemote(repo string, refs ...string) (map[string]string, error) {
	out, err := gitCmd(append([]string{"ls-remote", repo}, refs...)...).Output()
	if err != nil {
		return nil, fmt.Errorf("asking %s for %s: %v", repo, strings.Join(refs, ", "), err)
	}
	got := map[string]string{}
	for _, line := range strings.Split(string(out), "\n") {
		if c, ref, ok := strings.Cut(line, "\t"); ok {
			got[ref] = c
		}
	}
	return got, nil
}

// fetchSnapshot downloads the AUR's snapshot of a package (a .tar.gz of
// its git repository: the PKGBUILD and its files) and unpacks it into dir.
func fetchSnapshot(name, dir string) error {
	url := "https://aur.archlinux.org/cgit/aur.git/snapshot/" + name + ".tar.gz"
	resp, err := client.Get(url)
	if err != nil {
		return err
	}
	defer resp.Body.Close()
	if resp.StatusCode != http.StatusOK {
		return fmt.Errorf("the AUR has no package %q (%s)", name, resp.Status)
	}
	gz, err := gzip.NewReader(resp.Body)
	if err != nil {
		return err
	}
	tr := tar.NewReader(gz)
	for {
		h, err := tr.Next()
		if err == io.EOF {
			return nil
		}
		if err != nil {
			return err
		}
		// Only plain files and folders, and never anywhere outside dir.
		p := filepath.Join(dir, filepath.Clean("/"+h.Name))
		switch h.Typeflag {
		case tar.TypeDir:
			if err := os.MkdirAll(p, 0o755); err != nil {
				return err
			}
		case tar.TypeReg:
			if err := os.MkdirAll(filepath.Dir(p), 0o755); err != nil {
				return err
			}
			f, err := os.Create(p)
			if err != nil {
				return err
			}
			_, err = io.Copy(f, tr)
			f.Close()
			if err != nil {
				return err
			}
		}
	}
}

// readPKGBUILD asks bash what a PKGBUILD sets. Sourcing it runs whatever
// is at its top level, as makepkg does; that is why aur2star is for
// packages you have chosen, not for running over the whole AUR.
func readPKGBUILD(dir string) (*PKGBUILD, error) {
	cmd := exec.Command("bash", "-c", dumpScript, "dump", dir)
	var errBuf strings.Builder
	cmd.Stderr = &errBuf
	outb, err := cmd.Output()
	if err != nil {
		return nil, fmt.Errorf("bash couldn't read the PKGBUILD: %v %s", err, strings.TrimSpace(errBuf.String()))
	}
	pb := &PKGBUILD{}
	for _, line := range strings.Split(string(outb), "\n") {
		k, v, _ := strings.Cut(line, " ")
		switch k {
		case "name":
			pb.Names = append(pb.Names, v)
		case "version":
			pb.Version = v
		case "desc":
			pb.Description = v
		case "url":
			pb.URL = v
		case "depends":
			pb.Depends = append(pb.Depends, v)
		case "makedepends":
			pb.MakeDepends = append(pb.MakeDepends, v)
		case "source":
			pb.Sources = append(pb.Sources, v)
		case "sha256":
			pb.SHA256 = append(pb.SHA256, v)
		case "noextract":
			pb.NoExtract = append(pb.NoExtract, v)
		}
	}
	if len(pb.Names) == 0 || pb.Version == "" {
		return nil, errors.New("the PKGBUILD doesn't set pkgname and pkgver")
	}
	return pb, nil
}

// isVCS reports whether a source is fetched from version control rather
// than downloaded as a file.
func isVCS(url string) bool {
	for _, p := range []string{"git+", "git://", "svn+", "hg+", "bzr+", "fossil+"} {
		if strings.HasPrefix(url, p) {
			return true
		}
	}
	return false
}

func isSignature(name string) bool {
	for _, ext := range []string{".asc", ".sig", ".sign"} {
		if strings.HasSuffix(name, ext) {
			return true
		}
	}
	return false
}

// hashURL downloads a URL and returns its SHA-256, without keeping it.
func hashURL(url string) (string, error) {
	resp, err := client.Get(url)
	if err != nil {
		return "", err
	}
	defer resp.Body.Close()
	if resp.StatusCode != http.StatusOK {
		return "", errors.New(resp.Status)
	}
	h := sha256.New()
	if _, err := io.Copy(h, resp.Body); err != nil {
		return "", err
	}
	return hex.EncodeToString(h.Sum(nil)), nil
}

func q(s string) string { return strconv.Quote(s) }

func list(items []string) string {
	sorted := append([]string(nil), items...)
	sort.Strings(sorted)
	qs := make([]string, len(sorted))
	for i, s := range sorted {
		qs[i] = q(s)
	}
	one := "[" + strings.Join(qs, ", ") + "]"
	if len(one) < 70 {
		return one
	}
	return "[\n        " + strings.Join(qs, ",\n        ") + ",\n    ]"
}

func fatal(err error) {
	fmt.Fprintln(os.Stderr, "aur2star:", err)
	os.Exit(1)
}

// gitCmd runs git without ever stopping to ask for a password: a
// repository that's gone answers with an error, not a prompt.
func gitCmd(args ...string) *exec.Cmd {
	cmd := exec.Command("git", args...)
	cmd.Env = append(os.Environ(), "GIT_TERMINAL_PROMPT=0", "GIT_ASKPASS=true")
	return cmd
}

// ── Arch's own packages ────────────────────────────────────────────────

// archRecord is what archlinux.org's package search says of a package.
type archRecord struct {
	Name     string   `json:"pkgname"`
	Repo     string   `json:"repo"`
	Arch     string   `json:"arch"`
	Version  string   `json:"pkgver"`
	Release  string   `json:"pkgrel"`
	Epoch    int      `json:"epoch"`
	Desc     string   `json:"pkgdesc"`
	Depends  []string `json:"depends"`
	Filename string   `json:"filename"`
}

// archCache keeps archlinux.org's answers: it's asked about every
// dependency that's neither Artix's nor the AUR's.
var archCache = map[string]*archRecord{}

// archInfo finds a package in Arch's own repositories (core and extra,
// for x86_64).
func archInfo(name string) (*archRecord, error) {
	if r, ok := archCache[name]; ok {
		if r == nil {
			return nil, fmt.Errorf("Arch has no package %q", name)
		}
		return r, nil
	}
	archCache[name] = nil
	resp, err := client.Get("https://archlinux.org/packages/search/json/?name=" + url.QueryEscape(name))
	if err != nil {
		return nil, err
	}
	defer resp.Body.Close()
	var r struct{ Results []archRecord }
	if err := json.NewDecoder(resp.Body).Decode(&r); err != nil {
		return nil, err
	}
	for _, x := range r.Results {
		if x.Name == name && (x.Repo == "core" || x.Repo == "extra") && (x.Arch == "x86_64" || x.Arch == "any") {
			archCache[name] = &x
			return &x, nil
		}
	}
	return nil, fmt.Errorf("Arch has no package %q", name)
}

// fromArch writes a recipe for one of Arch's own packages, used as built
// (as Artix's are), and returns its dependencies that need recipes too.
func fromArch(name, out string, m *matcher) ([]string, error) {
	a, err := archInfo(name)
	if err != nil {
		return nil, fmt.Errorf("neither the AUR nor Arch has a package %q", name)
	}
	bare := func(d string) string {
		if i := strings.IndexAny(d, "<>="); i >= 0 {
			return d[:i]
		}
		return d
	}
	if needsSystemd(a) {
		// An AUR variant without systemd (an -openrc one, say) may do.
		if p := aurProvider(name); p != "" && p != name {
			fmt.Printf("%s: Arch's needs systemd; using the AUR's %s instead\n", name, p)
			return []string{p}, nil
		}
		return nil, fmt.Errorf("Arch's %s needs systemd, which Escapement doesn't have, and the AUR has nothing else providing it", name)
	}
	if b, err := os.ReadFile(filepath.Join(out, name+".star")); err == nil && strings.Contains(string(b), handEdited) {
		fmt.Printf("%s: edited by hand, left alone\n", name)
		return nil, nil
	}
	version := a.Version + "-" + a.Release
	if a.Epoch > 0 {
		version = fmt.Sprintf("%d:%s", a.Epoch, version)
	}
	archive := fmt.Sprintf("https://archive.archlinux.org/packages/%c/%s/%s", name[0], name, a.Filename)
	mirror := fmt.Sprintf("https://geo.mirror.pkgbuild.com/%s/os/x86_64/%s", a.Repo, a.Filename)
	fmt.Printf("%s: working out the SHA-256 of Arch's %s\n", name, a.Filename)
	sum, err := hashURL(archive)
	if err != nil {
		return nil, fmt.Errorf("downloading %s: %w", archive, err)
	}

	// Its dependencies, matched as the AUR's are.
	var needs, fromAUR, missing []string
	for _, d := range a.Depends {
		if initRe.MatchString(bare(d)) {
			continue // Escapement has its own init
		}
		r, how := m.resolve(bare(d))
		switch how {
		case "missing":
			missing = appendOnce(missing, bare(d))
			continue
		case "aur":
			fromAUR = appendOnce(fromAUR, r)
		}
		needs = appendOnce(needs, r)
	}

	var b strings.Builder
	fmt.Fprintf(&b, "# %s, from Arch Linux's %s repository: https://archlinux.org/packages/%s/%s/%s/\n", name, a.Repo, a.Repo, a.Arch, name)
	b.WriteString("#\n# Arch's own package, used as built (as Artix's are): Artix doesn't carry\n")
	b.WriteString("# it and the AUR doesn't have it. Written by tools/aur2star; add the line\n")
	b.WriteString("# \"# edited by hand\" to keep your own changes when it runs again.\n")
	if len(missing) > 0 {
		fmt.Fprintf(&b, "#\n# Left out of needs, found nowhere: %s\n", strings.Join(missing, ", "))
	}
	b.WriteString("\npackage(\n")
	fmt.Fprintf(&b, "    name = %s,\n    version = %s,\n", q(name), q(version))
	if a.Desc != "" {
		fmt.Fprintf(&b, "    description = %s,\n", q(a.Desc))
	}
	fmt.Fprintf(&b, "    binary = %s,\n    mirrors = [%s],\n    sha256 = %s,\n", q(mirror), q(archive), q(sum))
	if len(needs) > 0 {
		fmt.Fprintf(&b, "    needs = %s,\n", list(needs))
	}
	b.WriteString("    build = pacman(),\n)\n")
	if err := os.MkdirAll(out, 0o755); err != nil {
		return nil, err
	}
	if err := os.WriteFile(filepath.Join(out, name+".star"), []byte(b.String()), 0o644); err != nil {
		return nil, err
	}
	fmt.Printf("%s %s: written, from Arch's %s", name, version, a.Repo)
	if len(missing) > 0 {
		fmt.Printf(" (found nowhere: %s)", strings.Join(missing, ", "))
	}
	fmt.Println()
	return fromAUR, nil
}

// needsSystemd reports whether an Arch package depends on systemd.
func needsSystemd(a *archRecord) bool {
	for _, d := range a.Depends {
		n := d
		if i := strings.IndexAny(n, "<>="); i >= 0 {
			n = n[:i]
		}
		if n == "systemd" || n == "systemd-libs" || n == "libsystemd.so" {
			return true
		}
	}
	return false
}

// fileExists reports whether path is there.
func fileExists(path string) bool {
	_, err := os.Stat(path)
	return err == nil
}
