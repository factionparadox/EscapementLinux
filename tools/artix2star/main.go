// artix2star writes Escapement recipes for every package in Artix Linux's
// repositories, so that wind can install any of them from Artix's prebuilt
// binaries.
//
//	go run ./tools/artix2star
//
// Run from the top of the repository, it reads the package indexes of
// Artix's system, world, galaxy and lib32 repositories and writes one
// recipe file per repository into recipes/artix/, plus a REPORT.md saying
// what couldn't be matched. Running it again brings the recipes up to date
// with Artix.
//
// Every recipe is a binary package: Artix's .pkg.tar.zst, its SHA-256 (from
// the index, so nothing needs downloading to write the recipes) and the
// packages it needs to run. Each downloads from an Artix mirror first,
// which has a version the moment it's published, and falls back to Artix's
// archive (archive.artixlinux.org), which keeps every version ever
// published but catches up a little later. Mirrors delete a version once a
// newer one arrives; the archive never does, so a recipe written today
// still downloads in a year and a generation can always be rebuilt.
//
// Only Artix's packages are used, never pacman: wind downloads, checks and
// unpacks them into /store itself.
//
// Then, into recipes/more/, the ready-built packages Artix doesn't carry
// from two repositories beyond it (see more.go): Arch's multilib (the
// 32-bit pieces Artix's lib32 leaves out, MangoHud's and umu-launcher
// among them) and Chaotic-AUR (thousands of AUR packages, built). Those
// recipes are fallbacks: Artix's own package, or an AUR recipe someone
// chose, always comes first.
package main

import (
	"archive/tar"
	"bufio"
	"bytes"
	"compress/gzip"
	"flag"
	"fmt"
	"io"
	"net/http"
	"os"
	"path"
	"path/filepath"
	"regexp"
	"sort"
	"strconv"
	"strings"
	"time"

	"github.com/klauspost/compress/zstd"
)

// Package is one entry of a repository index (its "desc" file).
type Package struct {
	Repo        string
	Name        string
	Version     string // with epoch and release: 1:26.3.2-1
	Arch        string // x86_64 or any
	File        string // the .pkg.tar.zst's file name
	SHA256      string
	Description string
	Depends     []string // as written: names, maybe with versions, maybe virtual
	Provides    []string // other names it answers to, maybe with versions

	Needs []string // Depends, matched to real packages
}

// prefer settles virtual names that several packages provide, where the
// first in repository order isn't the right one for Escapement.
var prefer = map[string]string{
	// The kernel needs something to make its initramfs. dracut builds
	// one for any system, and OpenZFS ships its dracut support.
	"initramfs": "dracut",
	// Escapement's desktop uses seatd for seats; elogind is what other
	// programs expect when they ask for logind.
	"logind": "elogind",
	// The Framework 13 Pro's graphics are Intel's.
	"vulkan-driver":       "vulkan-intel",
	"lib32-vulkan-driver": "lib32-vulkan-intel",
	"opengl-driver":       "mesa",
	"lib32-opengl-driver": "lib32-mesa",
	// Titanium runs on river, a wlroots compositor.
	"wayland-compositor":      "river",
	"xdg-desktop-portal-impl": "xdg-desktop-portal-wlr",
	"chromium":                "chromium",
	"tessdata":                "tesseract-data-eng",
}

// initRe matches Artix's init-specific packages: service scripts for one
// of its inits (dbus-openrc, elogind-runit, …), the inits themselves, and
// the virtual names that stand for them. Escapement has its own init and
// writes its own rc scripts, so needs on these are left out.
var initRe = regexp.MustCompile(`(-(openrc|runit|s6|dinit|66|suite66)$)|^(openrc|runit|s6|dinit|66|suite66|s6-rc|svc-manager)$|^(init|logind|svc)-`)

// skip lists packages Escapement writes recipes for itself, which an Artix
// recipe of the same name would clash with.
var skip = map[string]string{
	"go": "recipes/go.star uses Go's official binary release",
}

func main() {
	mirror := flag.String("mirror", "https://mirrors.dotsrc.org/artix-linux/repos", "where to read the repository indexes")
	archive := flag.String("archive", "https://archive.artixlinux.org/packages", "where the recipes download packages from")
	out := flag.String("out", "recipes/artix", "where to write the recipes")
	reposFlag := flag.String("repos", "system,world,galaxy,lib32", "repositories, highest priority first (as in Artix's pacman.conf)")
	moreOut := flag.String("more-out", "recipes/more", "where to write the recipes from beyond Artix (multilib, Chaotic-AUR); \"\" for none")
	flag.Parse()
	repos := strings.Split(*reposFlag, ",")

	// ── Read the indexes ───────────────────────────────────────────────
	var all []*Package
	byName := map[string]*Package{}
	for _, repo := range repos {
		url := fmt.Sprintf("%s/%s/os/x86_64/%s.db", *mirror, repo, repo)
		pkgs, err := readIndex(url, repo)
		if err != nil {
			fatal(fmt.Errorf("%s: %w", repo, err))
		}
		fmt.Printf("%s: %d packages\n", repo, len(pkgs))
		for _, p := range pkgs {
			if _, ok := skip[p.Name]; ok {
				continue
			}
			// The same name in two repositories: the earlier repository
			// wins, as it does for pacman.
			if _, seen := byName[p.Name]; seen {
				continue
			}
			byName[p.Name] = p
			all = append(all, p)
		}
	}

	// ── Match each dependency to a package ─────────────────────────────
	// providers maps each name a package answers to (its own and its
	// provides=) to the packages answering to it, in repository order.
	providers := map[string][]*Package{}
	for _, p := range all {
		for _, v := range p.Provides {
			n := bareName(v)
			providers[n] = append(providers[n], p)
		}
	}
	// Our own recipes answer to their names too.
	for n := range skip {
		byName[n] = &Package{Name: n}
	}

	unmatched := map[string][]string{} // missing name → packages wanting it
	chosen := map[string]string{}      // virtual name → package picked, where there was a choice
	initNeeds := map[string]bool{}     // init-specific needs left out
	for _, p := range all {
		seen := map[string]bool{}
		for _, d := range p.Depends {
			n := bareName(d)
			if initRe.MatchString(n) {
				initNeeds[n] = true
				continue
			}
			target := ""
			switch {
			case byName[n] != nil:
				target = n
			case len(providers[n]) > 0:
				target = pickProvider(p, d, providers[n])
				if want, ok := prefer[n]; ok && byName[want] != nil {
					target = want
				}
				if len(providers[n]) > 1 && !strings.HasPrefix(p.Name, "lib32-") {
					chosen[n] = target
				}
			default:
				unmatched[n] = append(unmatched[n], p.Name)
				continue
			}
			if initRe.MatchString(target) {
				initNeeds[n] = true
				continue
			}
			if target != p.Name && !seen[target] {
				seen[target] = true
				p.Needs = append(p.Needs, target)
			}
		}
	}

	// ── Write ──────────────────────────────────────────────────────────
	if err := os.MkdirAll(*out, 0o755); err != nil {
		fatal(err)
	}
	for _, repo := range repos {
		var pkgs []*Package
		for _, p := range all {
			if p.Repo == repo {
				pkgs = append(pkgs, p)
			}
		}
		if err := os.WriteFile(filepath.Join(*out, repo+".star"), []byte(render(repo, *mirror, *archive, pkgs)), 0o644); err != nil {
			fatal(err)
		}
	}
	if err := writeProvides(filepath.Join(*out, "PROVIDES"), providers, byName, prefer); err != nil {
		fatal(err)
	}
	if err := writeReport(filepath.Join(*out, "REPORT.md"), len(all), unmatched, chosen, keys(initNeeds)); err != nil {
		fatal(err)
	}
	fmt.Printf("%d recipes written to %s; %d names nothing provides (see REPORT.md)\n", len(all), *out, len(unmatched))

	// ── Beyond Artix ───────────────────────────────────────────────────
	if *moreOut != "" {
		writeMore(*moreOut, all, byName, providers)
	}
}

// ── Reading an index ───────────────────────────────────────────────────

// readIndex downloads a repository's .db (a tar with a folder per
// package, each holding a "desc" file, compressed with gzip or, as
// Chaotic-AUR does, zstd) and reads every package from it.
func readIndex(url, repo string) ([]*Package, error) {
	client := &http.Client{Timeout: 5 * time.Minute}
	resp, err := client.Get(url)
	if err != nil {
		return nil, err
	}
	defer resp.Body.Close()
	if resp.StatusCode != http.StatusOK {
		return nil, fmt.Errorf("%s: HTTP %d", url, resp.StatusCode)
	}
	// Which compression: by the first bytes, not the name (both kinds are
	// called .db).
	body := bufio.NewReader(resp.Body)
	magic, _ := body.Peek(4)
	var rd io.Reader
	switch {
	case bytes.HasPrefix(magic, []byte{0x1f, 0x8b}):
		gz, err := gzip.NewReader(body)
		if err != nil {
			return nil, fmt.Errorf("%s: %w", url, err)
		}
		rd = gz
	case bytes.Equal(magic, []byte{0x28, 0xb5, 0x2f, 0xfd}):
		zr, err := zstd.NewReader(body)
		if err != nil {
			return nil, fmt.Errorf("%s: %w", url, err)
		}
		defer zr.Close()
		rd = zr
	default:
		return nil, fmt.Errorf("%s is neither gzip nor zstd", url)
	}
	tr := tar.NewReader(rd)
	var pkgs []*Package
	for {
		h, err := tr.Next()
		if err == io.EOF {
			break
		}
		if err != nil {
			return nil, err
		}
		if path.Base(h.Name) != "desc" {
			continue
		}
		p, err := parseDesc(tr)
		if err != nil {
			return nil, fmt.Errorf("%s: %w", h.Name, err)
		}
		p.Repo = repo
		pkgs = append(pkgs, p)
	}
	sort.Slice(pkgs, func(i, j int) bool { return pkgs[i].Name < pkgs[j].Name })
	return pkgs, nil
}

// parseDesc reads a desc file: sections headed %NAME%, each followed by
// its values one per line, ending at a blank line.
func parseDesc(r io.Reader) (*Package, error) {
	fields := map[string][]string{}
	key := ""
	sc := bufio.NewScanner(r)
	sc.Buffer(make([]byte, 1<<20), 1<<20)
	for sc.Scan() {
		line := sc.Text()
		switch {
		case strings.HasPrefix(line, "%") && strings.HasSuffix(line, "%") && len(line) > 2:
			key = strings.Trim(line, "%")
		case line == "":
			key = ""
		case key != "":
			fields[key] = append(fields[key], line)
		}
	}
	if err := sc.Err(); err != nil {
		return nil, err
	}
	one := func(k string) string {
		if v := fields[k]; len(v) > 0 {
			return v[0]
		}
		return ""
	}
	p := &Package{
		Name:        one("NAME"),
		Version:     one("VERSION"),
		Arch:        one("ARCH"),
		File:        one("FILENAME"),
		SHA256:      one("SHA256SUM"),
		Description: one("DESC"),
		Depends:     fields["DEPENDS"],
		Provides:    fields["PROVIDES"],
	}
	if p.Name == "" || p.Version == "" || p.File == "" || len(p.SHA256) != 64 {
		return nil, fmt.Errorf("incomplete entry for %q", p.Name)
	}
	return p, nil
}

// pickProvider chooses among the packages providing a dependency. A
// versioned library dependency (libgomp.so=1-64) goes to the package
// providing exactly that, which tells the 64-bit library from its lib32-
// twin (libgomp.so=1-32). Otherwise a lib32- package prefers a lib32-
// provider and every other package prefers one that isn't, and after that
// the first in repository order wins.
func pickProvider(p *Package, dep string, cands []*Package) string {
	if strings.Contains(dep, "=") {
		for _, c := range cands {
			for _, v := range c.Provides {
				if v == dep {
					return c.Name
				}
			}
		}
	}
	want32 := strings.HasPrefix(p.Name, "lib32-")
	for _, c := range cands {
		if strings.HasPrefix(c.Name, "lib32-") == want32 {
			return c.Name
		}
	}
	return cands[0].Name
}

// bareName strips a version from a dependency or provide: "glibc>=2.40"
// and "libacl.so=1-64" become "glibc" and "libacl.so".
func bareName(s string) string {
	if i := strings.IndexAny(s, "<>="); i >= 0 {
		return s[:i]
	}
	return s
}

// ── Writing recipes ────────────────────────────────────────────────────

// kernelRe picks out kernel packages (linux, linux-lts, linux-zen, …) but
// not the headers, firmware and documentation that share the prefix.
var kernelRe = regexp.MustCompile(`^linux(-[a-z0-9]+)?$`)

var notKernel = map[string]bool{
	"linux-firmware": true, "linux-headers": true, "linux-api-headers": true,
	"linux-docs": true, "linux-tools": true, "linux-tools-meta": true,
}

// kernelExtra puts a kernel package's image in boot/, where each
// generation's boot files are collected for the boot menu to find. Arch
// packages keep it in /usr/lib/modules/<version>/vmlinuz and leave
// installing it to a pacman hook, which Escapement doesn't run.
const kernelExtra = `for k in usr/lib/modules/*/vmlinuz; do
    [ -e "$k" ] || continue
    v=${k#usr/lib/modules/}
    install -Dm644 "$k" "boot/vmlinuz-${v%/vmlinuz}"
done`

// render writes one repository's recipes. Each package is one artix(…)
// call; artix() is defined at the top of the file and turns it into a
// package(…) with the download URL worked out from the archive's layout.
func render(repo, mirror, archive string, pkgs []*Package) string {
	var b strings.Builder
	fmt.Fprintf(&b, `# Artix Linux's %q repository: %d packages, as prebuilt binaries.
#
# Written by tools/artix2star (go run ./tools/artix2star); edits here are
# lost the next time it runs. To change a package, write your own recipe
# for it in /etc/escapement/recipes, which takes precedence over these.
#
# Each package downloads Artix's own .pkg.tar.zst (from a mirror, or from
# Artix's archive once the mirrors have moved on to a newer version),
# checks it against the SHA-256 Artix published, and unpacks it into the
# store. needs = […] are the packages it needs to run, which go into the
# same generation with it. pacman itself is never used.

MIRROR = %q
ARCHIVE = %q

def artix(name, version, sha256, arch = "x86_64", file = None, needs = [], description = "", extra = ""):
    """One Artix package. file is only given where Artix's file name isn't
    the usual name-version-arch.pkg.tar.zst."""
    if file == None:
        file = "%%s-%%s-%%s.pkg.tar.zst" %% (name, version, arch)
    package(
        name = name,
        version = version,
        description = description,
        binary = "%%s/%s/os/x86_64/%%s" %% (MIRROR, file),
        mirrors = ["%%s/%%s/%%s/%%s" %% (ARCHIVE, name[0], name, file)],
        sha256 = sha256,
        needs = needs,
        build = pacman(extra = extra),
    )

`, repo, len(pkgs), mirror, archive, repo)
	for _, p := range pkgs {
		fmt.Fprintf(&b, "artix(%s, %s, %s", q(p.Name), q(p.Version), q(p.SHA256))
		if p.Arch != "x86_64" {
			fmt.Fprintf(&b, ", arch = %s", q(p.Arch))
		}
		if want := fmt.Sprintf("%s-%s-%s.pkg.tar.zst", p.Name, p.Version, p.Arch); p.File != want {
			fmt.Fprintf(&b, ", file = %s", q(p.File))
		}
		if len(p.Needs) > 0 {
			qs := make([]string, len(p.Needs))
			for i, n := range p.Needs {
				qs[i] = q(n)
			}
			fmt.Fprintf(&b, ",\n    needs = [%s]", strings.Join(qs, ", "))
		}
		if p.Description != "" {
			fmt.Fprintf(&b, ",\n    description = %s", q(p.Description))
		}
		if kernelRe.MatchString(p.Name) && !notKernel[p.Name] {
			fmt.Fprintf(&b, ",\n    extra = %s", q(kernelExtra))
		}
		b.WriteString(")\n")
	}
	return b.String()
}

func q(s string) string { return strconv.Quote(s) }

func writeReport(path string, total int, unmatched map[string][]string, chosen map[string]string, initNeeds []string) error {
	var b strings.Builder
	fmt.Fprintf(&b, "# Artix recipes\n\n%d packages, written %s by tools/artix2star.\n\n", total, time.Now().UTC().Format("2 January 2006"))
	b.WriteString("## Needs that nothing provides\n\n")
	b.WriteString("These names appear in packages' dependencies, but no package in the repositories read answers to them (usually something Artix leaves to Arch's own repositories, or a systemd piece Artix doesn't ship). The packages wanting them are written without that need; installing one may need a recipe of your own for it.\n\n")
	names := keys(unmatched)
	if len(names) == 0 {
		b.WriteString("None.\n")
	}
	for _, n := range names {
		who := unmatched[n]
		sort.Strings(who)
		if len(who) > 6 {
			who = append(who[:6], fmt.Sprintf("and %d more", len(unmatched[n])-6))
		}
		fmt.Fprintf(&b, "- `%s`, wanted by %s\n", n, strings.Join(who, ", "))
	}
	b.WriteString("\n## Init pieces left out\n\nArtix ships service scripts for each of its inits. Escapement has its own init and rc scripts, so needs on these were dropped:\n\n")
	for _, n := range initNeeds {
		fmt.Fprintf(&b, "`%s` ", n)
	}
	b.WriteString("\n")
	b.WriteString("\n## Names several packages provide\n\nWhere a dependency names something several packages provide, this one was picked (change `prefer` in tools/artix2star to choose differently):\n\n")
	for _, n := range keys(chosen) {
		fmt.Fprintf(&b, "- `%s` → `%s`\n", n, chosen[n])
	}
	return os.WriteFile(path, []byte(b.String()), 0o644)
}

func keys[V any](m map[string]V) []string {
	out := make([]string, 0, len(m))
	for k := range m {
		out = append(out, k)
	}
	sort.Strings(out)
	return out
}

func fatal(err error) {
	fmt.Fprintln(os.Stderr, "artix2star:", err)
	os.Exit(1)
}

// writeProvides writes PROVIDES: every name an Artix package answers to
// without being called it (pacman's provides=), and the package that
// answers, one "name package" per line. aur2star reads it to match the
// AUR's dependencies, which use Arch's names for things (dbus-python is
// Artix's python-dbus, org.freedesktop.secrets is gnome-keyring, …).
// Where several packages answer, the preferred one or the first (in
// repository order) is written, as for Artix's own packages.
func writeProvides(path string, providers map[string][]*Package, byName map[string]*Package, prefer map[string]string) error {
	var b strings.Builder
	b.WriteString("# Names Artix packages provide, and the package that provides each.\n")
	b.WriteString("# Written by tools/artix2star; read by tools/aur2star.\n")
	for _, n := range keys(providers) {
		if byName[n] != nil {
			continue // a package's own name
		}
		target := providers[n][0].Name
		if want, ok := prefer[n]; ok && byName[want] != nil {
			target = want
		}
		fmt.Fprintf(&b, "%s %s\n", n, target)
	}
	return os.WriteFile(path, []byte(b.String()), 0o644)
}
