// Package icons draws Titanium, Escapement's icon theme.
//
// The style is the desktop's: Swiss (International Typographic Style) by
// way of Dieter Rams. Every icon is flat geometry on a grid, in the
// titanium greys, with the one red used for one thing at most: the part of
// the icon that matters (the item in the trash, the active state, the
// warning). No gradients, no shadows, no outlines for their own sake.
//
// There are two kinds, as the freedesktop icon theme spec has them:
//
//   - full icons, 48 units square, for apps, places, devices and file
//     types: drawn in the palette;
//   - symbolic icons, 16 units square, for buttons, menus and the panel:
//     one colour, made only of filled shapes, because GTK recolours them by
//     filling every shape with the text colour (a stroked line would come
//     out as a solid blob).
//
// Apps Titanium has no icon for get a tile (Tile): a titanium square with
// the app's initial set in the system typeface, so every app on the plane
// looks like part of the same system. Nothing of any app's own branding is
// drawn: an app is recognised by its name, as on a Swiss poster.
package icons

import (
	"fmt"
	"strings"
	"unicode"
)

// The palette.
const (
	Ink      = "#1C1D1F" // text, glyphs
	Graphite = "#55585C" // secondary marks
	Steel    = "#8E9196" // mid grey
	Titanium = "#B9BCBF" // the metal
	Light    = "#DDDFE1" // tiles
	Paper    = "#F2F3F4" // sheets
	Red      = "#E2231A" // the one red
)

// Font is the system typeface, for tiles: TeX Gyre Heros, a free
// Helvetica (from Artix's tex-gyre-fonts), as a Swiss system should have.
const Font = "'TeX Gyre Heros', 'Helvetica Neue', Helvetica, Arial, sans-serif"

// Icon is one icon: its theme context (the folder it lives in), its name,
// and its SVG body (the shapes inside the <svg> element).
type Icon struct {
	Context  string // apps, places, devices, mimetypes, status, actions
	Name     string
	Body     string
	Symbolic bool
}

// SVG is the whole file for an icon.
func (i Icon) SVG() []byte {
	size := 48
	if i.Symbolic {
		size = 16
	}
	return []byte(fmt.Sprintf(`<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d">%s</svg>
`, size, size, size, size, i.Body))
}

// FileName is the icon's file name in the theme.
func (i Icon) FileName() string {
	if i.Symbolic {
		return i.Name + "-symbolic.svg"
	}
	return i.Name + ".svg"
}

// ── drawing helpers ─────────────────────────────────────────────────────

func rect(x, y, w, h float64, fill string) string {
	return fmt.Sprintf(`<rect x="%g" y="%g" width="%g" height="%g" fill="%s"/>`, x, y, w, h, fill)
}

func rrect(x, y, w, h, r float64, fill string) string {
	return fmt.Sprintf(`<rect x="%g" y="%g" width="%g" height="%g" rx="%g" fill="%s"/>`, x, y, w, h, r, fill)
}

func circle(cx, cy, r float64, fill string) string {
	return fmt.Sprintf(`<circle cx="%g" cy="%g" r="%g" fill="%s"/>`, cx, cy, r, fill)
}

// ring is a circle with a hole, as one filled shape (even-odd), so it
// survives symbolic recolouring.
func ring(cx, cy, r, w float64, fill string) string {
	ri := r - w
	return fmt.Sprintf(`<path fill-rule="evenodd" fill="%s" d="M%g %ga%g %g 0 1 0 %g 0a%g %g 0 1 0 -%g 0zM%g %ga%g %g 0 1 0 %g 0a%g %g 0 1 0 -%g 0z"/>`,
		fill, cx-r, cy, r, r, 2*r, r, r, 2*r, cx-ri, cy, ri, ri, 2*ri, ri, ri, 2*ri)
}

func path(d, fill string) string {
	return fmt.Sprintf(`<path d="%s" fill="%s"/>`, d, fill)
}

func poly(points, fill string) string {
	return fmt.Sprintf(`<polygon points="%s" fill="%s"/>`, points, fill)
}

// ── full icons: shared shapes ───────────────────────────────────────────

// folder is a folder with an optional glyph on its front, in ink.
func folder(glyph string) string {
	return path("M6 11h13l3 4h20v24H6z", Steel) + rect(6, 17, 36, 22, Titanium) + glyph
}

// sheet is a document with a folded corner and an optional glyph.
func sheet(glyph string) string {
	return path("M11 5h18l9 9v29H11z", Light) + path("M29 5v9h9z", Steel) + glyph
}

// tile is the square every app icon sits on.
func tile(glyph string) string {
	return rrect(4, 4, 40, 40, 5, Light) + glyph
}

// lines are lines of text, for documents.
func lines(x, y float64, n int, w float64, fill string) string {
	var b strings.Builder
	for i := 0; i < n; i++ {
		ww := w
		if i == n-1 {
			ww = w * 0.6 // the last line of a paragraph is short
		}
		b.WriteString(rect(x, y+float64(i)*5, ww, 2, fill))
	}
	return b.String()
}

// Full are the full icons.
var Full = []Icon{
	// ── places ──
	{"places", "folder", folder(""), false},
	{"places", "folder-open", path("M6 11h13l3 4h20v6H6z", Steel) + path("M4 21h40l-4 18H6z", Titanium), false},
	{"places", "user-home", folder(poly("24,21 33,28 31,28 31,35 17,35 17,28 15,28", Ink) + rect(22, 30, 4, 5, Titanium)), false},
	{"places", "user-desktop", folder(rect(15, 21, 18, 11, Ink) + rect(22, 32, 4, 2, Ink) + rect(18, 34, 12, 2, Ink)), false},
	{"places", "folder-documents", folder(lines(16, 22, 3, 16, Ink)), false},
	{"places", "folder-download", folder(rect(22, 20, 4, 8, Ink) + poly("17,27 31,27 24,34", Ink) + rect(16, 35, 16, 2, Ink)), false},
	{"places", "folder-pictures", folder(poly("15,35 22,25 27,31 29,28 34,35", Ink) + circle(30, 23, 2.5, Red)), false},
	{"places", "folder-music", folder(rect(26, 20, 3, 12, Ink) + circle(23, 32, 4, Ink) + rect(26, 20, 7, 3, Ink)), false},
	{"places", "folder-videos", folder(poly("20,21 31,28 20,35", Ink)), false},
	{"places", "folder-remote", folder(circle(24, 28, 6, Ink) + rect(17, 27, 14, 2, Titanium) + rect(23, 21, 2, 14, Titanium)), false},
	{"places", "network-workgroup", rect(8, 10, 32, 20, Titanium) + rect(11, 13, 26, 14, Ink) + rect(22, 30, 4, 5, Steel) + rect(10, 35, 28, 3, Steel), false},
	{"places", "user-trash", rect(12, 13, 24, 28, Titanium) + rect(9, 9, 30, 4, Steel) + rect(20, 6, 8, 3, Steel) + rect(17, 18, 2, 18, Steel) + rect(23, 18, 2, 18, Steel) + rect(29, 18, 2, 18, Steel), false},
	{"places", "user-trash-full", rect(12, 13, 24, 28, Titanium) + rect(9, 9, 30, 4, Steel) + rect(20, 6, 8, 3, Steel) + rect(16, 17, 16, 9, Red) + rect(17, 29, 2, 8, Steel) + rect(23, 29, 2, 8, Steel) + rect(29, 29, 2, 8, Steel), false},

	// ── devices ──
	{"devices", "computer", rect(6, 8, 36, 24, Titanium) + rect(9, 11, 30, 18, Ink) + rect(21, 32, 6, 5, Steel) + rect(14, 37, 20, 3, Steel), false},
	{"devices", "computer-laptop", rect(9, 10, 30, 20, Titanium) + rect(12, 13, 24, 15, Ink) + path("M4 33h40l-3 5H7z", Steel), false},
	{"devices", "drive-harddisk", rrect(6, 14, 36, 20, 2, Titanium) + rect(6, 26, 36, 8, Steel) + circle(36, 30, 2, Red) + rect(10, 29, 14, 2, Ink), false},
	{"devices", "drive-removable-media", rect(14, 6, 20, 10, Steel) + rect(18, 9, 3, 4, Ink) + rect(27, 9, 3, 4, Ink) + rrect(10, 16, 28, 26, 2, Titanium) + circle(24, 32, 3, Red), false},
	{"devices", "media-optical", ring(24, 24, 18, 13, Titanium) + circle(24, 24, 3, Ink) + path("M24 6a18 18 0 0 1 18 18h-6a12 12 0 0 0-12-12z", Light), false},
	{"devices", "input-keyboard", rrect(4, 14, 40, 22, 2, Titanium) + keys(), false},
	{"devices", "input-mouse", rrect(14, 6, 20, 36, 10, Titanium) + rect(23, 6, 2, 13, Steel) + rect(14, 18, 20, 1, Steel) + rect(23, 10, 2, 5, Red), false},
	{"devices", "audio-headphones", path("M8 30v-6a16 16 0 0 1 32 0v6h-4v-6a12 12 0 0 0-24 0v6z", Steel) + rrect(7, 28, 9, 14, 2, Ink) + rrect(32, 28, 9, 14, 2, Ink), false},
	{"devices", "camera-photo", rrect(5, 14, 38, 26, 2, Titanium) + rect(16, 9, 16, 5, Steel) + ring(24, 27, 9, 3, Ink) + circle(24, 27, 4, Steel) + circle(37, 19, 1.5, Red), false},
	{"devices", "printer", rect(13, 6, 22, 12, Paper) + rrect(6, 17, 36, 16, 2, Titanium) + rect(13, 28, 22, 14, Paper) + lines(16, 32, 2, 16, Steel) + circle(36, 22, 1.5, Red), false},
	{"devices", "battery", rrect(6, 15, 33, 18, 2, Titanium) + rect(39, 20, 3, 8, Steel) + rect(9, 18, 20, 12, Ink), false},

	// ── file types ──
	{"mimetypes", "text-x-generic", sheet(lines(15, 19, 4, 19, Steel)), false},
	{"mimetypes", "x-office-document", sheet(rect(15, 17, 12, 3, Ink) + lines(15, 24, 3, 19, Steel)), false},
	{"mimetypes", "x-office-spreadsheet", sheet(grid(15, 18, 4, 4, 5, Steel) + rect(15, 18, 19, 4, Ink)), false},
	{"mimetypes", "x-office-presentation", sheet(rect(15, 18, 19, 12, Steel) + rect(15, 18, 7, 12, Red)), false},
	{"mimetypes", "application-pdf", sheet(rect(15, 17, 19, 10, Ink) + lines(15, 31, 2, 19, Steel)), false},
	{"mimetypes", "text-html", sheet(poly("19,24 15,28 19,32 19,30 17.5,28 19,26", Ink) + poly("30,24 34,28 30,32 30,30 31.5,28 30,26", Ink) + poly("25,22 27,22 24,34 22,34", Red)), false},
	{"mimetypes", "text-x-script", sheet(poly("15,22 21,26 15,30", Ink) + rect(23, 28, 10, 2, Ink) + lines(15, 35, 1, 19, Steel)), false},
	{"mimetypes", "image-x-generic", sheet(poly("15,37 22,26 27,32 29,29 34,37", Ink) + circle(29, 22, 2.5, Red)), false},
	{"mimetypes", "audio-x-generic", sheet(rect(25, 19, 3, 13, Ink) + circle(22, 32, 4, Ink) + rect(25, 19, 7, 3, Ink)), false},
	{"mimetypes", "video-x-generic", sheet(poly("19,21 31,28 19,35", Ink)), false},
	{"mimetypes", "package-x-generic", rect(8, 14, 32, 26, Titanium) + rect(6, 9, 36, 7, Steel) + rect(21, 9, 6, 31, Ink) + rect(21, 9, 6, 7, Red), false},
	{"mimetypes", "application-x-executable", rrect(6, 6, 36, 36, 3, Ink) + poly("12,16 20,22 12,28", Light) + rect(22, 26, 12, 3, Red), false},
	{"mimetypes", "application-x-addon", rect(10, 14, 24, 24, Titanium) + rect(19, 8, 6, 6, Titanium) + rect(34, 23, 6, 6, Titanium) + rect(14, 18, 4, 4, Red), false},
	{"mimetypes", "font-x-generic", sheet(textGlyph("Aa", 15, 34, 15, Ink)), false},

	// ── Escapement's own apps ──
	{"apps", "utilities-terminal", tile(rect(10, 10, 28, 28, Ink) + poly("14,17 20,21 14,25", Light) + rect(22, 25, 10, 2, Red)), false},
	{"apps", "system-search", tile(ring(21, 21, 10, 3.5, Ink) + path("M28 26l9 9-3 3-9-9z", Red)), false},
	{"apps", "preferences-system", tile(rect(10, 13, 28, 3, Ink) + rect(10, 22.5, 28, 3, Ink) + rect(10, 32, 28, 3, Ink) + rect(15, 10, 5, 9, Ink) + rect(27, 19.5, 5, 9, Red) + rect(19, 29, 5, 9, Ink)), false},
	{"apps", "system-file-manager", tile(folder("")), false},
	// Scrape, the file manager: a lark's ground nest, a bowl with two
	// eggs in it, the one that matters (the one picked out) red.
	{"apps", "scrape", tile(`<ellipse cx="19" cy="23" rx="5" ry="7" fill="` + Steel + `"/>` +
		`<ellipse cx="29" cy="22" rx="5" ry="7" fill="` + Red + `"/>` +
		path("M8 25h32a16 12 0 0 1-32 0z", Ink) + rect(13, 29, 22, 1.5, Steel) + rect(16, 33, 16, 1.5, Steel)), false},
	{"apps", "web-browser", tile(ring(24, 24, 14, 3, Ink) + rect(10, 22.5, 28, 3, Ink) + path("M23 10h2c4 4 6 9 6 14s-2 10-6 14h-2c4-4 5-9 5-14s-1-10-5-14z", Ink) + circle(24, 24, 3, Red)), false},
	{"apps", "accessories-text-editor", tile(sheet(lines(15, 19, 4, 19, Steel)) + path("M31 22l6 6-12 12h-6v-6z", Ink) + path("M31 22l6 6 2-2-6-6z", Red)), false},
	{"apps", "multimedia-video-player", tile(rect(8, 12, 32, 24, Ink) + poly("20,18 30,24 20,30", Red)), false},
	{"apps", "multimedia-audio-player", tile(rect(25, 12, 3, 18, Ink) + circle(21, 31, 5, Ink) + rect(25, 12, 9, 4, Red)), false},
	{"apps", "image-viewer", tile(rect(9, 11, 30, 26, Ink) + poly("12,34 21,22 27,29 30,25 36,34", Light) + circle(31, 17, 3, Red)), false},
	{"apps", "help-browser", tile(textGlyph("?", 16, 36, 28, Ink) + rect(29, 31, 5, 5, Red)), false},
	{"apps", "system-software-install", tile(package_()), false},
	{"apps", "preferences-desktop-display", tile(rect(8, 10, 32, 21, Ink) + rect(21, 31, 6, 4, Steel) + rect(15, 35, 18, 3, Steel) + rect(11, 13, 9, 6, Red)), false},
	{"apps", "escapement-plane", tile(grid(9, 13, 4, 3, 7.5, Steel) + rect(16.5, 20.5, 7.5, 7.5, Red)), false},
	{"apps", "escapement-time", tile(ring(24, 24, 14, 3, Ink) + rect(22.5, 14, 3, 11, Ink) + rect(22.5, 22.5, 9, 3, Red)), false},
	{"apps", "escapement-companion", tile(pet()), false},
	{"apps", "escapement-install", tile(rect(10, 30, 28, 8, Ink) + rect(22, 9, 4, 13, Ink) + poly("16,20 32,20 24,28", Red)), false},
}

// keys draws a keyboard's keys.
func keys() string {
	var b strings.Builder
	for row := 0; row < 3; row++ {
		for col := 0; col < 8; col++ {
			fill := Ink
			b.WriteString(rect(8+float64(col)*4.25, 17+float64(row)*4.5, 3, 3, fill))
		}
	}
	b.WriteString(rect(14, 31, 20, 2.5, Red)) // the space bar
	return b.String()
}

// grid draws a grid of squares.
func grid(x, y float64, cols, rows int, step float64, fill string) string {
	var b strings.Builder
	for r := 0; r < rows; r++ {
		for c := 0; c < cols; c++ {
			b.WriteString(rect(x+float64(c)*step, y+float64(r)*step, step-1.5, step-1.5, fill))
		}
	}
	return b.String()
}

// package_ is a parcel, for software.
func package_() string {
	return rect(10, 16, 28, 22, Titanium) + rect(8, 11, 32, 7, Steel) + rect(21, 11, 6, 27, Ink) + rect(21, 11, 6, 7, Red)
}

// pet is the companion: a small pixel creature, drawn on a 4-unit grid
// like the Tamagotchi-style pets it evolves into.
func pet() string {
	px := [][]int{
		{0, 1, 1, 1, 1, 1, 1, 0},
		{1, 1, 1, 1, 1, 1, 1, 1},
		{1, 1, 2, 1, 1, 2, 1, 1},
		{1, 1, 1, 1, 1, 1, 1, 1},
		{1, 1, 1, 3, 3, 1, 1, 1},
		{0, 1, 1, 1, 1, 1, 1, 0},
		{0, 1, 0, 0, 0, 0, 1, 0},
	}
	fills := map[int]string{1: Ink, 2: Light, 3: Red}
	var b strings.Builder
	for y, row := range px {
		for x, v := range row {
			if v != 0 {
				b.WriteString(rect(8+float64(x)*4, 10+float64(y)*4, 4, 4, fills[v]))
			}
		}
	}
	return b.String()
}

// textGlyph sets text in the system typeface.
func textGlyph(s string, x, y, size float64, fill string) string {
	return fmt.Sprintf(`<text x="%g" y="%g" font-family="%s" font-weight="700" font-size="%g" fill="%s">%s</text>`, x, y, Font, size, fill, s)
}

// ── symbolic icons ──────────────────────────────────────────────────────

// ink is the colour symbolic icons are drawn in; GTK replaces it with the
// text colour of wherever the icon is shown.
const ink = "#2e3436"

func s(name, body string) Icon {
	ctx := "actions"
	switch {
	case strings.HasPrefix(name, "battery"), strings.HasPrefix(name, "network-"), strings.HasPrefix(name, "audio-volume"), strings.HasPrefix(name, "dialog-"):
		ctx = "status"
	}
	return Icon{Context: ctx, Name: name, Body: body, Symbolic: true}
}

// arrow points right; rotate turns it.
func arrow(deg int) string {
	return fmt.Sprintf(`<g transform="rotate(%d 8 8)">%s</g>`, deg, poly("5,2 11,8 5,14 3.5,12.5 8,8 3.5,3.5", ink))
}

func battery(level int, charging bool) string {
	body := path("M1 4h12v8H1zM2.5 5.5v5h9v-5z", ink) + rect(13, 6, 2, 4, ink)
	if level > 0 {
		body += rect(3.5, 6.5, float64(level)*7/4, 3, ink)
	}
	if charging {
		body = path("M1 4h12v8H1zM2.5 5.5v5h9v-5z", ink) + rect(13, 6, 2, 4, ink) + poly("8,5 4.5,8.5 7,8.5 6,11 9.5,7.5 7,7.5", ink)
	}
	return body
}

func wifi(bars int) string {
	var b strings.Builder
	// Four bars rising left to right, Swiss-plain; the ones not lit are
	// drawn as a thin baseline so the shape still reads.
	for i := 0; i < 4; i++ {
		h := float64(3 + i*3)
		x := 1.5 + float64(i)*3.5
		if i < bars {
			b.WriteString(rect(x, 14-h, 2.5, h, ink))
		} else {
			b.WriteString(rect(x, 13, 2.5, 1, ink))
		}
	}
	return b.String()
}

func volume(level int) string {
	body := poly("1,5.5 4,5.5 8,2 8,14 4,10.5 1,10.5", ink)
	for i := 0; i < level; i++ {
		body += rect(10+float64(i)*2, 8-float64(i+1)*1.5, 1, float64(i+1)*3, ink)
	}
	if level < 0 { // muted
		body += path("M10 5.5l1-1 2 2 2-2 1 1-2 2 2 2-1 1-2-2-2 2-1-1 2-2z", ink)
	}
	return body
}

// holed is one shape whose inner parts are holes.
func holed(d string) string {
	return fmt.Sprintf(`<path fill-rule="evenodd" fill="%s" d="%s"/>`, ink, d)
}

// Symbolic are the symbolic icons.
var Symbolic = []Icon{
	s("go-next", arrow(0)),
	s("go-previous", arrow(180)),
	s("go-down", arrow(90)),
	s("go-up", arrow(270)),
	s("list-add", rect(7, 2, 2, 12, ink)+rect(2, 7, 12, 2, ink)),
	s("list-remove", rect(2, 7, 12, 2, ink)),
	s("window-close", path("M3.5 2L8 6.5 12.5 2 14 3.5 9.5 8 14 12.5 12.5 14 8 9.5 3.5 14 2 12.5 6.5 8 2 3.5z", ink)),
	s("window-maximize", path("M2 2h12v12H2zM3.5 5v7.5h9V5z", ink)),
	s("window-minimize", rect(3, 11, 10, 2, ink)),
	s("window-restore", path("M5 2h9v9h-3v3H2V5h3zm1.5 1.5V5H11v4.5h1.5v-6zM3.5 6.5v6h6v-6z", ink)),
	s("open-menu", rect(2, 3, 12, 2, ink)+rect(2, 7, 12, 2, ink)+rect(2, 11, 12, 2, ink)),
	s("view-grid", rect(2, 2, 5, 5, ink)+rect(9, 2, 5, 5, ink)+rect(2, 9, 5, 5, ink)+rect(9, 9, 5, 5, ink)),
	s("view-list", rect(2, 2, 2, 2, ink)+rect(6, 2, 8, 2, ink)+rect(2, 7, 2, 2, ink)+rect(6, 7, 8, 2, ink)+rect(2, 12, 2, 2, ink)+rect(6, 12, 8, 2, ink)),
	s("system-search", ring(6.5, 6.5, 5, 1.75, ink)+path("M9.5 10.75l1.25-1.25 4 4-1.25 1.25z", ink)),
	s("edit-find", ring(6.5, 6.5, 5, 1.75, ink)+path("M9.5 10.75l1.25-1.25 4 4-1.25 1.25z", ink)),
	s("edit-copy", path("M5 1h9v10H5zm1.5 1.5v7h6v-7z", ink)+path("M2 5h2v8.5h7.5V15H2z", ink)),
	s("edit-paste", path("M3 3h10v12H3zm1.5 1.5v9h7v-9z", ink)+rect(5.5, 1, 5, 3, ink)),
	s("edit-cut", ring(4.5, 12, 2.5, 1.25, ink)+ring(11.5, 12, 2.5, 1.25, ink)+poly("4,1 5.5,1 10,9.5 9,10.5", ink)+poly("12,1 10.5,1 6,9.5 7,10.5", ink)),
	s("edit-delete", rect(4, 4, 8, 11, ink)+rect(2, 2, 12, 1.5, ink)+rect(6, 0.5, 4, 1.5, ink)),
	s("document-new", path("M3 1h7l3 3v11H3zm1.5 1.5v11h7V5H9V2.5z", ink)+rect(7, 7, 2, 5, ink)+rect(5.5, 8.5, 5, 2, ink)),
	s("document-open", path("M1 3h5l1.5 2H15v9H1z", ink)),
	s("document-save", path("M2 2h10l2 2v10H2zm2 1.5V7h7V3.5zM5 10v2.5h6V10z", ink)),
	s("view-refresh", ring(8, 8, 6, 1.75, ink)+poly("9,0.5 13,3.5 9,6.5", ink)),
	s("process-stop", rect(3, 3, 10, 10, ink)),
	s("object-select", poly("2,8.5 3.5,7 6.5,10 12.5,3.5 14,5 6.5,13", ink)),
	s("media-playback-start", poly("4,2 14,8 4,14", ink)),
	s("media-playback-pause", rect(3, 2, 3.5, 12, ink)+rect(9.5, 2, 3.5, 12, ink)),
	s("media-playback-stop", rect(3, 3, 10, 10, ink)),
	s("media-skip-forward", poly("2,3 9,8 2,13", ink)+rect(10, 3, 2.5, 10, ink)),
	s("media-skip-backward", poly("14,3 7,8 14,13", ink)+rect(3.5, 3, 2.5, 10, ink)),
	s("audio-volume-high", volume(3)),
	s("audio-volume-medium", volume(2)),
	s("audio-volume-low", volume(1)),
	s("audio-volume-muted", volume(-1)),
	s("network-wireless-signal-excellent", wifi(4)),
	s("network-wireless-signal-good", wifi(3)),
	s("network-wireless-signal-ok", wifi(2)),
	s("network-wireless-signal-weak", wifi(1)),
	s("network-wireless-signal-none", wifi(0)),
	s("network-wireless-offline", wifi(0)+path("M10 1l1-1 2 2 2-2 1 1-2 2 2 2-1 1-2-2-2 2-1-1 2-2z", ink)),
	s("battery-full", battery(4, false)),
	s("battery-good", battery(3, false)),
	s("battery-low", battery(2, false)),
	s("battery-caution", battery(1, false)),
	s("battery-empty", battery(0, false)),
	s("battery-full-charging", battery(4, true)),
	s("battery-good-charging", battery(3, true)),
	s("battery-low-charging", battery(2, true)),
	// The marks inside these are holes (even-odd), not white shapes: GTK
	// fills every shape of a symbolic icon with the one colour.
	s("dialog-information", holed("M1 1h14v14H1zM7 6.5v6h2v-6zM7 3.5v2h2v-2z")),
	s("dialog-warning", holed("M8 1l7 13.5H1zM7.1 5.5v5h1.8v-5zM7.1 11.5v1.8h1.8v-1.8z")),
	s("dialog-error", holed("M1 8a7 7 0 1 0 14 0a7 7 0 1 0-14 0zM4 7v2h8V7z")),
	s("dialog-question", holed("M1 1h14v14H1zM5 3.5v2h4.25v1.75H7V10h2V9h2.25V3.5zM7 11v2h2v-2z")),
	s("system-shutdown", ring(8, 9, 6, 1.75, ink)+rect(7, 0.5, 2, 8, ink)),
	s("system-lock-screen", path("M4 7V5a4 4 0 0 1 8 0v2h-1.75V5a2.25 2.25 0 0 0-4.5 0v2z", ink)+rect(2.5, 7, 11, 8, ink)),
}

// ── tiles ───────────────────────────────────────────────────────────────

// Tile draws the icon for an app Titanium has no icon of its own for: a
// titanium square with the app's initials. The initials are the first
// letter of the first two words of its name ("Mousepad" → M, "Vesktop
// Settings" → VS), so apps with the same first letter still differ.
func Tile(appName string) []byte {
	words := strings.FieldsFunc(appName, func(r rune) bool { return !unicode.IsLetter(r) && !unicode.IsDigit(r) })
	initials := ""
	for _, w := range words {
		r := []rune(w)
		initials += strings.ToUpper(string(r[0]))
		if len([]rune(initials)) == 2 {
			break
		}
	}
	if initials == "" {
		initials = "·"
	}
	size := 22.0
	if len([]rune(initials)) == 2 {
		size = 17
	}
	body := rrect(4, 4, 40, 40, 5, Light) +
		// Ranged left and set low, as type is on a Swiss poster, with the
		// red rule above it.
		rect(10, 12, 10, 2.5, Red) +
		fmt.Sprintf(`<text x="10" y="37" font-family="%s" font-weight="700" font-size="%g" letter-spacing="-0.5" fill="%s">%s</text>`,
			Font, size, Ink, escape(initials))
	return Icon{Context: "apps", Body: body}.SVG()
}

// escape makes text safe inside SVG.
func escape(s string) string {
	r := strings.NewReplacer("&", "&amp;", "<", "&lt;", ">", "&gt;")
	return r.Replace(s)
}

// IndexTheme is the theme's index.theme. Titanium inherits Adwaita, for
// any symbolic icon a program asks for that it doesn't draw, then hicolor,
// the theme every app installs its own icons into (tiles cover apps; this
// is for the rest). The cursors (internal/titanium/cursors) live in the
// same folder, and fall back the same way.
const IndexTheme = `[Icon Theme]
Name=Titanium
Comment=Escapement's icons: Swiss style, titanium and one red
Inherits=Adwaita,hicolor
Example=folder
Directories=scalable/apps,scalable/places,scalable/devices,scalable/mimetypes,scalable/status,symbolic/actions,symbolic/status,symbolic/places,symbolic/devices,symbolic/mimetypes

[scalable/apps]
Size=48
MinSize=16
MaxSize=512
Context=Applications
Type=Scalable

[scalable/places]
Size=48
MinSize=16
MaxSize=512
Context=Places
Type=Scalable

[scalable/devices]
Size=48
MinSize=16
MaxSize=512
Context=Devices
Type=Scalable

[scalable/mimetypes]
Size=48
MinSize=16
MaxSize=512
Context=MimeTypes
Type=Scalable

[scalable/status]
Size=48
MinSize=16
MaxSize=512
Context=Status
Type=Scalable

[symbolic/places]
Size=16
MinSize=8
MaxSize=512
Context=Places
Type=Scalable

[symbolic/devices]
Size=16
MinSize=8
MaxSize=512
Context=Devices
Type=Scalable

[symbolic/mimetypes]
Size=16
MinSize=8
MaxSize=512
Context=MimeTypes
Type=Scalable

[symbolic/actions]
Size=16
MinSize=8
MaxSize=512
Context=Actions
Type=Scalable

[symbolic/status]
Size=16
MinSize=8
MaxSize=512
Context=Status
Type=Scalable
`

// Dir is where an icon goes inside the theme.
func (i Icon) Dir() string {
	if i.Symbolic {
		return "symbolic/" + i.Context
	}
	return "scalable/" + i.Context
}
