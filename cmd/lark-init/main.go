// Command lark-init is Escapement's init, named for the skylark:
// the first thing awake, as the init is the first thing running at boot.
//
// Started by the kernel as process 1, it brings the system up and watches
// its services. Started any other way, it is the tool for talking to the
// running init:
//
//	lark-init status
//	lark-init start|stop|restart NAME
//	lark-init reboot|poweroff|halt
//
// When installed, reboot, poweroff and halt are links to this program, so
// typing `reboot` works as anyone would expect. It tells which it was run
// as from the name it was started under.
package main

import (
	"fmt"
	"os"
	"path/filepath"
	"strings"

	"github.com/factionparadox/EscapementLinux/internal/initd"
)

func main() {
	if os.Getpid() == 1 {
		initd.RunPID1() // never returns
	}

	// Run as `reboot`, `poweroff` or `halt` through a link.
	name := filepath.Base(os.Args[0])
	args := os.Args[1:]
	switch name {
	case initd.Reboot, initd.PowerOff, initd.Halt:
		args = []string{name}
	}

	if len(args) == 0 {
		fmt.Fprintln(os.Stderr, "Usage: lark-init status | start NAME | stop NAME | restart NAME | reboot | poweroff | halt")
		os.Exit(2)
	}
	if err := initd.Ask(initd.SocketPath, strings.Join(args, " "), os.Stdout); err != nil {
		fmt.Fprintln(os.Stderr, "lark-init:", err)
		os.Exit(1)
	}
}
