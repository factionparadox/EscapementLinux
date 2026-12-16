package tui

import (
	"bytes"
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

func newTest(log *bytes.Buffer) Model {
	m := New(Options{
		Disks: []install.Disk{
			{Path: "/dev/nvme0n1", Model: "WD SN850X", Size: 1_000_204_886_016, Systems: 2},
			{Path: "/dev/sdb", Model: "Samsung T7", Size: 500_107_862_016, Removable: true},
		},
		DryRun: true,
		RAMGB:  31,
		Log:    log,
		Now:    func() time.Time { return time.Date(2026, 12, 16, 18, 0, 0, 0, time.UTC) },
	})
	nm, _ := m.Update(tea.WindowSizeMsg{Width: 110, Height: 36})
	return nm.(Model)
}

// snap saves a screen to testdata so it can be looked at by eye.
func snap(t *testing.T, name string, m Model) string {
	t.Helper()
	v := plain(m.View())
	_ = os.MkdirAll("testdata", 0o755)
	_ = os.WriteFile(filepath.Join("testdata", name+".txt"), []byte(v), 0o644)
	return v
}

func TestWholeWalkthrough(t *testing.T) {
	var log bytes.Buffer
	m := newTest(&log)

	v := snap(t, "1-welcome", m)
	if !strings.Contains(v, "Welcome to Escapement.") || !strings.Contains(v, "dry run · step 1 of 6") {
		t.Fatalf("welcome:\n%s", v)
	}

	m = press(m, "enter")
	v = snap(t, "2-disk", m)
	if !strings.Contains(v, "nvme0n1") || !strings.Contains(v, "2 systems found") || !strings.Contains(v, "31 GB swap") {
		t.Fatalf("disk:\n%s", v)
	}

	m = press(m, "down", "up", "enter")
	v = snap(t, "2b-disk-confirm", m)
	if !strings.Contains(v, "Erase nvme0n1 and continue?") {
		t.Fatalf("confirm:\n%s", v)
	}
	// "n" backs out of the erase prompt without moving on.
	m = press(m, "n")
	if m.screen != scDisk || m.confirmErase {
		t.Fatal("n should cancel the erase prompt")
	}
	m = press(m, "enter", "y")
	if m.screen != scEncryption || m.c.Disk.Path != "/dev/nvme0n1" {
		t.Fatalf("after y: screen %d disk %q", m.screen, m.c.Disk.Path)
	}
	snap(t, "3-encryption", m)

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
	m.youIdx = nYouFields - 1
	m = press(m, "enter")
	if !strings.Contains(m.err, "don't match") {
		t.Fatalf("mismatched passwords not caught: %q", m.err)
	}
	m.you[fPassword2].SetValue("hunter22")
	m.you[fTimezone].SetValue("Europe/London")
	m.you[fKeyboard].SetValue("gb")
	m.youIdx = nYouFields - 1
	snap(t, "4-you", m)
	m = press(m, "enter")
	if m.screen != scCompanion {
		t.Fatalf("you screen didn't advance: %s", m.err)
	}

	v = snap(t, "5-companion", m)
	if !strings.Contains(v, "›  Companion · Full voice (8B)") {
		t.Fatalf("8B should be preselected on 31 GB:\n%s", v)
	}
	m = press(m, "enter")
	v = snap(t, "6-summary", m)
	for _, want := range []string{"nvme0n1 · WD SN850X · 1.0 TB · will be erased", "Ada Lovelace (ada)", "engine", "Europe/London · gb", "Full voice (8B)", "Install Escapement now?"} {
		if !strings.Contains(v, want) {
			t.Fatalf("summary missing %q:\n%s", want, v)
		}
	}

	m = press(m, "y")
	if m.screen != scInstalling {
		t.Fatalf("install didn't start: %s", m.err)
	}
	snap(t, "7-installing", m)
	for m.screen == scInstalling {
		nm, _ := m.Update(m.runStep(m.cur)())
		m = nm.(Model)
	}
	v = snap(t, "8-done", m)
	if m.screen != scDone || !strings.Contains(v, "Dry run finished. Nothing was changed.") {
		t.Fatalf("end:\n%s", v)
	}
	if strings.Contains(log.String(), "correct horse") || strings.Contains(log.String(), "hunter22") {
		t.Fatal("a secret reached the log")
	}
	if !strings.Contains(log.String(), "zpool create") {
		t.Fatal("log is missing the plan")
	}
}

func TestEscGoesBack(t *testing.T) {
	var log bytes.Buffer
	m := newTest(&log)
	m = press(m, "enter", "enter", "y")
	if m.screen != scEncryption {
		t.Fatal("setup")
	}
	m = press(m, "esc")
	if m.screen != scDisk {
		t.Fatalf("esc from encryption went to %d", m.screen)
	}
}

func TestNoDisks(t *testing.T) {
	m := New(Options{DryRun: true})
	m = press(m, "enter", "enter")
	if m.screen != scDisk || m.confirmErase {
		t.Fatal("enter with no disks should do nothing")
	}
	if !strings.Contains(plain(m.View()), "No suitable disk found") {
		t.Fatal("no-disk message missing")
	}
}
