package wl

import (
	"bytes"
	"encoding/binary"
)

// The Wayland wire format: 32-bit words in the machine's byte order (little
// endian on everything Escapement runs on), strings as a length word then
// the bytes and a NUL, padded to a word, and fixed-point numbers as 24.8.
// The generated code calls these.

// Uint32 reads a word.
func Uint32(src []byte) uint32 { return binary.LittleEndian.Uint32(src) }

// PutUint32 writes a word.
func PutUint32(dst []byte, v uint32) { binary.LittleEndian.PutUint32(dst, v) }

// String reads a string's bytes up to its NUL. (The generated code has
// already taken the length word off.)
func String(src []byte) string {
	if i := bytes.IndexByte(src, 0); i >= 0 {
		src = src[:i]
	}
	return string(src)
}

// PutString writes a string as its length (NUL included), its bytes and a
// NUL, into dst, which the caller sized as 4 + paddedLen.
func PutString(dst []byte, s string, paddedLen int) {
	PutUint32(dst, uint32(len(s)+1))
	copy(dst[4:], s)
	for i := 4 + len(s); i < 4+paddedLen; i++ {
		dst[i] = 0
	}
}

// Fixed reads a 24.8 fixed-point number.
func Fixed(src []byte) float64 { return fixedToFloat64(int32(Uint32(src))) }

// PutFixed writes one.
func PutFixed(dst []byte, f float64) { PutUint32(dst, uint32(fixedFromfloat64(f))) }
