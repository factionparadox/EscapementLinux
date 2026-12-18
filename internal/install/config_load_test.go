package install_test

import (
	"os"
	"path/filepath"
	"regexp"
	"strings"
	"testing"
	"time"

	"github.com/factionparadox/EscapementLinux/internal/config"
	"github.com/factionparadox/EscapementLinux/internal/install"
	"github.com/factionparadox/EscapementLinux/internal/recipe"
)

// The config the installer writes for a Framework, beside Windows, on
// Wi-Fi, must be one wind reads, with the hardware's packages in it.
func TestConfigWithHardwareLoads(t *testing.T) {
	c := install.Choices{Username: "ada", Password: "pw", Hostname: "engine", Disk: install.Disk{Path: "/dev/vda"}}
	c.Hardware = install.Hardware{Machine: "Framework Laptop 13 Pro", Packages: []install.HardwarePackage{
		{Name: "intel-ucode", Why: "Intel processor: microcode updates"},
		{Name: "fprintd", Why: "Framework: fingerprint reader"},
		{Name: "iio-sensor-proxy", Why: "Framework: light sensor", Later: true}}}
	c.Locale = "fr_FR.UTF-8"
	src := install.RenderConfig(c, time.Date(2026, 12, 17, 0, 0, 0, 0, time.UTC))
	path := filepath.Join(t.TempDir(), "config.star")
	os.WriteFile(path, []byte(src), 0o644)
	cfg, err := config.Load(path)
	if err != nil {
		t.Fatalf("%v\n%s", err, src)
	}
	if cfg.System.Locale != "fr_FR.UTF-8" || strings.Join(cfg.Packages, " ") != "intel-ucode fprintd" {
		t.Errorf("locale %q, packages %v", cfg.System.Locale, cfg.Packages)
	}
	// What the stick lacks is there to add later, commented out.
	if !strings.Contains(src, `#     "iio-sensor-proxy",`) {
		t.Errorf("the package for later isn't written commented out:\n%s", src)
	}
}

// Every package hardware detection can add must ride along on the live
// image (live/config.star's carry list), or installing on that machine
// would need the network. hardware.go's add("name", …) calls are the list.
func TestLiveImageCarriesHardwarePackages(t *testing.T) {
	cfg, err := config.Load("../../live/config.star")
	if err != nil {
		t.Fatal(err)
	}
	carried := map[string]bool{}
	for _, n := range cfg.Carry {
		carried[n] = true
	}
	src, err := os.ReadFile("hardware.go")
	if err != nil {
		t.Fatal(err)
	}
	found := 0
	for _, m := range regexp.MustCompile(`add\("([a-z0-9-]+)"`).FindAllStringSubmatch(string(src), -1) {
		found++
		if !carried[m[1]] {
			t.Errorf("hardware.go can add %s, but live/config.star doesn't carry it", m[1])
		}
	}
	if found == 0 {
		t.Fatal("found no add(\"…\") calls in hardware.go")
	}
}

// The installed system's config must resolve against the recipes that
// ship: every package it comes to, essentials and the hardware's, has a
// recipe, and every package the live image carries does too. (A name
// renamed or dropped upstream would otherwise only show at install time.)
func TestInstalledConfigResolves(t *testing.T) {
	set, err := recipe.LoadDirs("../../recipes")
	if err != nil {
		t.Fatal(err)
	}
	c := install.Choices{Username: "ada", Password: "pw", Hostname: "engine", Disk: install.Disk{Path: "/dev/vda"},
		Companion: true, CompanionModel: "companion-8b"}
	c.Hardware = install.Hardware{Machine: "Framework Laptop 13 Pro", Packages: []install.HardwarePackage{
		{Name: "amd-ucode", Why: "microcode"}, {Name: "fprintd", Why: "fingerprint reader"}}}
	src := install.RenderConfig(c, time.Date(2026, 12, 18, 0, 0, 0, 0, time.UTC))
	path := filepath.Join(t.TempDir(), "config.star")
	os.WriteFile(path, []byte(src), 0o644)
	cfg, err := config.Load(path)
	if err != nil {
		t.Fatalf("%v\n%s", err, src)
	}
	wanted := append([]string{}, cfg.Packages...)
	if cfg.Companion.Enable && cfg.Companion.Model != "" {
		wanted = append(wanted, cfg.Companion.Model)
	}
	if _, err := set.ResolveWith(wanted, cfg.UseFor); err != nil {
		t.Fatalf("the installed config doesn't resolve: %v", err)
	}
	live, err := config.Load("../../live/config.star")
	if err != nil {
		t.Fatal(err)
	}
	if _, err := set.ResolveWith(append(live.Packages, live.Carry...), live.UseFor); err != nil {
		t.Fatalf("the live image doesn't resolve: %v", err)
	}
}

// A voice not on the stick, chosen offline, waits in config.star: the
// stick's voice is installed, and the chosen one is written in for later.
func TestVoiceForLater(t *testing.T) {
	dir := t.TempDir()
	os.WriteFile(filepath.Join(dir, "companion-3b.gguf"), []byte("x"), 0o644)
	install.StickModels = dir
	if got := install.DefaultVoice(31); got != "companion-3b" {
		t.Fatalf("default voice with 3B on the stick = %q", got)
	}
	c := install.Choices{Username: "ada", Password: "pw", Hostname: "engine",
		Companion: true, CompanionModel: "companion-3b", CompanionLater: "companion-8b",
		DesktopLine: `desktop(look = look(mode = "dark"))`}
	src := install.RenderConfig(c, time.Date(2026, 12, 18, 0, 0, 0, 0, time.UTC))
	path := filepath.Join(t.TempDir(), "config.star")
	os.WriteFile(path, []byte(src), 0o644)
	cfg, err := config.Load(path)
	if err != nil {
		t.Fatalf("%v\n%s", err, src)
	}
	if cfg.Companion.Model != "companion-3b" || !strings.Contains(src, `change the model to "companion-8b"`) {
		t.Errorf("voice %q:\n%s", cfg.Companion.Model, src)
	}
	if cfg.Desktop.Look.Mode != "dark" || !strings.Contains(src, "# Written by you in the installer.") {
		t.Errorf("their desktop line wasn't used:\n%s", src)
	}
}
