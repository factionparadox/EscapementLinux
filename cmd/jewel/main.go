// Jewel is Escapement's text editor (see internal/jewel).
//
//	jewel FILE          open a file (it's made on the first save if it's new)
//	jewel +12 FILE      open it at line 12
//	jewel FILE:12       the same, the way compilers write it
//
// It's EDITOR on Escapement, so wind, git and the installer open it too.
package main

import (
	"fmt"
	"os"
	"regexp"
	"strconv"
	"strings"

	tea "github.com/charmbracelet/bubbletea"

	"github.com/factionparadox/EscapementLinux/internal/jewel"
	"github.com/factionparadox/EscapementLinux/internal/titanium/portal"
)

// fileLine matches "file:12" (and "file:12:5"), as error messages give it.
var fileLine = regexp.MustCompile(`^(.+?):(\d+)(?::\d+)?$`)

func main() {
	var path string
	line := 0
	for _, a := range os.Args[1:] {
		switch {
		case a == "-h" || a == "--help":
			fmt.Println("jewel FILE       edit a file\njewel +N FILE    start at line N\nIn Jewel, F1 shows every key.")
			return
		case strings.HasPrefix(a, "+"):
			line, _ = strconv.Atoi(a[1:])
		case path == "":
			path = a
		default:
			fmt.Fprintln(os.Stderr, "jewel: one file at a time")
			os.Exit(2)
		}
	}
	if path == "" {
		fmt.Fprintln(os.Stderr, "jewel: which file? For example: jewel notes.txt")
		os.Exit(2)
	}
	// "file:12" means line 12, unless a file is really called that.
	if m := fileLine.FindStringSubmatch(path); m != nil {
		if _, err := os.Stat(path); err != nil {
			path = m[1]
			line, _ = strconv.Atoi(m[2])
		}
	}

	jewel.ChooseLook()
	e, err := jewel.Open(path, line)
	if err != nil {
		fmt.Fprintln(os.Stderr, "jewel:", err)
		os.Exit(1)
	}
	// The alternate screen leaves the terminal as it was afterwards; the
	// mouse is for clicking, dragging and the wheel.
	p := tea.NewProgram(e, tea.WithAltScreen(), tea.WithMouseCellMotion())
	// Follow the desktop between light and dark while open, unless the
	// colours were settled some other way (the console, or the session).
	if os.Getenv("TERM") != "linux" && os.Getenv("ESCAPEMENT_BACKGROUND") == "" {
		_ = portal.Watch(func(l portal.Look) { p.Send(jewel.LookMsg{Dark: l.Mode == "dark"}) })
	}
	if _, err := p.Run(); err != nil {
		fmt.Fprintln(os.Stderr, "jewel:", err)
		os.Exit(1)
	}
}
