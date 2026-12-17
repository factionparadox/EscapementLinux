// aur2star writes Escapement recipes for packages from the AUR, keeping
// each one's PKGBUILD exactly as its maintainer wrote it.
//
//	go run ./tools/aur2star vesktop-bin zfs-utils
//
// Run from the top of the repository. With no names it brings every
// package already in recipes/aur/ up to date with the AUR.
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
// which file is used. Split PKGBUILDs (several pkgname=) and sources from
// version control (git+https://…) aren't handled; aur2star says so and
// writes nothing for them. A recipe containing the line "# edited by hand"
// is never overwritten.
package main

import (
	"archive/tar"
	"compress/gzip"
	"crypto/sha256"
	"encoding/hex"
	"errors"
	"flag"
	"fmt"
	"io"
	"net/http"
	"os"
	"os/exec"
	"path/filepath"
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
	out := flag.String("out", "recipes/aur", "where to write the recipes")
	recipes := flag.String("recipes", "recipes", "the recipes the AUR packages' dependencies are matched against")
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
	known, err := recipe.LoadDirs(*recipes)
	if err != nil {
		fatal(err)
	}

	failed := 0
	for _, name := range names {
		if b, err := os.ReadFile(filepath.Join(*out, name+".star")); err == nil && strings.Contains(string(b), handEdited) {
			fmt.Printf("%s: edited by hand, left alone\n", name)
			continue
		}
		if err := translate(name, *out, known); err != nil {
			fmt.Printf("%s: %v\n", name, err)
			failed++
			continue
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

func translate(name, out string, known recipe.Set) error {
	// ── The AUR's snapshot ─────────────────────────────────────────────
	work, err := os.MkdirTemp("", "aur2star-")
	if err != nil {
		return err
	}
	defer os.RemoveAll(work)
	if err := fetchSnapshot(name, work); err != nil {
		return err
	}
	dir := filepath.Join(work, name)
	text, err := os.ReadFile(filepath.Join(dir, "PKGBUILD"))
	if err != nil {
		return fmt.Errorf("the snapshot has no PKGBUILD: %w", err)
	}

	pb, err := readPKGBUILD(dir)
	if err != nil {
		return err
	}
	if len(pb.Names) != 1 {
		return fmt.Errorf("a split PKGBUILD (%s); write this recipe by hand", strings.Join(pb.Names, ", "))
	}

	// ── Sources ────────────────────────────────────────────────────────
	type src struct {
		url, name, sum, local string
		noExtract              bool
	}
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
		switch {
		case isVCS(url):
			return fmt.Errorf("source %s comes from version control; write this recipe by hand", url)
		case url == "":
			// A file from the snapshot, copied beside the recipe.
			sources = append(sources, src{local: fname, name: fname})
		case sum == "SKIP" && isSignature(fname):
			continue // the checksum pins the file; its signature adds nothing here
		default:
			if sum == "SKIP" || sum == "none" {
				fmt.Printf("%s: working out the SHA-256 of %s\n", name, url)
				if sum, err = hashURL(url); err != nil {
					return fmt.Errorf("downloading %s: %w", url, err)
				}
			}
			sources = append(sources, src{url: url, name: fname, sum: sum, noExtract: noExtract[fname]})
		}
	}

	// ── Dependencies ───────────────────────────────────────────────────
	var missing []string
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
			if _, ok := known[n]; !ok {
				missing = append(missing, n)
				continue
			}
			got = append(got, n)
		}
		return got
	}
	needs := match(pb.Depends)
	deps := match(append(append([]string{"base", "base-devel"}, pb.MakeDepends...), pb.Depends...))

	// ── Write ──────────────────────────────────────────────────────────
	if err := os.MkdirAll(out, 0o755); err != nil {
		return err
	}
	os.RemoveAll(filepath.Join(out, name)) // files from an earlier version
	var b strings.Builder
	fmt.Fprintf(&b, "# %s, from the AUR: https://aur.archlinux.org/packages/%s\n", name, name)
	b.WriteString("#\n# Written by tools/aur2star (go run ./tools/aur2star); the PKGBUILD is\n")
	b.WriteString("# the AUR's, unchanged. Add the line \"# edited by hand\" to keep your own\n")
	b.WriteString("# changes when aur2star runs again.\n")
	if len(missing) > 0 {
		fmt.Fprintf(&b, "#\n# Left out of deps and needs, as no recipe has these names: %s\n", strings.Join(missing, ", "))
	}
	b.WriteString("\npackage(\n")
	fmt.Fprintf(&b, "    name = %s,\n    version = %s,\n", q(name), q(pb.Version))
	if pb.Description != "" {
		fmt.Fprintf(&b, "    description = %s,\n", q(pb.Description))
	}
	if pb.URL != "" {
		fmt.Fprintf(&b, "    homepage = %s,\n", q(pb.URL))
	}
	b.WriteString("    sources = [\n")
	for _, s := range sources {
		if s.local != "" {
			data, err := os.ReadFile(filepath.Join(dir, s.local))
			if err != nil {
				return fmt.Errorf("%s isn't in the snapshot", s.local)
			}
			dst := filepath.Join(out, name, s.local)
			if err := os.MkdirAll(filepath.Dir(dst), 0o755); err != nil {
				return err
			}
			if err := os.WriteFile(dst, data, 0o644); err != nil {
				return err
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
	body := string(text)
	if strings.Contains(body, `"""`) {
		return errors.New(`the PKGBUILD contains """, which can't sit in a Starlark raw string; write this recipe by hand`)
	}
	b.WriteString("    build = pkgbuild(r\"\"\"\n" + strings.TrimRight(body, "\n") + "\n\"\"\"),\n)\n")
	if err := os.WriteFile(filepath.Join(out, name+".star"), []byte(b.String()), 0o644); err != nil {
		return err
	}
	fmt.Printf("%s %s: written", name, pb.Version)
	if len(missing) > 0 {
		fmt.Printf(" (no recipe for %s)", strings.Join(missing, ", "))
	}
	fmt.Println()
	return nil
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
