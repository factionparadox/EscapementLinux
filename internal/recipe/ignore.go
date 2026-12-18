package recipe

import (
	"bufio"
	"os"
	"path"
	"path/filepath"
	"strings"
)

// ignore.go: what a local("…") source leaves out. A checkout holds more
// than its source: its history (.git), and whatever building in it made
// (the wind someone built to make the live image, the image itself, test
// snapshots). None of that is the package's source. Left in, a second
// `wind iso` would read the first image to fingerprint the source, then
// copy it into the escapement package, and so into the next image.
//
// So both fingerprinting (HashDir) and copying the source for a build
// (the store's copyLocal) leave out .git and what the source's own
// .gitignore lists. The .gitignore rules understood are the plain ones a
// source tree uses:
//
//	/wind            a name at the top, exactly
//	/*.iso           a pattern at the top
//	internal/tui/testdata/   a path from the top (a / in the middle anchors it)
//	*.o              a name pattern anywhere
//
// A trailing / means folders only. Negations (!) aren't understood, and
// such lines are skipped.

// Ignore says whether a path in a local source (relative, with /) is left
// out. isDir says whether it's a folder.
type Ignore func(rel string, isDir bool) bool

// IgnoreFor reads dir's .gitignore and returns what dir leaves out.
func IgnoreFor(dir string) Ignore {
	type rule struct {
		pattern  string
		anchored bool // matched against the whole path from the top
		dirOnly  bool
	}
	var rules []rule
	if f, err := os.Open(filepath.Join(dir, ".gitignore")); err == nil {
		sc := bufio.NewScanner(f)
		for sc.Scan() {
			l := strings.TrimSpace(sc.Text())
			if l == "" || strings.HasPrefix(l, "#") || strings.HasPrefix(l, "!") {
				continue
			}
			r := rule{}
			if strings.HasSuffix(l, "/") {
				r.dirOnly = true
				l = strings.TrimSuffix(l, "/")
			}
			if strings.HasPrefix(l, "/") || strings.Contains(l, "/") {
				r.anchored = true
				l = strings.TrimPrefix(l, "/")
			}
			r.pattern = l
			rules = append(rules, r)
		}
		f.Close()
	}
	return func(rel string, isDir bool) bool {
		rel = filepath.ToSlash(rel)
		if path.Base(rel) == ".git" {
			return true
		}
		for _, r := range rules {
			if r.dirOnly && !isDir {
				continue
			}
			target := path.Base(rel)
			if r.anchored {
				target = rel
			}
			if ok, _ := path.Match(r.pattern, target); ok {
				return true
			}
		}
		return false
	}
}
