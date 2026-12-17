// Command termlogo turns Escapement's mark into a terminal logo: coloured
// half-block characters that fastfetch prints as they are (its "file-raw"
// logo type), in any terminal, the bare console and SSH included.
//
//	go run ./tools/termlogo -in brand/skylark.png -size 36 \
//	    -out brand/skylark.ansi -preview /tmp/skylark-terminal.png
//
// Each character cell is "▀" with its foreground colour as the top pixel
// and its background as the bottom one, so the picture is made of square
// pixels, size wide and size tall (size columns by size/2 rows).
//
// Shrinking the drawing that far would blur it into in-between colours, so
// every pixel snaps to the nearest of Titanium's six colours, choosing the
// colour that covers most of the area it stands for. The exception is red:
// if red covers a fair share of a pixel (minRed), the pixel is red, so the
// lark's eye and the wheel's arbor stay visible however small the logo.
//
// Before shrinking, the picture is cropped to what is drawn on it, plus a
// pixel of paper all round, so no rows are wasted on empty tile.
package main

import (
	"bufio"
	"flag"
	"fmt"
	"image"
	"image/color"
	"image/png"
	"log"
	"os"
)

// palette is Titanium's: the paper the mark sits on, its four greys and
// the red. The first entry must be the paper.
var palette = []color.RGBA{
	{0xEE, 0xEF, 0xF0, 0xFF}, // titanium paper
	{0xC2, 0xC6, 0xCA, 0xFF}, // light grey
	{0x8A, 0x8F, 0x94, 0xFF}, // mid grey
	{0x6E, 0x73, 0x78, 0xFF}, // dark grey
	{0x3A, 0x3E, 0x42, 0xFF}, // graphite
	{0xE2, 0x23, 0x1A, 0xFF}, // red
}

const (
	paper = 0
	red   = 5
	// minRed is the share of a pixel's area red must cover to win it.
	minRed = 0.25
)

func main() {
	in := flag.String("in", "brand/skylark.png", "the mark, as a PNG on titanium paper")
	out := flag.String("out", "brand/skylark.ansi", "where to write the terminal logo")
	size := flag.Int("size", 36, "width and height in pixels (columns; rows are half)")
	preview := flag.String("preview", "", "also draw what a terminal will show, as a PNG")
	flag.Parse()
	if *size%2 != 0 {
		log.Fatal("termlogo: -size must be even (two pixels per character row)")
	}

	src := load(*in)
	px := shrink(src, crop(src), *size)

	if err := os.WriteFile(*out, []byte(ansi(px)), 0o644); err != nil {
		log.Fatal(err)
	}
	if *preview != "" {
		drawPreview(px, *preview)
	}
}

// load reads a PNG.
func load(path string) image.Image {
	f, err := os.Open(path)
	if err != nil {
		log.Fatal(err)
	}
	defer f.Close()
	img, err := png.Decode(f)
	if err != nil {
		log.Fatalf("termlogo: %s: %v", path, err)
	}
	return img
}

// nearest returns the index of the palette colour closest to c.
func nearest(c color.Color) int {
	r, g, b, _ := c.RGBA()
	best, bestD := 0, int64(-1)
	for i, p := range palette {
		dr := int64(r>>8) - int64(p.R)
		dg := int64(g>>8) - int64(p.G)
		db := int64(b>>8) - int64(p.B)
		d := dr*dr + dg*dg + db*db
		if bestD < 0 || d < bestD {
			best, bestD = i, d
		}
	}
	return best
}

// crop finds the square around everything that isn't paper, with one
// output pixel's worth of paper added later by shrink's margin.
func crop(img image.Image) image.Rectangle {
	b := img.Bounds()
	r := image.Rectangle{Min: b.Max, Max: b.Min}
	for y := b.Min.Y; y < b.Max.Y; y++ {
		for x := b.Min.X; x < b.Max.X; x++ {
			if nearest(img.At(x, y)) != paper {
				r = r.Union(image.Rect(x, y, x+1, y+1))
			}
		}
	}
	if r.Empty() {
		return b
	}
	// Make it square, keeping the drawing centred.
	w, h := r.Dx(), r.Dy()
	if w > h {
		r.Min.Y -= (w - h) / 2
		r.Max.Y = r.Min.Y + w
	} else {
		r.Min.X -= (h - w) / 2
		r.Max.X = r.Min.X + h
	}
	return r
}

// shrink samples the square area of img down to size×size palette
// indices, leaving a one-pixel border of paper.
func shrink(img image.Image, area image.Rectangle, size int) [][]int {
	inner := size - 2 // the border takes a pixel each side
	scale := float64(area.Dx()) / float64(inner)
	px := make([][]int, size)
	for y := range px {
		px[y] = make([]int, size)
	}
	for y := 0; y < inner; y++ {
		for x := 0; x < inner; x++ {
			// Count each palette colour over the source pixels this one
			// stands for. Points outside the image count as paper.
			counts := make([]int, len(palette))
			total := 0
			x0, y0 := area.Min.X+int(float64(x)*scale), area.Min.Y+int(float64(y)*scale)
			x1, y1 := area.Min.X+int(float64(x+1)*scale), area.Min.Y+int(float64(y+1)*scale)
			for sy := y0; sy < y1; sy++ {
				for sx := x0; sx < x1; sx++ {
					c := paper
					if (image.Point{sx, sy}).In(img.Bounds()) {
						c = nearest(img.At(sx, sy))
					}
					counts[c]++
					total++
				}
			}
			pick := paper
			for i, n := range counts {
				if n > counts[pick] {
					pick = i
				}
			}
			if total > 0 && float64(counts[red])/float64(total) >= minRed {
				pick = red
			}
			px[y+1][x+1] = pick
		}
	}
	return px
}

// ansi writes the pixels as "▀" characters in 24-bit colour, two pixel
// rows to a line, each line reset at its end so nothing bleeds into what
// fastfetch prints beside it.
func ansi(px [][]int) string {
	var s []byte
	for y := 0; y+1 < len(px); y += 2 {
		for x := range px[y] {
			t, b := palette[px[y][x]], palette[px[y+1][x]]
			s = fmt.Appendf(s, "\x1b[38;2;%d;%d;%dm\x1b[48;2;%d;%d;%dm▀", t.R, t.G, t.B, b.R, b.G, b.B)
		}
		s = append(s, "\x1b[0m\n"...)
	}
	return string(s)
}

// drawPreview draws the pixels as a terminal shows them (cells twice as
// tall as wide, eight pixels across), for checking without a terminal.
func drawPreview(px [][]int, path string) {
	const cell = 8 // each logo pixel is cell×cell on screen
	n := len(px)
	img := image.NewRGBA(image.Rect(0, 0, n*cell, n*cell))
	for y := 0; y < n; y++ {
		for x := 0; x < n; x++ {
			c := palette[px[y][x]]
			for dy := 0; dy < cell; dy++ {
				for dx := 0; dx < cell; dx++ {
					img.Set(x*cell+dx, y*cell+dy, c)
				}
			}
		}
	}
	f, err := os.Create(path)
	if err != nil {
		log.Fatal(err)
	}
	defer f.Close()
	w := bufio.NewWriter(f)
	if err := png.Encode(w, img); err != nil {
		log.Fatal(err)
	}
	w.Flush()
}
