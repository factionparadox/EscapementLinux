package config

import (
	"strings"
	"testing"
	"time"

	"github.com/factionparadox/EscapementLinux/internal/install"
)

// installerConfig is exactly what the installer writes, so these tests
// prove wind can read the installer's output.
func installerConfig(t *testing.T) []byte {
	t.Helper()
	return []byte(install.RenderConfig(install.Choices{
		Disk:           install.Disk{Path: "/dev/nvme0n1"},
		Encrypt:        true,
		Passphrase:     "correct horse",
		FullName:       "Ada Lovelace",
		Username:       "ada",
		Password:       "hunter22",
		Hostname:       "engine",
		Timezone:       "Europe/London",
		Keyboard:       "gb",
		Companion:      true,
		CompanionModel: "companion-8b",
		SwapGB:         32,
	}, time.Date(2026, 12, 16, 0, 0, 0, 0, time.UTC)))
}

func TestReadsInstallerOutput(t *testing.T) {
	c, err := LoadSource("config.star", installerConfig(t))
	if err != nil {
		t.Fatal(err)
	}
	if c.System.Hostname != "engine" || c.System.Timezone != "Europe/London" || c.System.Keyboard != "gb" {
		t.Errorf("system = %+v", c.System)
	}
	if len(c.Users) != 1 || c.Users[0].Name != "ada" || c.Users[0].UID != 1000 || !strings.HasPrefix(c.Users[0].PasswordHash, "$6$") {
		t.Errorf("users = %+v", c.Users)
	}
	if !c.Storage.Encrypted || c.Storage.Swap != "32G" {
		t.Errorf("storage = %+v", c.Storage)
	}
	if c.Companion.Model != "companion-8b" || !c.Companion.Enable {
		t.Errorf("companion = %+v", c.Companion)
	}
	if c.Desktop.Plane.RowWidth != 5 || c.Desktop.Plane.Gap != 40 || c.Desktop.Look.Accent != "#E2231A" {
		t.Errorf("desktop = %+v", c.Desktop)
	}
}

const minimal = `
system(hostname = "engine")
user("ada", password_hash = "!")
`

func TestDefaultsFillGaps(t *testing.T) {
	c, err := LoadSource("config.star", []byte(minimal))
	if err != nil {
		t.Fatal(err)
	}
	if c.Power.Lid != "sleep" || c.Desktop.Compositor != "river" || c.Companion.Load != "on_demand" || c.Users[0].Shell != "/bin/bash" {
		t.Errorf("defaults not applied: %+v", c)
	}
}

func TestServicesTimersPackages(t *testing.T) {
	src := minimal + `
packages(["firefox", "vesktop"])
packages("firefox", "steam")
service("syncthing", ["syncthing", "serve", "--no-browser"], user = "ada", after = ["network"])
service("network", "iwd", restart = "always")
timer("backup", "daily", "zfs snapshot rpool/home@daily")
`
	c, err := LoadSource("config.star", []byte(src))
	if err != nil {
		t.Fatal(err)
	}
	if strings.Join(c.Packages, ",") != "firefox,vesktop,steam" {
		t.Errorf("packages = %v", c.Packages)
	}
	order, _ := ServiceOrder(c.Services)
	if order[0].Name != "network" || order[1].Name != "syncthing" {
		t.Errorf("order = %v, %v", order[0].Name, order[1].Name)
	}
	if strings.Join(c.Services[0].Command, "|") != "syncthing|serve|--no-browser" {
		t.Errorf("command = %v", c.Services[0].Command)
	}
	if c.Timers[0].Command[0] != "zfs" {
		t.Errorf("timer = %+v", c.Timers[0])
	}
}

// Every mistake should come back with the line it's on.
func TestErrorsNameTheLine(t *testing.T) {
	cases := []struct{ src, want string }{
		{minimal + "system(hostname = \"again\")\n", "config.star:4: system() was already called at config.star:2"},
		{minimal + "user(\"ada\", password_hash = \"!\")\n", "user \"ada\" is already declared"},
		{"system(hostname = \"engine\")\nuser(\"ada\", password_hash = \"hunter22\")\n", "not a plain password"},
		{"system(hostname = \"engine\")\nuser(\"ada\")\n", "no password_hash"},
		{minimal + "power(lid = \"explode\")\n", "lid must be"},
		{minimal + "servce(\"x\", \"y\")\n", "config.star:4:1: undefined: servce"},
		{minimal + "service(\"a\", \"a\", after = [\"b\"])\nservice(\"b\", \"b\", after = [\"a\"])\n", "loop"},
		{minimal + "service(\"a\", \"a\", after = [\"ghost\"])\n", "\"ghost\", which isn't declared"},
		{minimal + "timer(\"t\", \"every tuesday\", \"x\")\n", "five cron fields"},
		{minimal + "desktop(look = look(mode = \"beige\"))\n", "mode must be"},
		{minimal + "desktop(look = look(wallpaper = \"clouds\"))\n", "wallpaper is \"movement\""},
		{minimal + "service(\"x\")\n", "what does it run?"},
		{minimal + "service(\"x\", command = \"x\", unit = \"x.service\")\n", "not both"},
		{minimal + "service(\"x\", unit = \"x.timer\")\n", "a service's file name"},
		{minimal + "desktop(look = look(wallpaper = \"~/notes.txt\"))\n", "PNG or JPEG"},
		{"user(\"ada\", password_hash = \"!\")\n", "system() is never called"},
		{"system(hostname = \"engine\")\n", "nobody would be able to log in"},
		{minimal + "companion(model = 5)\n", "model must be a package name or None"},
	}
	for _, tc := range cases {
		_, err := LoadSource("config.star", []byte(tc.src))
		if err == nil || !strings.Contains(err.Error(), tc.want) {
			t.Errorf("want error containing %q, got %v\nfor:\n%s", tc.want, err, tc.src)
		}
	}
}

func TestExplicitUIDsAreRespected(t *testing.T) {
	src := `
system(hostname = "engine")
user("ada", password_hash = "!", uid = 1000)
user("bob", password_hash = "!")
user("cat", password_hash = "!", uid = 1001)
`
	c, err := LoadSource("config.star", []byte(src))
	if err != nil {
		t.Fatal(err)
	}
	if c.Users[1].UID != 1002 {
		t.Errorf("bob got uid %d, want 1002 (1000 and 1001 are taken)", c.Users[1].UID)
	}
}

// use() turns flags on for everything or one package, and "-x" turns one
// off again for that package.
func TestUseFlags(t *testing.T) {
	cfg, err := LoadSource("config.star", []byte(minimal+`
use("nls", "wayland")
use("vulkan", package = "mesa")
use("-nls", package = "glibc")
`))
	if err != nil {
		t.Fatal(err)
	}
	for pkg, want := range map[string]string{
		"mesa":  "nls wayland vulkan",
		"glibc": "wayland",
		"zstd":  "nls wayland",
	} {
		if got := strings.Join(cfg.UseFor(pkg), " "); got != want {
			t.Errorf("%s: got %q, want %q", pkg, got, want)
		}
	}
}

// Networking is on unless network() turns it off, and a service of the
// same name in the config replaces the built-in one.
func TestNetworkServices(t *testing.T) {
	cfg, err := LoadSource("config.star", []byte(minimal+`
service("dhcpcd", command = ["/usr/bin/dhcpcd", "-B", "eth0"])
`))
	if err != nil {
		t.Fatal(err)
	}
	names := map[string][]string{}
	for _, s := range cfg.Services {
		names[s.Name] = s.Command
	}
	if names["iwd"] == nil || names["dbus"] == nil {
		t.Errorf("Wi-Fi services missing: %v", names)
	}
	if got := strings.Join(names["dhcpcd"], " "); got != "/usr/bin/dhcpcd -B eth0" {
		t.Errorf("config's own dhcpcd was replaced: %s", got)
	}
	off, err := LoadSource("config.star", []byte(minimal+"network(wifi = False, wired = False)\n"))
	if err != nil {
		t.Fatal(err)
	}
	for _, s := range off.Services {
		if s.Name != "seatd" { // the desktop's, not the network's
			t.Errorf("networking off still has %s", s.Name)
		}
	}
}

// Every desktop gets seatd, the live image's included: it starts into
// Titanium too.
func TestDesktopServices(t *testing.T) {
	for _, tc := range []struct {
		src  string
		want bool
	}{{minimal, true}, {`system(hostname = "escapement", live = True)` + "\n", true}} {
		c, err := LoadSource("config.star", []byte(tc.src))
		if err != nil {
			t.Fatal(err)
		}
		got := false
		for _, s := range c.Services {
			got = got || s.Name == "seatd"
		}
		if got != tc.want {
			t.Errorf("%q: seatd %v, want %v", tc.src, got, tc.want)
		}
	}
}

func TestDesktopScale(t *testing.T) {
	for src, want := range map[string]float64{
		`desktop(scale = 1.5)`: 1.5, `desktop(scale = 2)`: 2, `desktop(scale = "auto")`: 0, `desktop()`: 0,
	} {
		c, err := LoadSource("config.star", []byte(minimal+src+"\n"))
		if err != nil {
			t.Fatalf("%s: %v", src, err)
		}
		if c.Desktop.Scale != want {
			t.Errorf("%s: scale %g", src, c.Desktop.Scale)
		}
	}
	if _, err := LoadSource("config.star", []byte(minimal+"desktop(scale = 9)\n")); err == nil {
		t.Error("scale 9 was accepted")
	}
}

// A service made from a package's unit keeps restart unset, for the
// unit's own to fill in; one with a command gets the usual defaults.
func TestServiceFromUnit(t *testing.T) {
	c, err := LoadSource("config.star", []byte(minimal+"service(\"gfx\", unit = \"supergfxd.service\")\nservice(\"y\", command = \"y\")\n"))
	if err != nil {
		t.Fatal(err)
	}
	if err := c.Check(); err != nil {
		t.Fatal(err)
	}
	gfx, y := c.Services[0], c.Services[1]
	if gfx.Unit != "supergfxd.service" || gfx.Restart != "" || len(gfx.Command) != 0 {
		t.Errorf("unit service: %+v", gfx)
	}
	if y.Restart != RestartOnFailure || y.RestartDelay != "1s" {
		t.Errorf("command service: %+v", y)
	}
}
