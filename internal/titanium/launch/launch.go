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
}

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
	in, show, isApp := false, true, false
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
			a.Exec = cleanExec(val)
		case "Terminal":
			a.Terminal = val == "true"
		case "NoDisplay", "Hidden":
			if val == "true" {
				show = false
			}
		}
	}
	return a, isApp && show && a.Name != "" && a.Exec != ""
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
