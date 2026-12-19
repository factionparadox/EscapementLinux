// Command titanium-icons writes Titanium's look for other people's
// programs: the icon theme, and the tiles for apps it has no icon for, the
// cursors, and the GTK and Qt themes.
//
//	titanium-icons theme DIR    write the icon theme into DIR (the escapement
//	                            package does this into usr/share/icons/Titanium)
//	titanium-icons cursors DIR  write the cursors into DIR/cursors (the same
//	                            usr/share/icons/Titanium)
//	titanium-icons gtk DIR      write the GTK 3, GTK 4 and libadwaita theme
//	                            into DIR (usr/share/themes/Titanium)
//	titanium-icons qt DIR       write qt6ct's colour schemes, Titanium-light
//	                            and Titanium-dark, into DIR
//	                            (usr/share/qt6ct/colors)
//	titanium-icons tiles [ROOT] give every app under ROOT (default /) that
//	                            Titanium has no icon for a tile, written into
//	                            the theme (each generation's caches do this,
//	                            so the tiles match exactly its apps)
//	titanium-icons sheet FILE   write every icon onto one SVG page, to look at
package main

import (
	"bufio"
	"fmt"
	"os"
	"path/filepath"
	"sort"
	"strings"

	"github.com/factionparadox/EscapementLinux/internal/titanium/cursors"
	"github.com/factionparadox/EscapementLinux/internal/titanium/draw"
	"github.com/factionparadox/EscapementLinux/internal/titanium/gtktheme"
	"github.com/factionparadox/EscapementLinux/internal/titanium/icons"
)

// palette is the desktop's palette in a look ("light" or "dark"), with
// Titanium's own red: an accent chosen in config.star reaches libadwaita
// apps through the portal, and the rest keep the red.
func palette(mode string) gtktheme.Palette {
	draw.ApplyLook(mode, "")
	h := gtktheme.Hex
	return gtktheme.Palette{
		Plane: h(draw.Plane), Panel: h(draw.Panel), PanelEdge: h(draw.PanelEdge), PanelRule: h(draw.PanelRule),
		Cellbg: h(draw.Cellbg), Face: h(draw.Face), Field: h(draw.Field), Rule: h(draw.Rule),
		Ink: h(draw.Ink), Muted: h(draw.Muted), Paper: h(draw.Paper), Red: h(draw.Red), MarkRed: h(draw.MarkRed),
		Dark: mode == "dark",
	}
}

// writeQt writes the two colour schemes.
func writeQt(dir string) error {
	if err := os.MkdirAll(dir, 0o755); err != nil {
		return err
	}
	for _, mode := range []string{"light", "dark"} {
		if err := os.WriteFile(filepath.Join(dir, "Titanium-"+mode+".conf"), []byte(gtktheme.QtScheme(palette(mode))), 0o644); err != nil {
			return err
		}
	}
	return nil
}

func main() {
	if len(os.Args) < 2 {
		usage()
	}
	var err error
	switch os.Args[1] {
	case "theme":
		if len(os.Args) != 3 {
			usage()
		}
		err = writeTheme(os.Args[2])
	case "gtk":
		if len(os.Args) != 3 {
			usage()
		}
		err = gtktheme.Write(os.Args[2], palette("light"), palette("dark"))
	case "qt":
		if len(os.Args) != 3 {
			usage()
		}
		err = writeQt(os.Args[2])
	case "cursors":
		if len(os.Args) != 3 {
			usage()
		}
		err = cursors.Write(os.Args[2])
	case "tiles":
		root := "/"
		if len(os.Args) == 3 {
			root = os.Args[2]
		}
		err = writeTiles(root)
	case "sheet":
		if len(os.Args) != 3 {
			usage()
		}
		err = os.WriteFile(os.Args[2], sheet(), 0o644)
	default:
		usage()
	}
	if err != nil {
		fmt.Fprintln(os.Stderr, "titanium-icons:", err)
		os.Exit(1)
	}
}

func usage() {
	fmt.Fprintln(os.Stderr, "usage: titanium-icons theme DIR | cursors DIR | gtk DIR | qt DIR | tiles [ROOT] | sheet FILE")
	os.Exit(2)
}

// writeTheme writes index.theme and every icon.
func writeTheme(dir string) error {
	if err := os.MkdirAll(dir, 0o755); err != nil {
		return err
	}
	if err := os.WriteFile(filepath.Join(dir, "index.theme"), []byte(icons.IndexTheme), 0o644); err != nil {
		return err
	}
	for _, list := range [][]icons.Icon{icons.Full, icons.Symbolic} {
		for _, i := range list {
			d := filepath.Join(dir, i.Dir())
			if err := os.MkdirAll(d, 0o755); err != nil {
				return err
			}
			if err := os.WriteFile(filepath.Join(d, i.FileName()), i.SVG(), 0o644); err != nil {
				return err
			}
		}
	}
	// The other names, as links to the drawings they name.
	for alias, target := range icons.Aliases {
		p := filepath.Join(dir, alias+".svg")
		if err := os.MkdirAll(filepath.Dir(p), 0o755); err != nil {
			return err
		}
		rel, err := filepath.Rel(filepath.Dir(p), filepath.Join(dir, target+".svg"))
		if err != nil {
			return err
		}
		os.Remove(p)
		if err := os.Symlink(rel, p); err != nil {
			return err
		}
	}
	return nil
}

// writeTiles reads every app's .desktop file and writes a tile for each
// icon name the theme doesn't have.
func writeTiles(root string) error {
	theme := filepath.Join(root, "usr/share/icons/Titanium")
	if _, err := os.Stat(filepath.Join(theme, "index.theme")); err != nil {
		return fmt.Errorf("Titanium isn't installed under %s", root)
	}
	have := map[string]bool{}
	filepath.WalkDir(theme, func(p string, d os.DirEntry, err error) error {
		if err == nil && !d.IsDir() {
			n := strings.TrimSuffix(d.Name(), ".svg")
			have[strings.TrimSuffix(n, "-symbolic")] = true
		}
		return nil
	})
	apps, _ := filepath.Glob(filepath.Join(root, "usr/share/applications/*.desktop"))
	dst := filepath.Join(theme, "scalable/apps")
	if err := os.MkdirAll(dst, 0o755); err != nil {
		return err
	}
	made := 0
	for _, a := range apps {
		name, icon, hidden := readDesktop(a)
		// An icon given as a path, rather than a name, is the app's own
		// file and isn't looked up in themes at all.
		if hidden || icon == "" || name == "" || strings.Contains(icon, "/") || have[icon] {
			continue
		}
		f := filepath.Join(dst, icon+".svg")
		os.Remove(f) // a link from a package, if there is one: replace, don't write through
		if err := os.WriteFile(f, icons.Tile(name), 0o644); err != nil {
			return err
		}
		have[icon] = true
		made++
	}
	fmt.Printf("%d tiles\n", made)
	return nil
}

// readDesktop reads Name, Icon and NoDisplay from a .desktop file's main
// section.
func readDesktop(path string) (name, icon string, hidden bool) {
	f, err := os.Open(path)
	if err != nil {
		return "", "", true
	}
	defer f.Close()
	sc := bufio.NewScanner(f)
	inMain := false
	for sc.Scan() {
		l := strings.TrimSpace(sc.Text())
		if strings.HasPrefix(l, "[") {
			inMain = l == "[Desktop Entry]"
			continue
		}
		if !inMain {
			continue
		}
		k, v, ok := strings.Cut(l, "=")
		if !ok {
			continue
		}
		switch strings.TrimSpace(k) {
		case "Name":
			name = strings.TrimSpace(v)
		case "Icon":
			icon = strings.TrimSpace(v)
		case "NoDisplay", "Hidden":
			if strings.TrimSpace(v) == "true" {
				hidden = true
			}
		}
	}
	return name, icon, hidden
}

// sheet lays every icon out on one page, labelled, with some example
// tiles, for looking the set over.
func sheet() []byte {
	type cell struct {
		label string
		svg   []byte
		size  float64
	}
	var cells []cell
	for _, i := range icons.Full {
		cells = append(cells, cell{i.Name, i.SVG(), 48})
	}
	for _, n := range []string{"Firefox", "Vesktop", "Steam", "Mousepad", "Nouveau Aesthete"} {
		cells = append(cells, cell{"tile: " + n, icons.Tile(n), 48})
	}
	var sym []cell
	for _, i := range icons.Symbolic {
		sym = append(sym, cell{i.Name, i.SVG(), 16})
	}
	sort.SliceStable(sym, func(a, b int) bool { return false })

	const cols, cw, ch = 8, 150, 120
	rows := (len(cells) + cols - 1) / cols
	scols, sw, sh := 10, 120, 70
	srows := (len(sym) + scols - 1) / scols
	width := cols * cw
	height := 80 + rows*ch + 60 + srows*sh + 40
	var b strings.Builder
	fmt.Fprintf(&b, `<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d">`, width, height, width, height)
	fmt.Fprintf(&b, `<rect width="100%%" height="100%%" fill="%s"/>`, icons.Paper)
	fmt.Fprintf(&b, `<text x="30" y="50" font-family="%s" font-weight="700" font-size="26" fill="%s">Titanium</text>`, icons.Font, icons.Ink)
	fmt.Fprintf(&b, `<rect x="30" y="58" width="40" height="4" fill="%s"/>`, icons.Red)
	place := func(c cell, x, y float64, scale float64) {
		inner := strings.TrimSuffix(strings.TrimSpace(string(c.svg)), "</svg>")
		inner = inner[strings.Index(inner, ">")+1:]
		fmt.Fprintf(&b, `<g transform="translate(%g %g) scale(%g)">%s</g>`, x, y, scale, inner)
	}
	for k, c := range cells {
		x := float64(k%cols*cw) + (cw-64)/2
		y := 80 + float64(k/cols*ch)
		place(c, x, y, 64.0/48)
		fmt.Fprintf(&b, `<text x="%g" y="%g" font-family="%s" font-size="10" text-anchor="middle" fill="%s">%s</text>`, float64(k%cols*cw)+cw/2, y+82, icons.Font, icons.Graphite, c.label)
	}
	top := 80 + float64(rows*ch) + 30
	fmt.Fprintf(&b, `<text x="30" y="%g" font-family="%s" font-weight="700" font-size="16" fill="%s">Symbolic</text>`, top, icons.Font, icons.Ink)
	for k, c := range sym {
		x := 30 + float64(k%scols*sw) + (float64(sw)-32)/2 - 15
		y := top + 20 + float64(k/scols*sh)
		place(c, x, y, 2)
		fmt.Fprintf(&b, `<text x="%g" y="%g" font-family="%s" font-size="8" text-anchor="middle" fill="%s">%s</text>`, x+16, y+46, icons.Font, icons.Graphite, strings.TrimPrefix(c.label, "network-wireless-"))
	}
	b.WriteString("</svg>\n")
	return []byte(b.String())
}
