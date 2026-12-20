package generation

import (
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"testing"
)

// fakeProfile serves files of a profile from a map, for WithUnits.
func fakeProfile(files map[string]string) (func(string) (string, bool), func(string) []string) {
	read := func(rel string) (string, bool) { s, ok := files[rel]; return s, ok }
	list := func(dir string) []string {
		var out []string
		for p := range files {
			if d, n := filepath.Split(p); strings.TrimSuffix(d, "/") == dir {
				out = append(out, n)
			}
		}
		return out
	}
	return read, list
}

// unitScript makes a placeholder as Render would, then the script
// WithUnits writes for it.
func unitScript(t *testing.T, unit string, files map[string]string, user string, env []string) string {
	t.Helper()
	tree := Tree{"etc/escapement/services/x": {Contents: renderUnitPlaceholder("x", unit, "config.star:9", user, "", "", nil, env), Mode: 0o755}}
	read, list := fakeProfile(files)
	return tree.WithUnits(read, list)["etc/escapement/services/x"].Contents
}

// A typical daemon's unit becomes a script lark-init can run: settings
// above, environment, folders, ExecStartPre, then exec.
func TestUnitToScript(t *testing.T) {
	unit := `[Unit]
Description=Super Graphics Daemon
After=dbus.service

[Service]
Type=dbus
BusName=org.supergfxctl.Daemon
Environment="RUST_LOG=info" IS_SERVICE=1
EnvironmentFile=-/etc/default/supergfxd
ExecStartPre=-/usr/bin/true "pre step"
ExecStart=/usr/bin/supergfxd --mode $MODE ${OPTS} "--name=%n on %i"
Restart=on-failure
RestartSec=5
StateDirectory=supergfxd
ProtectSystem=strict

[Install]
WantedBy=multi-user.target
`
	s := unitScript(t, "supergfxd.service", map[string]string{"usr/lib/systemd/system/supergfxd.service": unit}, "", []string{"MODE=hybrid"})
	for _, want := range []string{
		"# Read from /usr/lib/systemd/system/supergfxd.service.",
		"(Super Graphics Daemon)",
		"isn't applied", // ProtectSystem, noted
		"user='root'\nrestart='on-failure'\nrestart_delay='5s'",
		"export RUST_LOG='info'\nexport IS_SERVICE='1'",
		"if [ -r '/etc/default/supergfxd' ]; then set -a; . '/etc/default/supergfxd'; set +a; fi",
		"export MODE='hybrid'", // config.star's, after the unit's
		"'/usr/bin/true' 'pre step' || true",
		`exec '/usr/bin/supergfxd' '--mode' $MODE "${OPTS}" '--name=supergfxd.service on '`,
	} {
		if !strings.Contains(s, want) {
			t.Errorf("missing %q in:\n%s", want, s)
		}
	}
	// Its folder is made at boot, by tmpfiles.d.
	tree := Tree{"etc/escapement/services/x": {Contents: renderUnitPlaceholder("x", "supergfxd.service", "c:1", "", "", "", nil, nil)}}
	read, list := fakeProfile(map[string]string{"usr/lib/systemd/system/supergfxd.service": unit})
	if tf := tree.WithUnits(read, list)[unitTmpfilesPath].Contents; !strings.Contains(tf, "d /var/lib/supergfxd 0755 root - -") {
		t.Errorf("tmpfiles: %q", tf)
	}
	// It's a working shell script: sh can read it.
	p := filepath.Join(t.TempDir(), "x")
	os.WriteFile(p, []byte(s), 0o755)
	if out, err := exec.Command("sh", "-n", p).CombinedOutput(); err != nil {
		t.Errorf("sh -n: %v %s", err, out)
	}
}

// config.star's settings win over the unit's; a drop-in changes the
// unit, and an empty ExecStart= in it starts the list again.
func TestUnitDropInsAndOverrides(t *testing.T) {
	files := map[string]string{
		"usr/lib/systemd/system/d.service":               "[Service]\nUser=daemon\nExecStart=/usr/bin/d --old\nRestart=always\n",
		"usr/lib/systemd/system/d.service.d/10-new.conf": "[Service]\nExecStart=\nExecStart=/usr/bin/d --new\n",
	}
	s := unitScript(t, "d.service", files, "alice", nil)
	for _, want := range []string{"user='alice'", "restart='always'", "exec '/usr/bin/d' '--new'"} {
		if !strings.Contains(s, want) {
			t.Errorf("missing %q in:\n%s", want, s)
		}
	}
	if strings.Contains(s, "--old") {
		t.Errorf("the drop-in's empty ExecStart= didn't clear it:\n%s", s)
	}
}

// A template's instance fills %i; a oneshot runs every ExecStart in turn
// and isn't restarted.
func TestUnitTemplateAndOneshot(t *testing.T) {
	files := map[string]string{
		"usr/lib/systemd/system/setup@.service": "[Service]\nType=oneshot\nExecStart=/usr/bin/a %i\nExecStart=-/usr/bin/b\nExecStart=/usr/bin/c %I\n",
	}
	s := unitScript(t, "setup@eth0.service", files, "", nil)
	for _, want := range []string{"restart='no'", "'/usr/bin/a' 'eth0' || exit 1", "'/usr/bin/b' || true", "exec '/usr/bin/c' 'eth0'"} {
		if !strings.Contains(s, want) {
			t.Errorf("missing %q in:\n%s", want, s)
		}
	}
}

// What can't work says why when it's started: forking daemons, accounts
// made on the fly, and a unit no package has.
func TestUnitsThatCantRun(t *testing.T) {
	fork := unitScript(t, "f.service", map[string]string{"usr/lib/systemd/system/f.service": "[Service]\nType=forking\nExecStart=/usr/bin/f -d\n"}, "", nil)
	if !strings.Contains(fork, "Type=forking") || !strings.Contains(fork, "exit 1") || strings.Contains(fork, "exec ") {
		t.Errorf("forking:\n%s", fork)
	}
	dyn := unitScript(t, "y.service", map[string]string{"usr/lib/systemd/system/y.service": "[Service]\nDynamicUser=yes\nExecStart=/usr/bin/y\n"}, "", nil)
	if !strings.Contains(dyn, "DynamicUser") || !strings.Contains(dyn, "exit 1") {
		t.Errorf("DynamicUser:\n%s", dyn)
	}
	// With an account given, it runs.
	if dyn = unitScript(t, "y.service", map[string]string{"usr/lib/systemd/system/y.service": "[Service]\nDynamicUser=yes\nExecStart=/usr/bin/y\n"}, "nobody", nil); !strings.Contains(dyn, "exec '/usr/bin/y'") {
		t.Errorf("DynamicUser with user:\n%s", dyn)
	}
	missing := unitScript(t, "nope.service", nil, "", nil)
	if !strings.Contains(missing, "no package in this generation has the unit nope.service") {
		t.Errorf("missing unit:\n%s", missing)
	}
}

// Time spans and words, as systemd writes them.
func TestUnitValues(t *testing.T) {
	for in, want := range map[string]string{"5": "5s", "500ms": "500ms", "1min 30s": "1m30s", "2h": "2h", "": "1s", "soon": "1s"} {
		if got := timespan(in, "1s"); got != want {
			t.Errorf("timespan(%q) = %q, want %q", in, got, want)
		}
	}
	got := unitWords(`/bin/x "a b" 'c d' e\ f \x41`)
	if strings.Join(got, "|") != "/bin/x|a b|c d|e f|A" {
		t.Errorf("words: %q", got)
	}
}
