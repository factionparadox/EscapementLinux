package cursors

import (
	"image"
	"image/color"
	"image/draw"
	"image/png"
	"os"
	"path/filepath"
	"testing"
)

// Every name is written once, links point at real cursors, and a sheet
// of them all at 48 is left in testdata to look at.
func TestWrite(t *testing.T) {
	seen := map[string]bool{}
	for _, n := range Names() {
		if seen[n] {
			t.Errorf("%s twice", n)
		}
		seen[n] = true
	}
	for _, need := range []string{"default", "left_ptr", "pointer", "text", "wait", "grabbing", "not-allowed", "nwse-resize", "col-resize"} {
		if !seen[need] {
			t.Errorf("no %s", need)
		}
	}
	dir := t.TempDir()
	if err := Write(dir); err != nil {
		t.Fatal(err)
	}
	for n := range seen {
		b, err := os.ReadFile(filepath.Join(dir, "cursors", n))
		if err != nil || string(b[:4]) != "Xcur" {
			t.Errorf("%s: %v", n, err)
		}
	}

	cs := all()
	sheet := image.NewRGBA(image.Rect(0, 0, 8*64, (len(cs)+7)/8*64))
	draw.Draw(sheet, sheet.Bounds(), image.NewUniform(color.RGBA{0xBF, 0xC3, 0xC7, 0xFF}), image.Point{}, draw.Src)
	for i, cu := range cs {
		im := render(cu, 48, 0)
		at := image.Pt(i%8*64+8, i/8*64+8)
		draw.Draw(sheet, im.Pixels.Bounds().Add(at), im.Pixels, image.Point{}, draw.Over)
		sheet.Set(at.X+im.HotX, at.Y+im.HotY, color.RGBA{0, 0xA0, 0, 0xFF}) // the hotspot
	}
	os.MkdirAll("testdata", 0o755)
	f, err := os.Create("testdata/sheet.png")
	if err != nil {
		t.Fatal(err)
	}
	defer f.Close()
	png.Encode(f, sheet)
}
