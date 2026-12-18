package scrape

import (
	"image/png"
	"os"
	"path/filepath"
	"testing"

	"github.com/factionparadox/EscapementLinux/internal/titanium/draw"
)

// The window draws, and is saved to testdata/ to look at (TITANIUM_FONTS
// pointing at TeX Gyre Heros, as for Titanium's own drawing tests).
func TestView(t *testing.T) {
	if dir := os.Getenv("TITANIUM_FONTS"); dir != "" {
		draw.FontDirs = []string{dir}
	}
	f, err := draw.LoadFonts()
	if err != nil {
		t.Skip("no fonts:", err)
	}
	st := ViewState{
		Places: []Place{{Name: "Home"}, {Name: "Documents"}, {Name: "Downloads"}, {Name: "Music"},
			{Name: "Pictures"}, {Name: "Videos"}, {Name: "Root"}, {Name: "Shells", Note: "4"}},
		Place: 1, Crumbs: []string{"Home", "Documents", "Open University", "A363"}, Count: "2 nests · 5 eggs",
		Rows: []Row{
			{Name: "TMA 01", Kind: "Nest", Size: "6", When: "3 November", Nest: true},
			{Name: "TMA 02", Kind: "Nest", Size: "2", When: "Yesterday", Nest: true, Clutched: true},
			{Name: "Sound the Siren draft 3.odt", Kind: "Document", Size: "48 KB", When: "09:41", Clutched: true},
			{Name: "Sound the Siren draft 4.odt", Kind: "Document", Size: "51 KB", When: "10:02"},
			{Name: "Chernobyl notes.md", Kind: "Text", Size: "12 KB", When: "Tuesday"},
			{Name: "Pripyat map.png", Kind: "Image", Size: "2.4 MB", When: "18 October"},
			{Name: "Module guide.pdf", Kind: "PDF", Size: "1.1 MB", When: "2 October"},
		},
		Cursor: 3,
		Foot: Footer{Status: "Clutch of 2 · 48 KB and a nest",
			Keys: [][2]string{{"Space", "clutch"}, {"Enter", "open"}, {"F2", "rename"}, {"Del", "to Shells"}}},
	}
	for name, foot := range map[string]Footer{
		"scrape":        st.Foot,
		"scrape-prompt": {Prompt: "Rename", Text: "Sound the Siren draft 4.odt", Caret: 23, Keys: [][2]string{{"Enter", "rename"}, {"Esc", "cancel"}}},
		"scrape-carry":  {Progress: "Carrying 3 eggs", Fraction: 0.42, Keys: [][2]string{{"Esc", "stop"}}},
	} {
		s := st
		s.Foot = foot
		c, hits := View(1100, 640, 1.5, f, s)
		if len(hits) < len(s.Rows)+len(s.Places) {
			t.Errorf("%s: %d hits", name, len(hits))
		}
		os.MkdirAll("testdata", 0o755)
		out, _ := os.Create(filepath.Join("testdata", name+".png"))
		png.Encode(out, c.RGBA)
		out.Close()
	}
}

// The path's crumbs, and the nest each one stands for.
func TestCrumbs(t *testing.T) {
	cr := Crumbs("/home/s/Documents/OU", "/home/s")
	if len(cr) != 3 || cr[0] != "Home" || cr[2] != "OU" {
		t.Errorf("%q", cr)
	}
	if p := CrumbPath("/home/s/Documents/OU", "/home/s", 1); p != "/home/s/Documents" {
		t.Errorf("crumb 1: %s", p)
	}
	if p := CrumbPath("/etc/x", "/home/s", 0); p != "/" {
		t.Errorf("root crumb: %s", p)
	}
}
