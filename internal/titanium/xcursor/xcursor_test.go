package xcursor

import (
	"encoding/binary"
	"image"
	"image/color"
	"testing"
)

// A file with two sizes reads back as the format says: the header, a
// table pointing at each image, and the pixels as ARGB.
func TestEncode(t *testing.T) {
	small := image.NewRGBA(image.Rect(0, 0, 2, 2))
	small.SetRGBA(1, 0, color.RGBA{0x10, 0x20, 0x30, 0xFF})
	big := image.NewRGBA(image.Rect(0, 0, 3, 3))
	out := Encode([]Image{{Size: 32, Pixels: big, HotX: 1, HotY: 2}, {Size: 24, Pixels: small, DelayMs: 50}})

	u := func(off int) uint32 { return binary.LittleEndian.Uint32(out[off:]) }
	if string(out[:4]) != "Xcur" || u(4) != 16 || u(12) != 2 {
		t.Fatalf("header % x", out[:16])
	}
	// The table lists 24 first, then 32.
	if u(16) != imageType || u(20) != 24 || u(28) != imageType || u(32) != 32 {
		t.Fatalf("table % x", out[16:40])
	}
	first := int(u(24))
	if first != 16+24 || u(first) != 36 || u(first+16) != 2 || u(first+32) != 50 {
		t.Errorf("first image header at %d: % x", first, out[first:first+36])
	}
	if px := u(first + 36 + 4); px != 0xFF102030 {
		t.Errorf("pixel (1,0) = %08x", px)
	}
	second := int(u(36))
	if second != first+36+16 || u(second+24) != 1 || u(second+28) != 2 {
		t.Errorf("second image at %d", second)
	}
	if len(out) != second+36+36 {
		t.Errorf("file is %d bytes", len(out))
	}
}
