package icons

import (
	"encoding/xml"
	"strings"
	"testing"
)

// Every icon is well-formed SVG, and no name is drawn twice.
func TestIconsAreValid(t *testing.T) {
	seen := map[string]bool{}
	for _, list := range [][]Icon{Full, Symbolic} {
		for _, i := range list {
			key := i.Dir() + "/" + i.FileName()
			if seen[key] {
				t.Errorf("%s is drawn twice", key)
			}
			seen[key] = true
			if err := xml.Unmarshal(i.SVG(), new(struct{})); err != nil {
				t.Errorf("%s isn't valid SVG: %v", key, err)
			}
		}
	}
}

// Symbolic icons use one colour and no strokes, since GTK fills every
// shape of a symbolic icon with the text colour.
func TestSymbolicIconsRecolour(t *testing.T) {
	for _, i := range Symbolic {
		svg := string(i.SVG())
		if strings.Contains(svg, "stroke") {
			t.Errorf("%s uses a stroke", i.Name)
		}
		for _, c := range []string{Red, Ink, "#fff"} {
			if strings.Contains(svg, `"`+c+`"`) {
				t.Errorf("%s uses %s; symbolic icons are drawn in %s only", i.Name, c, ink)
			}
		}
	}
}

// Tiles carry the initials of the first two words of the app's name.
func TestTileInitials(t *testing.T) {
	for name, want := range map[string]string{
		"Firefox":                        ">F<",
		"Nouveau Aesthete":               ">NA<",
		"GNU Image Manipulation Program": ">GI<",
		"":                               ">·<",
	} {
		if got := string(Tile(name)); !strings.Contains(got, want) {
			t.Errorf("Tile(%q) doesn't contain %s", name, want)
		}
	}
}
