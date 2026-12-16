package tui

import "os/exec"

// execReboot asks the init system to restart the machine.
func execReboot() error {
	return exec.Command("reboot").Run()
}
