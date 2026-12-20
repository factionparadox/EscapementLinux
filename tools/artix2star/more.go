package main

// more.go: ready-built packages from beyond Artix.
//
// Artix carries most of what anyone needs, but not all of it. Two other
// repositories of ready-built packages fill gaps, and both are made the
// same way as Artix's (Arch's own build system, the same libraries), so
// their packages install beside Artix's as they are:
//
//   - Arch Linux's multilib: the 32-bit libraries and programs for running
//     32-bit software (Steam, Wine, Proton games). Artix's lib32 already
//     has nearly all of it; what it leaves out (MangoHud's 32-bit half,
//     umu-launcher, a few GL tools) comes from here.
//   - Chaotic-AUR: thousands of popular AUR packages, already built, so
//     they install in seconds instead of compiling on the machine.
//
// Their recipes are fallbacks (package(…, fallback = True)): a package of
// the same name from Artix, or an AUR recipe someone chose, comes first.
// So does anything earlier in this list: multilib before Chaotic-AUR.
//
// What's left out, and why, goes in REPORT.md beside the recipes:
//
//   - packages that need systemd, which Escapement doesn't have: a program
//     linked against libsystemd won't start without it;
//   - kernels and their headers: Escapement's kernel comes with the ZFS
//     module built to match it, which another kernel wouldn't have;
//   - packages needing something nothing here provides (often a package
//     only in Arch's own repositories), and packages needing one that was
//     left out. A recipe is only written if everything it needs is there,
//     so whatever's offered installs.

import (
	"fmt"
	"os"
	"path/filepath"
	"sort"
	"strings"
	"time"
)

// moreRepo is one repository beyond Artix.
type moreRepo struct {
	Name   string // its name, and its recipe file's (multilib.star)
	Fn     string // the Starlark helper its recipes call
	Title  string // what it is, for the recipe file's heading
	Index  string // its package index (.db)
	Folder string // where its packages are, on its own servers
	// More folders holding the same files, tried in turn when the first
	// fails.
	Mirrors []string
	// Archive, for Arch's repositories: archive.archlinux.org keeps every
	// version ever published, as ARCHIVE/n/name/file, so a recipe written
	// today still downloads in a year. "" where there's no such archive.
	Archive string
	// What it means for rebuilding an old generation, for the recipe
	// file's heading.
	Keeps string
}

var moreRepos = []moreRepo{
	{
		Name:    "multilib",
		Fn:      "multilib",
		Title:   `Arch Linux's "multilib" repository: the 32-bit packages Artix's lib32 doesn't have`,
		Index:   "https://geo.mirror.pkgbuild.com/multilib/os/x86_64/multilib.db",
		Folder:  "https://geo.mirror.pkgbuild.com/multilib/os/x86_64",
		Archive: "https://archive.archlinux.org/packages",
		Keeps: `# Arch's archive keeps every version ever published, so these download
# for as long as it exists, and an old generation can always be rebuilt.`,
	},
	{
		Name:   "chaotic-aur",
		Fn:     "chaotic",
		Title:  "Chaotic-AUR: AUR packages, already built",
		Index:  "https://cdn-mirror.chaotic.cx/chaotic-aur/x86_64/chaotic-aur.db",
		Folder: "https://cdn-mirror.chaotic.cx/chaotic-aur/x86_64",
		Mirrors: []string{
			"https://geo-mirror.chaotic.cx/chaotic-aur/x86_64",
		},
		Keeps: `# Chaotic-AUR keeps only the newest build of each package, so a recipe
# here stops downloading once it's replaced: doas wind update fetches the
# current list. Generations already made aren't affected (the store keeps
# what they use); only rebuilding one from nothing would be.`,
	},
}

// systemdNames are dependencies that mean a package needs systemd itself.
var systemdNames = map[string]bool{
	"systemd": true, "systemd-libs": true, "libsystemd": true,
	"libsystemd.so": true, "lib32-systemd": true,
}

// moreLeft says why a package from beyond Artix was left out.
type moreLeft struct {
	repo, name, why string
}

// writeMore reads the repositories beyond Artix and writes their recipes
// into out. artix is every Artix package, byName the same by name, and
// providers every name Artix packages provide (as main worked them out).
// A repository that can't be read is reported and left out; nothing
// else stops for it.
func writeMore(out string, artix []*Package, byName map[string]*Package, providers map[string][]*Package) {
	if err := os.MkdirAll(out, 0o755); err != nil {
		fatal(err)
	}

	// ── Read each repository, keeping what Artix (or an earlier one)
	// doesn't have, and what can run here at all ──────────────────────
	var (
		taken     []*Package // the packages being considered
		takenBy   = map[string]*Package{}
		left      []moreLeft          // left out, with why
		dropped   = map[string]bool{} // names left out
		failed    []string            // repositories that couldn't be read
		shadowed  = map[string]int{}  // per repository: how many Artix has
		readCount = map[string]int{}
	)
	for _, mr := range moreRepos {
		pkgs, err := readIndex(mr.Index, mr.Name)
		if err != nil {
			fmt.Printf("%s: %v (left out)\n", mr.Name, err)
			failed = append(failed, fmt.Sprintf("%s: %v", mr.Name, err))
			continue
		}
		readCount[mr.Name] = len(pkgs)
		for _, p := range pkgs {
			switch {
			case byName[p.Name] != nil || takenBy[p.Name] != nil:
				shadowed[mr.Name]++ // Artix's (or an earlier repository's) comes first
				continue
			case isKernel(p):
				left = append(left, moreLeft{mr.Name, p.Name, "a kernel, or a kernel's headers"})
			case needsSystemdPkg(p):
				left = append(left, moreLeft{mr.Name, p.Name, "needs systemd"})
			default:
				taken = append(taken, p)
				takenBy[p.Name] = p
				continue
			}
			dropped[p.Name] = true
		}
	}

	// ── Match each dependency, as for Artix's own ──────────────────────
	// Everything Artix provides first, then these: where both provide a
	// name, Artix's package is used.
	provs := map[string][]*Package{}
	for n, ps := range providers {
		provs[n] = append([]*Package(nil), ps...)
	}
	for _, p := range taken {
		for _, v := range p.Provides {
			n := bareName(v)
			provs[n] = append(provs[n], p)
		}
	}
	has := func(n string) bool { return byName[n] != nil || takenBy[n] != nil }
	for _, p := range taken {
		seen := map[string]bool{}
	deps:
		for _, d := range p.Depends {
			n := bareName(d)
			if initRe.MatchString(n) || n == p.Name {
				continue
			}
			target := ""
			switch {
			case has(n):
				target = n
			case len(provs[n]) > 0:
				target = pickProvider(p, d, provs[n])
				if want, ok := prefer[n]; ok && has(want) {
					target = want
				}
			case dropped[n]:
				left = append(left, moreLeft{p.Repo, p.Name, fmt.Sprintf("needs `%s`, which was left out", n)})
				dropped[p.Name] = true
				break deps
			default:
				left = append(left, moreLeft{p.Repo, p.Name, fmt.Sprintf("needs `%s`, which nothing here provides", n)})
				dropped[p.Name] = true
				break deps
			}
			if initRe.MatchString(target) || target == p.Name || seen[target] {
				continue
			}
			seen[target] = true
			p.Needs = append(p.Needs, target)
		}
	}

	// ── Leave out whatever needs something left out, until nothing more
	// is: a package that's offered must install with all it needs ──────
	for changed := true; changed; {
		changed = false
		for _, p := range taken {
			if dropped[p.Name] {
				continue
			}
			for _, n := range p.Needs {
				if dropped[n] {
					left = append(left, moreLeft{p.Repo, p.Name, fmt.Sprintf("needs `%s`, which was left out", n)})
					dropped[p.Name] = true
					changed = true
					break
				}
			}
		}
	}

	// ── Write ──────────────────────────────────────────────────────────
	written := map[string]int{}
	for _, mr := range moreRepos {
		if _, ok := readCount[mr.Name]; !ok {
			continue // not read: nothing to write, and no file left behind
		}
		var pkgs []*Package
		for _, p := range taken {
			if p.Repo == mr.Name && !dropped[p.Name] {
				pkgs = append(pkgs, p)
			}
		}
		written[mr.Name] = len(pkgs)
		if err := os.WriteFile(filepath.Join(out, mr.Name+".star"), []byte(renderMore(mr, pkgs)), 0o644); err != nil {
			fatal(err)
		}
		fmt.Printf("%s: %d recipes written to %s\n", mr.Name, len(pkgs), out)
	}
	if err := writeMoreReport(filepath.Join(out, "REPORT.md"), readCount, shadowed, written, left, failed); err != nil {
		fatal(err)
	}
}

// isKernel reports whether a package is a kernel (it needs an initramfs
// maker, as every Arch kernel package does) or a kernel's headers.
func isKernel(p *Package) bool {
	if strings.HasPrefix(p.Name, "linux") && strings.HasSuffix(p.Name, "-headers") {
		return true
	}
	for _, d := range p.Depends {
		if bareName(d) == "initramfs" {
			return true
		}
	}
	return false
}

// needsSystemdPkg reports whether a package needs systemd.
func needsSystemdPkg(p *Package) bool {
	for _, d := range p.Depends {
		if systemdNames[bareName(d)] {
			return true
		}
	}
	return false
}

// renderMore writes one repository's recipes. Each package is one call to
// the repository's helper, defined at the top of the file, which turns it
// into a fallback package(…) downloading from the repository's servers
// (and Arch's archive, for Arch's).
func renderMore(mr moreRepo, pkgs []*Package) string {
	var b strings.Builder
	fmt.Fprintf(&b, `# %s.
# %d packages, as prebuilt binaries.
#
# Written by tools/artix2star (go run ./tools/artix2star; on a running
# system, doas wind update); edits here are lost the next time it runs.
# To change a package, write your own recipe for it in
# /etc/escapement/recipes.
#
# Every recipe here is a fallback: a package of the same name from Artix,
# or any recipe of your own, is used instead. Packages needing systemd,
# kernels, and packages needing something that isn't here were left out
# (REPORT.md says which). Each downloads the repository's own
# .pkg.tar.zst, checks it against the SHA-256 the repository published,
# and unpacks it into the store; pacman itself is never used.
#
%s

`, mr.Title, len(pkgs), mr.Keeps)
	folders := append([]string{mr.Folder}, mr.Mirrors...)
	qs := make([]string, len(folders))
	for i, f := range folders {
		qs[i] = q(f)
	}
	fmt.Fprintf(&b, "FOLDERS = [%s]\n", strings.Join(qs, ", "))
	archive := "[]"
	if mr.Archive != "" {
		fmt.Fprintf(&b, "ARCHIVE = %s\n", q(mr.Archive))
		archive = `["%s/%s/%s/%s" % (ARCHIVE, name[0], name, file)]`
	}
	fmt.Fprintf(&b, `
def %s(name, version, sha256, arch = "x86_64", file = None, needs = [], description = ""):
    """One package. file is only given where the repository's file name
    isn't the usual name-version-arch.pkg.tar.zst."""
    if file == None:
        file = "%%s-%%s-%%s.pkg.tar.zst" %% (name, version, arch)
    package(
        name = name,
        version = version,
        description = description,
        binary = "%%s/%%s" %% (FOLDERS[0], file),
        mirrors = ["%%s/%%s" %% (f, file) for f in FOLDERS[1:]] + %s,
        sha256 = sha256,
        needs = needs,
        build = pacman(),
        fallback = True,
    )

`, mr.Fn, archive)
	for _, p := range pkgs {
		fmt.Fprintf(&b, "%s(%s, %s, %s", mr.Fn, q(p.Name), q(p.Version), q(p.SHA256))
		if p.Arch != "x86_64" {
			fmt.Fprintf(&b, ", arch = %s", q(p.Arch))
		}
		if want := fmt.Sprintf("%s-%s-%s.pkg.tar.zst", p.Name, p.Version, p.Arch); p.File != want {
			fmt.Fprintf(&b, ", file = %s", q(p.File))
		}
		if len(p.Needs) > 0 {
			nq := make([]string, len(p.Needs))
			for i, n := range p.Needs {
				nq[i] = q(n)
			}
			fmt.Fprintf(&b, ",\n    needs = [%s]", strings.Join(nq, ", "))
		}
		if p.Description != "" {
			fmt.Fprintf(&b, ",\n    description = %s", q(p.Description))
		}
		b.WriteString(")\n")
	}
	return b.String()
}

// writeMoreReport says what was read from each repository, what was
// written, and what was left out and why.
func writeMoreReport(path string, read, shadowed, written map[string]int, left []moreLeft, failed []string) error {
	var b strings.Builder
	fmt.Fprintf(&b, "# Packages from beyond Artix\n\nWritten %s by tools/artix2star.\n\n", time.Now().UTC().Format("2 January 2006"))
	b.WriteString("| Repository | Packages | Artix has its own | Left out | Written |\n|---|---|---|---|---|\n")
	byRepo := map[string][]moreLeft{}
	for _, l := range left {
		byRepo[l.repo] = append(byRepo[l.repo], l)
	}
	for _, mr := range moreRepos {
		if _, ok := read[mr.Name]; !ok {
			fmt.Fprintf(&b, "| %s | couldn't be read | | | |\n", mr.Name)
			continue
		}
		fmt.Fprintf(&b, "| %s | %d | %d | %d | %d |\n", mr.Name, read[mr.Name], shadowed[mr.Name], len(byRepo[mr.Name]), written[mr.Name])
	}
	if len(failed) > 0 {
		b.WriteString("\n## Couldn't be read\n\n")
		for _, f := range failed {
			fmt.Fprintf(&b, "- %s\n", f)
		}
	}
	for _, mr := range moreRepos {
		ls := byRepo[mr.Name]
		if len(ls) == 0 {
			continue
		}
		sort.Slice(ls, func(i, j int) bool { return ls[i].name < ls[j].name })
		fmt.Fprintf(&b, "\n## Left out of %s\n\n", mr.Name)
		for _, l := range ls {
			fmt.Fprintf(&b, "- `%s`: %s\n", l.name, l.why)
		}
	}
	return os.WriteFile(path, []byte(b.String()), 0o644)
}
