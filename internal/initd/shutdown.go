package initd

import (
	"fmt"
	"syscall"
	"time"
)

// How the machine should end up after shutting down.
const (
	Reboot   = "reboot"
	PowerOff = "poweroff"
	Halt     = "halt" // stop, but leave the power on (for reading the screen)
)

// Shutdown takes the system down in the reverse order it came up, then
// reboots, powers off or halts. It never returns.
//
//  1. Stop every service, last started first, each with SIGTERM and then
//     SIGKILL after StopTimeout.
//  2. Ask anything still running (logged-in shells, things people started
//     by hand) to exit, wait a moment, then kill what's left.
//  3. Turn swap off and unmount the ZFS datasets other than /.
//  4. Write everything still in memory to disk.
//  5. Tell the kernel to reboot or power off.
//
// / itself stays mounted: the kernel can't unmount the filesystem the init
// is running from, and ZFS needs no read-only remount once synced, because
// every write it has acknowledged is already consistent on disk.
func (in *Init) Shutdown(how string) {
	fmt.Fprintf(in.Console, "\nEscapement is shutting down (%s).\n", how)
	in.StopAll()

	fmt.Fprintln(in.Console, "  Asking everything else to exit")
	// kill(-1, …) signals every process except PID 1 itself.
	_ = syscall.Kill(-1, syscall.SIGTERM)
	time.Sleep(2 * time.Second)
	_ = syscall.Kill(-1, syscall.SIGKILL)
	time.Sleep(200 * time.Millisecond)

	fmt.Fprintln(in.Console, "  Turning off swap")
	_ = in.run("swapoff", "-a")
	fmt.Fprintln(in.Console, "  Unmounting datasets")
	_ = in.run("zfs", "umount", "-a")

	fmt.Fprintln(in.Console, "  Writing everything to disk")
	syscall.Sync()

	cmd := map[string]int{
		Reboot:   syscall.LINUX_REBOOT_CMD_RESTART,
		PowerOff: syscall.LINUX_REBOOT_CMD_POWER_OFF,
		Halt:     syscall.LINUX_REBOOT_CMD_HALT,
	}[how]
	fmt.Fprintln(in.Console, "  Goodbye.")
	_ = syscall.Reboot(cmd)

	// If the kernel didn't act (which it always should), PID 1 still must
	// not exit: the kernel panics if it does. Wait forever instead.
	select {}
}
