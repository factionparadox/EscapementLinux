// Package launch is the logic behind Titanium's search ("Search
// everything" on the design board): the apps installed, found from their
// .desktop files, and matching what's typed against them and against the
// windows on the plane. It knows nothing about drawing or Wayland.
package launch

import (
	"bufio"
	"os"
	"path/filepath"
	"sort"
	"strings"
)

// App is one installed program, from its .desktop file.
type App struct {
	Name     string // as people know it: "Firefox"
	Generic  string // what it is: "Web Browser"
	Keywords []string
	Exec     string // the command, field codes (%u, %F…) removed
	Terminal bool   // runs in a terminal (Crystal)
	ID       string // the file's name without .desktop, e.g. "firefox"

	// For opening files with it (Scrape): the kinds of file it opens
	// (image/png, …), its Exec line as written, with its field codes, and
	// whether it's listed among the apps at all (a helper that only opens
	// files has NoDisplay=true).
	MimeTypes []string
	RawExec   string
	Listed    bool
}

// Live is whether this is the live image (Titanium sets it). Apps marked
// X-Escapement-LiveOnly=true (Install Escapement) are listed only there.
var Live bool

// AppDirs are where .desktop files are looked for, the person's own first
// so theirs replace the system's of the same name.
func AppDirs() []string {
	home, _ := os.UserHomeDir()
	data := os.Getenv("XDG_DATA_HOME")
	if data == "" {
		data = filepath.Join(home, ".local/share")
	}
	return []string{filepath.Join(data, "applications"), "/usr/share/applications"}
}

// Apps reads every app in dirs, earlier dirs winning for the same ID, and
// leaves out what isn't meant to be listed (NoDisplay, Hidden, not an
// Application), sorted by name.
func Apps(dirs []string) []App {
	var out []App
	for _, a := range AllApps(dirs) {
		if a.Listed {
			out = append(out, a)
		}
	}
	return out
}

// AllApps is Apps with the unlisted ones too (NoDisplay helpers), which can
// still be what opens a kind of file.
func AllApps(dirs []string) []App {
	seen := map[string]bool{}
	var out []App
	for _, dir := range dirs {
		files, _ := filepath.Glob(filepath.Join(dir, "*.desktop"))
		for _, f := range files {
			id := strings.TrimSuffix(filepath.Base(f), ".desktop")
			if seen[id] {
				continue
			}
			seen[id] = true
			if a, ok := readDesktop(f); ok {
				a.ID = id
				out = append(out, a)
			}
		}
	}
	sort.Slice(out, func(i, j int) bool { return strings.ToLower(out[i].Name) < strings.ToLower(out[j].Name) })
	return out
}

// readDesktop reads a .desktop file's [Desktop Entry] group.
func readDesktop(path string) (App, bool) {
	f, err := os.Open(path)
	if err != nil {
		return App{}, false
	}
	defer f.Close()
	var a App
	in, hidden, isApp := false, false, false
	a.Listed = true
	sc := bufio.NewScanner(f)
	for sc.Scan() {
		line := strings.TrimSpace(sc.Text())
		if strings.HasPrefix(line, "[") {
			in = line == "[Desktop Entry]"
			continue
		}
		key, val, ok := strings.Cut(line, "=")
		if !in || !ok {
			continue
		}
		switch strings.TrimSpace(key) {
		case "Type":
			isApp = val == "Application"
		case "Name":
			a.Name = val
		case "GenericName":
			a.Generic = val
		case "Keywords":
			for _, k := range strings.Split(val, ";") {
				if k = strings.TrimSpace(k); k != "" {
					a.Keywords = append(a.Keywords, k)
				}
			}
		case "Exec":
			a.Exec, a.RawExec = cleanExec(val), val
		case "MimeType":
			for _, m := range strings.Split(val, ";") {
				if m = strings.TrimSpace(m); m != "" {
					a.MimeTypes = append(a.MimeTypes, m)
				}
			}
		case "Terminal":
			a.Terminal = val == "true"
		case "NoDisplay":
			if val == "true" {
				a.Listed = false
			}
		case "X-Escapement-LiveOnly":
			if val == "true" && !Live {
				a.Listed = false
			}
		case "Hidden": // deleted, as far as the spec is concerned
			hidden = val == "true"
		}
	}
	return a, isApp && !hidden && a.Name != "" && a.Exec != ""
}

// OpenCommand is the command (as arguments, not for a shell) that opens a
// file with the app: its Exec line split as the desktop entry spec quotes
// it, with %f, %F, %u and %U standing for the file (or the file added at
// the end if it has none of them), and the codes that mean nothing here
// (%i, %c, %k) left out. In Crystal if it wants a terminal.
func (a App) OpenCommand(path string) []string {
	var out []string
	used := false
	for _, w := range splitExec(a.RawExec) {
		switch w {
		case "%f", "%F", "%u", "%U":
			out = append(out, path)
			used = true
			continue
		case "%i", "%c", "%k", "%d", "%D", "%n", "%N", "%v", "%m":
			continue
		}
		out = append(out, strings.ReplaceAll(w, "%%", "%"))
	}
	if !used {
		out = append(out, path)
	}
	if a.Terminal {
		out = append([]string{"crystal", "-e"}, out...)
	}
	return out
}

// splitExec splits an Exec line into arguments: spaces separate them,
// except inside double quotes, where a backslash escapes ", `, $ and \.
func splitExec(s string) []string {
	var out []string
	var cur strings.Builder
	inArg, quoted := false, false
	for i := 0; i < len(s); i++ {
		c := s[i]
		switch {
		case quoted && c == '\\' && i+1 < len(s):
			i++
			cur.WriteByte(s[i])
		case c == '"':
			quoted, inArg = !quoted, true
		case !quoted && (c == ' ' || c == '\t'):
			if inArg {
				out = append(out, cur.String())
				cur.Reset()
				inArg = false
			}
		default:
			cur.WriteByte(c)
			inArg = true
		}
	}
	if inArg {
		out = append(out, cur.String())
	}
	return out
}

// cleanExec drops the field codes (%f, %U…) that a launcher with no file
// to open leaves out, and turns %% into %.
func cleanExec(s string) string {
	var out []string
	for _, w := range strings.Fields(s) {
		if len(w) == 2 && w[0] == '%' && w != "%%" {
			continue
		}
		out = append(out, strings.ReplaceAll(w, "%%", "%"))
	}
	return strings.Join(out, " ")
}

// Command is what to run to start the app: its Exec, inside Crystal if it
// wants a terminal.
func (a App) Command() string {
	if a.Terminal {
		return "crystal -e " + a.Exec
	}
	return a.Exec
}

// Match is how well a text matches a query: Score (higher is better, 0 is
// no match) and where in the text the match is, for marking it in red.
type Match struct {
	Score      int
	Start, End int // byte offsets of the matched part of the text
}

// MatchText matches a query against a text, ignoring case: the text
// starting with it is best, a word in it starting with it next, and it
// appearing anywhere last.
func MatchText(query, text string) Match {
	q, t := strings.ToLower(strings.TrimSpace(query)), strings.ToLower(text)
	if q == "" {
		return Match{}
	}
	i := strings.Index(t, q)
	if i < 0 {
		return Match{}
	}
	score := 1
	switch {
	case i == 0:
		score = 3
	case !isWordChar(t[i-1]):
		score = 2
	}
	return Match{Score: score, Start: i, End: i + len(q)}
}

func isWordChar(b byte) bool {
	return b >= 'a' && b <= 'z' || b >= '0' && b <= '9' || b >= 0x80
}

// AppResult is an app that matches, with where its name matched (or no
// marking, when it matched on what it is or a keyword).
type AppResult struct {
	App   App
	Match Match
}

// SearchApps returns the apps matching a query, best first: on the name
// first, then on what the app is or its keywords (so "browser" finds
// Firefox), alphabetical within a score.
func SearchApps(apps []App, query string) []AppResult {
	var out []AppResult
	for _, a := range apps {
		m := MatchText(query, a.Name)
		if m.Score > 0 {
			m.Score += 10 // a name match beats any other
		} else {
			best := MatchText(query, a.Generic).Score
			for _, k := range a.Keywords {
				best = max(best, MatchText(query, k).Score)
			}
			if best == 0 {
				continue
			}
			m = Match{Score: best} // nothing in the name to mark
		}
		out = append(out, AppResult{a, m})
	}
	sort.SliceStable(out, func(i, j int) bool { return out[i].Match.Score > out[j].Match.Score })
	return out
}
