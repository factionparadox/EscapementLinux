// pkgfile2star translates Platinum Linux's ports (CRUX-style Pkgfiles,
// written in bash) into Escapement recipes (Starlark).
//
//	go run ./tools/pkgfile2star
//
// run from the top of the Escapement repository, with PlatinumLinux cloned
// beside it. The flags (-ports, -out, -platinum-commit) and the categories
// to translate default to exactly that.
//
// For each port it:
//
//   - asks bash what the Pkgfile says (name, version, release, sources,
//     flags), so variables like $version in URLs come out expanded exactly
//     as pkgmk would have expanded them;
//   - reads the "# Depends on:" and "# Description:" comments from the file;
//   - keeps the working part of the Pkgfile (build() and anything it
//     needs) as it was written, comments and all, inside pkgfile(r"""…""");
//   - downloads every source to work out its SHA-256 (Platinum's ports
//     carried no checksums: pkgmk recorded them on first download), and
//     remembers the answers in a sums file so a second run downloads
//     nothing it has seen;
//   - copies files kept in the port folder (patches, configs) beside the
//     recipe.
//
// Running it again is safe: checksums already worked out aren't fetched
// again, a recipe that has been fixed by hand (its file contains the line
// "# edited by hand") is left alone, and a port that moves between
// recipes/ and recipes/pending/ leaves no stale copy behind.
//
// A port that can't be translated cleanly (a source that won't download, a
// file it needs that isn't there) is written to <out>/pending/ instead,
// where Escapement doesn't load it, and listed in <out>/pending/REPORT.md
// with the reason.
package main

import (
	"bufio"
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
	"regexp"
	"sort"
	"strconv"
	"strings"
	"sync"
	"time"
)

// platinumCommit is the PlatinumLinux commit the recipes were translated
// from (12 December 2026), fetched by ports that build Platinum's own
// programs.
const platinumCommit = "c62ded673f5ecfd1cc2cad102a1e4da2acb38873"

// handEdited marks a recipe someone has fixed by hand, which the
// translator then never overwrites.
const handEdited = "# edited by hand"

// Port is what a Pkgfile says, once bash has read it.
type Port struct {
	Category    string // core, desktop, lib32, platinum
	Dir         string // the port's folder
	Name        string
	Version     string
	Release     int
	Description string
	Homepage    string
	Deps        []string
	Sources     []string // as written in source=(…), expanded
	Flags       []string
	Body        string // the working part of the Pkgfile, as written
	Base        string // for lib32 ports: the port folder they build on

	// Filled in while translating.
	Fetches []fetch  // downloads, with checksums
	Files   []string // files from the port folder, by name
	Problem string   // why it went to pending/, if it did
}

// fetch is one download: its URL, the name pkgmk saved it as, and its
// SHA-256.
type fetch struct {
	URL, Name, SHA256 string
}

// skip lists ports that don't come across, and why. They are noted in the
// report rather than translated.
var skip = map[string]string{
	"pkgmk":    "Platinum's package builder: Escapement builds with sys",
	"pkgutils": "CRUX's pkgadd and friends: Escapement's store replaces them",
	"go":       "Escapement uses Go's official binary release (recipes/go.star) rather than building the bootstrap chain",
}

func main() {
	ports := flag.String("ports", "../PlatinumLinux/ports", "Platinum's ports folder")
	out := flag.String("out", "recipes", "where to write the recipes")
	sumsPath := flag.String("sums", "", "file remembering each URL's SHA-256 between runs (default <out>/.sums)")
	commit := flag.String("platinum-commit", platinumCommit, "the PlatinumLinux commit to fetch for ports that build Platinum's own programs")
	jobs := flag.Int("jobs", 6, "downloads at once")
	flag.Parse()
	categories := flag.Args()
	if len(categories) == 0 {
		categories = []string{"core", "desktop", "lib32", "platinum"}
	}
	if *sumsPath == "" {
		*sumsPath = filepath.Join(*out, ".sums")
	}

	// ── Read every port ────────────────────────────────────────────────
	var all []*Port
	var skipped []string
	for _, cat := range categories {
		dirs, err := filepath.Glob(filepath.Join(*ports, cat, "*", "Pkgfile"))
		if err != nil {
			fatal(err)
		}
		sort.Strings(dirs)
		for _, pf := range dirs {
			dir := filepath.Dir(pf)
			if why, ok := skip[filepath.Base(dir)]; ok {
				skipped = append(skipped, fmt.Sprintf("- `%s/%s`: %s", cat, filepath.Base(dir), why))
				continue
			}
			p, err := readPort(cat, dir)
			if err != nil {
				p = &Port{Category: cat, Dir: dir, Name: filepath.Base(dir), Problem: err.Error()}
			}
			all = append(all, p)
		}
	}

	// Ports that build Platinum's own programs copy them out of the
	// Platinum repository (${PLATINUM:-/platinum}/wm, …). Here that becomes
	// one more download: the repository at a fixed commit.
	repoURL := ""
	if *commit != "" {
		repoURL = "https://github.com/factionparadox/PlatinumLinux/archive/" + *commit + ".tar.gz"
	}
	for _, p := range all {
		if p.Problem == "" && strings.Contains(p.Body, "PLATINUM") {
			if repoURL == "" {
				p.Problem = "uses Platinum's own repository; run with -platinum-commit"
				continue
			}
			p.Sources = append(p.Sources, "PlatinumLinux-"+*commit+".tar.gz::"+repoURL)
			// $PLATINUM is where the repository unpacks to.
			p.Body = "# Platinum's own repository, unpacked from the download above\nPLATINUM=\"$SRC/PlatinumLinux-" + *commit + "\"\n\n" + p.Body
		}
	}

	// ── Sort sources into downloads and port files ─────────────────────
	sums := loadSums(*sumsPath)
	var want []string // URLs whose checksum isn't known yet
	for _, p := range all {
		if p.Problem != "" {
			continue
		}
		for _, s := range p.Sources {
			name, url := splitSource(s)
			if url == "" {
				// A file in the port folder. pkgmk copied directories
				// too; recipes only carry files.
				fi, err := os.Stat(portFile(p, name))
				switch {
				case err != nil:
					p.Problem = name + " isn't in the port folder"
				case fi.IsDir():
					p.Problem = name + " is a folder; file() only carries single files"
				default:
					p.Files = append(p.Files, name)
				}
				continue
			}
			p.Fetches = append(p.Fetches, fetch{URL: url, Name: name})
			if _, ok := sums.get(url); !ok {
				want = append(want, url)
			}
		}
	}

	// ── Checksums, downloading what isn't known ────────────────────────
	failed := hashAll(dedupe(want), sums, *jobs)
	if err := sums.save(*sumsPath); err != nil {
		fatal(err)
	}
	for _, p := range all {
		for i, f := range p.Fetches {
			if why, bad := failed[f.URL]; bad && p.Problem == "" {
				p.Problem = "couldn't download " + f.URL + " (" + why + ")"
			}
			p.Fetches[i].SHA256, _ = sums.get(f.URL)
		}
	}

	// ── Dependencies on ports that aren't there ────────────────────────
	have := map[string]bool{"go": true, "escapement": true} // recipes written by hand
	for _, p := range all {
		if p.Problem == "" {
			have[p.Name] = true
		}
	}
	// A port whose dependency went to pending/ can't build either, and so
	// on down the line; go round until nothing more moves.
	for moved := true; moved; {
		moved = false
		for _, p := range all {
			if p.Problem != "" {
				continue
			}
			for _, d := range p.Deps {
				if !have[d] {
					p.Problem = "depends on " + d + ", which isn't translated"
					delete(have, p.Name)
					moved = true
					break
				}
			}
		}
	}

	// ── Write ──────────────────────────────────────────────────────────
	written, kept := 0, 0
	var pending []string
	for _, p := range all {
		ready := filepath.Join(*out, p.Category)
		waiting := filepath.Join(*out, "pending", p.Category)
		// A recipe fixed by hand, in either place, stays as it is.
		if edited(ready, p.Name) || edited(waiting, p.Name) {
			kept++
			continue
		}
		dir, other := ready, waiting
		if p.Problem != "" {
			dir, other = waiting, ready
			pending = append(pending, fmt.Sprintf("- `%s/%s`: %s", p.Category, p.Name, p.Problem))
		}
		// Take away the copy from a run where it was on the other side.
		os.Remove(filepath.Join(other, p.Name+".star"))
		os.RemoveAll(filepath.Join(other, p.Name))
		if err := write(p, dir); err != nil {
			fatal(fmt.Errorf("%s: %w", p.Name, err))
		}
		if p.Problem == "" {
			written++
		}
	}
	if err := writeReport(filepath.Join(*out, "pending", "REPORT.md"), written, pending, skipped); err != nil {
		fatal(err)
	}
	fmt.Printf("%d recipes written, %d pending, %d skipped, %d edited by hand and left alone (see %s)\n",
		written, len(pending), len(skipped), kept, filepath.Join(*out, "pending", "REPORT.md"))
}

// ── Reading a Pkgfile ──────────────────────────────────────────────────

// dumpScript sources a Pkgfile the way pkgmk did and prints what it set,
// one "key value" line each. $port is set because lib32 ports source their
// 64-bit port's Pkgfile through it.
const dumpScript = `
port=$1
cd "$port" || exit 1
name= version= release=1 description= url= nostrip=
source=() flags=()
. ./Pkgfile >/dev/null || exit 1
printf 'name %s\n' "$name"
printf 'version %s\n' "$version"
printf 'release %s\n' "$release"
printf 'description %s\n' "$description"
printf 'url %s\n' "$url"
for s in "${source[@]}"; do printf 'source %s\n' "$s"; done
for f in "${flags[@]}"; do printf 'flag %s\n' "$f"; done
`

func readPort(cat, dir string) (*Port, error) {
	out, err := exec.Command("bash", "-c", dumpScript, "dump", dir).Output()
	if err != nil {
		return nil, fmt.Errorf("bash couldn't read the Pkgfile: %v", err)
	}
	p := &Port{Category: cat, Dir: dir}
	for _, line := range strings.Split(string(out), "\n") {
		k, v, _ := strings.Cut(line, " ")
		switch k {
		case "name":
			p.Name = v
		case "version":
			p.Version = v
		case "release":
			p.Release, _ = strconv.Atoi(v)
		case "description":
			p.Description = v
		case "url":
			p.Homepage = v
		case "source":
			p.Sources = append(p.Sources, v)
		case "flag":
			p.Flags = append(p.Flags, v)
		}
	}
	if p.Name == "" || p.Version == "" {
		return nil, errors.New("the Pkgfile doesn't set name and version")
	}
	if p.Release < 1 {
		p.Release = 1
	}

	raw, err := os.ReadFile(filepath.Join(dir, "Pkgfile"))
	if err != nil {
		return nil, err
	}
	text := string(raw)
	head := headerComments(text)
	p.Deps = strings.Fields(strings.ReplaceAll(head["Depends on"], ",", " "))
	if p.Description == "" {
		p.Description = head["Description"]
	}
	if p.Homepage == "" {
		p.Homepage = head["URL"]
	}

	// lib32 ports start by sourcing their 64-bit port's Pkgfile. Anything
	// that file sets up beside its metadata and build() (a _commit=, a
	// helper function) is carried in front of the lib32 port's own body.
	body := text
	if m := sourceBaseRe.FindStringSubmatch(text); m != nil {
		p.Base = filepath.Clean(filepath.Join(dir, m[1]))
		baseRaw, err := os.ReadFile(filepath.Join(p.Base, "Pkgfile"))
		if err != nil {
			return nil, fmt.Errorf("its 64-bit port %s: %v", m[1], err)
		}
		extra := strings.TrimSpace(dropFunction(workingPart(string(baseRaw)), "build"))
		body = sourceBaseRe.ReplaceAllString(text, "")
		if extra != "" {
			rel, _ := filepath.Rel(filepath.Dir(filepath.Dir(dir)), p.Base)
			body = "# from " + rel + "'s Pkgfile\n" + extra + "\n\n" + body
		}
	}
	p.Body = strings.TrimSpace(workingPart(body))
	return p, nil
}

// sourceBaseRe matches a lib32 port's line sourcing its 64-bit port.
var sourceBaseRe = regexp.MustCompile(`(?m)^\s*\.\s+"\$port/([^"]+)/Pkgfile"\s*\n`)

// headerComments reads "# Key: value" comments from the top of a Pkgfile.
func headerComments(text string) map[string]string {
	out := map[string]string{}
	for _, line := range strings.Split(text, "\n") {
		m := headerRe.FindStringSubmatch(line)
		if m != nil {
			out[m[1]] = strings.TrimSpace(m[2])
		}
	}
	return out
}

var headerRe = regexp.MustCompile(`^#\s*(Depends on|Description|URL|Maintainer|Packager):\s*(.*)$`)

// workingPart is a Pkgfile without what the recipe now says in Starlark:
// the header comments, name/version/release/description/url, and the
// source and flags arrays (which may run over several lines).
func workingPart(text string) string {
	var out []string
	lines := strings.Split(text, "\n")
	for i := 0; i < len(lines); i++ {
		line := lines[i]
		t := strings.TrimSpace(line)
		switch {
		case headerRe.MatchString(t):
			continue
		case metaRe.MatchString(line):
			continue
		case arrayRe.MatchString(line):
			// Skip to the line that closes the array.
			for !closes(lines[i]) && i+1 < len(lines) {
				i++
			}
			continue
		}
		out = append(out, line)
	}
	// Squeeze runs of blank lines left where the metadata was.
	s := strings.Join(out, "\n")
	for strings.Contains(s, "\n\n\n") {
		s = strings.ReplaceAll(s, "\n\n\n", "\n\n")
	}
	return s
}

var (
	metaRe  = regexp.MustCompile(`^(name|version|release|description|url)=`)
	arrayRe = regexp.MustCompile(`^(source|flags)=\(`)
)

// closes reports whether a line ends an array: a ")" outside quotes,
// ignoring any comment after it.
func closes(line string) bool {
	inQuote := rune(0)
	for _, c := range line {
		switch {
		case inQuote != 0:
			if c == inQuote {
				inQuote = 0
			}
		case c == '"' || c == '\'':
			inQuote = c
		case c == '#':
			return false
		case c == ')':
			return true
		}
	}
	return false
}

// dropFunction removes a top-level shell function (name() { … } ending
// with a "}" at the start of a line) from text.
func dropFunction(text, name string) string {
	lines := strings.Split(text, "\n")
	var out []string
	in := false
	for _, l := range lines {
		if !in && strings.HasPrefix(l, name+"()") {
			in = true
			continue
		}
		if in {
			if strings.HasPrefix(l, "}") {
				in = false
			}
			continue
		}
		out = append(out, l)
	}
	return strings.Join(out, "\n")
}

// portFile finds a file a port's sources name: in its own folder, or, for
// a lib32 port, in the 64-bit port's folder its source list came from.
func portFile(p *Port, name string) string {
	own := filepath.Join(p.Dir, name)
	if _, err := os.Stat(own); err != nil && p.Base != "" {
		return filepath.Join(p.Base, name)
	}
	return own
}

// splitSource splits a source=() entry the way pkgmk's _src did:
// "name::url", a bare URL (named by its last part), or a port file.
func splitSource(s string) (name, url string) {
	switch {
	case strings.Contains(s, "::"):
		name, url, _ = strings.Cut(s, "::")
		return name, url
	case strings.Contains(s, "://"):
		return s[strings.LastIndex(s, "/")+1:], s
	}
	return s, ""
}

// ── Checksums ──────────────────────────────────────────────────────────

// sumFile remembers URL → SHA-256, one "sha256 url" line each.
type sumFile struct {
	mu sync.Mutex
	m  map[string]string
}

func loadSums(path string) *sumFile {
	s := &sumFile{m: map[string]string{}}
	f, err := os.Open(path)
	if err != nil {
		return s
	}
	defer f.Close()
	sc := bufio.NewScanner(f)
	for sc.Scan() {
		if sum, url, ok := strings.Cut(sc.Text(), " "); ok {
			s.m[url] = sum
		}
	}
	return s
}

func (s *sumFile) get(url string) (string, bool) {
	s.mu.Lock()
	defer s.mu.Unlock()
	v, ok := s.m[url]
	return v, ok
}

func (s *sumFile) set(url, sum string) {
	s.mu.Lock()
	s.m[url] = sum
	s.mu.Unlock()
}

func (s *sumFile) save(path string) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	var urls []string
	for u := range s.m {
		urls = append(urls, u)
	}
	sort.Strings(urls)
	var b strings.Builder
	for _, u := range urls {
		fmt.Fprintf(&b, "%s %s\n", s.m[u], u)
	}
	if err := os.MkdirAll(filepath.Dir(path), 0o755); err != nil {
		return err
	}
	return os.WriteFile(path, []byte(b.String()), 0o644)
}

// hashAll downloads each URL, hashing it as it arrives (nothing is kept),
// jobs at a time. It returns the URLs that failed, with why.
func hashAll(urls []string, sums *sumFile, jobs int) map[string]string {
	failed := map[string]string{}
	var mu sync.Mutex
	work := make(chan string)
	var wg sync.WaitGroup
	client := &http.Client{Timeout: 30 * time.Minute}
	done := 0
	for i := 0; i < jobs; i++ {
		wg.Add(1)
		go func() {
			defer wg.Done()
			for u := range work {
				sum, err := hashURL(client, u)
				mu.Lock()
				done++
				if err != nil {
					failed[u] = err.Error()
					fmt.Printf("[%d/%d] FAILED %s: %v\n", done, len(urls), u, err)
				} else {
					sums.set(u, sum)
					fmt.Printf("[%d/%d] %s\n", done, len(urls), u)
				}
				mu.Unlock()
			}
		}()
	}
	for _, u := range urls {
		work <- u
	}
	close(work)
	wg.Wait()
	return failed
}

// hashURL downloads one URL and returns its SHA-256, trying three times.
func hashURL(c *http.Client, url string) (string, error) {
	var last error
	for try := 0; try < 3; try++ {
		resp, err := c.Get(url)
		if err != nil {
			last = err
			continue
		}
		if resp.StatusCode != http.StatusOK {
			resp.Body.Close()
			last = fmt.Errorf("HTTP %d", resp.StatusCode)
			if resp.StatusCode == 404 {
				break // it won't appear by asking again
			}
			continue
		}
		h := sha256.New()
		_, err = io.Copy(h, resp.Body)
		resp.Body.Close()
		if err != nil {
			last = err
			continue
		}
		return hex.EncodeToString(h.Sum(nil)), nil
	}
	return "", last
}

func dedupe(in []string) []string {
	seen := map[string]bool{}
	var out []string
	for _, s := range in {
		if !seen[s] {
			seen[s] = true
			out = append(out, s)
		}
	}
	return out
}

// ── Writing a recipe ───────────────────────────────────────────────────

// edited reports whether dir/<name>.star has been fixed by hand.
func edited(dir, name string) bool {
	b, err := os.ReadFile(filepath.Join(dir, name+".star"))
	return err == nil && strings.Contains(string(b), handEdited)
}

// write puts a port's recipe at dir/<name>.star, and its port files in
// dir/<name>/.
func write(p *Port, dir string) error {
	if err := os.MkdirAll(dir, 0o755); err != nil {
		return err
	}
	for _, f := range p.Files {
		data, err := os.ReadFile(portFile(p, f))
		if err != nil {
			return err
		}
		dst := filepath.Join(dir, p.Name, f)
		if err := os.MkdirAll(filepath.Dir(dst), 0o755); err != nil {
			return err
		}
		if err := os.WriteFile(dst, data, 0o644); err != nil {
			return err
		}
	}
	return os.WriteFile(filepath.Join(dir, p.Name+".star"), []byte(render(p)), 0o644)
}

// render writes the Starlark for one port.
func render(p *Port) string {
	var b strings.Builder
	rel := p.Category + "/" + filepath.Base(p.Dir)
	fmt.Fprintf(&b, "# %s, translated from Platinum Linux's ports/%s/Pkgfile.\n", p.Name, rel)
	if p.Problem != "" {
		fmt.Fprintf(&b, "# PENDING: %s\n", p.Problem)
	}
	b.WriteString("\npackage(\n")
	fmt.Fprintf(&b, "    name = %s,\n", quote(p.Name))
	fmt.Fprintf(&b, "    version = %s,\n", quote(p.Version))
	if p.Release != 1 {
		fmt.Fprintf(&b, "    release = %d,\n", p.Release)
	}
	if p.Description != "" {
		fmt.Fprintf(&b, "    description = %s,\n", quote(p.Description))
	}
	if p.Homepage != "" {
		fmt.Fprintf(&b, "    homepage = %s,\n", quote(p.Homepage))
	}
	b.WriteString("    sources = [\n")
	for _, f := range p.Fetches {
		sum := f.SHA256
		if sum == "" {
			sum = strings.Repeat("0", 64) // pending: not known
		}
		urlName := f.URL[strings.LastIndex(f.URL, "/")+1:]
		if f.Name != urlName {
			fmt.Fprintf(&b, "        fetch(\n            %s,\n            sha256 = %s,\n            name = %s,\n        ),\n", quote(f.URL), quote(sum), quote(f.Name))
		} else {
			fmt.Fprintf(&b, "        fetch(\n            %s,\n            sha256 = %s,\n        ),\n", quote(f.URL), quote(sum))
		}
	}
	for _, f := range p.Files {
		fmt.Fprintf(&b, "        file(%s),\n", quote(p.Name+"/"+f))
	}
	b.WriteString("    ],\n")
	if len(p.Deps) > 0 {
		fmt.Fprintf(&b, "    deps = %s,\n", list(p.Deps))
	}
	if len(p.Flags) > 0 {
		fmt.Fprintf(&b, "    flags = %s,\n", list(p.Flags))
	}
	b.WriteString("    build = pkgfile(" + longString(p.Body) + "),\n")
	b.WriteString(")\n")
	return b.String()
}

// longString writes a Pkgfile body as a raw triple-quoted Starlark string,
// indented to sit inside the call, so it reads as the Pkgfile did. A body
// that itself contains """ (none of Platinum's do) falls back to an
// ordinary quoted string.
func longString(body string) string {
	if strings.Contains(body, `"""`) || strings.HasSuffix(body, `"`) || strings.HasSuffix(body, `\`) {
		return strconv.Quote(body)
	}
	return "r\"\"\"\n" + body + "\n\"\"\""
}

func quote(s string) string { return strconv.Quote(s) }

func list(items []string) string {
	q := make([]string, len(items))
	for i, s := range items {
		q[i] = quote(s)
	}
	one := "[" + strings.Join(q, ", ") + "]"
	if len(one) < 70 {
		return one
	}
	return "[\n        " + strings.Join(q, ",\n        ") + ",\n    ]"
}

func writeReport(path string, written int, pending, skipped []string) error {
	if err := os.MkdirAll(filepath.Dir(path), 0o755); err != nil {
		return err
	}
	var b strings.Builder
	b.WriteString("# Ports waiting to come across\n\n")
	fmt.Fprintf(&b, "pkgfile2star translated %d of Platinum's ports into recipes. ", written)
	b.WriteString("The ones below are kept here, where Escapement doesn't load them, until they're fixed by hand.\n\n")
	b.WriteString("## Pending\n\n")
	if len(pending) == 0 {
		b.WriteString("None.\n")
	}
	for _, l := range pending {
		b.WriteString(l + "\n")
	}
	b.WriteString("\n## Not translated on purpose\n\n")
	for _, l := range skipped {
		b.WriteString(l + "\n")
	}
	return os.WriteFile(path, []byte(b.String()), 0o644)
}

func fatal(err error) {
	fmt.Fprintln(os.Stderr, "pkgfile2star:", err)
	os.Exit(1)
}
