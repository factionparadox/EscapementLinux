package main

import (
	"encoding/json"
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"time"

	"github.com/factionparadox/EscapementLinux/internal/titanium/draw"
)

// desktopConfig is /etc/escapement/desktop.json, which wind writes from
// config.star's desktop(…) (see internal/generation/render.go).
type desktopConfig struct {
	Plane struct {
		RowWidth    int  `json:"row_width"`
		Gap         int  `json:"gap"`
		CentreFocus bool `json:"centre_focus"`
	} `json:"plane"`
	Look struct {
		Mode   string `json:"mode"`
		Accent string `json:"accent"`
	} `json:"look"`
	Scale float64 `json:"scale"` // 0: chosen from the screen
}

// readDesktopConfig reads it, with the design's defaults for anything not
// set (or no file at all, as on a development machine).
func readDesktopConfig(path string) desktopConfig {
	var c desktopConfig
	if b, err := os.ReadFile(path); err == nil {
		json.Unmarshal(b, &c)
	}
	if c.Plane.RowWidth < 1 {
		c.Plane.RowWidth = 5
	}
	if c.Plane.Gap <= 0 {
		c.Plane.Gap = 40
	}
	return c
}

// barState gathers what the bar shows now: the focused window, the
// battery, the network, the date and time.
func (t *Titanium) barState() draw.BarState {
	now := time.Now()
	st := draw.BarState{
		Battery: battery(),
		Network: network(),
		Date:    now.Format("Mon 2 Jan"),
		Time:    now.Format("15:04"),
	}
	if w := t.windows[t.plane.Focused()]; w != nil {
		if c, ok := t.plane.CellOf(w.id); ok {
			st.Cell = c.Name()
		}
		st.App = draw.AppName(w.appID)
		st.Title = w.title
	} else {
		// An empty plane: say how to start.
		st.Title = "Super+Return opens Crystal"
	}
	return st
}

// battery is the first battery's charge in percent, or -1 with none.
func battery() int {
	paths, _ := filepath.Glob("/sys/class/power_supply/BAT*/capacity")
	for _, p := range paths {
		if b, err := os.ReadFile(p); err == nil {
			if n, err := strconv.Atoi(strings.TrimSpace(string(b))); err == nil {
				return n
			}
		}
	}
	return -1
}

// network says how the machine is connected: Wi-Fi (with the network's
// name, from iwd's state), a cable, or not at all.
func network() string {
	ifaces, _ := filepath.Glob("/sys/class/net/*")
	wired := false
	for _, dir := range ifaces {
		name := filepath.Base(dir)
		if name == "lo" {
			continue
		}
		state, _ := os.ReadFile(filepath.Join(dir, "operstate"))
		if strings.TrimSpace(string(state)) != "up" {
			continue
		}
		if _, err := os.Stat(filepath.Join(dir, "wireless")); err == nil {
			if ssid := iwdNetwork(); ssid != "" {
				return "Wi-Fi " + ssid
			}
			return "Wi-Fi"
		}
		wired = true
	}
	if wired {
		return "Wired"
	}
	return "Offline"
}

// iwdNetwork is the name of the Wi-Fi network iwd most recently joined:
// the newest of its saved network files, which iwd touches on connecting.
// (Asking iwd over D-Bus would be exact; this needs no D-Bus client.)
func iwdNetwork() string {
	files, _ := filepath.Glob("/var/lib/iwd/*.psk")
	open, _ := filepath.Glob("/var/lib/iwd/*.open")
	files = append(files, open...)
	newest, when := "", time.Time{}
	for _, f := range files {
		if fi, err := os.Stat(f); err == nil && fi.ModTime().After(when) {
			newest, when = f, fi.ModTime()
		}
	}
	if newest == "" {
		return ""
	}
	name := strings.TrimSuffix(filepath.Base(newest), filepath.Ext(newest))
	if strings.HasPrefix(name, "=") {
		return "" // a hex-encoded name; not worth decoding for the bar
	}
	return name
}
