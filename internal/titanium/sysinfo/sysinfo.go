// Package sysinfo reads the machine's state for Titanium's bar and lock
// screen: the battery, the network, and the running generation.
package sysinfo

import (
	"encoding/json"
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"time"
)

// Battery is the first battery's charge in percent, or -1 with none.
func Battery() int {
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

// Network says how the machine is connected: Wi-Fi (with the network's
// name, from iwd's state), a cable, or not at all.
func Network() string {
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

// Generation is the running generation's number, from the file wind
// writes into each one, or 0 if it can't be read.
func Generation() int {
	b, err := os.ReadFile("/etc/escapement/generation.json")
	if err != nil {
		return 0
	}
	var g struct {
		Generation int `json:"generation"`
	}
	json.Unmarshal(b, &g)
	return g.Generation
}
