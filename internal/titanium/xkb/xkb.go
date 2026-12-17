// Package xkb reads the keyboard map a Wayland compositor sends (the XKB
// text format) far enough to turn key presses into characters: which
// keysyms each key gives at each shift level. Titanium needs that to type
// into its own surfaces (the launcher's search), and this keeps it free of
// C libraries. It covers ordinary typing in every layout xkeyboard-config
// ships (plain, Shift, AltGr, AltGr+Shift, and Caps Lock on letters); it
// doesn't do dead keys or compose sequences, which the launcher doesn't
// need.
package xkb

import (
	"fmt"
	"regexp"
	"strconv"
	"strings"
	"unicode"
)

// Keymap is the part of a keymap Titanium uses: keysyms by key code and
// level, for the first layout (group).
type Keymap struct {
	levels map[uint32][]uint32 // XKB key code → keysym at level 1, 2, 3, 4…
}

// Modifier bits as the compositor reports them (wl_keyboard.modifiers):
// XKB's real modifiers. AltGr is Mod5 in every xkeyboard-config layout.
const (
	ModShift = 1 << 0
	ModLock  = 1 << 1 // Caps Lock
	ModCtrl  = 1 << 2
	ModAlt   = 1 << 3
	ModLogo  = 1 << 6 // Super
	ModAltGr = 1 << 7
)

var (
	keycodeLine = regexp.MustCompile(`^\s*<([A-Za-z0-9_+-]+)>\s*=\s*(\d+)\s*;`)
	aliasLine   = regexp.MustCompile(`^\s*alias\s*<([A-Za-z0-9_+-]+)>\s*=\s*<([A-Za-z0-9_+-]+)>\s*;`)
	keyStart    = regexp.MustCompile(`^\s*key\s*<([A-Za-z0-9_+-]+)>\s*\{`)
	firstList   = regexp.MustCompile(`\[([^\]]*)\]`)
)

// Parse reads a keymap in the XKB text format.
func Parse(text string) (*Keymap, error) {
	section := ""
	codes := map[string]uint32{}
	km := &Keymap{levels: map[uint32][]uint32{}}

	lines := strings.Split(text, "\n")
	for i := 0; i < len(lines); i++ {
		line := lines[i]
		trim := strings.TrimSpace(line)
		switch {
		case strings.HasPrefix(trim, "xkb_keycodes"):
			section = "keycodes"
			continue
		case strings.HasPrefix(trim, "xkb_symbols"):
			section = "symbols"
			continue
		case strings.HasPrefix(trim, "xkb_types"), strings.HasPrefix(trim, "xkb_compatibility"),
			strings.HasPrefix(trim, "xkb_compat"), strings.HasPrefix(trim, "xkb_geometry"):
			section = "other"
			continue
		}
		switch section {
		case "keycodes":
			if m := keycodeLine.FindStringSubmatch(line); m != nil {
				n, _ := strconv.Atoi(m[2])
				codes[m[1]] = uint32(n)
			} else if m := aliasLine.FindStringSubmatch(line); m != nil {
				if c, ok := codes[m[2]]; ok {
					codes[m[1]] = c
				}
			}
		case "symbols":
			m := keyStart.FindStringSubmatch(line)
			if m == nil {
				continue
			}
			// A key's definition can run over several lines; gather it
			// up to its closing "};".
			body := line
			for !strings.Contains(body, "};") && i+1 < len(lines) {
				i++
				body += " " + lines[i]
			}
			code, ok := codes[m[1]]
			if !ok {
				continue
			}
			// The first [ … ] is group 1's symbols (whether written bare
			// or as symbols[Group1]= [ … ]).
			list := firstList.FindStringSubmatch(body[strings.Index(body, "{"):])
			if list == nil {
				continue
			}
			var syms []uint32
			for _, name := range strings.Split(list[1], ",") {
				syms = append(syms, Keysym(strings.TrimSpace(name)))
			}
			km.levels[code] = syms
		}
	}
	if len(km.levels) == 0 {
		return nil, fmt.Errorf("the keymap has no keys")
	}
	return km, nil
}

// Keysym is the keysym a keymap names: a name from xkbcommon's list ("a",
// "sterling", "BackSpace"), a Unicode one ("U20AC"), or a number ("0x…").
// An unknown name is NoSymbol (0).
func Keysym(name string) uint32 {
	if v, ok := keysymNames[name]; ok {
		return v
	}
	if len(name) > 1 && name[0] == 'U' {
		if cp, err := strconv.ParseUint(name[1:], 16, 32); err == nil {
			return 0x01000000 + uint32(cp)
		}
	}
	if strings.HasPrefix(name, "0x") {
		if v, err := strconv.ParseUint(name, 0, 32); err == nil {
			return uint32(v)
		}
	}
	return 0
}

// KeysymRune is the character a keysym types, or 0 for one that types
// nothing (Return, the arrows, the modifiers…).
func KeysymRune(sym uint32) rune {
	if sym >= 0x01000100 && sym <= 0x0110ffff {
		return rune(sym - 0x01000000)
	}
	return keysymRunes[sym]
}

// Sym is the keysym a key gives with the modifiers held. key is the code a
// wl_keyboard key event carries (evdev's); XKB's are 8 higher.
func (k *Keymap) Sym(key uint32, mods uint32) uint32 {
	levels := k.levels[key+8]
	if len(levels) == 0 {
		return 0
	}
	shift := mods&ModShift != 0
	// Caps Lock shifts letters only (XKB's ALPHABETIC key types).
	if mods&ModLock != 0 && isLetterKey(levels) {
		shift = !shift
	}
	level := 0
	if mods&ModAltGr != 0 {
		level = 2
	}
	if shift {
		level++
	}
	for level >= len(levels) || levels[level] == 0 {
		// A key with fewer levels falls back to its last (a one-level key
		// like Return gives Return with Shift too), and AltGr falls back
		// to the plain levels.
		switch {
		case level >= 2:
			level -= 2
		case level == 1:
			level = 0
		default:
			return levels[0]
		}
	}
	return levels[level]
}

// Rune is the character a key types with the modifiers held, or 0.
func (k *Keymap) Rune(key uint32, mods uint32) rune {
	if mods&(ModCtrl|ModAlt|ModLogo) != 0 {
		return 0 // a shortcut, not typing
	}
	return KeysymRune(k.Sym(key, mods))
}

// isLetterKey reports whether a key's first two levels are a letter's
// lower and upper case, as Caps Lock affects.
func isLetterKey(levels []uint32) bool {
	if len(levels) < 2 {
		return false
	}
	lo, up := KeysymRune(levels[0]), KeysymRune(levels[1])
	return unicode.IsLower(lo) && unicode.ToUpper(lo) == up
}
