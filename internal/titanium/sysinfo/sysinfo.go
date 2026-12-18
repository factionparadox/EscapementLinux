// Package sysinfo reads the machine's state for Titanium's bar and lock
// screen: the battery, the network, and the running generation.
package sysinfo

import (
	"sync"

	"encoding/json"
	"github.com/godbus/dbus/v5"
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
// name), a cable, or not at all, and "· VPN" while a VPN is up. It asks
// NetworkManager when that's running the network, and otherwise looks at
// the interfaces and iwd's state itself.
func Network() string {
	if s, ok := nmNetwork(); ok {
		return s
	}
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

// nm is the system bus connection NetworkManager is asked over (made once),
// and its last answer, kept a few seconds: the bar is drawn often.
var nm struct {
	mu      sync.Mutex
	conn    *dbus.Conn
	failed  bool
	answer  string
	ok      bool
	checked time.Time
}

// nmNetwork asks NetworkManager what's connected. ok is false when it
// isn't running (the live image, or network(manager = "iwd")).
func nmNetwork() (string, bool) {
	nm.mu.Lock()
	defer nm.mu.Unlock()
	if time.Since(nm.checked) < 5*time.Second {
		return nm.answer, nm.ok
	}
	nm.checked = time.Now()
	nm.answer, nm.ok = "", false
	if nm.conn == nil && !nm.failed {
		c, err := dbus.SystemBus()
		if err != nil {
			nm.failed = true
			return "", false
		}
		nm.conn = c
	}
	if nm.conn == nil {
		return "", false
	}
	const svc = "org.freedesktop.NetworkManager"
	root := nm.conn.Object(svc, "/org/freedesktop/NetworkManager")
	v, err := root.GetProperty(svc + ".ActiveConnections")
	if err != nil {
		return "", false // not running
	}
	paths, _ := v.Value().([]dbus.ObjectPath)
	main, vpn := "Offline", false
	for _, p := range paths {
		ac := nm.conn.Object(svc, p)
		t, err1 := ac.GetProperty(svc + ".Connection.Active.Type")
		id, err2 := ac.GetProperty(svc + ".Connection.Active.Id")
		if err1 != nil || err2 != nil {
			continue
		}
		name, _ := id.Value().(string)
		switch t.Value() {
		case "802-11-wireless":
			main = "Wi-Fi " + name
		case "802-3-ethernet":
			if main == "Offline" {
				main = "Wired"
			}
		case "vpn", "wireguard":
			vpn = true
		}
	}
	if vpn {
		main += " · VPN"
	}
	nm.answer, nm.ok = main, true
	return main, true
}
