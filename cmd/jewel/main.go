// Jewel is Escapement's text editor: Neovim's way of editing, in a native
// Titanium window (see internal/jewel).
//
//	jewel [FILE…]       open files (none: a new one)
//	jewel +12 FILE      start at line 12
//	jewel FILE:12       the same, the way error messages write it
//	jewel -t FILE       in the terminal, even on the desktop
//
// On the desktop it opens a window of its own, and the command waits
// until the window closes, so it works as EDITOR for git and the like.
// Where there's no desktop (the console, ssh) it runs in the terminal,
// with the same keys. Run with doas from Crystal, it still opens its
// window on the person's desktop.
package main

import (
	"fmt"
	"os"
	"os/user"
	"path/filepath"
	"regexp"
	"strconv"
	"strings"

	"github.com/factionparadox/EscapementLinux/internal/jewel"
)

// fileLine matches "file:12" (and "file:12:5"), as error messages give it.
var fileLine = regexp.MustCompile(`^(.+?):(\d+)(?::\d+)?$`)

func main() {
	var paths []string
	line := 0
	term := false
	for _, a := range os.Args[1:] {
		switch {
		case a == "-h" || a == "--help":
			fmt.Println("jewel [FILE…]     edit files\njewel +N FILE     start at line N\njewel -t FILE     in the terminal\nIn Jewel, F1 shows every key.")
			return
		case a == "-t" || a == "--terminal":
			term = true
		case strings.HasPrefix(a, "+") && len(a) > 1:
			line, _ = strconv.Atoi(a[1:])
		default:
			// "file:12" means line 12, unless a file is really called that.
			if m := fileLine.FindStringSubmatch(a); m != nil {
				if _, err := os.Stat(a); err != nil {
					a = m[1]
					line, _ = strconv.Atoi(m[2])
				}
			}
			paths = append(paths, a)
		}
	}
	e, err := jewel.New(paths, line)
	if err != nil {
		fmt.Fprintln(os.Stderr, "jewel:", err)
		os.Exit(1)
	}
	if !term && desktop() {
		if err := runNative(e); err == nil {
			return
		} else if err != errNoWindow {
			fmt.Fprintln(os.Stderr, "jewel:", err)
			os.Exit(1)
		}
	}
	if err := runTerminal(e); err != nil {
		fmt.Fprintln(os.Stderr, "jewel:", err)
		os.Exit(1)
	}
}

// desktop reports whether there's a desktop to open a window on. Run with
// doas, the desktop's address isn't passed on, so it's found from the
// person who ran doas: their runtime folder holds Titanium's socket. Not
// on the console (TERM=linux) or over ssh, though, where a window would
// open on a screen nobody's looking at.
func desktop() bool {
	if os.Getenv("TERM") == "linux" || os.Getenv("SSH_CONNECTION") != "" {
		return false
	}
	if os.Getenv("WAYLAND_DISPLAY") != "" {
		return true
	}
	who := os.Getenv("DOAS_USER")
	if who == "" {
		who = os.Getenv("SUDO_USER")
	}
	if who == "" {
		return false
	}
	u, err := user.Lookup(who)
	if err != nil {
		return false
	}
	run := filepath.Join("/run/user", u.Uid)
	socks, _ := filepath.Glob(filepath.Join(run, "wayland-[0-9]"))
	if len(socks) == 0 {
		return false
	}
	os.Setenv("XDG_RUNTIME_DIR", run)
	os.Setenv("WAYLAND_DISPLAY", filepath.Base(socks[0]))
	if _, err := os.Stat(filepath.Join(run, "bus")); err == nil {
		os.Setenv("DBUS_SESSION_BUS_ADDRESS", "unix:path="+filepath.Join(run, "bus"))
	}
	return true
}
