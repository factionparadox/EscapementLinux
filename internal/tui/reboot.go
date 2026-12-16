package tui

import "os/exec"

// execReboot asks the init system to restart the machine. It is its own
// file so a test build can replace it without ever rebooting anything.
func execReboot() error {
	return exec.Command("reboot").Run()
}
