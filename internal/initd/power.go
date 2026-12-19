package initd

import (
	"bufio"
	"fmt"
	"io"
	"net"
	"os"
	"path/filepath"
	"strings"
	"sync"
	"time"
)

// power.go puts the machine to sleep: when the desktop asks (Super+Z), and
// when the lid closes (power(lid = …) in config.star, through rc.conf).
//
// The desktop runs as the person, who can't write /sys/power/state, so it
// asks the init on a socket of its own. That socket takes only what the
// person at the machine could do with its own buttons anyway, and only from
// people in the "seat" group (those allowed to sit at the screen and
// keyboard):
//
//	sleep, hibernate   what closing the lid does
//	restart, poweroff  what holding the power button does, but tidily
//	saving on|off      power saving, switched until the next boot
//	saving             is power saving on? ("on" or "off")
//
// Everything else stays on the root-only control socket.

// PowerSocket is where the init listens for sleep and hibernate.
const PowerSocket = "/run/escapement/power.sock"

// SeatGID is the "seat" group's number (see internal/generation's groups).
const SeatGID = 14

// LidGlob finds the lid's state on machines whose firmware reports one.
const LidGlob = "/proc/acpi/button/lid/*/state"

// powerStateFile is where the kernel is told to sleep, and resumeFile says
// which swap the boot image resumes from ("0:0" for none); a test changes
// them.
var (
	powerStateFile = "/sys/power/state"
	resumeFile     = "/sys/power/resume"
)

// CanResume reports whether a hibernated system would come back: the
// boot image was told which swap to resume from (resume= on the kernel
// command line, which wind boot install sets) and found it. Hibernating
// without that would write memory to swap and then start afresh, losing
// everything that was open, so it's refused.
func CanResume() bool {
	b, err := os.ReadFile(resumeFile)
	if err != nil {
		return false
	}
	r := strings.TrimSpace(string(b))
	return r != "" && r != "0:0"
}

var sleeping sync.Mutex // one sleep at a time

// ServePower answers the seat's power requests on path, which only the
// seat group may use. Restart and power-off requests go to shutdown.
func (in *Init) ServePower(path string, gid int, shutdown chan<- string) error {
	in.shutdown = shutdown
	_ = os.Remove(path)
	if err := os.MkdirAll(dirOf(path), 0o755); err != nil {
		return err
	}
	l, err := net.Listen("unix", path)
	if err != nil {
		return err
	}
	if err := os.Chown(path, 0, gid); err != nil {
		l.Close()
		return err
	}
	if err := os.Chmod(path, 0o660); err != nil {
		l.Close()
		return err
	}
	for {
		conn, err := l.Accept()
		if err != nil {
			return err
		}
		go func() {
			defer conn.Close()
			_ = conn.SetDeadline(time.Now().Add(10 * time.Second))
			line, _ := bufio.NewReader(conn).ReadString('\n')
			in.HandlePower(strings.TrimSpace(line), conn)
		}()
	}
}

// HandlePower carries out one power request, answering first: the answer
// has to be sent before the machine stops.
func (in *Init) HandlePower(req string, w io.Writer) {
	switch req {
	case "restart", "poweroff":
		if in.shutdown == nil {
			fmt.Fprintf(w, "error: can't %s from here\n", req)
			return
		}
		fmt.Fprintf(w, "Shutting down (%s).\n", req)
		if c, ok := w.(net.Conn); ok {
			c.Close()
		}
		in.shutdown <- map[string]string{"restart": Reboot, "poweroff": PowerOff}[req]
		return
	case "saving":
		fmt.Fprintln(w, onOff(in.savingNow.Load()))
		return
	case "saving on", "saving off":
		in.SetSaving(req == "saving on")
		fmt.Fprintln(w, onOff(in.savingNow.Load()))
		return
	}
	state := map[string]string{"sleep": "mem", "hibernate": "disk"}[req]
	if state == "" {
		fmt.Fprintf(w, "error: %q isn't asked for here\n", req)
		return
	}
	if !canSleep(state) {
		fmt.Fprintf(w, "error: this machine can't %s\n", req)
		return
	}
	if state == "disk" && !CanResume() {
		fmt.Fprintln(w, "error: there's no swap to come back from, so hibernating would lose what's open")
		return
	}
	fmt.Fprintf(w, "Going to %s.\n", req)
	if c, ok := w.(net.Conn); ok {
		c.Close()
	}
	if err := sleep(state); err != nil {
		fmt.Fprintf(in.Console, "  ✗ %s: %v\n", req, err)
	}
}

func onOff(b bool) string {
	if b {
		return "on"
	}
	return "off"
}

// canSleep reports whether the kernel offers a sleep state ("mem", "disk").
func canSleep(state string) bool {
	b, err := os.ReadFile(powerStateFile)
	if err != nil {
		return false
	}
	for _, s := range strings.Fields(string(b)) {
		if s == state {
			return true
		}
	}
	return false
}

// sleep puts the machine into a sleep state. Writing it returns once the
// machine is awake again.
func sleep(state string) error {
	if !sleeping.TryLock() {
		return nil // already going to sleep
	}
	defer sleeping.Unlock()
	return os.WriteFile(powerStateFile, []byte(state), 0)
}

// WatchLid does what rc.conf's lid says when the lid closes: sleep,
// hibernate, or nothing. It looks at the lid every two seconds (the
// firmware's ACPI lid, which every laptop Escapement runs on reports). The
// desktop locks the screen when it sees the lid close too, so it's given a
// moment to before the machine goes.
func (in *Init) WatchLid(glob string) {
	state := map[string]string{"sleep": "mem", "hibernate": "disk"}[in.Lid]
	if state == "" {
		return // "nothing", or not set
	}
	files, _ := filepath.Glob(glob)
	if len(files) == 0 {
		return // no lid: a desktop machine
	}
	if state == "disk" && !CanResume() {
		// Hibernating couldn't come back (no swap to resume from): sleep
		// instead, which keeps everything, rather than lose it.
		fmt.Fprintln(in.Console, "  ✗ the lid can't hibernate (no swap to resume from); it'll sleep instead")
		state = "mem"
	}
	wasOpen := true
	for range time.Tick(2 * time.Second) {
		open := lidOpen(files[0])
		if wasOpen && !open && canSleep(state) {
			time.Sleep(1500 * time.Millisecond) // the lock screen's moment
			if !lidOpen(files[0]) {
				if err := sleep(state); err != nil {
					fmt.Fprintf(in.Console, "  ✗ sleeping on the lid: %v\n", err)
				}
			}
			open = lidOpen(files[0]) // awake again: as it is now
		}
		wasOpen = open
	}
}

// lidOpen reads a lid state file ("state:      open").
func lidOpen(path string) bool {
	b, err := os.ReadFile(path)
	return err != nil || !strings.Contains(string(b), "closed")
}
