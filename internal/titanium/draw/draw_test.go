package draw

import (
	"image/png"
	"os"
	"path/filepath"
	"testing"
)

// fontsForTest finds TeX Gyre Heros: the system's, or a store's copy named
// by $TITANIUM_FONTS. Without either the drawing tests are skipped.
func fontsForTest(t *testing.T) *Fonts {
	if d := os.Getenv("TITANIUM_FONTS"); d != "" {
		FontDirs = append([]string{d}, FontDirs...)
	}
	f, err := LoadFonts()
	if err != nil {
		t.Skip("TeX Gyre Heros isn't installed here:", err)
	}
	return f
}

func save(t *testing.T, name string, c *Canvas) {
	os.MkdirAll("testdata", 0o755)
	out, err := os.Create(filepath.Join("testdata", name+".png"))
	if err != nil {
		t.Fatal(err)
	}
	defer out.Close()
	png.Encode(out, c.RGBA)
}

// The board's bar and minimap, drawn for a 1440-wide screen.
func TestDrawBoard(t *testing.T) {
	f := fontsForTest(t)
	bar, ctl := Bar(1440, 1, f, BarState{Cell: "Escapement · Docs", App: "Writing", Title: "Draft — chapter-two.md",
		Date: "Wed 16 Dec", Time: "16:47", Controls: BarControls{Battery: 60, Charging: true, Net: "wifi", Bars: 3}})
	if bar.Bounds().Dx() != 1416 || bar.Bounds().Dy() != 49 || ctl < 100 || ctl > 200 {
		t.Errorf("bar is %v, its controls %v wide", bar.Bounds(), ctl)
	}
	save(t, "bar", bar)
	open, _ := Bar(1440, 1, f, BarState{Cell: "A1", Controls: BarControls{Battery: 100, Net: "wired", Open: true}})
	save(t, "bar-open", open)
	labels := map[[2]int]string{{1, 0}: "Mail", {2, 0}: "Notes", {0, 1}: "Chat", {1, 1}: "Steam", {2, 1}: "Docs",
		{0, 2}: "Ref", {1, 2}: "Editor", {2, 2}: "Term", {3, 2}: "Firefox", {1, 3}: "Music", {2, 3}: "Files"}
	m := Minimap(1, f, MapState{Cols: 5, Rows: 4, Labels: labels, Focus: [2]int{1, 2}, HasFocus: true,
		OnScreen: map[[2]int]bool{{1, 2}: true, {2, 2}: true}, Windows: 11})
	save(t, "minimap", m)
	if AppName("org.mozilla.firefox") != "Firefox" || AppName("crystal") != "Crystal" {
		t.Error("AppName")
	}
}

// Controls, with a network's passphrase being typed, and with a question.
func TestDrawControls(t *testing.T) {
	f := fontsForTest(t)
	items := []ControlItem{
		{Kind: CtlSwitch, Label: "Power saving", On: true},
		{Section: "Wi-Fi", Kind: CtlSwitch, Label: "Wi-Fi", On: true},
		{Section: "Wi-Fi", Kind: CtlNetwork, Label: "Home", Bars: 4, Secured: true, Note: "Connected", Strong: true},
		{Section: "Wi-Fi", Kind: CtlNetwork, Label: "Library Guest", Bars: 2},
		{Section: "Wi-Fi", Kind: CtlNetwork, Label: "Cafe Rosa", Bars: 3, Secured: true},
		{Section: "Screen and sound", Kind: CtlLevel, Label: "Brightness", Value: 60},
		{Section: "Screen and sound", Kind: CtlLevel, Label: "Volume", Value: 35},
		{Kind: CtlPower, Label: "Lock"}, {Kind: CtlPower, Label: "Sleep"}, {Kind: CtlPower, Label: "Hibernate"},
		{Kind: CtlPower, Label: "Restart"}, {Kind: CtlPower, Label: "Shut down"},
	}
	c, hits := Controls(1, f, ControlsState{Battery: 78, BatteryLine: "On battery · 4 h 12 min left",
		Items: items, Sel: 4, Asking: 4, Typed: 6})
	if len(hits) < len(items) {
		t.Errorf("%d hits for %d items", len(hits), len(items))
	}
	if c.H > 760 {
		t.Errorf("the panel is %d tall", c.H)
	}
	save(t, "controls", c)
	q, _ := Controls(1, f, ControlsState{Battery: -1, Items: items[1:], Sel: 10, Asking: -1, Question: "Shut down now?"})
	save(t, "controls-ask", q)
}

// The board's search, as far as the first version goes (apps and windows).
func TestDrawSearch(t *testing.T) {
	f := fontsForTest(t)
	s := Search(960, 1, f, SearchState{Query: "fire", Count: "3 results", SelectedNote: "Open at D3 · Enter",
		Sections: []SearchSection{
			{"Apps", []SearchRow{{"Firefox", 0, 4, ""}, {"Firewall settings", 0, 4, "Settings"}}},
			{"On the plane", []SearchRow{{"Firefox — Release notes", 0, 4, "Window at D3"}}},
		}})
	save(t, "search", s)
}

func TestDrawNotes(t *testing.T) {
	f := fontsForTest(t)
	c, rows := Notes(1, f, []Note{
		{App: "wind", When: "now", Summary: "Generation 44 didn't start", Body: "Generation 43 is running instead. Nothing is lost: wind back 44 tries it again.", Urgent: true},
		{App: "Firefox", When: "2 min", Summary: "Download finished", Body: "report.pdf"},
	})
	if len(rows) != 2 || rows[1][0] <= rows[0][1] {
		t.Errorf("rows %v", rows)
	}
	save(t, "notes", c)
}

func TestDrawLock(t *testing.T) {
	f := fontsForTest(t)
	PixelFontPaths = append(PixelFontPaths, "../../../brand/fonts/Silkscreen-Regular.ttf")
	f, _ = LoadFonts()
	c := Lock(1440, 960, 1, f, LockState{Time: "16:47", Date: "Wednesday 16 December", User: "factionparadox",
		Typed: 8, Pet: "drowse", PetName: "Drowse", Battery: 64, Network: "Wi-Fi Home", Generation: 43})
	save(t, "lock", c)
}

func TestDrawPanel(t *testing.T) {
	f := fontsForTest(t)
	PixelFontPaths = append(PixelFontPaths, "../../../brand/fonts/Silkscreen-Regular.ttf")
	f, _ = LoadFonts()
	c := CompanionPanel(1440, 960, 1, f, PanelState{Form: "quill", Name: "Quill", Line: "writing line", Age: "75 days · generation 43",
		Mood: "Content, a bit sleepy", Voice: "8B · loaded · 5.6 GB", CanTalk: true,
		Diary: [][2]string{{"Gen 1", "Hatched as Pip, 2 Oct"}, {"Gen 12", "Became Scrib"}, {"Gen 30", "Became Quill"}, {"Gen 41", "First trip back in time"}},
		Talk: []Said{{true, "You're back! You wrote 412 words before lunch. That's more than yesterday."},
			{false, "Didn't sleep well. Chapter two feels stuck."},
			{true, "Sorry. Stuck chapters usually need a walk, not more staring. Go outside for twenty minutes? I'll mind the draft."}}})
	save(t, "panel", c)
}

func TestSettings(t *testing.T) {
	f := fontsForTest(t)
	st := SettingsState{
		Sections: []string{"Screen", "Plane", "Lock", "Companion"}, Section: 3, Row: 1,
		Generation: 12, Pending: 2,
		Rows: []SettingRow{
			{Label: "Companion", Help: "Lives in the minimap and the bar, and grows with how this machine is used.", Kind: Switch, Options: []string{"Off", "On"}, Value: 1},
			{Label: "Voice", Help: "A model that runs on this machine. Bigger ones talk better and need more memory.", Options: []string{"None", "3B", "8B", "14B"}, Value: 2, Later: true, Changed: true},
			{Label: "Voice stays loaded", Help: "Kept in memory always, or started when talked to.", Options: []string{"When talked to", "Always"}},
			{Label: "Cells in a row", Help: "New windows fill a row this long.", Kind: Stepper, Options: []string{"1", "2", "3", "4", "5", "6"}, Value: 4, Changed: true},
		},
	}
	c, hits := Settings(1440, 900, 1, f, st)
	save(t, "settings", c)
	// Every option of every row can be clicked, and the button.
	var apply, rows int
	for _, h := range hits {
		if h.Apply {
			apply++
		}
		if h.Row >= 0 && h.W > 0 {
			rows++
		}
	}
	if apply != 1 || rows != 1+4+2+2 {
		t.Errorf("hits: %d apply, %d row targets", apply, rows)
	}
}
