// Package scrape is Scrape, Escapement's file manager: what it knows
// about files, apart from drawing them and the window they're drawn in
// (cmd/scrape).
//
// A skylark nests on the ground, in a shallow hollow it scratches out: a
// scrape. So in Scrape a folder is a nest, a file is an egg, the eggs you
// pick out are a clutch, and the bin is Shells. The words are only Scrape's
// own; files keep their ordinary names and places, and every other program
// sees them as usual.
package scrape

import (
	"io/fs"
	"os"
	"path/filepath"
	"sort"
	"strconv"
	"strings"
	"time"
	"unicode"
)

// Egg is one thing in a nest: a file (an egg) or a folder (a nest).
type Egg struct {
	Name   string
	Path   string
	Nest   bool      // a folder (or a link to one)
	Link   bool      // a symbolic link
	Size   int64     // bytes; for a nest, how many things are in it (-1 if it can't be read)
	Mod    time.Time // last changed
	Hidden bool      // its name starts with a dot
	Kind   string    // what it is, in words: "PDF", "Image", "Nest"
}

// Read lists a nest: nests first, then eggs, each in natural order (so
// "Chapter 2" comes before "Chapter 10"), ignoring case. Hidden ones (a
// name starting with ".") are left out unless hidden is true.
func Read(dir string, hidden bool) ([]Egg, error) {
	entries, err := os.ReadDir(dir)
	if err != nil {
		return nil, err
	}
	out := make([]Egg, 0, len(entries))
	for _, e := range entries {
		name := e.Name()
		if !hidden && strings.HasPrefix(name, ".") {
			continue
		}
		out = append(out, Stat(filepath.Join(dir, name)))
	}
	Sort(out)
	return out, nil
}

// Stat describes one path. A link is described by what it points to (a
// link to a nest is a nest), and marked as a link; a broken one is an egg.
func Stat(path string) Egg {
	e := Egg{Name: filepath.Base(path), Path: path}
	e.Hidden = strings.HasPrefix(e.Name, ".")
	li, err := os.Lstat(path)
	if err != nil {
		e.Kind = "Unreadable"
		return e
	}
	e.Link = li.Mode()&fs.ModeSymlink != 0
	info := li
	if e.Link {
		if fi, err := os.Stat(path); err == nil {
			info = fi
		}
	}
	e.Mod = info.ModTime()
	if info.IsDir() {
		e.Nest, e.Kind = true, "Nest"
		e.Size = -1
		if f, err := os.Open(path); err == nil {
			names, _ := f.Readdirnames(-1)
			f.Close()
			e.Size = int64(len(names))
		}
		return e
	}
	e.Size = info.Size()
	e.Kind = KindOf(e.Name, info.Mode())
	return e
}

// Sort puts nests before eggs, each in natural, case-blind order.
func Sort(eggs []Egg) {
	sort.SliceStable(eggs, func(i, j int) bool {
		if eggs[i].Nest != eggs[j].Nest {
			return eggs[i].Nest
		}
		return Natural(eggs[i].Name, eggs[j].Name)
	})
}

// Natural compares names as people read them: runs of digits as numbers
// ("2" before "10"), letters ignoring case, a leading dot ignored.
func Natural(a, b string) bool {
	a, b = strings.TrimPrefix(a, "."), strings.TrimPrefix(b, ".")
	ra, rb := []rune(a), []rune(b)
	i, j := 0, 0
	for i < len(ra) && j < len(rb) {
		if unicode.IsDigit(ra[i]) && unicode.IsDigit(rb[j]) {
			// Compare the two numbers: strip leading zeros, then the
			// longer is bigger, else digit by digit.
			si, sj := i, j
			for i < len(ra) && unicode.IsDigit(ra[i]) {
				i++
			}
			for j < len(rb) && unicode.IsDigit(rb[j]) {
				j++
			}
			na := strings.TrimLeft(string(ra[si:i]), "0")
			nb := strings.TrimLeft(string(rb[sj:j]), "0")
			if len(na) != len(nb) {
				return len(na) < len(nb)
			}
			if na != nb {
				return na < nb
			}
			continue
		}
		ca, cb := unicode.ToLower(ra[i]), unicode.ToLower(rb[j])
		if ca != cb {
			return ca < cb
		}
		i++
		j++
	}
	if len(ra)-i != len(rb)-j {
		return len(ra)-i < len(rb)-j
	}
	return a < b // the same but for case: a fixed order all the same
}

// kinds are what an egg is, by its extension, in words for the list.
var kinds = map[string]string{
	".txt": "Text", ".md": "Text", ".rst": "Text", ".org": "Text", ".log": "Log",
	".pdf": "PDF", ".epub": "Book", ".mobi": "Book", ".djvu": "Book",
	".odt": "Document", ".doc": "Document", ".docx": "Document", ".rtf": "Document", ".fdx": "Script",
	".ods": "Spreadsheet", ".xls": "Spreadsheet", ".xlsx": "Spreadsheet", ".csv": "Table",
	".odp": "Slides", ".ppt": "Slides", ".pptx": "Slides",
	".png": "Image", ".jpg": "Image", ".jpeg": "Image", ".gif": "Image", ".webp": "Image",
	".avif": "Image", ".heic": "Image", ".bmp": "Image", ".tiff": "Image", ".svg": "Drawing", ".kra": "Drawing", ".xcf": "Drawing",
	".flac": "Audio", ".mp3": "Audio", ".ogg": "Audio", ".opus": "Audio", ".wav": "Audio", ".m4a": "Audio", ".aac": "Audio",
	".mkv": "Video", ".mp4": "Video", ".webm": "Video", ".mov": "Video", ".avi": "Video",
	".zip": "Archive", ".tar": "Archive", ".gz": "Archive", ".xz": "Archive", ".zst": "Archive", ".7z": "Archive", ".rar": "Archive", ".bz2": "Archive",
	".iso": "Disc image", ".img": "Disk image",
	".go": "Code", ".py": "Code", ".c": "Code", ".h": "Code", ".rs": "Code", ".js": "Code", ".ts": "Code",
	".sh": "Script", ".star": "Config", ".toml": "Config", ".yaml": "Config", ".yml": "Config", ".json": "Data", ".xml": "Data",
	".html": "Web page", ".css": "Style sheet",
	".ttf": "Font", ".otf": "Font", ".woff2": "Font",
	".desktop": "App entry", ".pkg": "Package",
}

// KindOf says what an egg is, from its name (and, for one with no
// telling extension, whether it can be run).
func KindOf(name string, mode fs.FileMode) string {
	ext := strings.ToLower(filepath.Ext(name))
	if strings.HasSuffix(strings.ToLower(name), ".pkg.tar.zst") {
		return "Package"
	}
	if k, ok := kinds[ext]; ok {
		return k
	}
	if mode&0o111 != 0 {
		return "Program"
	}
	if ext != "" && len(ext) <= 6 {
		return strings.ToUpper(ext[1:])
	}
	return "Egg"
}

// HumanSize is a size as people say it: 980 B, 12 KB, 4.2 MB (powers of
// 1000, as disks are sold).
func HumanSize(n int64) string {
	switch {
	case n < 1000:
		return itoa(n) + " B"
	case n < 1000*1000:
		return oneDecimal(float64(n)/1000) + " KB"
	case n < 1000*1000*1000:
		return oneDecimal(float64(n)/1e6) + " MB"
	case n < 1000*1000*1000*1000:
		return oneDecimal(float64(n)/1e9) + " GB"
	}
	return oneDecimal(float64(n)/1e12) + " TB"
}

// oneDecimal shows one decimal place below 10, none above (4.2, 42).
func oneDecimal(f float64) string {
	if f < 10 {
		return strings.TrimSuffix(strconv.FormatFloat(f, 'f', 1, 64), ".0")
	}
	return strconv.FormatFloat(f, 'f', 0, 64)
}

func itoa(n int64) string { return strconv.FormatInt(n, 10) }

// When says when something changed, as people would: "14:02" today,
// "Yesterday", the weekday within a week, "3 March" this year, else
// "3 March 2024".
func When(t, now time.Time) string {
	if t.IsZero() {
		return ""
	}
	y1, m1, d1 := t.Date()
	y2, m2, d2 := now.Date()
	day := time.Date(y1, m1, d1, 0, 0, 0, 0, t.Location())
	today := time.Date(y2, m2, d2, 0, 0, 0, 0, now.Location())
	switch days := int(today.Sub(day).Hours() / 24); {
	case days == 0:
		return t.Format("15:04")
	case days == 1:
		return "Yesterday"
	case days > 1 && days < 7:
		return t.Format("Monday")
	case y1 == y2:
		return t.Format("2 January")
	}
	return t.Format("2 January 2006")
}

// Count says how many nests and eggs there are: "3 nests · 12 eggs".
func Count(eggs []Egg) string {
	nests, n := 0, 0
	for _, e := range eggs {
		if e.Nest {
			nests++
		} else {
			n++
		}
	}
	var parts []string
	if nests > 0 {
		parts = append(parts, plural(nests, "nest", "nests"))
	}
	if n > 0 {
		parts = append(parts, plural(n, "egg", "eggs"))
	}
	if len(parts) == 0 {
		return "Empty"
	}
	return strings.Join(parts, " · ")
}

func plural(n int, one, many string) string {
	if n == 1 {
		return "1 " + one
	}
	return itoa(int64(n)) + " " + many
}
