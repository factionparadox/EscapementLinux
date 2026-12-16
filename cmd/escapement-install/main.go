// Command escapement-install puts Escapement on a disk.
//
// It runs as a dry run unless started as root, and even as root it can be
// asked to only show what it would do:
//
//	escapement-install --dry-run
package main

import (
	"flag"
	"fmt"
	"os"

	tea "github.com/charmbracelet/bubbletea"

	"github.com/factionparadox/EscapementLinux/internal/install"
	"github.com/factionparadox/EscapementLinux/internal/tui"
)

func main() {
	dry := flag.Bool("dry-run", false, "show every step without changing anything")
	flag.Parse()

	if os.Geteuid() != 0 && !*dry {
		fmt.Fprintln(os.Stderr, "Not running as root, so this is a dry run: nothing will be changed.")
		*dry = true
	}

	disks, err := install.ListDisks()
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}

	logf, err := os.OpenFile(tui.LogPath(), os.O_CREATE|os.O_WRONLY|os.O_TRUNC, 0o600)
	if err != nil {
		fmt.Fprintln(os.Stderr, "can't open the log:", err)
		os.Exit(1)
	}
	defer logf.Close()

	m := tui.New(tui.Options{
		Disks:  disks,
		DryRun: *dry,
		RAMGB:  install.MemoryGB(),
		Log:    logf,
	})
	final, err := tea.NewProgram(m, tea.WithAltScreen()).Run()
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	if fm, ok := final.(tui.Model); ok && fm.WantsReboot() {
		if err := tui.Reboot(); err != nil {
			fmt.Fprintln(os.Stderr, "couldn't restart:", err)
			os.Exit(1)
		}
	}
}
