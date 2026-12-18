package main

import (
	"fmt"
	"path/filepath"
	"strings"
	"time"

	"golang.org/x/sys/unix"

	"github.com/factionparadox/EscapementLinux/internal/scrape"
	"github.com/factionparadox/EscapementLinux/internal/titanium/wl"
	"github.com/factionparadox/EscapementLinux/internal/titanium/xkb"
)

// Keys and the pointer.
//
//	Up, Down, Page Up/Down, Home, End   move     (with Shift: add to the clutch)
//	Enter, Right, double click          open: go into a nest, open an egg in its app
//	Backspace, Left, Alt+Up             up to the nest this one is in
//	Alt+Left, Alt+Right                 back, forward
//	Space, right click, Ctrl+click      put in or take out of the clutch
//	Ctrl+A, Esc                         clutch everything; let the clutch go
//	Ctrl+C, Ctrl+X, Ctrl+V              carry, cut, put down here
//	Delete                              to Shells (Ctrl+Z puts back);  Shift+Delete: for good
//	F2                                  rename;  Ctrl+N  new nest
//	Ctrl+L, /                           go to a path (Tab completes)
//	Ctrl+H                              hidden eggs, shown or not
//	Tab                                 between the places and the list
//	typing                              finds the egg with that name
//	Ctrl+W, Ctrl+Q                      close
//
// In Shells: Enter puts back, Delete deletes for good, E empties it.

// The keysyms Scrape answers to.
const (
	kUp        = 0xff52
	kDown      = 0xff54
	kLeft      = 0xff51
	kRight     = 0xff53
	kPageUp    = 0xff55
	kPageDown  = 0xff56
	kHome      = 0xff50
	kEnd       = 0xff57
	kReturn    = 0xff0d
	kKPEnter   = 0xff8d
	kBackSpace = 0xff08
	kTab       = 0xff09
	kLeftTab   = 0xfe20
	kEscape    = 0xff1b
	kDelete    = 0xffff
	kF2        = 0xffbf
	kF5        = 0xffc2
	kSpace     = 0x20
)

// Linux's mouse button codes.
const (
	btnLeft  = 0x110
	btnRight = 0x111
)

// watchSeat listens to the keyboard and pointer, once the seat has them.
func (a *app) watchSeat(seat *wl.Seat) {
	var kb, ptr bool
	seat.SetCapabilitiesHandler(func(e wl.SeatCapabilitiesEvent) {
		if e.Capabilities&2 != 0 && !kb {
			kb = true
			a.watchKeyboard(seat)
		}
		if e.Capabilities&1 != 0 && !ptr {
			ptr = true
			a.watchPointer(seat)
		}
	})
}

func (a *app) watchKeyboard(seat *wl.Seat) {
	k, err := seat.GetKeyboard()
	if err != nil {
		return
	}
	k.SetKeymapHandler(func(e wl.KeyboardKeymapEvent) {
		defer unix.Close(e.Fd)
		mem, err := unix.Mmap(e.Fd, 0, int(e.Size), unix.PROT_READ, unix.MAP_PRIVATE)
		if err != nil {
			return
		}
		if km, err := xkb.Parse(strings.TrimRight(string(mem), "\x00")); err == nil {
			a.keymap = km
		}
		unix.Munmap(mem)
	})
	k.SetModifiersHandler(func(e wl.KeyboardModifiersEvent) {
		a.mods = e.ModsDepressed | e.ModsLatched | e.ModsLocked
	})
	k.SetRepeatInfoHandler(func(e wl.KeyboardRepeatInfoEvent) {
		a.repeatRate, a.repeatDelay = int(e.Rate), time.Duration(e.Delay)*time.Millisecond
	})
	k.SetLeaveHandler(func(wl.KeyboardLeaveEvent) { a.held = 0 })
	k.SetKeyHandler(func(e wl.KeyboardKeyEvent) {
		if a.keymap == nil {
			return
		}
		if e.State == 0 { // released
			if e.Key == a.held {
				a.held = 0
			}
			return
		}
		a.held, a.nextRepeat = e.Key, time.Now().Add(a.repeatDelay)
		a.key(e.Key)
	})
}

// nextRepeatAt is when a held key repeats next (zero: none held).
func (a *app) nextRepeatAt() time.Time {
	if a.held == 0 || a.repeatRate <= 0 {
		return time.Time{}
	}
	return a.nextRepeat
}

// repeat repeats a held key when it's time.
func (a *app) repeat() {
	if t := a.nextRepeatAt(); !t.IsZero() && !time.Now().Before(t) {
		a.nextRepeat = time.Now().Add(time.Second / time.Duration(a.repeatRate))
		a.key(a.held)
	}
}

// key does what a key press means where the keyboard is.
func (a *app) key(code uint32) {
	sym := a.keymap.Sym(code, a.mods)
	ctrl, shift, alt := a.mods&xkb.ModCtrl != 0, a.mods&xkb.ModShift != 0, a.mods&xkb.ModAlt != 0
	letter := func(c rune) bool { return sym == uint32(c) || sym == uint32(c-'a'+'A') }
	a.dirty = true

	// A job in progress: only Esc, to stop it.
	if a.job != nil {
		if sym == kEscape {
			a.job.cancel()
		}
		return
	}
	// A question: y or n, one key, nothing to type.
	if a.question != "" {
		yes := a.yes
		a.question, a.yes = "", nil
		if letter('y') {
			yes()
		}
		return
	}
	// A prompt: typing into it.
	if a.prompt != "" {
		a.promptKey(sym, code, ctrl)
		return
	}

	switch {
	case ctrl && (letter('w') || letter('q')):
		a.closed = true
	case ctrl && letter('c'):
		a.carry(false)
	case ctrl && letter('x'):
		a.carry(true)
	case ctrl && letter('v'):
		a.putDown()
	case ctrl && letter('z'):
		a.undoThrow()
	case ctrl && letter('a'):
		a.clutchAll()
	case ctrl && letter('n'):
		a.newNest()
	case ctrl && letter('h'):
		a.hidden = !a.hidden
		a.reload()
		a.say(map[bool]string{true: "Showing hidden eggs", false: "Hiding hidden eggs"}[a.hidden], false)
	case ctrl && letter('l'):
		a.goPrompt(a.dir + "/")
	case alt && sym == kLeft:
		a.goBack()
	case alt && sym == kRight:
		a.goForward()
	case alt && sym == kUp:
		a.goUp()
	case sym == kTab || sym == kLeftTab:
		a.inPlaces = !a.inPlaces
		a.placeCursor = max(a.currentPlace(), 0)
	case a.inPlaces:
		a.placesKey(sym)
	default:
		a.listKey(sym, code, shift, ctrl)
	}
}

// listKey handles a key on the list.
func (a *app) listKey(sym, code uint32, shift, ctrl bool) {
	page := max(scrapeRows(a.h)-1, 1)
	switch sym {
	case kUp:
		a.moveCursor(-1, shift)
	case kDown:
		a.moveCursor(1, shift)
	case kPageUp:
		a.moveCursor(-page, shift)
	case kPageDown:
		a.moveCursor(page, shift)
	case kHome:
		a.moveCursor(-a.count(), shift)
	case kEnd:
		a.moveCursor(a.count(), shift)
	case kReturn, kKPEnter, kRight:
		a.open()
	case kBackSpace, kLeft:
		a.goUp()
	case kSpace:
		a.toggleClutch(a.cursor)
		a.moveCursor(1, false)
	case kEscape:
		if len(a.clutch) > 0 {
			a.clutch = map[string]bool{}
		} else {
			a.clip = nil
			a.say("", false)
		}
	case kDelete:
		if shift {
			a.destroy()
		} else {
			a.throw()
		}
	case kF2:
		a.rename()
	case kF5:
		a.reload()
	default:
		r := a.keymap.Rune(code, a.mods)
		switch {
		case r == 0 || ctrl:
		case r == '/' && a.find == "":
			a.goPrompt("/")
		case r == '~' && a.find == "":
			a.goPrompt("~/")
		case (r == 'e' || r == 'E') && a.inShells && a.find == "":
			a.emptyShells()
		default:
			a.findType(r)
		}
	}
}

// placesKey handles a key on the places.
func (a *app) placesKey(sym uint32) {
	switch sym {
	case kUp:
		a.placeCursor = max(0, a.placeCursor-1)
	case kDown:
		a.placeCursor = min(len(a.places)-1, a.placeCursor+1)
	case kReturn, kKPEnter, kRight:
		a.goPlace(a.placeCursor)
		a.inPlaces = false
	case kEscape, kLeft:
		a.inPlaces = false
	}
}

// goPlace goes to place i.
func (a *app) goPlace(i int) {
	if i < 0 || i >= len(a.places) {
		return
	}
	if a.places[i].path == "" {
		a.goShells()
	} else {
		a.goTo(a.places[i].path, "")
	}
}

// currentPlace is the place you're in (the deepest that holds the nest
// shown, so Documents rather than Home), or -1.
func (a *app) currentPlace() int {
	if a.inShells {
		return len(a.places) - 1
	}
	best, bestLen := -1, -1
	for i, p := range a.places {
		if p.path == "" {
			continue
		}
		if (a.dir == p.path || strings.HasPrefix(a.dir, strings.TrimSuffix(p.path, "/")+"/")) && len(p.path) > bestLen {
			best, bestLen = i, len(p.path)
		}
	}
	return best
}

// promptKey edits the prompt's text.
func (a *app) promptKey(sym, code uint32, ctrl bool) {
	switch sym {
	case kEscape:
		a.prompt, a.answered = "", nil
	case kReturn, kKPEnter:
		done, text := a.answered, string(a.text)
		a.prompt, a.answered = "", nil
		if done != nil && strings.TrimSpace(text) != "" {
			done(text)
		}
	case kLeft:
		a.caret = max(0, a.caret-1)
	case kRight:
		a.caret = min(len(a.text), a.caret+1)
	case kHome:
		a.caret = 0
	case kEnd:
		a.caret = len(a.text)
	case kBackSpace:
		if ctrl { // a word at a time
			i := a.caret
			for i > 0 && a.text[i-1] == ' ' {
				i--
			}
			for i > 0 && a.text[i-1] != ' ' && a.text[i-1] != '/' {
				i--
			}
			a.text = append(a.text[:i], a.text[a.caret:]...)
			a.caret = i
		} else if a.caret > 0 {
			a.text = append(a.text[:a.caret-1], a.text[a.caret:]...)
			a.caret--
		}
	case kDelete:
		if a.caret < len(a.text) {
			a.text = append(a.text[:a.caret], a.text[a.caret+1:]...)
		}
	case kTab:
		if a.prompt == "Go to" {
			a.complete()
		}
	default:
		if r := a.keymap.Rune(code, a.mods); r != 0 && !ctrl && len(a.text) < 255 {
			a.text = append(a.text[:a.caret], append([]rune{r}, a.text[a.caret:]...)...)
			a.caret++
		}
	}
}

// watchPointer listens to the pointer: clicks and the wheel.
func (a *app) watchPointer(seat *wl.Seat) {
	p, err := seat.GetPointer()
	if err != nil {
		return
	}
	p.SetEnterHandler(func(e wl.PointerEnterEvent) { a.px, a.py = e.SurfaceX, e.SurfaceY })
	p.SetMotionHandler(func(e wl.PointerMotionEvent) { a.px, a.py = e.SurfaceX, e.SurfaceY })
	p.SetButtonHandler(func(e wl.PointerButtonEvent) {
		if e.State == 1 {
			a.click(e.Button)
		}
	})
	p.SetAxisHandler(func(e wl.PointerAxisEvent) {
		if e.Axis != 0 { // only the vertical wheel
			return
		}
		// A notch of the wheel is about 15; three rows a notch.
		rows := int(e.Value / 5)
		if rows == 0 {
			if e.Value > 0 {
				rows = 1
			} else {
				rows = -1
			}
		}
		n := scrapeRows(a.h)
		a.topRow = max(0, min(a.topRow+rows, max(a.count()-n, 0)))
		// The cursor stays on screen, so drawing doesn't scroll back.
		a.cursor = max(a.topRow, min(a.cursor, a.topRow+n-1))
		a.dirty = true
	})
}

// click does what a click at the pointer means.
func (a *app) click(button uint32) {
	if a.job != nil || a.question != "" {
		return
	}
	a.prompt, a.answered = "", nil
	for _, h := range a.hits {
		if a.px < h.X || a.px >= h.X+h.W || a.py < h.Y || a.py >= h.Y+h.H {
			continue
		}
		switch {
		case h.Place >= 0:
			a.goPlace(h.Place)
		case h.Crumb >= 0:
			if !a.inShells {
				a.goTo(scrape.CrumbPath(a.dir, a.home, h.Crumb), "")
			}
		case h.Row >= 0:
			a.inPlaces = false
			ctrl := a.mods&xkb.ModCtrl != 0
			switch {
			case button == btnRight || ctrl:
				a.toggleClutch(h.Row)
				a.cursor = h.Row
			case h.Row == a.lastRow && time.Since(a.lastClick) < 400*time.Millisecond:
				a.cursor = h.Row
				a.open()
				a.lastClick = time.Time{}
				return
			default:
				a.cursor = h.Row
			}
			a.lastClick, a.lastRow = time.Now(), h.Row
		}
		a.dirty = true
		return
	}
}

// ── What's drawn ───────────────────────────────────────────────────────

// viewState is the window as internal/scrape draws it.
func (a *app) viewState() scrape.ViewState {
	st := scrape.ViewState{
		Place: a.currentPlace(), PlaceCursor: a.placeCursor, InPlaces: a.inPlaces,
		Cursor: a.cursor, Top: a.topRow, Shells: a.inShells,
	}
	for _, p := range a.places {
		pl := scrape.Place{Name: p.name}
		if p.path == "" {
			if a.shellCount > 0 {
				pl.Note = fmt.Sprint(a.shellCount)
			}
		}
		st.Places = append(st.Places, pl)
	}
	now := time.Now()
	if a.inShells {
		st.Crumbs = []string{"Shells"}
		for _, s := range a.shells {
			from := filepath.Dir(s.From)
			if cr := scrape.Crumbs(from, a.home); len(cr) > 0 {
				from = strings.Join(cr, " / ")
			}
			st.Rows = append(st.Rows, row(s.Egg, from, scrape.When(s.Thrown, now), a.clutch[s.Path]))
		}
		st.Count = plural(len(a.shells), "egg", "eggs")
		st.Empty = "Shells is empty"
	} else {
		st.Crumbs = scrape.Crumbs(a.dir, a.home)
		for _, e := range a.eggs {
			kind := e.Kind
			if e.Link {
				kind = "Link · " + kind
			}
			st.Rows = append(st.Rows, row(e, kind, scrape.When(e.Mod, now), a.clutch[e.Path]))
		}
		st.Count = scrape.Count(a.eggs)
		st.Empty = "An empty nest"
	}
	st.Foot = a.foot()
	return st
}

// row is one egg as a row.
func row(e scrape.Egg, kind, when string, clutched bool) scrape.Row {
	size := scrape.HumanSize(e.Size)
	if e.Nest {
		switch {
		case e.Size < 0:
			size = "" // couldn't look inside
		case e.Size == 0:
			size = "Empty"
		default:
			size = fmt.Sprintf("%d inside", e.Size)
		}
	}
	return scrape.Row{Name: e.Name, Kind: kind, Size: size, When: when, Nest: e.Nest, Clutched: clutched}
}

// foot is what the foot of the window shows now.
func (a *app) foot() scrape.Footer {
	f := scrape.Footer{}
	switch {
	case a.job != nil:
		f.Progress = a.job.label
		if a.job.progress.Total > 0 {
			f.Fraction = float64(a.job.progress.Done) / float64(a.job.progress.Total)
		}
		f.Keys = [][2]string{{"Esc", "stop"}}
	case a.question != "":
		f.Question = a.question
		f.Keys = [][2]string{{"Y", "yes"}, {"N", "no"}}
	case a.prompt != "":
		f.Prompt, f.Text, f.Caret = a.prompt, string(a.text), a.caret
		verb := map[string]string{"Rename": "rename", "New nest": "make it", "Go to": "go"}[a.prompt]
		f.Keys = [][2]string{{"Enter", verb}, {"Esc", "cancel"}}
		if a.prompt == "Go to" {
			f.Keys = append([][2]string{{"Tab", "complete"}}, f.Keys...)
		}
	default:
		f.Status, f.Error = a.status, a.statusErr
		if f.Status == "" {
			f.Status = a.describe()
		}
		switch {
		case a.inShells:
			f.Keys = [][2]string{{"Enter", "put back"}, {"Del", "delete"}, {"E", "empty"}}
		case len(a.clip) > 0:
			f.Keys = [][2]string{{"Ctrl+V", "put down"}, {"Space", "clutch"}, {"Enter", "open"}, {"Del", "to Shells"}}
		default:
			f.Keys = [][2]string{{"Space", "clutch"}, {"Enter", "open"}, {"F2", "rename"}, {"Del", "to Shells"}}
		}
	}
	return f
}

// describe is the foot's line when nothing's to be said: the clutch, or
// the egg under the cursor.
func (a *app) describe() string {
	if len(a.clutch) > 0 {
		var size int64
		nests, eggs := 0, 0
		for i := 0; i < a.count(); i++ {
			if !a.clutch[a.pathAt(i)] {
				continue
			}
			if e := a.eggAt(i); e.Nest {
				nests++
			} else {
				eggs++
				size += e.Size
			}
		}
		s := fmt.Sprintf("Clutch of %d", nests+eggs)
		if eggs > 0 {
			s += " · " + scrape.HumanSize(size)
		}
		if nests > 0 && eggs > 0 {
			s += " and " + plural(nests, "nest", "nests")
		}
		return s
	}
	if a.cursor < a.count() {
		e := a.eggAt(a.cursor)
		if e.Nest {
			return e.Name + " · a nest"
		}
		return e.Name + " · " + e.Kind + " · " + scrape.HumanSize(e.Size)
	}
	return ""
}
