package initd

import (
	"fmt"
	"os"
	"os/signal"
	"runtime/debug"
	"syscall"
	"unsafe"

	"golang.org/x/sys/unix"
)

// RunPID1 is the init's main loop, for when the kernel has started it as
// process 1. It boots the system, serves the control socket and waits to be
// told to shut down. It never returns: PID 1 exiting panics the kernel.
func RunPID1() {
	// The kernel starts this program through the /sbin/init link, and
	// process names can come from either the link or the file. Set it
	// outright, so process 1 is lark-init however it was started.
	// (Linux keeps up to 15 characters; "lark-init" fits.)
	_ = unix.Prctl(unix.PR_SET_NAME, uintptr(unsafe.Pointer(&[]byte("lark-init\x00")[0])), 0, 0, 0)

	console, err := os.OpenFile("/dev/console", os.O_RDWR, 0)
	if err != nil {
		// Without a console there is nowhere to report anything, but the
		// system can still come up; carry on writing to whatever stdout is.
		console = os.Stdout
	}

	in := New(console, "/var/log/services")

	// A bug in the init must not take the kernel down with it. If anything
	// panics, print what happened and drop to an emergency shell.
	defer func() {
		if r := recover(); r != nil {
			fmt.Fprintf(console, "\nThe init failed: %v\n%s\n", r, debug.Stack())
			in.emergency()
		}
	}()

	// Ctrl+Alt+Del normally reboots instantly, straight from the kernel,
	// without stopping anything. CAD_OFF makes the kernel send PID 1 a
	// SIGINT instead, so it can shut down properly.
	_ = syscall.Reboot(syscall.LINUX_REBOOT_CMD_CAD_OFF)

	shutdown := make(chan string, 1)

	// The usual signals for asking an init to stop, so `kill -TERM 1` and
	// friends work as on other systems, as well as the control socket.
	sig := make(chan os.Signal, 4)
	signal.Notify(sig, syscall.SIGTERM, syscall.SIGINT, syscall.SIGUSR1, syscall.SIGUSR2)
	go func() {
		for s := range sig {
			switch s {
			case syscall.SIGTERM, syscall.SIGINT: // also Ctrl+Alt+Del
				shutdown <- Reboot
			case syscall.SIGUSR1:
				shutdown <- Halt
			case syscall.SIGUSR2:
				shutdown <- PowerOff
			}
		}
	}()

	if err := in.Boot(); err != nil {
		fmt.Fprintf(console, "\nStarting failed: %v\n", err)
		in.emergency()
	}

	go func() {
		if err := in.Serve(SocketPath, shutdown); err != nil {
			fmt.Fprintf(console, "  ✗ control socket: %v (reboot with ctrl+alt+del)\n", err)
		}
	}()
	go func() {
		if err := in.ServePower(PowerSocket, SeatGID, shutdown); err != nil {
			fmt.Fprintf(console, "  ✗ power socket: %v (the desktop can't sleep the machine)\n", err)
		}
	}()
	go in.WatchLid(LidGlob)
	go in.WatchSaving()
	go in.KeepLogsSmall()

	in.Shutdown(<-shutdown)
}

// emergency gives the person a root shell on the console to repair the
// system, then reboots when they leave it. Most repairs here are choosing an
// older generation: `wind list`, `wind back`, then exit.
func (in *Init) emergency() {
	fmt.Fprintln(in.Console, "\nEmergency shell. To go back to an earlier generation:")
	fmt.Fprintln(in.Console, "  wind list")
	fmt.Fprintln(in.Console, "  wind back")
	fmt.Fprintln(in.Console, "Leave the shell (exit) to restart.")
	_ = in.runInteractive("sh")
	in.Shutdown(Reboot)
}
