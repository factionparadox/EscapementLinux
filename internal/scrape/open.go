package scrape

import (
	"bufio"
	"net/http"
	"os"
	"path/filepath"
	"sort"
	"strconv"
	"strings"

	"github.com/factionparadox/EscapementLinux/internal/titanium/launch"
)

// Opening an egg: what kind of file it is (its MIME type), then which app
// opens that kind, as the freedesktop.org specs have it, so the choices
// made for other programs hold in Scrape too.

// glob is one line of shared-mime-info's globs2: a pattern and its type.
type glob struct {
	weight  int
	typ     string
	pattern string
}

// globs are read once, the first time a type is asked for.
var globs []glob

// mimeDirs are where shared-mime-info's database lives, the person's own
// first.
func mimeDirs() []string {
	home, _ := os.UserHomeDir()
	data := os.Getenv("XDG_DATA_HOME")
	if data == "" {
		data = filepath.Join(home, ".local/share")
	}
	return []string{filepath.Join(data, "mime"), "/usr/share/mime"}
}

// loadGlobs reads globs2 ("weight:type:pattern" a line), heaviest first,
// and longer patterns before shorter ones of the same weight (so
// "*.tar.gz" wins over "*.gz").
func loadGlobs() {
	for _, d := range mimeDirs() {
		f, err := os.Open(filepath.Join(d, "globs2"))
		if err != nil {
			continue
		}
		sc := bufio.NewScanner(f)
		for sc.Scan() {
			line := sc.Text()
			if strings.HasPrefix(line, "#") {
				continue
			}
			parts := strings.SplitN(line, ":", 4)
			if len(parts) < 3 {
				continue
			}
			w, err := strconv.Atoi(parts[0])
			if err != nil {
				w = 50 // the spec's default weight
			}
			globs = append(globs, glob{w, parts[1], parts[2]})
		}
		f.Close()
	}
	sort.SliceStable(globs, func(i, j int) bool {
		if globs[i].weight != globs[j].weight {
			return globs[i].weight > globs[j].weight
		}
		return len(globs[i].pattern) > len(globs[j].pattern)
	})
}

// MimeType is what kind of file path is: from its name, by
// shared-mime-info's patterns; failing that, from its first bytes; a nest
// is inode/directory.
func MimeType(path string) string {
	if fi, err := os.Stat(path); err == nil && fi.IsDir() {
		return "inode/directory"
	}
	if globs == nil {
		loadGlobs()
	}
	name := filepath.Base(path)
	lower := strings.ToLower(name)
	for _, g := range globs {
		if ok, _ := filepath.Match(g.pattern, name); ok {
			return g.typ
		}
		if ok, _ := filepath.Match(strings.ToLower(g.pattern), lower); ok {
			return g.typ
		}
	}
	// Its first bytes: Go's sniffing knows text, images, PDF, archives…
	if f, err := os.Open(path); err == nil {
		buf := make([]byte, 512)
		n, _ := f.Read(buf)
		f.Close()
		t := http.DetectContentType(buf[:n])
		t, _, _ = strings.Cut(t, ";")
		if t == "application/octet-stream" && n == 0 {
			return "text/plain" // an empty file is something to write in
		}
		return t
	}
	return "application/octet-stream"
}

// mimeappsFiles are the mimeapps.list files in the order the spec reads
// them: the person's first, then the system's.
func mimeappsFiles() []string {
	home, _ := os.UserHomeDir()
	cfg := os.Getenv("XDG_CONFIG_HOME")
	if cfg == "" {
		cfg = filepath.Join(home, ".config")
	}
	data := os.Getenv("XDG_DATA_HOME")
	if data == "" {
		data = filepath.Join(home, ".local/share")
	}
	return []string{
		filepath.Join(cfg, "mimeapps.list"),
		"/etc/xdg/mimeapps.list",
		filepath.Join(data, "applications/mimeapps.list"),
		"/usr/share/applications/mimeapps.list",
	}
}

// defaults reads the [Default Applications] chosen for a type, in order.
func defaults(typ string) []string {
	var ids []string
	for _, path := range mimeappsFiles() {
		f, err := os.Open(path)
		if err != nil {
			continue
		}
		in := false
		sc := bufio.NewScanner(f)
		for sc.Scan() {
			line := strings.TrimSpace(sc.Text())
			if strings.HasPrefix(line, "[") {
				in = line == "[Default Applications]"
				continue
			}
			k, v, ok := strings.Cut(line, "=")
			if in && ok && strings.TrimSpace(k) == typ {
				for _, id := range strings.Split(v, ";") {
					if id = strings.TrimSuffix(strings.TrimSpace(id), ".desktop"); id != "" {
						ids = append(ids, id)
					}
				}
			}
		}
		f.Close()
	}
	return ids
}

// AppFor finds the app that opens a kind of file: the default chosen in
// mimeapps.list if it's installed, else the first installed app that says
// it opens that kind. For text of any sort, a text editor will do; failing
// all that, ok is false.
func AppFor(typ string) (launch.App, bool) {
	apps := launch.AllApps(launch.AppDirs())
	byID := map[string]launch.App{}
	for _, a := range apps {
		byID[a.ID] = a
	}
	for _, id := range defaults(typ) {
		if a, ok := byID[id]; ok {
			return a, true
		}
	}
	// Otherwise an app that says it opens the kind: the person's own
	// first (one they put there is likelier the one they want), then the
	// system's, listed apps before helpers, by name.
	own := launch.AllApps(launch.AppDirs()[:1])
	opens := func(t string) (launch.App, bool) {
		for _, set := range [][]launch.App{own, apps} {
			for _, listed := range []bool{true, false} {
				for _, a := range set {
					if a.Listed != listed {
						continue
					}
					for _, m := range a.MimeTypes {
						if m == t {
							return a, true
						}
					}
				}
			}
		}
		return launch.App{}, false
	}
	if a, ok := opens(typ); ok {
		return a, true
	}
	// Any text (source code, config, a log) opens in a text editor.
	if strings.HasPrefix(typ, "text/") || typ == "application/json" || typ == "application/xml" ||
		typ == "application/x-shellscript" || typ == "application/toml" {
		if a, ok := opens("text/plain"); ok {
			return a, true
		}
	}
	return launch.App{}, false
}

// OpenWith is the command that opens path in the right app, and the app's
// name; if nothing opens that kind of file, text opens in Crystal with the
// editor $EDITOR names (or Jewel), and anything else gets nil.
func OpenWith(path string) (argv []string, app string) {
	typ := MimeType(path)
	if a, ok := AppFor(typ); ok {
		return a.OpenCommand(path), a.Name
	}
	if strings.HasPrefix(typ, "text/") {
		editor := os.Getenv("EDITOR")
		if editor == "" {
			editor = "jewel"
		}
		return []string{"crystal", "-e", editor, path}, "Crystal"
	}
	return nil, ""
}
