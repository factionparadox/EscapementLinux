package main

import (
	"bytes"
	"os"
	"path/filepath"
	"reflect"
	"strings"
	"testing"
)

// systemd-escape gives what systemd's does (examples from
// systemd-escape(1) and systemd.unit(5)).
func TestEscape(t *testing.T) {
	cases := map[string]string{
		"Hallöchen, Meister": `Hall\xc3\xb6chen\x2c\x20Meister`,
		"tmp/waldi/foobar":   `tmp-waldi-foobar`,
		".hidden":            `\x2ehidden`,
		"a-b":                `a\x2db`,
	}
	for in, want := range cases {
		if got := escapeUnit(in); got != want {
			t.Errorf("escape %q = %q, want %q", in, got, want)
		}
		if back, _ := unescapeUnit(want, false); back != in {
			t.Errorf("unescape %q = %q, want %q", want, back, in)
		}
	}
	if got := escapeUnit(tidyPath("//tmp//waldi/foobar/")); got != "tmp-waldi-foobar" {
		t.Errorf("--path: %q", got)
	}
	if got := escapeUnit(tidyPath("/")); got != "-" {
		t.Errorf("--path /: %q", got)
	}
	if got, _ := unescapeUnit("tmp-waldi-foobar", true); got != "/tmp/waldi/foobar" {
		t.Errorf("--unescape --path: %q", got)
	}
}

// A unit's name becomes a service's: kind cut off, lower case.
func TestServiceName(t *testing.T) {
	for in, want := range map[string][2]string{
		"NetworkManager.service": {"networkmanager", ".service"},
		"bluetooth":              {"bluetooth", ".service"},
		"fstrim.timer":           {"fstrim", ".timer"},
		"getty@.service":         {"getty", ".service"},
	} {
		n, k := serviceName(in)
		if n != want[0] || k != want[1] {
			t.Errorf("%s: %s %s", in, n, k)
		}
	}
}

// systemctl's arguments: the verb, the units, and the flags that matter,
// wherever they come.
func TestParseSystemctl(t *testing.T) {
	a := parseSystemctl([]string{"--now", "enable", "--no-block", "foo.service", "-q", "bar"})
	if a.verb != "enable" || !a.now || !a.quiet || !reflect.DeepEqual(a.names, []string{"foo.service", "bar"}) {
		t.Errorf("%+v", a)
	}
	a = parseSystemctl([]string{"show", "x", "-p", "ActiveState,MainPID", "--value"})
	if !reflect.DeepEqual(a.props, []string{"ActiveState", "MainPID"}) || !a.value {
		t.Errorf("%+v", a)
	}
	if a = parseSystemctl([]string{"--user"}); a.verb != "list-units" || !a.user {
		t.Errorf("%+v", a)
	}
}

// Things that need no init answer as systemd's would.
func TestSystemctlWithoutInit(t *testing.T) {
	if c := systemctl([]string{"is-system-running", "-q"}); c != exitFailed {
		t.Errorf("is-system-running: %d", c)
	}
	if c := systemctl([]string{"daemon-reload"}); c != exitOK {
		t.Errorf("daemon-reload: %d", c)
	}
	if c := systemctl([]string{"--user", "-q", "start", "pipewire"}); c != exitOK {
		t.Errorf("--user start: %d", c)
	}
	if c := systemctl([]string{"--user", "-q", "is-active", "pipewire"}); c != exitNotRunning {
		t.Errorf("--user is-active: %d", c)
	}
	if c := systemctl([]string{"isolate", "rescue.target"}); c != exitFailed {
		t.Errorf("isolate: %d", c)
	}
}

// systemd-run's options end at the command, whose own options are left
// alone; values come as -x V, -xV, --x=V or --x V.
func TestSplitCommand(t *testing.T) {
	opts, cmd := splitCommand([]string{"--user", "--scope", "-EFOO=1", "-p", "MemoryMax=1G", "--unit=app", "firefox", "--new-window", "-p"}, runTakesValue)
	if !reflect.DeepEqual(cmd, []string{"firefox", "--new-window", "-p"}) {
		t.Errorf("command: %q", cmd)
	}
	if first(opts, "-E") != "FOO=1" || first(opts, "-p") != "MemoryMax=1G" || first(opts, "--unit") != "app" || !has(opts, "--scope") {
		t.Errorf("options: %v", opts)
	}
	_, cmd = splitCommand([]string{"--why=x", "--", "-weird"}, inhibitTakesValue)
	if !reflect.DeepEqual(cmd, []string{"-weird"}) {
		t.Errorf("after --: %q", cmd)
	}
}

// systemd-run --scope runs the command and passes on its exit status.
func TestRunScope(t *testing.T) {
	if c := systemdRun([]string{"--scope", "-q", "sh", "-c", "exit 7"}); c != 7 {
		t.Errorf("exit = %d", c)
	}
	if c := systemdInhibit([]string{"--what=idle", "--why=test", "true"}); c != 0 {
		t.Errorf("inhibit: %d", c)
	}
	if c := systemdRun([]string{"--on-calendar=daily", "true"}); c != 1 {
		t.Errorf("a timer should be refused: %d", c)
	}
}

// A machine's kind, from the firmware's names and the processor's flags.
func TestDetectVirt(t *testing.T) {
	root := t.TempDir()
	dmiDir, cpuinfoPath, rootDir = filepath.Join(root, "dmi"), filepath.Join(root, "cpuinfo"), root+"/"
	defer func() { dmiDir, cpuinfoPath, rootDir = "/sys/class/dmi/id", "/proc/cpuinfo", "/" }()
	os.MkdirAll(dmiDir, 0o755)
	write := func(p, s string) { os.MkdirAll(filepath.Dir(p), 0o755); os.WriteFile(p, []byte(s), 0o644) }

	write(filepath.Join(dmiDir, "sys_vendor"), "Framework\n")
	write(cpuinfoPath, "flags\t\t: fpu vme de pse\n")
	if k := vm(); k != "none" {
		t.Errorf("a Framework: %s", k)
	}
	write(filepath.Join(dmiDir, "sys_vendor"), "QEMU\n")
	if k := vm(); k != "qemu" {
		t.Errorf("QEMU: %s", k)
	}
	write(filepath.Join(dmiDir, "sys_vendor"), "Someone\n")
	write(cpuinfoPath, "flags\t\t: fpu hypervisor lm\n")
	if k := vm(); k != "vm-other" {
		t.Errorf("an unknown VM: %s", k)
	}
	if k := container(); k != "none" {
		t.Errorf("no container: %s", k)
	}
	write(filepath.Join(root, "run/.containerenv"), "")
	if k := container(); k != "podman" {
		t.Errorf("podman: %s", k)
	}
}

// journalctl -n gives a log's last lines.
func TestTail(t *testing.T) {
	p := filepath.Join(t.TempDir(), "x.log")
	os.WriteFile(p, []byte("one\ntwo\nthree\nfour\n"), 0o644)
	var b bytes.Buffer
	printTail(p, 2, &b)
	if b.String() != "three\nfour\n" {
		t.Errorf("%q", b.String())
	}
	b.Reset()
	printTail(p, -1, &b)
	if strings.Count(b.String(), "\n") != 4 {
		t.Errorf("all: %q", b.String())
	}
}
