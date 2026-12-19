package initd

import (
	"bytes"
	"os"
	"path/filepath"
	"strings"
	"testing"
)

// The power socket only sleeps and hibernates, and only into states the
// kernel offers.
func TestHandlePower(t *testing.T) {
	dir := t.TempDir()
	powerStateFile = filepath.Join(dir, "state")
	defer func() { powerStateFile = "/sys/power/state" }()
	os.WriteFile(powerStateFile, []byte("freeze mem\n"), 0o644)
	in := New(&bytes.Buffer{}, dir)

	var w bytes.Buffer
	in.HandlePower("sleep", &w)
	if b, _ := os.ReadFile(powerStateFile); string(b) != "mem" || !strings.Contains(w.String(), "Going to sleep") {
		t.Errorf("sleep: wrote %q, said %q", b, w.String())
	}
	os.WriteFile(powerStateFile, []byte("freeze mem\n"), 0o644)
	w.Reset()
	in.HandlePower("hibernate", &w)
	if !strings.Contains(w.String(), "can't hibernate") {
		t.Errorf("hibernate without disk: %q", w.String())
	}
	// The kernel can hibernate, but nothing would resume: refused.
	resumeFile = filepath.Join(dir, "resume")
	defer func() { resumeFile = "/sys/power/resume" }()
	os.WriteFile(resumeFile, []byte("0:0\n"), 0o644)
	os.WriteFile(powerStateFile, []byte("freeze mem disk\n"), 0o644)
	w.Reset()
	in.HandlePower("hibernate", &w)
	if !strings.Contains(w.String(), "no swap to come back from") {
		t.Errorf("hibernate with nothing to resume from: %q", w.String())
	}
	os.WriteFile(resumeFile, []byte("259:2\n"), 0o644)
	w.Reset()
	in.HandlePower("hibernate", &w)
	if b, _ := os.ReadFile(powerStateFile); string(b) != "disk" {
		t.Errorf("hibernate: wrote %q, said %q", b, w.String())
	}
	w.Reset()
	in.HandlePower("reboot now", &w)
	if !strings.HasPrefix(w.String(), "error") {
		t.Errorf("an unknown request accepted: %q", w.String())
	}

	// Restart and power off go to the shutdown channel, as from the
	// control socket.
	down := make(chan string, 1)
	in.shutdown = down
	w.Reset()
	in.HandlePower("poweroff", &w)
	if got := <-down; got != PowerOff || !strings.Contains(w.String(), "Shutting down") {
		t.Errorf("poweroff: sent %q, said %q", got, w.String())
	}
	in.HandlePower("restart", &w)
	if got := <-down; got != Reboot {
		t.Errorf("restart: sent %q", got)
	}

	// Power saving: asked about, and switched.
	sysRoot = dir
	defer func() { sysRoot = "/sys" }()
	for _, c := range []struct{ req, want string }{{"saving", "off"}, {"saving on", "on"}, {"saving", "on"}, {"saving off", "off"}} {
		w.Reset()
		in.HandlePower(c.req, &w)
		if strings.TrimSpace(w.String()) != c.want {
			t.Errorf("%s: said %q, want %q", c.req, w.String(), c.want)
		}
	}
}

// The live image's first console logs in its person: the first account
// with a person's number, never root or a system account.
func TestLivePerson(t *testing.T) {
	p := filepath.Join(t.TempDir(), "passwd")
	os.WriteFile(p, []byte("root:x:0:0::/root:/bin/bash\ndbus:x:81:81::/:/usr/bin/nologin\nlive:x:1000:1000::/home/live:/bin/bash\nnobody:x:65534:65534::/:/usr/bin/nologin\n"), 0o644)
	if got := livePerson(p); got != "live" {
		t.Fatalf("livePerson = %q", got)
	}
	os.WriteFile(p, []byte("root:x:0:0::/root:/bin/bash\n"), 0o644)
	if got := livePerson(p); got != "" {
		t.Fatalf("no person, but livePerson = %q", got)
	}
}
