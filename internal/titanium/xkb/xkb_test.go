package xkb

import (
	"os"
	"testing"
)

// Keymaps compiled by xkbcli from xkeyboard-config, the text river sends.
func load(t *testing.T, name string) *Keymap {
	b, err := os.ReadFile("testdata/" + name + ".xkb")
	if err != nil {
		t.Fatal(err)
	}
	k, err := Parse(string(b))
	if err != nil {
		t.Fatal(err)
	}
	return k
}

// evdev key codes (what wl_keyboard sends)
const (
	key3         = 4
	keyQ         = 16
	keyA         = 30
	keySemicolon = 39
	keyE         = 18
)

func TestBritish(t *testing.T) {
	k := load(t, "gb")
	for _, c := range []struct {
		key, mods uint32
		want      rune
	}{
		{keyQ, 0, 'q'}, {keyQ, ModShift, 'Q'}, {keyQ, ModLock, 'Q'}, {keyQ, ModLock | ModShift, 'q'},
		{key3, 0, '3'}, {key3, ModShift, '£'}, {key3, ModLock, '3'},
		{keySemicolon, ModShift, ':'},
		{keyE, ModAltGr, 'e'},
		{keyQ, ModCtrl, 0},
	} {
		if got := k.Rune(c.key, c.mods); got != c.want {
			t.Errorf("key %d mods %#x: %q, want %q", c.key, c.mods, got, c.want)
		}
	}
}

func TestFrench(t *testing.T) {
	k := load(t, "fr")
	if got := k.Rune(keyQ, 0); got != 'a' {
		t.Errorf("AZERTY's A key typed %q", got)
	}
	if got := k.Rune(keyE, ModAltGr); got != '€' {
		t.Errorf("AltGr+E typed %q, want €", got)
	}
}

func TestKeysymNames(t *testing.T) {
	if Keysym("BackSpace") != 0xff08 || Keysym("U20AC") != 0x10020ac || KeysymRune(Keysym("U20AC")) != '€' {
		t.Error("keysym names")
	}
}
