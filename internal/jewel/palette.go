package jewel

// palette.go is the palette: a list to type into and choose from, opened
// with Space in Normal mode (or Ctrl+P anywhere). It finds files in the
// project, open files, commands, lines in this file, problems, and the
// keys (F1).
//
// Matching is fuzzy: the letters typed must appear in order, and matches
// at the start of words, in a row, and in a file's own name (rather than
// its folders) come first.

import (
	"fmt"
	"io/fs"
	"os"
	"path/filepath"
	"sort"
	"strings"
	"unicode"

	"github.com/factionparadox/EscapementLinux/internal/recipe"
)

// Palette is the open palette.
type Palette struct {
	Kind  string // files, buffers, commands, help, lines, problems
	Title string
	Query string
	Shown []PalItem // the items matching Query, best first
	Sel   int
	Top   int // the first item shown, when the list scrolls

	items []PalItem
}

// PalItem is one thing in the palette.
type PalItem struct {
	Label, Detail string
	Hits          []int // which characters of Label matched, to light them
	run           func(e *Editor)
	score         int
}

// openPalette opens the palette on a list.
func (e *Editor) openPalette(kind string) {
	p := &Palette{Kind: kind}
	switch kind {
	case "files":
		root := e.projectRoot()
		p.Title = "Files in " + ShortPath(root)
		p.items = e.fileItems(root)
	case "buffers":
		p.Title = "Open files"
		for i, d := range e.Docs {
			d := d
			detail := ShortPath(filepath.Dir(d.Path))
			if d.Modified() {
				detail = "changed · " + detail
			}
			p.items = append(p.items, PalItem{Label: fmt.Sprintf("%d  %s", i+1, d.Name()), Detail: detail,
				run: func(e *Editor) { e.show(d) }})
		}
	case "commands":
		p.Title = "Commands"
		for _, c := range paletteCommands {
			c := c
			p.items = append(p.items, PalItem{Label: c.name, Detail: c.keys, run: c.run})
		}
	case "help":
		p.Title = "Keys (type to find one)"
		for _, h := range helpKeys {
			p.items = append(p.items, PalItem{Label: h[1], Detail: h[0]})
		}
	case "lines":
		p.Title = "Lines in " + e.Win.Doc.Name()
		for i, l := range e.Win.Doc.Buf.Lines {
			if strings.TrimSpace(l) == "" {
				continue
			}
			i := i
			p.items = append(p.items, PalItem{Label: strings.TrimSpace(l), Detail: fmt.Sprint(i + 1),
				run: func(e *Editor) { e.jump(e.Win.Doc, Pos{i, firstNonBlank(e.Win.Doc.Buf.Lines[i])}) }})
		}
	case "problems":
		p.Title = "Problems"
		for _, d := range e.Docs {
			for _, x := range d.Diags() {
				d, x := d, x
				p.items = append(p.items, PalItem{Label: x.Msg, Detail: fmt.Sprintf("%s:%d", d.Name(), x.Line+1),
					run: func(e *Editor) { e.show(d); e.jump(d, Pos{x.Line, x.Col}) }})
			}
		}
		if len(p.items) == 0 {
			e.say(false, "No problems found.")
			return
		}
	}
	e.Palette = p
	p.refilter()
}

// jump moves the cursor, remembering where it was for ” to go back.
func (e *Editor) jump(d *Doc, p Pos) {
	d.Marks['\''] = e.Win.Cur
	e.Win.Cur = d.Buf.Clamp(p)
	e.clampNormal()
	e.Win.Top = max(0, e.Win.Cur.Line-e.Win.H/3)
}

// paletteKey takes a key while the palette is open.
func (e *Editor) paletteKey(k string) {
	p := e.Palette
	switch k {
	case "<Esc>", "<C-c>":
		e.Palette = nil
	case "<Down>", "<C-n>", "<Tab>", "<C-j>":
		if len(p.Shown) > 0 {
			p.Sel = (p.Sel + 1) % len(p.Shown)
		}
	case "<Up>", "<C-p>", "<S-Tab>", "<C-k>":
		if len(p.Shown) > 0 {
			p.Sel = (p.Sel - 1 + len(p.Shown)) % len(p.Shown)
		}
	case "<PageDown>":
		p.Sel = min(len(p.Shown)-1, p.Sel+10)
	case "<PageUp>":
		p.Sel = max(0, p.Sel-10)
	case "<CR>":
		e.Palette = nil
		if p.Sel < len(p.Shown) && p.Shown[p.Sel].run != nil {
			p.Shown[p.Sel].run(e)
		}
	case "<BS>":
		if r := []rune(p.Query); len(r) > 0 {
			p.Query = string(r[:len(r)-1])
			p.refilter()
		}
	case "<C-u>":
		p.Query = ""
		p.refilter()
	default:
		if !named(k) {
			p.Query += k
			p.refilter()
		}
	}
}

// refilter matches the items against the query, best first.
func (p *Palette) refilter() {
	p.Shown = p.Shown[:0]
	for _, it := range p.items {
		if s, hits, ok := fuzzy(p.Query, it.Label, p.Kind == "files"); ok {
			it.score, it.Hits = s, hits
			p.Shown = append(p.Shown, it)
		}
	}
	if p.Query != "" {
		sort.SliceStable(p.Shown, func(i, j int) bool { return p.Shown[i].score > p.Shown[j].score })
	}
	p.Sel, p.Top = 0, 0
}

// fuzzy scores how well query matches label: its letters in order, case
// ignored. It returns the score, which letters matched, and whether it
// matched at all. path weighs matches in a file's own name over its
// folders.
func fuzzy(query, label string, path bool) (int, []int, bool) {
	if query == "" {
		return 0, nil, true
	}
	q := []rune(strings.ToLower(query))
	l := []rune(label)
	lower := []rune(strings.ToLower(label))
	base := 0
	if path {
		base = strings.LastIndex(label, "/") + 1
		base = lineLen(label[:base])
	}
	var hits []int
	score, qi, prev := 0, 0, -2
	for i := 0; i < len(lower) && qi < len(q); i++ {
		if lower[i] != q[qi] {
			continue
		}
		score += 10
		if i == prev+1 {
			score += 15 // in a row
		}
		if i == 0 || strings.ContainsRune("/_-. ", l[i-1]) || (unicode.IsUpper(l[i]) && unicode.IsLower(l[i-1])) {
			score += 20 // the start of a word
		}
		if path && i >= base {
			score += 25 // in the file's own name
		}
		hits = append(hits, i)
		prev = i
		qi++
	}
	if qi < len(q) {
		return 0, nil, false
	}
	return score - len(l)/4, hits, true
}

// projectRoot is the folder whose files the palette finds: the nearest one
// up from the current file holding .git or go.mod, or else its own.
func (e *Editor) projectRoot() string {
	dir := filepath.Dir(e.Win.Doc.Path)
	if e.Win.Doc.Path == "" {
		dir, _ = os.Getwd()
	}
	for d := dir; ; d = filepath.Dir(d) {
		for _, mark := range []string{".git", "go.mod"} {
			if _, err := os.Stat(filepath.Join(d, mark)); err == nil {
				return d
			}
		}
		if d == filepath.Dir(d) {
			break
		}
	}
	return dir
}

// fileItems lists the files under root (leaving out what its .gitignore
// does, and hidden folders), up to a limit that keeps a home folder quick.
func (e *Editor) fileItems(root string) []PalItem {
	const most = 20000
	ignore := recipe.IgnoreFor(root)
	var items []PalItem
	filepath.WalkDir(root, func(path string, d fs.DirEntry, err error) error {
		if err != nil || len(items) >= most {
			return filepath.SkipDir
		}
		rel, _ := filepath.Rel(root, path)
		if rel == "." {
			return nil
		}
		if d.IsDir() {
			if strings.HasPrefix(d.Name(), ".") || ignore(filepath.ToSlash(rel), true) || d.Name() == "node_modules" || strings.Count(rel, "/") > 8 {
				return filepath.SkipDir
			}
			return nil
		}
		if ignore(filepath.ToSlash(rel), false) {
			return nil
		}
		path2 := path
		items = append(items, PalItem{Label: rel, run: func(e *Editor) {
			if err := e.open(path2); err != nil {
				e.say(true, "%v", err)
			}
		}})
		return nil
	})
	return items
}

// ── What the palette lists ───────────────────────────────────────────────

type paletteCommand struct {
	name, keys string
	run        func(e *Editor)
}

// paletteCommands is set up in init, since its commands open palettes.
var paletteCommands []paletteCommand

func init() {
	paletteCommands = []paletteCommand{
		{"Save", "Ctrl+S  :w", func(e *Editor) { e.save(e.Win.Doc, "") }},
		{"Save all", ":wa", func(e *Editor) { e.ex("wa") }},
		{"Leave Jewel", "Ctrl+Q  :q", func(e *Editor) { e.leave(false) }},
		{"Find a file", "Space f  Ctrl+P", func(e *Editor) { e.openPalette("files") }},
		{"Switch to an open file", "Space b", func(e *Editor) { e.openPalette("buffers") }},
		{"Find a line in this file", "Space /", func(e *Editor) { e.openPalette("lines") }},
		{"Problems", "Space d", func(e *Editor) { e.openPalette("problems") }},
		{"Split: a pane beside", ":vs  Ctrl+W v", func(e *Editor) { e.splitWin(true) }},
		{"Split: a pane below", ":sp  Ctrl+W s", func(e *Editor) { e.splitWin(false) }},
		{"Close this pane", ":q  Ctrl+W q", func(e *Editor) { e.closeOrLeave(false) }},
		{"Only this pane", ":only  Ctrl+W o", func(e *Editor) { e.ex("only") }},
		{"Next open file", ":bn  gt", func(e *Editor) { e.cycleDoc(1) }},
		{"Previous open file", ":bp  gT", func(e *Editor) { e.cycleDoc(-1) }},
		{"New file", ":enew", func(e *Editor) { e.ex("enew") }},
		{"Go to definition", "gd", func(e *Editor) { e.definition() }},
		{"Show what this is", "K", func(e *Editor) { e.hover() }},
		{"Line numbers on or off", ":set nonumber", func(e *Editor) { e.Number = !e.Number }},
		{"Relative line numbers on or off", ":set relativenumber", func(e *Editor) { e.Relative = !e.Relative }},
		{"Stop lighting search matches", ":noh", func(e *Editor) { e.Highlight = false }},
		{"Throw away changes: read the file again", ":e!", func(e *Editor) { e.ex("e!") }},
		{"Keys", "F1  Space ?", func(e *Editor) { e.openPalette("help") }},
	}
}

// helpKeys is F1's list: what a key does, and the key.
var helpKeys = [][2]string{
	{"Ctrl+S", "Save (in any mode)"},
	{"Ctrl+Q", "Leave (asks first if anything isn't saved)"},
	{"Esc", "Stop typing: to Normal mode, for commands"},
	{"i  a  o  O", "Start typing: before, after, a new line below, above"},
	{"I  A", "Start typing at the start, or the end, of the line"},
	{"h j k l, arrows", "Move left, down, up, right"},
	{"w  b  e", "A word forward, back, to its end (W B E: by spaces only)"},
	{"0  ^  $", "The line's start, first character, end"},
	{"gg  G  5G", "The top, the end, line 5"},
	{"f x  t x  ;  ,", "To the next x on the line (t: just before it); again; back"},
	{"%", "The matching bracket"},
	{"{  }", "The paragraph before, after"},
	{"Ctrl+D  Ctrl+U", "Half a screen down, up"},
	{"d  c  y", "Delete, change, copy: then a movement (dw, c$, y3j)"},
	{"dd  cc  yy", "Delete, change, copy the whole line"},
	{"diw  ci\"  da(", "Delete the word, change in quotes, delete the brackets and all"},
	{">>  <<", "Indent the line, take an indent out"},
	{"x  X", "Delete the character under, before the cursor"},
	{"p  P", "Paste after, before (lines: below, above)"},
	{"u  Ctrl+R", "Undo, redo (Ctrl+Z also undoes)"},
	{".", "Do the last change again"},
	{"v  V", "Select by character, by line; then d, c, y, >, ~"},
	{"/word  ?word", "Search forward, back; n, N for the next, previous"},
	{"*  #", "Search for the word under the cursor"},
	{":s/old/new/g", "Replace on this line (:%s/old/new/g everywhere)"},
	{"r x  J  ~", "Replace a character with x, join lines, swap case"},
	{"Ctrl+A  Ctrl+X", "Add one to the number, take one away"},
	{"qa … q  @a", "Record keys into a, play them back"},
	{"ma  `a", "Mark a place as a, go back to it"},
	{"Space f  Ctrl+P", "Find a file"},
	{"Space b", "Switch between open files (also gt, gT)"},
	{"Space c", "All commands"},
	{"Space /", "Find a line in this file"},
	{"Space d", "Problems found"},
	{":e name", "Open a file"},
	{":vs  :sp", "Split into panes beside, below (with a file name: that file)"},
	{"Ctrl+W h j k l", "Move between panes (Ctrl+W q closes one)"},
	{"gd  K", "Go to where it's defined; what it is (Go)"},
	{"gf", "Open the file named under the cursor"},
	{"Ctrl+Space", "Suggestions while typing (Go, package names in config.star, words)"},
	{":w  :q  :wq  :q!", "Save, leave, both, leave without saving"},
}
