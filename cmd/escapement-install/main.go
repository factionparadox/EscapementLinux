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
	"os/exec"

	tea "github.com/charmbracelet/bubbletea"

	"github.com/factionparadox/EscapementLinux/internal/install"
	"github.com/factionparadox/EscapementLinux/internal/tui"
)

// checkConfig is the summary page's check of an edited config.star: wind
// check, when wind is here (it always is on the stick).
func checkConfig() func(string) error {
	wind, err := exec.LookPath("wind")
	if err != nil {
		return nil
	}
	return tui.CheckConfigWith(wind)
}

func main() {
	dry := flag.Bool("dry-run", false, "show every step without changing anything")
	// On the live image, agetty starts the installer in place of a login
	// shell and passes the user name as it would to login ("-f root", or
	// "-- root"). It means nothing here.
	flag.String("f", "", "ignored (the user name agetty passes on the live image)")
	// The Go lesson's code runs in a process of its own: this one, started
	// again with --run-lesson (see internal/tui/gorun.go).
	lesson := flag.Bool("run-lesson", false, "run the Go lesson's code from standard input (the installer uses it)")
	flag.Parse()
	if *lesson {
		tui.ServeLesson()
	}
	if exe, err := os.Executable(); err == nil {
		tui.RunGo = tui.RunGoProcess(exe)
	}

	// Partitioning and ZFS need root. Rather than fail halfway through, a
	// non-root run becomes a dry run from the start and says so.
	if os.Geteuid() != 0 && !*dry {
		fmt.Fprintln(os.Stderr, "Not running as root, so this is a dry run: nothing will be changed.")
		*dry = true
	}

	disks, err := install.ListDisks()
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}

	// The log goes to /tmp, which is in RAM on the live system, and is
	// readable only by root because it lists the disk layout and names.
	logf, err := os.OpenFile(tui.LogPath(), os.O_CREATE|os.O_WRONLY|os.O_TRUNC, 0o600)
	if err != nil {
		fmt.Fprintln(os.Stderr, "can't open the log:", err)
		os.Exit(1)
	}
	defer logf.Close()

	// The machine's hardware, and which of the packages it needs the stick
	// has. On a dry run (a developer's machine, not the stick) every
	// package is taken as present, so the config shows what it would be.
	hardware := install.DetectHardware()
	if !*dry {
		hardware.MarkMissing(install.SeedStore)
	}

	// On the bare Linux console (the live image), use its own colours.
	if os.Getenv("TERM") == "linux" {
		tui.UseConsoleColours()
	} else {
		// Where the session knows the background, take its word rather
		// than asking the terminal (tui.UseBackground says why).
		switch os.Getenv("ESCAPEMENT_BACKGROUND") {
		case "light":
			tui.UseBackground(false)
		case "dark":
			tui.UseBackground(true)
		}
	}
	// Everything the pages need from the machine, read once here: its
	// firmware and hardware, the lists the language page offers, and the
	// network functions the network page calls.
	m := tui.New(tui.Options{
		Disks:         disks,
		DryRun:        *dry,
		RAMGB:         install.MemoryGB(),
		Log:           logf,
		LogFile:       tui.LogPath(),
		Firmware:      install.CheckFirmware(),
		Hardware:      hardware,
		Languages:     install.Languages(),
		Timezones:     install.Timezones(),
		Keyboards:     install.Keyboards(),
		ApplyKeyboard: install.ApplyKeyboard,
		Online:        install.Online,
		WifiDevice:    install.WifiDevice(),
		Scan:          install.Scan,
		Connect:       install.Connect,
		// config.star as edited on the summary page is checked by wind,
		// as a switch would read it, before anything is installed.
		CheckConfig: checkConfig(),
	})
	// The alternate screen keeps the installer from scribbling over the
	// console's scrollback, and puts it back as it was on exit.
	final, err := tea.NewProgram(m, tea.WithAltScreen()).Run()
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	// Restart only after the TUI has handed the terminal back.
	if fm, ok := final.(tui.Model); ok && fm.WantsReboot() {
		if err := tui.Reboot(); err != nil {
			fmt.Fprintln(os.Stderr, "couldn't restart:", err)
			os.Exit(1)
		}
	}
}
