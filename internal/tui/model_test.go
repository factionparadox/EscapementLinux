package tui

import (
	"bytes"
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"regexp"
	"strings"
	"testing"
	"time"

	tea "github.com/charmbracelet/bubbletea"

	"github.com/factionparadox/EscapementLinux/internal/install"
)

var ansi = regexp.MustCompile(`\x1b\[[0-9;]*[a-zA-Z]`)

func plain(s string) string { return ansi.ReplaceAllString(s, "") }

func press(m Model, keys ...string) Model {
	for _, k := range keys {
		var msg tea.KeyMsg
		switch k {
		case "enter":
			msg = tea.KeyMsg{Type: tea.KeyEnter}
		case "esc":
			msg = tea.KeyMsg{Type: tea.KeyEsc}
		case "tab":
			msg = tea.KeyMsg{Type: tea.KeyTab}
		case "up":
			msg = tea.KeyMsg{Type: tea.KeyUp}
		case "down":
			msg = tea.KeyMsg{Type: tea.KeyDown}
		default:
			msg = tea.KeyMsg{Type: tea.KeyRunes, Runes: []rune(k)}
		}
		nm, _ := m.Update(msg)
		m = nm.(Model)
	}
	return m
}

// applied records the keyboard layouts the installer set on the "live"
// system, so tests can check it happens as soon as one is chosen.
var applied []string

func newTest(log *bytes.Buffer) Model {
	applied = nil
	m := New(Options{
		Disks: []install.Disk{
			{Path: "/dev/nvme0n1", Model: "WD SN850X", Size: 1_000_204_886_016, Systems: 1, Table: "gpt",
				Parts: []install.Part{
					{Path: "/dev/nvme0n1p1", Size: 104_857_600, FSType: "vfat", Label: "SYSTEM"},
					{Path: "/dev/nvme0n1p3", Size: 400_000_000_000, FSType: "ntfs", Label: "Windows"},
				},
				FreeBytes: 600_000_000_000, NextNumbers: [3]int{4, 5, 6}},
			{Path: "/dev/sdb", Model: "Samsung T7", Size: 500_107_862_016, Removable: true},
		},
		DryRun:   true,
		RAMGB:    31,
		Log:      log,
		LogFile:  filepath.Join(os.TempDir(), "escapement-install-test.log"),
		Now:      func() time.Time { return time.Date(2026, 12, 16, 18, 0, 0, 0, time.UTC) },
		Firmware: install.Firmware{UEFI: true},
		Hardware: install.Hardware{Machine: "Framework Laptop 13 Pro", Parts: []string{"Intel processor"},
			Packages: []install.HardwarePackage{{Name: "intel-ucode", Why: "microcode"}}},
		Languages:     []install.Option{{Value: "en_GB.UTF-8", Label: "English, Britain"}, {Value: "fr_FR.UTF-8", Label: "French, France"}},
		Timezones:     []install.Option{{Value: "UTC", Label: "UTC"}, {Value: "Europe/London", Label: "Europe / London"}},
		Keyboards:     []install.Option{{Value: "gb", Label: "English (UK)"}, {Value: "us", Label: "English (US)"}, {Value: "fr", Label: "French"}},
		ApplyKeyboard: func(l string) error { applied = append(applied, l); return nil },
		Online:        func() bool { return false },
		WifiDevice:    "wlan0",
		Scan: func(string) ([]install.Network, error) {
			return []install.Network{{SSID: "Home", Security: "psk", Signal: 4}, {SSID: "Cafe", Security: "open", Signal: 2}}, nil
		},
		Connect: func(string, install.Network, string) error { return nil },
	})
	// The size of the live image's installer window (1280×800 in Crystal
	// at 13 pt), so the tests see what a real screen would.
	nm, _ := m.Update(tea.WindowSizeMsg{Width: 110, Height: 30})
	return nm.(Model)
}

// update feeds a message straight in (a background job's result).
func update(m Model, msg tea.Msg) Model {
	nm, _ := m.Update(msg)
	return nm.(Model)
}

// snap saves a screen to testdata so it can be looked at by eye.
func snap(t *testing.T, name string, m Model) string {
	t.Helper()
	v := plain(m.View())
	// Every page fits the window; one that doesn't pushes the header off
	// the top of the screen.
	if h := strings.Count(strings.TrimRight(v, "\n"), "\n") + 1; m.h > 0 && h > m.h {
		t.Errorf("%s is %d lines, taller than the %d-line window", name, h, m.h)
	}
	_ = os.MkdirAll("testdata", 0o755)
	_ = os.WriteFile(filepath.Join("testdata", name+".txt"), []byte(v), 0o644)
	return v
}

func TestWholeWalkthrough(t *testing.T) {
	var log bytes.Buffer
	m := newTest(&log)
	t.Setenv("LANG", "en_GB.UTF-8")

	v := snap(t, "1-welcome", m)
	if !strings.Contains(v, "Welcome to Escapement.") || !strings.Contains(v, "dry run · step 1 of 12") {
		t.Fatalf("welcome:\n%s", v)
	}

	// Language: British English is already chosen; the time zone list is
	// searched; the keyboard is searched for "french", then changed back.
	m = press(m, "enter")
	v = snap(t, "2-language", m)
	if m.screen != scRegion || !strings.Contains(v, "English, Britain") {
		t.Fatalf("language:\n%s", v)
	}
	m = press(m, "enter")
	m = press(m, "lon", "enter")
	if m.region[1].value() != "Europe/London" {
		t.Fatalf("time zone = %q", m.region[1].value())
	}
	m = press(m, "uk")
	v = snap(t, "2b-keyboard", m)
	m = press(m, "enter")
	if m.screen != scNetwork || m.c.Keyboard != "gb" || m.c.Locale != "en_GB.UTF-8" || m.c.Timezone != "Europe/London" {
		t.Fatalf("after language: screen %d, %q %q %q", m.screen, m.c.Locale, m.c.Timezone, m.c.Keyboard)
	}

	// Network: looking, then the list, then Home's passphrase.
	if m.net != netScanning {
		t.Fatalf("net state %d", m.net)
	}
	m = update(m, scanMsg{nets: []install.Network{{SSID: "Home", Security: "psk", Signal: 4}, {SSID: "Cafe", Security: "open", Signal: 2}}})
	v = snap(t, "3-network", m)
	if !strings.Contains(v, "Home") || !strings.Contains(v, "passphrase") {
		t.Fatalf("network:\n%s", v)
	}
	m = press(m, "enter", "short", "enter")
	if !strings.Contains(m.err, "at least 8") {
		t.Fatalf("short Wi-Fi passphrase not refused: %q", m.err)
	}
	m.netPass.SetValue("wifi-secret-99")
	m = press(m, "enter")
	m = update(m, joinMsg{})
	v = snap(t, "3b-network-joined", m)
	if m.net != netOnline || m.c.Wifi == nil || !strings.Contains(v, "Wi-Fi: Home") {
		t.Fatalf("joined:\n%s", v)
	}

	// Disk: Windows is shown, then "beside" is chosen.
	m = press(m, "enter")
	v = snap(t, "4-disk", m)
	for _, want := range []string{"nvme0n1", "Windows (NTFS) · Windows", "600 GB not in any partition", "31 GB swap"} {
		if !strings.Contains(v, want) {
			t.Fatalf("disk missing %q:\n%s", want, v)
		}
	}
	m = press(m, "s")
	if !strings.Contains(plain(m.View()), "4 GB swap, no hibernation") {
		t.Fatal("s didn't change the swap size")
	}
	m = press(m, "s", "enter")
	v = snap(t, "4b-disk-mode", m)
	if !m.askMode || !strings.Contains(v, "Use the 600 GB free") || !strings.Contains(v, "Choose which partitions") {
		t.Fatalf("mode question:\n%s", v)
	}
	m = press(m, "b")
	v = snap(t, "4c-disk-confirm", m)
	if !strings.Contains(v, "Use the 600 GB free on nvme0n1, keeping what's there?") {
		t.Fatalf("confirm:\n%s", v)
	}
	// "n" backs out of the prompt without moving on.
	m = press(m, "n")
	if m.screen != scDisk || m.confirmErase {
		t.Fatal("n should cancel the prompt")
	}
	m = press(m, "enter", "b", "y")
	if m.screen != scEncryption || m.c.Disk.Path != "/dev/nvme0n1" || !m.c.Alongside || m.c.SwapGB != 31 {
		t.Fatalf("after y: screen %d disk %q alongside %v swap %d", m.screen, m.c.Disk.Path, m.c.Alongside, m.c.SwapGB)
	}
	snap(t, "5-encryption", m)

	m = press(m, "y")
	m = press(m, "short", "enter", "short", "enter")
	if !strings.Contains(plain(m.View()), "at least 8 characters") {
		t.Fatal("short passphrase not refused")
	}
	m.pass[0].SetValue("")
	m.pass[1].SetValue("")
	m.passIdx = 0
	m = press(m, "correct horse", "enter", "correct horse", "enter")
	if m.screen != scYou {
		t.Fatalf("passphrase not accepted: %s", m.err)
	}

	m = press(m, "Ada Lovelace")
	if m.you[fUsername].Value() != "ada" {
		t.Fatalf("user name suggestion = %q", m.you[fUsername].Value())
	}
	m = press(m, "tab", "tab", "engine", "tab", "hunter22", "tab", "hunter2X")
	m = press(m, "enter")
	if !strings.Contains(m.err, "don't match") {
		t.Fatalf("mismatched passwords not caught: %q", m.err)
	}
	m.you[fPassword2].SetValue("hunter22")
	m.youIdx = nYouFields - 1
	snap(t, "6-you", m)
	m = press(m, "enter")
	if m.screen != scCompanion {
		t.Fatalf("you screen didn't advance: %s", m.err)
	}

	v = snap(t, "7-companion", m)
	if !strings.Contains(v, "›  Companion · Full voice (8B)") {
		t.Fatalf("8B should be preselected on 31 GB:\n%s", v)
	}
	m = press(m, "enter")
	v = snap(t, "7b-your-config", m)
	for _, want := range []string{"Your config.star", `system(hostname = "engine"`, `user("ada"`, `"intel-ucode"`,
		`companion(enable = True, model = "companion-8b")`, "doas wind switch"} {
		if !strings.Contains(v, want) {
			t.Fatalf("config page missing %q:\n%s", want, v)
		}
	}
	m = press(m, "enter")
	if m.screen != scHaveAGo {
		t.Fatal("enter on the config page didn't go to Have a go")
	}
	// A mistake first: a missing quote, explained, and nothing changed.
	m.goTry.input.SetValue(`desktop(look = look(mode = dark))`)
	m = press(m, "enter")
	v = snap(t, "7c-have-a-go-wrong", m)
	if m.goTry.ok || !strings.Contains(v, "Not quite.") || !strings.Contains(v, "missing quote") {
		t.Fatalf("a mistake wasn't explained:\n%s", v)
	}
	m = press(m, "enter")
	if m.screen != scHaveAGo {
		t.Fatal("went on with a wrong line")
	}
	// Then right: checked, praised, and on the second Enter, kept.
	m.goTry.input.SetValue(`desktop(look = look(mode = "dark"))`)
	m = press(m, "enter")
	v = snap(t, "7d-have-a-go-right", m)
	if !m.goTry.ok || !strings.Contains(v, "start dark") {
		t.Fatalf("a right line wasn't recognised:\n%s", v)
	}
	m = press(m, "enter")
	if m.c.DesktopLine != `desktop(look = look(mode = "dark"))` {
		t.Fatalf("their line wasn't kept: %q", m.c.DesktopLine)
	}

	// A little Go: read, then changed and run.
	v = snap(t, "7e-a-little-go", m)
	if m.screen != scGoLesson || !strings.Contains(v, "func dimTarget(cur, max int) (to int, ok bool) {") || !strings.Contains(v, "// a third of now") {
		t.Fatalf("the Go lesson:\n%s", v)
	}
	m = press(m, "enter")
	m.goLesson.input.SetValue("to = cur / 2.5")
	m = press(m, "enter")
	v = snap(t, "7f-go-wrong", m)
	if !strings.Contains(v, "truncated to int") || !strings.Contains(v, "two fifths") {
		t.Fatalf("Go's complaint wasn't shown:\n%s", v)
	}
	m.goLesson.input.SetValue("to = cur / 2")
	m = press(m, "enter")
	v = snap(t, "7g-go-right", m)
	if !strings.Contains(v, "It runs.") || !strings.Contains(v, "dims to 50") || !strings.Contains(v, "Titanium's: 33") {
		t.Fatalf("the run wasn't shown:\n%s", v)
	}
	m = press(m, "enter")
	v = snap(t, "8-summary", m)
	for _, want := range []string{"nvme0n1 · WD SN850X · 600 GB free used, the rest kept", "Ada Lovelace (ada)", "engine",
		"English, Britain", "Europe/London · English (UK)", "Wi-Fi: Home, remembered", "Framework Laptop 13 Pro · Intel processor",
		"intel-ucode", "Full voice (8B)", "Install Escapement now?"} {
		if !strings.Contains(v, want) {
			t.Fatalf("summary missing %q:\n%s", want, v)
		}
	}

	m = press(m, "y")
	if m.screen != scInstalling {
		t.Fatalf("install didn't start: %s", m.err)
	}
	snap(t, "9-installing", m)
	m = press(m, "l")
	if !m.showLog {
		t.Fatal("l didn't show the log")
	}
	// A long log and a failure: the page still fits, header and all, with
	// the error and the log's end on it.
	var long strings.Builder
	for i := 0; i < 60; i++ {
		fmt.Fprintf(&long, "Downloading https://mirrors.example.org/artix/repos/system/os/x86_64/package-%d.pkg.tar.zst\n", i)
	}
	os.WriteFile(m.opt.LogFile, []byte(long.String()), 0o600)
	snap(t, "9b-installing-log", m)
	failed := update(m, stepMsg{i: m.cur, err: errors.New(`wind: amd-ucode: Get "https://mirrors.example.org/…": dial tcp: lookup mirrors.example.org: no such host`)})
	if v := snap(t, "9c-failed", failed); !strings.Contains(v, "That step didn't work.") || !strings.Contains(v, "ESCAPEMENT") || !strings.Contains(v, "Downloading https:") {
		t.Fatalf("failure page:\n%s", v)
	}
	m = press(m, "l")
	for m.screen == scInstalling {
		nm, _ := m.Update(m.runStep(m.cur)())
		m = nm.(Model)
	}
	v = snap(t, "10-done", m)
	if m.screen != scDone || !strings.Contains(v, "Dry run finished. Nothing was changed.") {
		t.Fatalf("end:\n%s", v)
	}
	for _, secret := range []string{"correct horse", "hunter22", "wifi-secret-99"} {
		if strings.Contains(log.String(), secret) {
			t.Fatalf("a secret reached the log: %q", secret)
		}
	}
	for _, want := range []string{"zpool create", "-n4:0:+512M", "--part 4", "/var/lib/NetworkManager/system-connections/Home.nmconnection (passphrase"} {
		if !strings.Contains(log.String(), want) {
			t.Fatalf("log is missing %q", want)
		}
	}
	if strings.Contains(log.String(), "wipefs") {
		t.Fatal("an install beside Windows wiped the disk")
	}
}

// Without UEFI there's nothing to install for: the welcome page explains
// and goes no further.
func TestLegacyBIOSStops(t *testing.T) {
	m := New(Options{Firmware: install.Firmware{UEFI: false}})
	m = press(m, "enter")
	if m.screen != scWelcome || !strings.Contains(plain(m.View()), "legacy (BIOS) mode") {
		t.Fatal("legacy BIOS should stop at the welcome page")
	}
}

// Secure Boot on: a warning, but the install can go ahead.
func TestSecureBootWarns(t *testing.T) {
	m := New(Options{Firmware: install.Firmware{UEFI: true, SecureBoot: true}})
	if !strings.Contains(plain(m.View()), "Secure Boot is on") {
		t.Fatal("no Secure Boot warning")
	}
	if m = press(m, "enter"); m.screen != scRegion {
		t.Fatal("Secure Boot shouldn't block the install")
	}
}

// Choosing a keyboard sets it on the live system there and then.
func TestKeyboardAppliedLive(t *testing.T) {
	var log bytes.Buffer
	m := newTest(&log)
	m.opt.DryRun = false
	m = press(m, "enter", "enter", "enter", "fr", "enter")
	if len(applied) != 1 || applied[0] != "fr" {
		t.Fatalf("applied = %v", applied)
	}
}

func TestEscGoesBack(t *testing.T) {
	var log bytes.Buffer
	m := newTest(&log)
	m.opt.Online = func() bool { return true }
	m = press(m, "enter", "enter", "enter", "enter", "enter", "enter", "e", "y")
	if m.screen != scEncryption {
		t.Fatalf("setup: screen %d %s", m.screen, m.err)
	}
	m = press(m, "esc")
	if m.screen != scDisk {
		t.Fatalf("esc from encryption went to %d", m.screen)
	}
}

func TestNoDisks(t *testing.T) {
	m := New(Options{DryRun: true})
	m.screen = scDisk
	m = press(m, "enter")
	if m.screen != scDisk || m.confirmErase {
		t.Fatal("enter with no disks should do nothing")
	}
	if !strings.Contains(plain(m.View()), "No suitable disk found") {
		t.Fatal("no-disk message missing")
	}
}

// The keyboard list starts on the layout for the language's country.
func TestDefaultKeyboard(t *testing.T) {
	t.Setenv("XKB_DEFAULT_LAYOUT", "")
	opts := []install.Option{{Value: "gb"}, {Value: "us"}, {Value: "fr"}}
	for lang, want := range map[string]string{"en_GB.UTF-8": "gb", "fr_FR.UTF-8": "fr", "ja_JP.UTF-8": "us", "C": "us"} {
		if got := defaultKeyboard(lang, opts); got != want {
			t.Errorf("%s: got %s, want %s", lang, got, want)
		}
	}
}

// Choosing partitions on a disk with no free space, like the Framework's:
// each list in turn, esc stepping back one list, and the confirmation
// showing what happens to every partition before y.
func TestChoosePartitions(t *testing.T) {
	var log bytes.Buffer
	m := newTest(&log)
	m.opt.Disks = []install.Disk{{Path: "/dev/nvme0n1", Model: "WD_BLACK SN7100 2TB", Size: 2000e9, Systems: 2, Table: "gpt",
		Parts: []install.Part{
			{Path: "/dev/nvme0n1p1", Num: 1, Size: 1e9, FSType: "vfat", ESP: true},
			{Path: "/dev/nvme0n1p2", Num: 2, Size: 217e9, FSType: "btrfs", Label: "DreamOS"},
			{Path: "/dev/nvme0n1p3", Num: 3, Size: 1700e9, FSType: "btrfs", Label: "armatos-home"},
			{Path: "/dev/nvme0n1p4", Num: 4, Size: 34e9, FSType: "swap", UUID: "1111-2222"},
		}}}
	m.screen = scDisk
	m = press(m, "enter")
	v := snap(t, "4p-disk-mode", m)
	if !m.askMode || strings.Contains(v, "free, keeping") || !strings.Contains(v, "Choose which partitions") {
		t.Fatalf("mode question:\n%s", v)
	}
	m = press(m, "p")
	if m.pickStage != pickPool {
		t.Fatal("p didn't start choosing")
	}
	// The EFI partition is far too small for Escapement.
	m = press(m, "enter")
	if m.pickStage != pickPool || !strings.Contains(plain(m.View()), "too small for Escapement") {
		t.Fatalf("small partition accepted:\n%s", plain(m.View()))
	}
	m = press(m, "down", "down", "enter") // p3
	v = snap(t, "4q-disk-boot", m)
	if m.pickStage != pickBoot || m.pick.Pool.Num != 3 || !strings.Contains(v, "shared, nothing removed") {
		t.Fatalf("boot list:\n%s", v)
	}
	// esc goes back one list, and forward again keeps working.
	m = press(m, "esc")
	if m.pickStage != pickPool {
		t.Fatal("esc didn't go back a list")
	}
	m = press(m, "down", "down", "enter", "enter") // p3, then the EFI partition it starts on
	if m.pickStage != pickSwap || m.pick.Boot.Num != 1 {
		t.Fatalf("stage %d boot %+v", m.pickStage, m.pick.Boot)
	}
	v = snap(t, "4r-disk-swap", m)
	if !strings.Contains(v, "No swap") || strings.Contains(v, "armatos-home") {
		t.Fatalf("swap list:\n%s", v)
	}
	m = press(m, "enter") // starts on the existing swap, p4
	v = snap(t, "4s-disk-pick-confirm", m)
	for _, want := range []string{"Erase nvme0n1p3 and install there?", "ERASE", "share", "keep     nvme0n1p2", "DreamOS"} {
		if !strings.Contains(v, want) {
			t.Fatalf("confirm missing %q:\n%s", want, v)
		}
	}
	m = press(m, "n")
	if m.pickStage != pickSwap {
		t.Fatal("n didn't go back to the swap list")
	}
	m = press(m, "enter", "y")
	if m.screen != scEncryption || m.c.Picked == nil || m.c.Picked.Pool.Num != 3 || m.c.Picked.Swap.Num != 4 || m.c.SwapGB != 31 {
		t.Fatalf("after y: screen %d picked %+v swap %d", m.screen, m.c.Picked, m.c.SwapGB)
	}
}

// Editing config.star on the summary page: the edit is what gets
// installed, a config that fails its check can't be installed until it's
// fixed, and r starts it afresh from the pages.
func TestEditConfig(t *testing.T) {
	var log bytes.Buffer
	m := newTest(&log)
	m.c.Disk = m.opt.Disks[0]
	m.c.Username, m.c.Password, m.c.Hostname = "stephen", "pw", "framework"
	m.c.Passphrase = "correct horse"
	m.screen = scSummary
	checked := ""
	m.opt.CheckConfig = func(path string) error {
		b, _ := os.ReadFile(path)
		checked = string(b)
		if strings.Contains(checked, "audacty") {
			return errors.New(`no package called "audacty"`)
		}
		return nil
	}
	// Pressing e writes the config out for the editor to open.
	nm, cmd := m.Update(tea.KeyMsg{Type: tea.KeyRunes, Runes: []rune("e")})
	m = nm.(Model)
	if cmd == nil {
		t.Fatal("e didn't open an editor")
	}
	b, err := os.ReadFile(configPath())
	if err != nil || !strings.Contains(string(b), `user("stephen"`) {
		t.Fatalf("config written for editing: %v\n%s", err, b)
	}
	// The person adds a package with a typo, saves and leaves the editor.
	os.WriteFile(configPath(), append(b, []byte("packages(\"audacty\")\n")...), 0o600)
	m = update(m, editedMsg{})
	v := plain(m.View())
	if m.configBad == "" || !strings.Contains(v, `no package called "audacty"`) || !strings.Contains(checked, "audacty") {
		t.Fatalf("typo not caught:\n%s", v)
	}
	m = press(m, "y")
	if m.screen != scSummary || !strings.Contains(m.err, "needs fixing") {
		t.Fatal("installed a config that failed its check")
	}
	// Fixed: it's installed as edited.
	os.WriteFile(configPath(), append(b, []byte("packages(\"audacity\")\n")...), 0o600)
	m = update(m, editedMsg{})
	if m.configBad != "" || !strings.Contains(plain(m.View()), "edited by you and checked") {
		t.Fatalf("fixed config still refused: %s", m.configBad)
	}
	steps, err := install.Plan(m.c, time.Now())
	if err != nil {
		t.Fatal(err)
	}
	found := false
	for _, s := range steps {
		if s.File == "/etc/escapement/config.star" {
			found = strings.Contains(s.Contents, `packages("audacity")`)
		}
	}
	if !found {
		t.Fatal("the edited config isn't what gets installed")
	}
	// r: back to the one made from the pages.
	m = press(m, "r")
	if m.configEdited || m.c.ConfigText != "" {
		t.Fatal("r didn't start afresh")
	}
}
