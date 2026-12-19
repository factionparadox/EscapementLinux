// Package xcursor writes cursor files in the XCursor format, the one
// libXcursor, wlroots (and so river) and GTK read cursor themes in.
//
// A file holds one cursor at several sizes, each one image or a run of
// frames for an animated one. Everything is little-endian:
//
//	header   "Xcur", header size (16), version (1.0), number of entries
//	table    per image: type (0xfffd0002), nominal size, offset in the file
//	images   per image: a 36-byte header (size, type, nominal size,
//	         version, width, height, hotspot x and y, frame delay in ms),
//	         then width×height pixels, ARGB, premultiplied by alpha
package xcursor

import (
	"bytes"
	"encoding/binary"
	"image"
	"sort"
)

// Image is one image of a cursor: a size's only image, or one frame.
type Image struct {
	Size       int // the nominal size it's drawn for (24, 32, 48…)
	Pixels     *image.RGBA
	HotX, HotY int // where the pointer is, in pixels from the top left
	DelayMs    int // an animation frame's time on screen; 0 when still
}

const (
	magic       = 0x72756358 // "Xcur", little-endian
	fileHeader  = 16
	version     = 0x10000
	imageType   = 0xfffd0002
	imageHeader = 36
	imageVer    = 1
)

// Encode writes a cursor file holding the images, smallest size first and
// frames in the order given.
func Encode(images []Image) []byte {
	imgs := append([]Image(nil), images...)
	sort.SliceStable(imgs, func(i, j int) bool { return imgs[i].Size < imgs[j].Size })

	var b bytes.Buffer
	put := func(v uint32) { binary.Write(&b, binary.LittleEndian, v) }
	put(magic)
	put(fileHeader)
	put(version)
	put(uint32(len(imgs)))

	// The table: each image's place follows from the sizes before it.
	off := fileHeader + 12*len(imgs)
	for _, im := range imgs {
		put(imageType)
		put(uint32(im.Size))
		put(uint32(off))
		r := im.Pixels.Bounds()
		off += imageHeader + 4*r.Dx()*r.Dy()
	}
	for _, im := range imgs {
		r := im.Pixels.Bounds()
		put(imageHeader)
		put(imageType)
		put(uint32(im.Size))
		put(imageVer)
		put(uint32(r.Dx()))
		put(uint32(r.Dy()))
		put(uint32(im.HotX))
		put(uint32(im.HotY))
		put(uint32(im.DelayMs))
		for y := r.Min.Y; y < r.Max.Y; y++ {
			for x := r.Min.X; x < r.Max.X; x++ {
				// image.RGBA is premultiplied already, as XCursor wants.
				c := im.Pixels.RGBAAt(x, y)
				put(uint32(c.A)<<24 | uint32(c.R)<<16 | uint32(c.G)<<8 | uint32(c.B))
			}
		}
	}
	return b.Bytes()
}
