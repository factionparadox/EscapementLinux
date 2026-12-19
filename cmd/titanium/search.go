package main

import (
	"fmt"
	"log"
	"os"
	"strings"
	"unicode/utf8"

	"golang.org/x/sys/unix"

	"github.com/factionparadox/EscapementLinux/internal/titanium/draw"
	"github.com/factionparadox/EscapementLinux/internal/titanium/launch"
	"github.com/factionparadox/EscapementLinux/internal/titanium/plane"
	"github.com/factionparadox/EscapementLinux/internal/titanium/wl"
	"github.com/factionparadox/EscapementLinux/internal/titanium/xkb"
)

// search is Titanium's "Search everything" (Super+Space): a column on the
// left of the screen over a dimmed plane, finding apps to open and windows
// on the plane to go to. While it's open it has the keyboard, which reaches
// titanium through wl_keyboard and the keymap river sends.
type search struct {
	open    bool
	query   string
	sel     int
	results []result
	apps    []launch.App

	column, dim *surface

	keymap *xkb.Keymap
	mods   uint32
	dirty  bool // needs drawing again
}

// result is one thing Enter can do.
type result struct {
	section  string
	row      draw.SearchRow
	app      *launch.App // open this app…
	settings bool        // …or Settings…
	window   uint32      // …or go to this window…
	place    *plane.Cell // …or go to this rank or column
}

// watchSeat waits for a wl_seat to have a keyboard (asking for one before
// is a protocol error, and a keyboard can be plugged in later), then
// listens to it.
func (t *Titanium) watchSeat(seat *wl.Seat) {
	listening := false
	seat.SetCapabilitiesHandler(func(e wl.SeatCapabilitiesEvent) {
		if e.Capabilities&2 != 0 && !listening { // 2: keyboard
			listening = true
			t.bindKeyboard(seat)
		}
	})
}

// bindKeyboard listens to a wl_seat's keyboard, for typing into the search.
func (t *Titanium) bindKeyboard(seat *wl.Seat) {
	kb, err := seat.GetKeyboard()
	if err != nil {
		log.Print(err)
		return
	}
	kb.SetKeymapHandler(func(e wl.KeyboardKeymapEvent) {
		defer unix.Close(e.Fd)
		if e.Format != 1 { // 1: xkb_v1, the text format
			return
		}
		mem, err := unix.Mmap(e.Fd, 0, int(e.Size), unix.PROT_READ, unix.MAP_PRIVATE)
		if err != nil {
			log.Print(err)
			return
		}
		text := strings.TrimRight(string(mem), "\x00")
		unix.Munmap(mem)
		if km, err := xkb.Parse(text); err == nil {
			t.search.keymap = km
		} else {
			log.Printf("can't read the keymap: %v", err)
		}
	})
	kb.SetModifiersHandler(func(e wl.KeyboardModifiersEvent) {
		t.search.mods = e.ModsDepressed | e.ModsLatched | e.ModsLocked
	})
	if debugFocus {
		kb.SetEnterHandler(func(e wl.KeyboardEnterEvent) { log.Printf("keyboard enter %T#%d", e.Surface, e.Surface.ID()) })
		kb.SetLeaveHandler(func(e wl.KeyboardLeaveEvent) { log.Printf("keyboard leave") })
	}
	kb.SetKeyHandler(func(e wl.KeyboardKeyEvent) {
		if e.State != 1 || t.search.keymap == nil { // 1: pressed
			return
		}
		switch {
		case t.search.open:
			t.searchKey(e.Key)
		case t.overview.open:
			t.overviewKey(e.Key)
		case t.settings.open:
			t.settingsKey(e.Key)
		case t.controls.open:
			t.controlsKey(e.Key)
		case t.panel.open:
			t.panelKey(e.Key)
		}
	})
}

var debugFocus = os.Getenv("TITANIUM_WAYLAND_DEBUG") != ""

// openSearch opens the search, empty, listing every app.
func (t *Titanium) openSearch() {
	s := &t.search
	if s.open {
		return
	}
	s.open, s.query, s.sel, s.dirty = true, "", 0, true
	// One full-screen view at a time: search replaces the overview.
	t.overview.open, t.overview.dirty = false, true
	if t.controls.open {
		t.closeControls()
	}
	s.apps = launch.Apps(launch.AppDirs()) // read afresh: apps come and go with generations
	t.refreshResults()
}

func (t *Titanium) closeSearch() {
	t.search.open, t.search.dirty = false, true
}

// Keysyms the search acts on rather than types.
const (
	symBackSpace  = 0xff08
	symTab        = 0xff09
	symReturn     = 0xff0d
	symEscape     = 0xff1b
	symUp         = 0xff52
	symDown       = 0xff54
	symLeft       = 0xff51
	symRight      = 0xff53
	symSpace      = 0x20
	symISOLeftTab = 0xfe20 // Shift+Tab
	symKPEnter    = 0xff8d
)

// searchKey handles a key pressed while the search is open.
func (t *Titanium) searchKey(key uint32) {
	s := &t.search
	if s.keymap == nil {
		return
	}
	switch s.keymap.Sym(key, s.mods) {
	case symEscape:
		t.closeSearch()
	case symReturn, symKPEnter:
		if s.sel < len(s.results) {
			r := s.results[s.sel]
			t.actions = append(t.actions, func() { t.choose(r) })
		}
		t.closeSearch()
	case symUp:
		s.sel = max(0, s.sel-1)
	case symDown, symTab:
		s.sel = min(len(s.results)-1, s.sel+1)
	case symBackSpace:
		if s.query != "" {
			_, n := utf8.DecodeLastRuneInString(s.query)
			s.query = s.query[:len(s.query)-n]
			t.refreshResults()
		}
	default:
		if r := s.keymap.Rune(key, s.mods); r != 0 {
			s.query += string(r)
			t.refreshResults()
		}
	}
	s.dirty = true
	t.wm.ManageDirty()
}

// choose does what a result is for. It runs in a manage step.
func (t *Titanium) choose(r result) {
	switch {
	case r.settings:
		t.openSettings()
	case r.app != nil:
		spawn(r.app.Command()) // it opens in the next free cell, as the note said
	case r.window != 0:
		t.plane.Focus(r.window)
		t.focusChanged = true
	case r.place != nil:
		t.floatFocus = 0
		t.plane.GoTo(*r.place)
		t.focusChanged = true
	}
}

// refreshResults matches the query against the apps and the windows.
func (t *Titanium) refreshResults() {
	s := &t.search
	s.results, s.sel = nil, 0
	q := strings.TrimSpace(s.query)

	if q == "" {
		for i := range s.apps {
			if i == 12 {
				break
			}
			a := &s.apps[i]
			s.results = append(s.results, result{section: "Apps", row: draw.SearchRow{Text: a.Name, Note: a.Generic}, app: a})
		}
		return
	}
	for i, r := range launch.SearchApps(s.apps, q) {
		if i == 6 {
			break
		}
		a := r.App
		s.results = append(s.results, result{section: "Apps",
			row: draw.SearchRow{Text: a.Name, Start: r.Match.Start, End: r.Match.End, Note: a.Generic}, app: &a})
	}
	for _, name := range []string{"Settings", "Preferences"} {
		if m := launch.MatchText(q, name); m.Score > 0 {
			row := draw.SearchRow{Text: "Settings", Note: "Super+,"}
			if name == "Settings" {
				row.Start, row.End = m.Start, m.End
			}
			s.results = append(s.results, result{section: "Titanium", row: row, settings: true})
			break
		}
	}
	// Named ranks and columns: going to a rank keeps your column, and to a
	// column keeps your rank, as Super+number and Super+Alt+number do.
	here := t.plane.Here()
	for i, name := range t.plane.Ranks {
		if m := launch.MatchText(q, name); name != "" && m.Score > 0 {
			c := plane.Cell{Col: here.Col, Row: i}
			s.results = append(s.results, result{section: "Places",
				row: draw.SearchRow{Text: name, Start: m.Start, End: m.End, Note: fmt.Sprintf("Rank %d · Super+%d", i+1, i+1)}, place: &c})
		}
	}
	for i, name := range t.plane.Columns {
		if m := launch.MatchText(q, name); name != "" && m.Score > 0 {
			c := plane.Cell{Col: i, Row: here.Row}
			s.results = append(s.results, result{section: "Places",
				row: draw.SearchRow{Text: name, Start: m.Start, End: m.End, Note: fmt.Sprintf("Column %s · Super+Alt+%d", plane.ColumnLetters(i), i+1)}, place: &c})
		}
	}
	for _, p := range t.plane.Windows() {
		w := t.windows[p.ID]
		if w == nil {
			continue
		}
		text := w.title
		if app := draw.AppName(w.appID); app != "" && !strings.Contains(strings.ToLower(text), strings.ToLower(app)) {
			text = app + " — " + text
		}
		if m := launch.MatchText(q, text); m.Score > 0 {
			s.results = append(s.results, result{section: "On the plane",
				row: draw.SearchRow{Text: text, Start: m.Start, End: m.End, Note: "Window at " + t.plane.Label(p.Cell)}, window: p.ID})
		}
	}
}

// searchState is what the column draws.
func (t *Titanium) searchState() draw.SearchState {
	s := &t.search
	st := draw.SearchState{Query: s.query, Selected: s.sel}
	if s.query != "" {
		st.Count = fmt.Sprintf("%d %s", len(s.results), map[bool]string{true: "result", false: "results"}[len(s.results) == 1])
	}
	for _, r := range s.results {
		if n := len(st.Sections); n == 0 || st.Sections[n-1].Title != r.section {
			st.Sections = append(st.Sections, draw.SearchSection{Title: r.section})
		}
		sec := &st.Sections[len(st.Sections)-1]
		sec.Rows = append(sec.Rows, r.row)
	}
	if s.sel < len(s.results) {
		r := s.results[s.sel]
		switch {
		case r.settings:
			st.SelectedNote = "Open Settings · Enter"
		case r.app != nil:
			st.SelectedNote = "Open at " + t.plane.Label(t.plane.NextFree()) + " · Enter"
		case r.place != nil:
			st.SelectedNote = "Go to " + t.plane.Label(*r.place) + " · Enter"
		default:
			c, _ := t.plane.CellOf(r.window)
			st.SelectedNote = "Go to " + t.plane.Label(c) + " · Enter"
		}
	}
	return st
}

// placeSearch draws and places the search's surfaces in a render step: over
// everything while open, emptied while closed.
func (t *Titanium) placeSearch() {
	s := &t.search
	if s.column == nil {
		s.column, s.dim = newSurface(t), newSurface(t)
	}
	if !s.dirty {
		if s.open {
			s.dim.node.PlaceTop()
			s.column.node.PlaceTop()
		}
		return
	}
	s.dirty = false
	if !s.open {
		for _, sf := range []*surface{s.dim, s.column} {
			sf.clear()
		}
		return
	}
	// The plane behind is dimmed, as on the board (its #BFC3C7 shows
	// as #A9AEB3): ink at a tenth.
	dim := draw.NewCanvas(t.outW, t.outH, t.scale, t.fonts)
	dim.Rect(0, 0, float64(t.outW), float64(t.outH), draw.Ink)
	for i := 3; i < len(dim.Pix); i += 4 {
		dim.Pix[i-3], dim.Pix[i-2], dim.Pix[i-1], dim.Pix[i] = 2, 2, 2, 26 // premultiplied
	}
	s.dim.paint(t, dim)
	s.column.paint(t, draw.Search(t.outH, t.scale, t.fonts, t.searchState()))
	s.dim.node.SetPosition(0, 0)
	s.column.node.SetPosition(0, 0)
	s.dim.node.PlaceTop()
	s.column.node.PlaceTop()
}

// clear takes a shell surface's picture away (it shows nothing until
// painted again).
func (s *surface) clear() {
	if s.buf == nil {
		return
	}
	s.wls.Attach(nil, 0, 0)
	s.shell.SyncNextCommit()
	s.wls.Commit()
	s.buf = nil // destroyed when the compositor releases it
}
