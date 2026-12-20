// Command systemd-compat stands in for systemd's commands, for programs
// from Arch's repositories and Chaotic-AUR that expect systemd to be there.
//
// Escapement has no systemd: its init is lark-init. But many of Arch's
// packages were built on a system that has it, and call its commands:
// systemctl to start a helper service, systemd-run to launch something,
// systemd-inhibit to keep the machine awake during a long job,
// systemd-detect-virt to see if they're in a virtual machine. Without the
// commands, they fail or stop. systemd-compat is one program installed
// under each of their names, which acts on the name it was started under
// (as busybox does) and does what that command means on Escapement:
//
//	systemctl            services: lark-init's (start, stop, status, …);
//	                     enabling: config.star's job, and it says so;
//	                     power: the init's power socket
//	journalctl           the services' logs, /var/log/services/NAME.log
//	systemd-run          runs the command (no transient units here)
//	systemd-inhibit      runs the command (nothing to inhibit through)
//	systemd-notify       nothing to notify: succeeds, or says "not booted"
//	systemd-cat          runs the command, or passes its input through
//	systemd-detect-virt  works out the machine's kind from the firmware
//	systemd-escape       escapes names the way systemd does
//	systemd-tmpfiles     Artix's etmpfiles, the same program by another name
//	systemd-sysusers     accounts come with each generation: nothing to do
//
// Wherever a program asks for something Escapement does differently, the
// command says how on standard error, so a person reading the output
// learns where the setting lives, and a script carrying on doesn't stop.
//
// Its package, systemd-compat (recipes/systemd-compat.star), is only in a
// generation when a package needing "systemd" is.
package main

import (
	"fmt"
	"os"
	"path/filepath"
)

// commands are the names this program answers to, and what each does.
var commands = map[string]func(args []string) int{
	"systemctl":           systemctl,
	"journalctl":          journalctl,
	"systemd-run":         systemdRun,
	"systemd-inhibit":     systemdInhibit,
	"systemd-notify":      systemdNotify,
	"systemd-cat":         systemdCat,
	"systemd-detect-virt": systemdDetectVirt,
	"systemd-escape":      systemdEscape,
	"systemd-tmpfiles":    systemdTmpfiles,
	"systemd-sysusers":    systemdSysusers,
}

func main() {
	name := filepath.Base(os.Args[0])
	args := os.Args[1:]
	// Run as itself, the command's name comes first:
	// systemd-compat systemctl status.
	if name == "systemd-compat" {
		if len(args) == 0 {
			fmt.Fprintln(os.Stderr, "Usage: systemd-compat COMMAND [ARGS…]: one of systemd's commands, done Escapement's way")
			os.Exit(2)
		}
		name, args = args[0], args[1:]
	}
	run, ok := commands[name]
	if !ok {
		fmt.Fprintf(os.Stderr, "systemd-compat: %s isn't one of the commands it stands in for\n", name)
		os.Exit(2)
	}
	os.Exit(run(args))
}

// note tells a person, on standard error, how Escapement does something
// a command asked for. It never changes the exit status.
func note(cmd, format string, a ...any) {
	fmt.Fprintf(os.Stderr, "%s (Escapement): %s\n", cmd, fmt.Sprintf(format, a...))
}
