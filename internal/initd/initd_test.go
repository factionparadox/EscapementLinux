package initd

import (
	"bytes"
	"os"
	"os/user"
	"path/filepath"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/factionparadox/EscapementLinux/internal/config"
	"github.com/factionparadox/EscapementLinux/internal/generation"
)

// One reaper for the whole test binary: two reapers in one process would
// each wait for "any child" and steal each other's exit statuses, which is
// exactly the clash the reaper exists to prevent.
var (
	reaperOnce sync.Once
	testReaper *Reaper
)

func reaper() *Reaper {
	reaperOnce.Do(func() { testReaper = NewReaper() })
	return testReaper
}

func me(t *testing.T) string {
	t.Helper()
	u, err := user.Current()
	if err != nil {
		t.Skip("can't find the current user")
	}
	return u.Username
}

// script writes an executable shell script into dir and returns its path.
func script(t *testing.T, dir, name, body string) string {
	t.Helper()
	p := filepath.Join(dir, name)
	if err := os.WriteFile(p, []byte("#!/bin/sh\n"+body+"\n"), 0o755); err != nil {
		t.Fatal(err)
	}
	return p
}

// waitFor polls until the service reaches state, or fails the test.
func waitFor(t *testing.T, s *Service, state string, within time.Duration) Status {
	t.Helper()
	deadline := time.Now().Add(within)
	for time.Now().Before(deadline) {
		if st := s.Status(); st.State == state {
			return st
		}
		time.Sleep(20 * time.Millisecond)
	}
	t.Fatalf("%s: wanted %s, still %+v", s.Spec.Name, state, s.Status())
	return Status{}
}

func TestReadSettings(t *testing.T) {
	in := `#!/bin/sh
# comment
user='ada'
restart=always
quote='it'\''s'
after='net time'

export X='1'
exec 'never' 'read'
`
	s, err := ReadSettings(strings.NewReader(in))
	if err != nil {
		t.Fatal(err)
	}
	if s["user"] != "ada" || s["restart"] != "always" || s["quote"] != "it's" || s["after"] != "net time" {
		t.Errorf("settings = %v", s)
	}
	if _, ok := s["X"]; ok {
		t.Error("read past the settings block")
	}
	if _, err := ReadSettings(strings.NewReader("a='open\n")); err == nil {
		t.Error("unclosed quote accepted")
	}
}

// What wind writes, the init must read. This renders a real config with the
// generation builder and reads the result back with the init's reader.
func TestReadsWhatSysWrites(t *testing.T) {
	cfg, err := config.LoadSource("config.star", []byte(`
system(hostname = "engine", keyboard = "gb")
user("ada", password_hash = "!")
service("net", "iwd", restart = "always")
service("sync", ["syncthing", "serve"], user = "ada", after = ["net"], restart_delay = "3s")
storage(encrypted = True)
`))
	if err != nil {
		t.Fatal(err)
	}
	tree, err := generation.Render(cfg, time.Now())
	if err != nil {
		t.Fatal(err)
	}
	root := t.TempDir()
	if err := tree.Write(root); err != nil {
		t.Fatal(err)
	}
	rc, err := ReadSettingsFile(filepath.Join(root, RCConf))
	if err != nil {
		t.Fatal(err)
	}
	if rc["hostname"] != "engine" || rc["keymap"] != "uk" || rc["services"] != "net sync dbus iwd networkmanager seatd" || rc["swap_encrypted"] != "yes" {
		t.Errorf("rc.conf = %v", rc)
	}
	spec, err := ReadService(filepath.Join(root, ServicesDir), "sync")
	if err != nil {
		t.Fatal(err)
	}
	if spec.User != "ada" || spec.Restart != "on-failure" || spec.RestartDelay != "3s" || strings.Join(spec.After, ",") != "net" {
		t.Errorf("spec = %+v", spec)
	}
}

func TestRunReturnsExitStatus(t *testing.T) {
	ws, err := reaper().Run([]string{"/bin/sh", "-c", "exit 7"}, [3]*os.File{})
	if err != nil || ws.ExitStatus() != 7 {
		t.Fatalf("status %d, err %v", ws.ExitStatus(), err)
	}
}

func TestCrashLoopGivesUp(t *testing.T) {
	dir := t.TempDir()
	s := NewService(ServiceSpec{Name: "crashy", Script: script(t, dir, "crashy", "echo boom; exit 3"), User: me(t), Restart: "on-failure", RestartDelay: "0s"}, reaper(), dir)
	s.Start()
	st := waitFor(t, s, StateFailed, 5*time.Second)
	if !strings.Contains(st.LastExit, "exited with code 3") || !strings.Contains(st.LastExit, "gave up after 5 restarts") {
		t.Errorf("last exit = %q", st.LastExit)
	}
	log, _ := os.ReadFile(filepath.Join(dir, "crashy.log"))
	if strings.Count(string(log), "boom") != GiveUp {
		t.Errorf("ran %d times, want %d:\n%s", strings.Count(string(log), "boom"), GiveUp, log)
	}
}

func TestPolicies(t *testing.T) {
	dir := t.TempDir()
	cases := []struct {
		name, body, restart, want string
	}{
		{"clean-onfail", "exit 0", "on-failure", StateFinished},
		{"crash-no", "exit 1", "no", StateFailed},
		{"clean-no", "exit 0", "no", StateFinished},
		// always restarts even clean exits, so a quick-exiting one ends up
		// given up on, just like a crash loop.
		{"clean-always", "exit 0", "always", StateFailed},
	}
	for _, c := range cases {
		s := NewService(ServiceSpec{Name: c.name, Script: script(t, dir, c.name, c.body), User: me(t), Restart: c.restart, RestartDelay: "0s"}, reaper(), dir)
		s.Start()
		waitFor(t, s, c.want, 5*time.Second)
	}
}

func TestStopIsPromptAndFinal(t *testing.T) {
	dir := t.TempDir()
	s := NewService(ServiceSpec{Name: "sleeper", Script: script(t, dir, "sleeper", "exec sleep 30"), User: me(t), Restart: "always", RestartDelay: "0s"}, reaper(), dir)
	s.Start()
	st := waitFor(t, s, StateRunning, 3*time.Second)
	if st.PID == 0 {
		t.Fatal("no pid while running")
	}
	start := time.Now()
	s.Stop()
	if took := time.Since(start); took > 3*time.Second {
		t.Errorf("stop took %v; SIGTERM should end sleep at once", took)
	}
	st = s.Status()
	if st.State != StateStopped || !strings.Contains(st.LastExit, "terminated") {
		t.Errorf("after stop: %+v", st)
	}
	// "always" must not bring it back after a deliberate stop.
	time.Sleep(300 * time.Millisecond)
	if s.Status().State != StateStopped {
		t.Error("service came back after being stopped")
	}
}

func TestControlRequests(t *testing.T) {
	dir := t.TempDir()
	in := &Init{Reaper: reaper(), Console: &bytes.Buffer{}, LogDir: dir, byName: map[string]*Service{}}
	in.Add(ServiceSpec{Name: "sleeper", Script: script(t, dir, "sleeper", "exec sleep 30"), User: me(t), Restart: "on-failure", RestartDelay: "0s"})
	defer in.StopAll()
	s, _ := in.Get("sleeper")
	waitFor(t, s, StateRunning, 3*time.Second)

	shutdown := make(chan string, 1)
	ask := func(req string) string {
		var b bytes.Buffer
		in.Handle(req, &b, shutdown)
		return b.String()
	}

	if out := ask("status"); !strings.Contains(out, "sleeper") || !strings.Contains(out, "running") {
		t.Errorf("status:\n%s", out)
	}
	if out := ask("stop sleeper"); out != "sleeper: stopped\n" {
		t.Errorf("stop: %q", out)
	}
	if out := ask("start sleeper"); !strings.Contains(out, "sleeper:") {
		t.Errorf("start: %q", out)
	}
	waitFor(t, s, StateRunning, 3*time.Second)
	if out := ask("stop ghost"); !strings.Contains(out, "no service called \"ghost\"") {
		t.Errorf("unknown service: %q", out)
	}
	if out := ask("dance"); !strings.Contains(out, "unknown request") {
		t.Errorf("unknown request: %q", out)
	}
	ask("poweroff")
	if got := <-shutdown; got != PowerOff {
		t.Errorf("shutdown request = %q", got)
	}
}

func TestSocketRoundTrip(t *testing.T) {
	dir := t.TempDir()
	in := &Init{Reaper: reaper(), Console: &bytes.Buffer{}, LogDir: dir, byName: map[string]*Service{}}
	sock := filepath.Join(dir, "run", "init.sock")
	go in.Serve(sock, make(chan string, 1))

	var out bytes.Buffer
	var err error
	for i := 0; i < 50; i++ { // the listener takes a moment to appear
		out.Reset()
		if err = Ask(sock, "status", &out); err == nil {
			break
		}
		time.Sleep(20 * time.Millisecond)
	}
	if err != nil || !strings.HasPrefix(out.String(), "SERVICE") {
		t.Fatalf("err %v, reply %q", err, out.String())
	}
	if fi, _ := os.Stat(sock); fi.Mode().Perm() != 0o600 {
		t.Errorf("socket mode %v, want 0600", fi.Mode().Perm())
	}
}
