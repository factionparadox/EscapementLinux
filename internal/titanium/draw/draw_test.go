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
	bar := Bar(1440, 1, f, BarState{Cell: "B3", App: "Writing", Title: "Draft — chapter-two.md",
		Battery: 60, Network: "Wi-Fi Home", Date: "Wed 16 Dec", Time: "16:47"})
	if bar.Bounds().Dx() != 1416 || bar.Bounds().Dy() != 49 {
		t.Errorf("bar is %v", bar.Bounds())
	}
	save(t, "bar", bar)
	labels := map[[2]int]string{{1, 0}: "Mail", {2, 0}: "Notes", {0, 1}: "Chat", {1, 1}: "Steam", {2, 1}: "Docs",
		{0, 2}: "Ref", {1, 2}: "Editor", {2, 2}: "Term", {3, 2}: "Firefox", {1, 3}: "Music", {2, 3}: "Files"}
	m := Minimap(1, f, MapState{Cols: 5, Rows: 4, Labels: labels, Focus: [2]int{1, 2}, HasFocus: true,
		OnScreen: map[[2]int]bool{{1, 2}: true, {2, 2}: true}, Windows: 11})
	save(t, "minimap", m)
	if AppName("org.mozilla.firefox") != "Firefox" || AppName("crystal") != "Crystal" {
		t.Error("AppName")
	}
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
