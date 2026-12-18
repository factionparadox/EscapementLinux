package portal

import (
	"os/exec"
	"testing"
	"time"
)

// TestServeReadWatch runs a private session bus, serves a look on it, reads
// it back as a program would, and sees a change arrive. It's skipped where
// dbus-daemon isn't installed.
func TestServeReadWatch(t *testing.T) {
	if _, err := exec.LookPath("dbus-daemon"); err != nil {
		t.Skip("no dbus-daemon")
	}
	cmd := exec.Command("dbus-daemon", "--session", "--nofork", "--print-address")
	out, _ := cmd.StdoutPipe()
	if err := cmd.Start(); err != nil {
		t.Fatal(err)
	}
	defer cmd.Process.Kill()
	buf := make([]byte, 512)
	n, _ := out.Read(buf)
	t.Setenv("DBUS_SESSION_BUS_ADDRESS", string(buf[:n-1]))

	s, err := Serve(Look{Mode: "light", Accent: "#E2231A"})
	if err != nil {
		t.Fatal(err)
	}
	if got, ok := Read(); !ok || got != (Look{"light", "#E2231A"}) {
		t.Fatalf("Read = %v %v", got, ok)
	}
	changes := make(chan Look, 4)
	if err := Watch(func(l Look) { changes <- l }); err != nil {
		t.Fatal(err)
	}
	time.Sleep(100 * time.Millisecond) // the match reaching the bus
	s.Set(Look{Mode: "dark", Accent: "#0057B8"})
	select {
	case l := <-changes:
		if l != (Look{"dark", "#0057B8"}) {
			t.Fatalf("change = %v", l)
		}
	case <-time.After(3 * time.Second):
		t.Fatal("no change arrived")
	}
	// A second program can't take the name.
	if _, err := Serve(Look{}); err == nil {
		t.Fatal("served twice")
	}
}

func TestMatches(t *testing.T) {
	for p, want := range map[string]bool{"": true, "org.freedesktop.appearance": true,
		"org.freedesktop.*": true, "org.gnome.*": false, "org.freedesktop.appearance.x": false} {
		if matches(p) != want {
			t.Errorf("matches(%q) = %v", p, !want)
		}
	}
}
