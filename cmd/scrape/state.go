package main

import (
	"bufio"
	"context"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"syscall"
	"time"

	"github.com/factionparadox/EscapementLinux/internal/scrape"
)

// files is what Scrape shows and does: the nest shown, the cursor, the
// clutch, the places, and the foot's prompt, question or job.
type files struct {
	home     string
	dir      string         // the nest shown
	inShells bool           // showing Shells, not a nest
	eggs     []scrape.Egg   // what's in it
	shells   []scrape.Shell // Shells' contents, when that's shown
	cursor   int
	topRow   int
	clutch   map[string]bool // picked out, by path
	hidden   bool            // showing hidden eggs (Ctrl+H)

	places      []place
	inPlaces    bool // the keyboard is on the places
	placeCursor int

	back, forward []string // nests gone through (Alt+Left, Alt+Right)

	find   string    // typed to find a name
	findAt time.Time // when the last letter of it was typed

	status    string
	statusErr bool

	// A prompt at the foot asks for text: rename, new nest, go to.
	prompt   string
	text     []rune
	caret    int
	answered func(string)

	// A question at the foot asks y or n.
	question string
	yes      func()

	job       *job
	clip      []string // carried or cut (Ctrl+C, Ctrl+X), to put down with Ctrl+V
	clipCut   bool
	lastThrow []string // what the last Delete threw, for Ctrl+Z

	shellCount int // how many are in Shells, for the place's note
}

// place is one of the places down the left.
type place struct {
	name, path string // path "" is Shells
}

// job is something long being done: carrying, moving, throwing.
type job struct {
	label    string
	progress scrape.Progress
	cancel   context.CancelFunc
}

// initFiles sets out the places and the starting nest.
func (a *app) initFiles(start string) {
	a.home, _ = os.UserHomeDir()
	a.dir = start
	a.clutch = map[string]bool{}
	a.places = []place{{"Home", a.home}}
	// The person's own folders, as user-dirs.dirs names them (it may give
	// them other names, in another language), if they're there.
	dirs := userDirs(a.home)
	for _, k := range []struct{ key, name string }{
		{"DOCUMENTS", "Documents"}, {"DOWNLOAD", "Downloads"}, {"MUSIC", "Music"},
		{"PICTURES", "Pictures"}, {"VIDEOS", "Videos"},
	} {
		p := dirs[k.key]
		if p == "" {
			p = filepath.Join(a.home, k.name)
		}
		if st, err := os.Stat(p); err == nil && st.IsDir() && p != a.home {
			a.places = append(a.places, place{filepath.Base(p), p})
		}
	}
	a.places = append(a.places, place{"Root", "/"}, place{"Shells", ""})
}

// userDirs reads ~/.config/user-dirs.dirs (XDG_DOCUMENTS_DIR="$HOME/…").
func userDirs(home string) map[string]string {
	out := map[string]string{}
	cfg := os.Getenv("XDG_CONFIG_HOME")
	if cfg == "" {
		cfg = filepath.Join(home, ".config")
	}
	f, err := os.Open(filepath.Join(cfg, "user-dirs.dirs"))
	if err != nil {
		return out
	}
	defer f.Close()
	sc := bufio.NewScanner(f)
	for sc.Scan() {
		k, v, ok := strings.Cut(strings.TrimSpace(sc.Text()), "=")
		if !ok || !strings.HasPrefix(k, "XDG_") || !strings.HasSuffix(k, "_DIR") {
			continue
		}
		v = strings.Trim(v, `"`)
		v = strings.Replace(v, "$HOME", home, 1)
		out[strings.TrimSuffix(strings.TrimPrefix(k, "XDG_"), "_DIR")] = v
	}
	return out
}

// ── Where you are ──────────────────────────────────────────────────────

// goTo shows a nest, the cursor on the egg called land if it's there (so
// going up lands on the nest you came from).
func (a *app) goTo(dir, land string) {
	eggs, err := scrape.Read(dir, a.hidden)
	if err != nil {
		a.say(fmt.Sprintf("Can't open %s: %s", filepath.Base(dir), reason(err)), true)
		return
	}
	if dir != a.dir || a.inShells {
		a.back = append(a.back, a.where())
		a.forward = nil
	}
	a.dir, a.inShells, a.eggs = dir, false, eggs
	a.clutch = map[string]bool{}
	a.find = "" // a new nest, a new find
	a.cursor, a.topRow = 0, 0
	for i, e := range eggs {
		if e.Name == land {
			a.cursor = i
		}
	}
	a.watchNest(dir)
	a.shellCount = len(scrape.Shells())
	a.title(a.here())
	a.say("", false)
	a.dirty = true
}

// goShells shows Shells, the bin.
func (a *app) goShells() {
	if !a.inShells {
		a.back = append(a.back, a.where())
		a.forward = nil
	}
	a.inShells = true
	a.find = ""
	a.shells = scrape.Shells()
	a.shellCount = len(a.shells)
	a.clutch = map[string]bool{}
	a.cursor, a.topRow = 0, 0
	os.MkdirAll(filepath.Join(scrape.ShellsDir(), "files"), 0o700)
	a.watchNest(filepath.Join(scrape.ShellsDir(), "files"))
	a.title("Shells")
	a.say("", false)
	a.dirty = true
}

// where is where you are, for the history ("" for Shells).
func (a *app) where() string {
	if a.inShells {
		return ""
	}
	return a.dir
}

// goBack and goForward go through the nests seen.
func (a *app) goBack() {
	if len(a.back) == 0 {
		return
	}
	to := a.back[len(a.back)-1]
	a.back = a.back[:len(a.back)-1]
	here := a.where()
	a.visit(to)
	a.back = a.back[:len(a.back)-1] // visit pushed; history is moving, not growing
	a.forward = append(a.forward, here)
}

func (a *app) goForward() {
	if len(a.forward) == 0 {
		return
	}
	to := a.forward[len(a.forward)-1]
	a.forward = a.forward[:len(a.forward)-1]
	keep := a.forward
	a.visit(to)
	a.forward = keep
}

// visit goes to a history entry: a nest, or "" for Shells.
func (a *app) visit(to string) {
	if to == "" {
		a.goShells()
	} else {
		a.goTo(to, "")
	}
}

// goUp goes to the nest this one is in, landing on this one.
func (a *app) goUp() {
	if a.inShells || a.dir == "/" {
		return
	}
	a.goTo(filepath.Dir(a.dir), filepath.Base(a.dir))
}

// reload reads the nest (or Shells) again, keeping the cursor on the same
// egg and the clutch on the eggs still there.
func (a *app) reload() {
	name := ""
	if r := a.cursorPath(); r != "" {
		name = filepath.Base(r)
	}
	if a.inShells {
		a.shells = scrape.Shells()
	} else {
		eggs, err := scrape.Read(a.dir, a.hidden)
		if err != nil { // the nest went: up until one's there
			d := a.dir
			for d != "/" {
				d = filepath.Dir(d)
				if _, err := os.Stat(d); err == nil {
					break
				}
			}
			a.goTo(d, "")
			return
		}
		a.eggs = eggs
	}
	a.shellCount = len(scrape.Shells())
	n := a.count()
	a.cursor = min(a.cursor, max(n-1, 0))
	for i := 0; i < n; i++ {
		if filepath.Base(a.pathAt(i)) == name {
			a.cursor = i
		}
	}
	still := map[string]bool{}
	for i := 0; i < n; i++ {
		if a.clutch[a.pathAt(i)] {
			still[a.pathAt(i)] = true
		}
	}
	a.clutch = still
	a.dirty = true
}

// here is the nest shown's name, as the title and crumbs say it.
func (a *app) here() string {
	if a.inShells {
		return "Shells"
	}
	cr := scrape.Crumbs(a.dir, a.home)
	return cr[len(cr)-1]
}

// count is how many rows there are.
func (a *app) count() int {
	if a.inShells {
		return len(a.shells)
	}
	return len(a.eggs)
}

// pathAt is row i's path.
func (a *app) pathAt(i int) string {
	if i < 0 || i >= a.count() {
		return ""
	}
	if a.inShells {
		return a.shells[i].Path
	}
	return a.eggs[i].Path
}

// eggAt is row i.
func (a *app) eggAt(i int) scrape.Egg {
	if a.inShells {
		return a.shells[i].Egg
	}
	return a.eggs[i]
}

func (a *app) cursorPath() string { return a.pathAt(a.cursor) }

// picked is what an action works on: the clutch if there is one, else the
// egg under the cursor.
func (a *app) picked() []string {
	var out []string
	for i := 0; i < a.count(); i++ {
		if a.clutch[a.pathAt(i)] {
			out = append(out, a.pathAt(i))
		}
	}
	if len(out) == 0 && a.cursorPath() != "" {
		out = []string{a.cursorPath()}
	}
	return out
}

// keepCursorInView scrolls so the cursor's row is shown.
func (a *app) keepCursorInView() {
	n := scrapeRows(a.h)
	if a.cursor < a.topRow {
		a.topRow = a.cursor
	}
	if a.cursor >= a.topRow+n {
		a.topRow = a.cursor - n + 1
	}
	a.topRow = max(0, min(a.topRow, max(a.count()-n, 0)))
}

func scrapeRows(h int) int { return scrape.Rows(h) }

// moveCursor moves the cursor by d rows, held within the list. With
// extend, every egg passed over joins the clutch (Shift+arrows).
func (a *app) moveCursor(d int, extend bool) {
	if a.count() == 0 {
		return
	}
	to := max(0, min(a.count()-1, a.cursor+d))
	if extend {
		step := 1
		if to < a.cursor {
			step = -1
		}
		for i := a.cursor; i != to+step; i += step {
			a.clutch[a.pathAt(i)] = true
		}
	}
	a.cursor = to
	a.dirty = true
}

// ── Opening ────────────────────────────────────────────────────────────

// open opens what's under the cursor: a nest is gone into; an egg opens
// in its app; in Shells, Enter puts it back.
func (a *app) open() {
	if a.inShells {
		a.putBack()
		return
	}
	if a.cursor >= len(a.eggs) {
		return
	}
	e := a.eggs[a.cursor]
	if e.Nest {
		a.goTo(e.Path, "")
		return
	}
	argv, app := scrape.OpenWith(e.Path)
	if argv == nil {
		a.say(fmt.Sprintf("Nothing here opens %s eggs. Add an app that does to packages(…) in config.star.", e.Kind), true)
		return
	}
	if err := spawn(argv); err != nil {
		a.say(fmt.Sprintf("%s wouldn't start: %s", app, reason(err)), true)
		return
	}
	a.say(fmt.Sprintf("Opened %s in %s", e.Name, app), false)
}

// spawn starts a program on its own, not tied to Scrape: in its own
// session, so closing Scrape doesn't close it, and waited for, so it
// doesn't linger as a zombie.
func spawn(argv []string) error {
	cmd := exec.Command(argv[0], argv[1:]...)
	cmd.SysProcAttr = &syscall.SysProcAttr{Setsid: true}
	if err := cmd.Start(); err != nil {
		return err
	}
	go cmd.Wait()
	return nil
}

// ── The clutch ─────────────────────────────────────────────────────────

func (a *app) toggleClutch(i int) {
	if p := a.pathAt(i); p != "" {
		if a.clutch[p] {
			delete(a.clutch, p)
		} else {
			a.clutch[p] = true
		}
		a.dirty = true
	}
}

func (a *app) clutchAll() {
	for i := 0; i < a.count(); i++ {
		a.clutch[a.pathAt(i)] = true
	}
	a.dirty = true
}

// ── Carrying, moving, throwing ─────────────────────────────────────────

// carry and cut get the picked eggs ready to put down elsewhere.
func (a *app) carry(cut bool) {
	if a.inShells {
		return
	}
	a.clip, a.clipCut = a.picked(), cut
	verb := "carry"
	if cut {
		verb = "move"
	}
	a.say(fmt.Sprintf("%s ready to %s: Ctrl+V puts %s down", eggWords(a.clip), verb, them(len(a.clip))), false)
}

// putDown puts what was carried or cut into the nest shown.
func (a *app) putDown() {
	if len(a.clip) == 0 || a.inShells {
		return
	}
	paths, cut, dir := a.clip, a.clipCut, a.dir
	label := "Carrying " + eggWords(paths)
	if cut {
		label = "Moving " + eggWords(paths)
		a.clip = nil // a move happens once
	}
	a.startJob(label, func(ctx context.Context, report func(scrape.Progress)) (string, error) {
		var err error
		if cut {
			_, err = scrape.Move(ctx, paths, dir, report)
		} else {
			_, err = scrape.Carry(ctx, paths, dir, report)
		}
		if err != nil {
			return "", err
		}
		done := strings.Replace(strings.Replace(label, "Carrying", "Carried", 1), "Moving", "Moved", 1)
		return done + " here", nil
	})
}

// throw puts the picked eggs in Shells. Ctrl+Z puts them back.
func (a *app) throw() {
	if a.inShells {
		a.destroy() // in Shells, Delete is for good
		return
	}
	paths := a.picked()
	if len(paths) == 0 {
		return
	}
	a.lastThrow = paths
	a.startJob("Throwing "+eggWords(paths)+" into Shells", func(ctx context.Context, report func(scrape.Progress)) (string, error) {
		if err := scrape.Throw(ctx, paths, report); err != nil {
			return "", err
		}
		return eggWords(paths) + " in Shells. Ctrl+Z puts " + them(len(paths)) + " back", nil
	})
}

// undoThrow puts back what the last Delete threw.
func (a *app) undoThrow() {
	if len(a.lastThrow) == 0 {
		return
	}
	want := map[string]bool{}
	for _, p := range a.lastThrow {
		want[p] = true
	}
	a.lastThrow = nil
	a.startJob("Putting back", func(ctx context.Context, report func(scrape.Progress)) (string, error) {
		n := 0
		for _, s := range scrape.Shells() {
			if want[s.From] {
				if _, err := scrape.PutBack(ctx, s, report); err != nil {
					return "", err
				}
				n++
			}
		}
		return fmt.Sprintf("Put back %s", plural(n, "egg", "eggs")), nil
	})
}

// putBack returns the picked shells to where they were thrown from.
func (a *app) putBack() {
	var picked []scrape.Shell
	for i, s := range a.shells {
		if a.clutch[s.Path] || (len(a.clutch) == 0 && i == a.cursor) {
			picked = append(picked, s)
		}
	}
	if len(picked) == 0 {
		return
	}
	a.startJob("Putting back "+plural(len(picked), "egg", "eggs"), func(ctx context.Context, report func(scrape.Progress)) (string, error) {
		for _, s := range picked {
			if _, err := scrape.PutBack(ctx, s, report); err != nil {
				return "", err
			}
		}
		return fmt.Sprintf("Put back %s", plural(len(picked), "egg", "eggs")), nil
	})
}

// destroy deletes the picked eggs for good, after asking (y/n).
func (a *app) destroy() {
	paths := a.picked()
	if len(paths) == 0 {
		return
	}
	a.ask(fmt.Sprintf("Delete %s for good? This can't be undone.", eggWords(paths)), func() {
		if err := scrape.Destroy(paths); err != nil {
			a.say("Couldn't delete: "+reason(err), true)
			return
		}
		a.say("Deleted "+eggWords(paths), false)
		a.reload()
	})
}

// emptyShells empties the bin, after asking.
func (a *app) emptyShells() {
	n := len(scrape.Shells())
	if n == 0 {
		a.say("Shells is empty", false)
		return
	}
	a.ask(fmt.Sprintf("Empty Shells, deleting %s for good?", plural(n, "egg", "eggs")), func() {
		if err := scrape.EmptyShells(); err != nil {
			a.say("Couldn't empty Shells: "+reason(err), true)
			return
		}
		a.say("Shells emptied", false)
		a.reload()
	})
}

// startJob runs a long job off the loop, showing its progress at the foot
// (Esc stops it), and its outcome when done.
func (a *app) startJob(label string, run func(context.Context, func(scrape.Progress)) (string, error)) {
	if a.job != nil {
		a.say("Wait for "+strings.ToLower(a.job.label[:1])+a.job.label[1:]+" to finish", true)
		return
	}
	ctx, cancel := context.WithCancel(context.Background())
	j := &job{label: label, cancel: cancel}
	a.job = j
	a.dirty = true
	go func() {
		last := time.Time{}
		report := func(p scrape.Progress) {
			// At most ten a second: the window needn't redraw for
			// every megabyte.
			if time.Since(last) < 100*time.Millisecond {
				return
			}
			last = time.Now()
			a.soon(func() { j.progress = p })
		}
		done, err := run(ctx, report)
		a.soon(func() {
			a.job = nil
			cancel()
			if err != nil {
				a.say(label+" stopped: "+reason(err), true)
			} else {
				a.say(strings.TrimSpace(done), false)
			}
			a.clutch = map[string]bool{}
			a.reload()
		})
	}()
}

// ── The foot: prompts and questions ────────────────────────────────────

// ask asks y or n at the foot; y runs yes.
func (a *app) ask(q string, yes func()) {
	a.question, a.yes = q, yes
	a.dirty = true
}

// promptFor asks for text at the foot, starting with text and the caret
// at caret; Enter hands what's typed to done.
func (a *app) promptFor(label, text string, caret int, done func(string)) {
	a.prompt, a.text, a.caret, a.answered = label, []rune(text), caret, done
	a.dirty = true
}

// rename asks for the cursor egg's new name, the caret before its
// extension (so typing replaces the name, not the kind).
func (a *app) rename() {
	p := a.cursorPath()
	if p == "" || a.inShells {
		return
	}
	name := filepath.Base(p)
	caret := len([]rune(strings.TrimSuffix(name, filepath.Ext(name))))
	if strings.HasPrefix(name, ".") && filepath.Ext(name) == name {
		caret = len([]rune(name))
	}
	a.promptFor("Rename", name, caret, func(to string) {
		if to == name {
			return
		}
		got, err := scrape.Rename(p, to)
		if err != nil {
			a.say("Couldn't rename: "+reason(err), true)
			return
		}
		a.reload()
		for i := 0; i < a.count(); i++ {
			if a.pathAt(i) == got {
				a.cursor = i
			}
		}
		a.say("Renamed to "+to, false)
	})
}

// newNest asks for a new nest's name and makes it.
func (a *app) newNest() {
	if a.inShells {
		return
	}
	a.promptFor("New nest", "New nest", len("New nest"), func(name string) {
		p, err := scrape.NewNest(a.dir, name)
		if err != nil {
			a.say("Couldn't make the nest: "+reason(err), true)
			return
		}
		a.reload()
		for i := 0; i < a.count(); i++ {
			if a.pathAt(i) == p {
				a.cursor = i
			}
		}
	})
}

// goPrompt asks for a nest to go to by its path (Ctrl+L, or typing /).
// "~" is home; Tab completes.
func (a *app) goPrompt(start string) {
	a.promptFor("Go to", start, len([]rune(start)), func(to string) {
		to = expand(to, a.home)
		st, err := os.Stat(to)
		switch {
		case err != nil:
			a.say("There's no "+to, true)
		case st.IsDir():
			a.goTo(to, "")
		default: // an egg: go to its nest, the cursor on it
			a.goTo(filepath.Dir(to), filepath.Base(to))
		}
	})
}

// expand makes a typed path whole: ~ is home, a relative one is from the
// nest shown.
func expand(p, home string) string {
	switch {
	case p == "~":
		return home
	case strings.HasPrefix(p, "~/"):
		return filepath.Join(home, p[2:])
	}
	return filepath.Clean(p)
}

// complete fills in as much of the go-to prompt's last name as every nest
// starting with it shares.
func (a *app) complete() {
	typed := expand(string(a.text), a.home)
	if strings.HasSuffix(string(a.text), "/") {
		typed += "/"
	}
	dir, partial := filepath.Split(typed)
	entries, err := os.ReadDir(dir)
	if err != nil {
		return
	}
	var match []string
	for _, e := range entries {
		if e.IsDir() && strings.HasPrefix(e.Name(), partial) && (a.hidden || !strings.HasPrefix(e.Name(), ".") || strings.HasPrefix(partial, ".")) {
			match = append(match, e.Name())
		}
	}
	if len(match) == 0 {
		return
	}
	common := match[0]
	for _, m := range match[1:] {
		for !strings.HasPrefix(m, common) {
			common = common[:len(common)-1]
		}
	}
	out := filepath.Join(dir, common)
	if len(match) == 1 {
		out += "/"
	}
	a.text = []rune(out)
	a.caret = len(a.text)
	a.dirty = true
}

// say shows a line at the foot (err: in red, as something went wrong).
func (a *app) say(s string, err bool) {
	a.status, a.statusErr = s, err
	a.dirty = true
}

// ── Finding by typing ──────────────────────────────────────────────────

// findType adds a letter to what's being found, and moves the cursor to
// the first egg whose name starts with it (or, failing that, has it in
// it). A pause of a second starts a new find.
func (a *app) findType(r rune) {
	if time.Since(a.findAt) > time.Second {
		a.find = ""
	}
	a.find += string(r)
	a.findAt = time.Now()
	q := strings.ToLower(a.find)
	best := -1
	for i := 0; i < a.count(); i++ {
		name := strings.ToLower(a.eggAt(i).Name)
		if strings.HasPrefix(name, q) {
			best = i
			break
		}
		if best < 0 && strings.Contains(name, q) {
			best = i
		}
	}
	if best >= 0 {
		a.cursor = best
	}
	a.dirty = true
}

// findEnds is when the find being typed lapses (zero: none).
func (a *app) findEnds() time.Time {
	if a.find == "" {
		return time.Time{}
	}
	return a.findAt.Add(time.Second)
}

// ── Words ──────────────────────────────────────────────────────────────

// eggWords says how many eggs and nests: "Draft.md", "3 eggs", "a nest
// and 2 eggs".
func eggWords(paths []string) string {
	if len(paths) == 1 {
		return filepath.Base(paths[0])
	}
	nests, eggs := 0, 0
	for _, p := range paths {
		if st, err := os.Stat(p); err == nil && st.IsDir() {
			nests++
		} else {
			eggs++
		}
	}
	switch {
	case nests == 0:
		return plural(eggs, "egg", "eggs")
	case eggs == 0:
		return plural(nests, "nest", "nests")
	}
	return plural(nests, "nest", "nests") + " and " + plural(eggs, "egg", "eggs")
}

func them(n int) string {
	if n == 1 {
		return "it"
	}
	return "them"
}

func plural(n int, one, many string) string {
	if n == 1 {
		switch one {
		case "egg":
			return "an egg"
		case "nest":
			return "a nest"
		}
		return "1 " + one
	}
	return fmt.Sprintf("%d %s", n, many)
}

// reason is an error said plainly: "permission denied", not the whole
// "open /x/y: permission denied".
func reason(err error) string {
	if e, ok := err.(*os.PathError); ok {
		return e.Err.Error()
	}
	if e, ok := err.(*os.LinkError); ok {
		return e.Err.Error()
	}
	return err.Error()
}
