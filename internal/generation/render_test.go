package generation

import (
	"os"
	"path/filepath"
	"strings"
	"testing"
	"time"

	"github.com/factionparadox/EscapementLinux/internal/config"
)

var when = time.Date(2026, 12, 16, 18, 0, 0, 0, time.UTC)

const src = `
system(hostname = "engine", timezone = "Europe/London", keyboard = "gb")
user("ada", full_name = "Ada: Countess", groups = ["wheel", "audio", "printers"], password_hash = "$6$salt$hash")
packages("firefox")
service("syncthing", ["syncthing", "serve"], user = "ada", after = ["net"], env = {"STNORESTART": "1", "A": "it's"})
service("net", "iwd", restart = "always")
timer("backup", "daily", "zfs snapshot rpool/home@daily")
timer("tidy", "30 3 * * 0", ["find", "/tmp", "-mtime", "+7", "-delete"], user = "ada")
`

func render(t *testing.T, s string) Tree {
	t.Helper()
	c, err := config.LoadSource("config.star", []byte(s))
	if err != nil {
		t.Fatal(err)
	}
	tree, err := Render(c, when)
	if err != nil {
		t.Fatal(err)
	}
	return tree
}

func TestRenderedFiles(t *testing.T) {
	tree := render(t, src)
	checks := map[string][]string{
		"etc/hostname":                      {"engine\n"},
		"etc/vconsole.conf":                 {"KEYMAP=uk"},
		"etc/passwd":                        {"root:x:0:0:", "ada:x:1000:1000:Ada  Countess:/home/ada:/bin/bash"},
		"etc/group":                         {"wheel:x:10:ada", "audio:x:11:ada", "ada:x:1000:", "printers:x:2000:ada"},
		"etc/shadow":                        {"root:!:", "ada:$6$salt$hash:"},
		"etc/crontab":                       {"@daily", "30 3 * * 0", "'find' '/tmp' '-mtime' '+7' '-delete'"},
		"etc/escapement/rc.conf":            {"services='net syncthing dbus iwd networkmanager seatd'", "lid='sleep'"},
		"etc/escapement/services/syncthing": {"user='ada'", "export A='it'\\''s'", "exec 'syncthing' 'serve'", "after='net'"},
		"etc/escapement/desktop.json":       {`"compositor": "river"`, `"row_width": 5`},
	}
	for path, wants := range checks {
		f, ok := tree[path]
		if !ok {
			t.Errorf("missing %s", path)
			continue
		}
		for _, w := range wants {
			if !strings.Contains(f.Contents, w) {
				t.Errorf("%s lacks %q:\n%s", path, w, f.Contents)
			}
		}
	}
	if tree["etc/localtime"].Link != "/usr/share/zoneinfo/Europe/London" {
		t.Errorf("localtime = %+v", tree["etc/localtime"])
	}
	if tree["etc/shadow"].Mode != 0o600 || !tree["etc/shadow"].Secret {
		t.Error("shadow must be private and secret")
	}
}

// The same config must always give the same generation.
func TestRenderIsRepeatable(t *testing.T) {
	if render(t, src).Hash() != render(t, src).Hash() {
		t.Fatal("same config, different hash")
	}
	other := strings.Replace(src, `"engine"`, `"difference"`, 1)
	if render(t, src).Hash() == render(t, other).Hash() {
		t.Fatal("different config, same hash")
	}
}

func TestWriteAndReadBack(t *testing.T) {
	dir := t.TempDir()
	tree := render(t, src).WithManifest(3, 2, "2026-12-16T18:00:00Z", []string{"firefox"})
	if err := tree.Write(dir); err != nil {
		t.Fatal(err)
	}
	if fi, _ := os.Stat(filepath.Join(dir, "tmp")); fi.Mode().Perm() != 0o777 || fi.Mode()&os.ModeSticky == 0 {
		t.Errorf("tmp mode = %v", fi.Mode())
	}
	if fi, _ := os.Stat(filepath.Join(dir, "etc/shadow")); fi.Mode().Perm() != 0o600 {
		t.Errorf("shadow mode = %v", fi.Mode())
	}
	back, m, err := Read(dir)
	if err != nil {
		t.Fatal(err)
	}
	if m.Generation != 3 || m.Hash != render(t, src).Hash() {
		t.Errorf("manifest = %+v", m)
	}
	if len(Diff(back, tree)) != 0 {
		t.Errorf("read-back differs: %+v", Diff(back, tree))
	}
}

func TestDiffShowsOnlyChangedLines(t *testing.T) {
	a := render(t, src)
	b := render(t, strings.Replace(src, `"engine"`, `"difference"`, 1))
	changes := Diff(a, b)
	var hostname *Change
	for i := range changes {
		if changes[i].Path == "etc/hostname" {
			hostname = &changes[i]
		}
	}
	if hostname == nil || strings.Join(hostname.Lines, "|") != "- engine|+ difference" {
		t.Fatalf("hostname change = %+v", hostname)
	}
	if got := Summary(changes, []string{"firefox", "vesktop"}, []string{"firefox", "steam"}); got != "+steam, −vesktop, 3 files changed" {
		t.Errorf("summary = %q", got)
	}
}

func TestSecretsNeverShownInDiff(t *testing.T) {
	a := render(t, src)
	b := render(t, strings.Replace(src, "$6$salt$hash", "$6$salt$other", 1))
	for _, c := range Diff(a, b) {
		for _, l := range c.Lines {
			if strings.Contains(l, "$6$") {
				t.Fatalf("a hash appeared in the diff: %s", l)
			}
		}
	}
}

func TestManifestRefusesEscapingPaths(t *testing.T) {
	dir := t.TempDir()
	os.MkdirAll(filepath.Join(dir, "etc/escapement"), 0o755)
	os.WriteFile(filepath.Join(dir, ManifestPath), []byte(`{"files":{"../../etc/passwd":{"mode":420}}}`), 0o644)
	if _, _, err := Read(dir); err == nil || !strings.Contains(err.Error(), "unsafe") {
		t.Fatalf("expected unsafe path error, got %v", err)
	}
}

func TestInitIsLinked(t *testing.T) {
	tree := render(t, src)
	for _, name := range []string{"init", "reboot", "poweroff", "halt"} {
		if tree["sbin/"+name].Link != InitPath {
			t.Errorf("sbin/%s = %+v", name, tree["sbin/"+name])
		}
	}
}
