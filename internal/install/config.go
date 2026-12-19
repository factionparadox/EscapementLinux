package install

import (
	"fmt"
	"strconv"
	"strings"
	"time"

	"github.com/GehirnInc/crypt"
	_ "github.com/GehirnInc/crypt/sha512_crypt"
)

// config.go writes the new system's first config.star. That file is the
// single source of truth for the system from then on: wind builds every
// generation from it, and the person edits it to change anything. So it is
// laid out to be read by a person, with defaults written out in full rather
// than left implicit.

// HashPassword returns a SHA-512 crypt hash ($6$…), the form /etc/shadow
// expects. Only the hash goes into config.star; the plain password is
// never written anywhere. A fresh random salt is made on every call.
func HashPassword(password string) (string, error) {
	return crypt.SHA512.New().Generate([]byte(password), nil)
}

// q quotes a string for Starlark. Go's strconv.Quote produces a double-
// quoted string using only escapes (\", \\, \n, \uXXXX…) that Starlark
// also understands, so any name, even with quotes in it, is safe.
func q(s string) string { return strconv.Quote(s) }

// RenderConfig writes the first config.star for the new system. It is the
// file the person edits from then on, so it is laid out to be read.
func RenderConfig(c Choices, now time.Time) string {
	hash, err := HashPassword(c.Password)
	if err != nil {
		// Generate only fails on a broken salt source; leave a locked
		// account rather than an open one.
		hash = "!"
	}
	var b strings.Builder
	w := func(format string, a ...any) { fmt.Fprintf(&b, format, a...) }

	w("# Escapement system config\n")
	w("# Written by the installer on %s.\n", now.Format("2 January 2006"))
	w("# Edit this file, then run `wind switch` to build a new generation.\n\n")

	// What the machine needs beyond what every system has (microcode,
	// graphics drivers, a Framework's sensors): found by DetectHardware,
	// written out with why, so the person can see and change them.
	if len(c.Hardware.Packages) > 0 {
		machine := c.Hardware.Machine
		if machine == "" {
			machine = "this computer"
		}
		var now, later []HardwarePackage
		for _, p := range c.Hardware.Packages {
			if p.Later {
				later = append(later, p)
			} else {
				now = append(now, p)
			}
		}
		w("# For %s's hardware:\n", machine)
		if len(now) > 0 {
			w("packages(\n")
			for _, p := range now {
				w("    %s,  # %s\n", q(p.Name), p.Why)
			}
			w(")\n")
		}
		// What the stick didn't have waits here, commented out, rather
		// than make the install fetch it.
		if len(later) > 0 {
			w("# Not on the install stick, so not installed yet. Once online,\n")
			w("# remove the # from these lines and run: doas wind switch\n")
			w("# packages(\n")
			for _, p := range later {
				w("#     %s,  # %s\n", q(p.Name), p.Why)
			}
			w("# )\n")
		}
		w("\n")
	}

	w("system(\n")
	w("    hostname = %s,\n", q(c.Hostname))
	w("    timezone = %s,\n", q(orDefault(c.Timezone, "UTC")))
	w("    keyboard = %s,\n", q(orDefault(c.Keyboard, "us")))
	w("    locale = %s,\n", q(orDefault(c.Locale, "en_GB.UTF-8")))
	w(")\n\n")

	w("user(%s,\n", q(c.Username))
	if c.FullName != "" {
		w("    full_name = %s,\n", q(c.FullName))
	}
	w("    groups = [\"wheel\", \"audio\", \"video\", \"input\", \"seat\"],\n")
	w("    password_hash = %s,\n", q(hash))
	w(")\n\n")

	w("storage(\n")
	w("    pool = %s,\n", q(Pool))
	w("    encrypted = %s,\n", pyBool(c.Encrypt))
	if c.HasSwap() {
		w("    swap = %s,\n", q(fmt.Sprintf("%dG", swapOr(c.SwapGB))))
	} else {
		w("    swap = \"none\",\n")
	}
	w(")\n\n")

	// The sections below aren't asked about in the installer. They are
	// written out with their defaults so the person can see they exist and
	// change them later, rather than having to know they're there.
	w("power(\n")
	w("    saving = True,\n")
	w("    dim_after = \"5m\",\n")
	w("    lid = \"sleep\",\n")
	w(")\n\n")

	if c.DesktopLine != "" {
		// Their own line, from the installer's "Have a go" page.
		w("# Written by you in the installer.\n")
		w("%s\n\n", strings.TrimSpace(c.DesktopLine))
	} else {
		w("desktop(\n")
		w("    compositor = \"river\",\n")
		// The plane as designed: rows five cells wide, 40 apart, the view
		// moving only as far as it must to follow focus.
		w("    plane = plane(row_width = 5, gap = 40, centre_focus = False),\n")
		w("    look = look(mode = \"light\", accent = \"#E2231A\"),\n")
		w(")\n\n")
	}

	w("companion(\n")
	w("    enable = %s,\n", pyBool(c.Companion))
	if c.Companion && c.CompanionModel != "" {
		if c.CompanionLater != "" {
			w("    # The voice chosen in the installer wasn't on the stick. Once\n")
			w("    # online, change the model to %s, then: doas wind switch\n", q(c.CompanionLater))
		}
		w("    model = %s,\n", q(c.CompanionModel))
		w("    loading = \"on_demand\",\n")
		w("    unload_after = \"5m\",\n")
	} else {
		w("    model = None,\n")
	}
	w("    diary = True,\n")
	w(")\n")
	return b.String()
}

// orDefault returns d when s is empty or only spaces.
func orDefault(s, d string) string {
	if strings.TrimSpace(s) == "" {
		return d
	}
	return s
}

// swapOr matches Plan's fallback swap size, so the config always states
// the size that was really made.
func swapOr(gb int) int {
	if gb <= 0 {
		return 8
	}
	return gb
}

// pyBool spells a Go bool the way Starlark does.
func pyBool(v bool) string {
	if v {
		return "True"
	}
	return "False"
}
