package install_test

import (
	"testing"

	"github.com/factionparadox/EscapementLinux/internal/generation"
	"github.com/factionparadox/EscapementLinux/internal/install"
)

// The installer sets the live console with its own copy of the keymap
// table; the installed system uses generation's. They must agree, or the
// password typed in the installer could differ from the one typed at the
// first login.
func TestConsoleKeymapTablesAgree(t *testing.T) {
	for xkb, console := range generation.ConsoleKeymaps {
		if got := install.ConsoleKeymap(xkb); got != console {
			t.Errorf("%s: installer %q, system %q", xkb, got, console)
		}
	}
}
