package install

import (
	"bufio"
	"encoding/hex"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"regexp"
	"strings"
	"time"
)

// network.go gets the live system online, which the install needs for any
// package that isn't already on the USB stick, and remembers a Wi-Fi
// network so the installed system joins it by itself on first boot.
//
// Wired networks need nothing: the live system's dhcpcd brings any cable
// up as soon as it's plugged in. Wi-Fi goes through iwd, which the live
// system runs, driven with its command-line client iwctl. iwd hands out
// addresses itself (EnableNetworkConfiguration in /etc/iwd/main.conf).

// Variables, so tests can use made-up files.
var (
	routeTable  = "/proc/net/route"
	netClassDir = "/sys/class/net"
)

// Online reports whether the live system has a route to the internet: a
// default route on an interface other than loopback.
func Online() bool {
	f, err := os.Open(routeTable)
	if err != nil {
		return false
	}
	defer f.Close()
	sc := bufio.NewScanner(f)
	sc.Scan() // the header
	for sc.Scan() {
		// Iface, Destination, Gateway, …: a default route has destination
		// 00000000.
		fields := strings.Fields(sc.Text())
		if len(fields) > 1 && fields[0] != "lo" && fields[1] == "00000000" {
			return true
		}
	}
	return false
}

// WifiDevice returns the first wireless interface (one with a "wireless"
// folder in /sys/class/net), or "" if the machine has none.
func WifiDevice() string {
	entries, err := os.ReadDir(netClassDir)
	if err != nil {
		return ""
	}
	for _, e := range entries {
		if _, err := os.Stat(filepath.Join(netClassDir, e.Name(), "wireless")); err == nil {
			return e.Name()
		}
	}
	return ""
}

// Network is a Wi-Fi network iwd can see.
type Network struct {
	SSID     string
	Security string // "psk", "open" or "8021x" (enterprise, not offered)
	Signal   int    // 0–4 bars
}

// Secured reports whether joining it needs a passphrase.
func (n Network) Secured() bool { return n.Security != "open" }

// Scan asks iwd to look for networks, waits for it, and returns what it
// found, strongest first (iwd's own order).
func Scan(dev string) ([]Network, error) {
	// A scan can take a few seconds; iwctl's scan only starts it.
	_ = exec.Command("iwctl", "station", dev, "scan").Run()
	time.Sleep(4 * time.Second)
	out, err := exec.Command("iwctl", "station", dev, "get-networks").Output()
	if err != nil {
		return nil, fmt.Errorf("asking iwd for networks: %w", err)
	}
	return parseNetworks(string(out)), nil
}

// ansi matches the colour codes iwctl puts in its tables.
var ansi = regexp.MustCompile(`\x1b\[[0-9;]*[A-Za-z]`)

// parseNetworks reads iwctl's get-networks table:
//
//	                               Available networks
//	--------------------------------------------------------------------------------
//	      Network name                      Security            Signal
//	--------------------------------------------------------------------------------
//	  >   Home                              psk                 ****
//	      Cafe Guest                        open                **
//
// Network names may contain spaces, so each row is read from the right:
// the last field is the signal (stars), the one before it the security,
// and everything before that (after the ">" that marks the connected one)
// is the name.
func parseNetworks(table string) []Network {
	var out []Network
	rule := 0
	for _, line := range strings.Split(ansi.ReplaceAllString(table, ""), "\n") {
		if strings.HasPrefix(strings.TrimSpace(line), "---") {
			rule++
			continue
		}
		if rule < 2 {
			continue // the title and the column headings
		}
		fields := strings.Fields(line)
		if len(fields) < 3 {
			continue
		}
		if fields[0] == ">" {
			fields = fields[1:]
		}
		signal := fields[len(fields)-1]
		if strings.Trim(signal, "*") != "" || len(fields) < 3 {
			continue
		}
		out = append(out, Network{
			SSID:     strings.Join(fields[:len(fields)-2], " "),
			Security: fields[len(fields)-2],
			Signal:   len(signal),
		})
	}
	return out
}

// Connect joins a network and waits up to 20 seconds for an address. The
// passphrase goes to iwctl as an argument, the only non-interactive way
// it takes one; it exists only in the live system's memory.
func Connect(dev string, n Network, passphrase string) error {
	args := []string{"station", dev, "connect", n.SSID}
	if n.Secured() {
		args = append([]string{"--passphrase", passphrase}, args...)
	}
	cmd := exec.Command("iwctl", args...)
	if out, err := cmd.CombinedOutput(); err != nil {
		msg := strings.TrimSpace(ansi.ReplaceAllString(string(out), ""))
		if msg == "" {
			msg = err.Error()
		}
		return fmt.Errorf("couldn't join %s: %s", n.SSID, msg)
	}
	for i := 0; i < 20; i++ {
		if Online() {
			return nil
		}
		time.Sleep(time.Second)
	}
	return fmt.Errorf("joined %s, but no address came (is it the right passphrase?)", n.SSID)
}

// IwdNetworkFile returns the file name and contents iwd keeps a known
// network in, under /var/lib/iwd, so the installed system joins it by
// itself. iwd names the file after the SSID when it's made only of
// letters, digits, spaces, - and _; otherwise "=" and the SSID in hex. The
// extension says the security: .psk or .open.
func IwdNetworkFile(n Network, passphrase string) (name, contents string) {
	safe := regexp.MustCompile(`^[A-Za-z0-9 _-]+$`).MatchString(n.SSID)
	base := n.SSID
	if !safe {
		base = "=" + hex.EncodeToString([]byte(n.SSID))
	}
	if !n.Secured() {
		return base + ".open", "[Settings]\nAutoConnect=true\n"
	}
	return base + ".psk", "[Security]\nPassphrase=" + passphrase + "\n\n[Settings]\nAutoConnect=true\n"
}

// NetworkManagerFile returns the file name and contents of a NetworkManager
// connection profile for a Wi-Fi network, kept in
// /var/lib/NetworkManager/system-connections (see the generation's
// NetworkManager.conf), so the installed system joins it by itself. The
// name is the SSID when it's plain, otherwise its hex; inside, a plain
// SSID is written as it is, others as their bytes (NetworkManager's
// keyfile form for those).
func NetworkManagerFile(n Network, passphrase string) (name, contents string) {
	plain := regexp.MustCompile(`^[A-Za-z0-9 _-]+$`).MatchString(n.SSID)
	name, ssid := n.SSID, n.SSID
	if !plain {
		name = "wifi-" + hex.EncodeToString([]byte(n.SSID))
		var b strings.Builder
		for _, c := range []byte(n.SSID) {
			fmt.Fprintf(&b, "%d;", c)
		}
		ssid = b.String()
	}
	var f strings.Builder
	fmt.Fprintf(&f, "[connection]\nid=%s\ntype=wifi\nautoconnect=true\n\n", keyfileEscape(n.SSID))
	fmt.Fprintf(&f, "[wifi]\nmode=infrastructure\nssid=%s\n\n", ssid)
	if n.Secured() {
		fmt.Fprintf(&f, "[wifi-security]\nkey-mgmt=wpa-psk\npsk=%s\n\n", keyfileEscape(passphrase))
	}
	f.WriteString("[ipv4]\nmethod=auto\n\n[ipv6]\nmethod=auto\n")
	return name + ".nmconnection", f.String()
}

// keyfileEscape writes a value as NetworkManager's keyfiles (GLib key
// files) read it back: backslashes doubled, and spaces at either end kept
// as \s, since the reader drops them otherwise.
func keyfileEscape(s string) string {
	s = strings.ReplaceAll(s, `\`, `\\`)
	s = strings.ReplaceAll(s, "\n", `\n`)
	if strings.HasPrefix(s, " ") {
		s = `\s` + s[1:]
	}
	if strings.HasSuffix(s, " ") && len(s) > 1 {
		s = s[:len(s)-1] + `\s`
	}
	return s
}
