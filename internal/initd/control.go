package initd

import (
	"bufio"
	"fmt"
	"io"
	"net"
	"os"
	"strings"
	"time"
)

// control.go is how anything else talks to the running init: a Unix socket
// that takes one line, does it, answers in plain text and closes.
//
//	status            every service and its state
//	start NAME        start a stopped service
//	stop NAME         stop a service (it stays stopped until started)
//	restart NAME      stop then start
//	reboot            shut down and restart the machine
//	poweroff          shut down and turn the power off
//	halt              shut down and stop, power left on
//
// The socket is mode 0600 and owned by root, so only root (or someone
// using doas) can control services or turn the machine off.

// SocketPath is where the init listens.
const SocketPath = "/run/escapement/init.sock"

// Serve listens on path and answers requests until the listener fails.
// Requests to reboot, power off or halt are sent on shutdown, for the main
// loop to act on, so the socket can answer "shutting down" before the
// connection is cut.
func (in *Init) Serve(path string, shutdown chan<- string) error {
	_ = os.Remove(path) // a stale socket from before a crash
	if err := os.MkdirAll(dirOf(path), 0o755); err != nil {
		return err
	}
	l, err := net.Listen("unix", path)
	if err != nil {
		return err
	}
	if err := os.Chmod(path, 0o600); err != nil {
		l.Close()
		return err
	}
	for {
		conn, err := l.Accept()
		if err != nil {
			return err
		}
		go in.answer(conn, shutdown)
	}
}

// answer handles one connection: read one line, reply, close.
func (in *Init) answer(conn net.Conn, shutdown chan<- string) {
	defer conn.Close()
	// A client that connects and then says nothing mustn't hold a goroutine
	// open forever.
	_ = conn.SetDeadline(time.Now().Add(30 * time.Second))
	line, err := bufio.NewReader(conn).ReadString('\n')
	if err != nil && line == "" {
		return
	}
	in.Handle(strings.TrimSpace(line), conn, shutdown)
}

// Handle carries out one request and writes the reply to w. It is separate
// from the socket so it can be tested directly.
func (in *Init) Handle(req string, w io.Writer, shutdown chan<- string) {
	f := strings.Fields(req)
	if len(f) == 0 {
		fmt.Fprintln(w, "error: empty request")
		return
	}
	switch f[0] {
	case "status":
		writeStatus(w, in.Statuses())

	case "start", "stop", "restart":
		if len(f) != 2 {
			fmt.Fprintf(w, "error: %s needs one service name\n", f[0])
			return
		}
		s, err := in.Get(f[1])
		if err != nil {
			fmt.Fprintln(w, "error:", err)
			return
		}
		if f[0] != "start" {
			s.Stop()
		}
		if f[0] != "stop" {
			s.Start()
		}
		st := s.Status()
		fmt.Fprintf(w, "%s: %s\n", st.Name, st.State)

	case Reboot, PowerOff, Halt:
		fmt.Fprintf(w, "Shutting down (%s).\n", f[0])
		shutdown <- f[0]

	default:
		fmt.Fprintf(w, "error: unknown request %q\n", f[0])
	}
}

// writeStatus prints the service table: name, state, pid, for how long,
// and how it last ended.
func writeStatus(w io.Writer, list []Status) {
	fmt.Fprintf(w, "%-16s %-11s %7s  %-9s %s\n", "SERVICE", "STATE", "PID", "FOR", "LAST")
	for _, s := range list {
		pid := "-"
		if s.PID > 0 {
			pid = fmt.Sprint(s.PID)
		}
		fmt.Fprintf(w, "%-16s %-11s %7s  %-9s %s\n", s.Name, s.State, pid, roughly(time.Since(s.Since)), s.LastExit)
	}
}

// roughly gives a duration in the largest sensible unit: 12s, 4m, 3h, 2d.
func roughly(d time.Duration) string {
	switch {
	case d < time.Minute:
		return fmt.Sprintf("%ds", int(d.Seconds()))
	case d < time.Hour:
		return fmt.Sprintf("%dm", int(d.Minutes()))
	case d < 48*time.Hour:
		return fmt.Sprintf("%dh", int(d.Hours()))
	}
	return fmt.Sprintf("%dd", int(d.Hours()/24))
}

// Ask sends one request to the running init and copies its reply to w.
// This is the client side, used by `escapement-init status`, reboot and
// the rest.
func Ask(path, req string, w io.Writer) error {
	conn, err := net.Dial("unix", path)
	if err != nil {
		return fmt.Errorf("can't reach the init (is this running as root?): %w", err)
	}
	defer conn.Close()
	if _, err := fmt.Fprintln(conn, req); err != nil {
		return err
	}
	_, err = io.Copy(w, conn)
	return err
}

func dirOf(path string) string {
	if i := strings.LastIndexByte(path, '/'); i > 0 {
		return path[:i]
	}
	return "."
}
