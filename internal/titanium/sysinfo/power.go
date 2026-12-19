package sysinfo

import (
	"os"
	"os/exec"
	"path/filepath"
	"strconv"
	"strings"
)

// sysRoot is where /sys is; a test changes it.
var sysRoot = "/sys"

// PowerInfo is the battery in more detail than Battery, for Controls.
type PowerInfo struct {
	Percent int    // the charge, or -1 with no battery
	State   string // "charging", "discharging", "full" or "plugged" (in, not charging)
	Minutes int    // to empty while discharging, to full while charging; -1 unknown
}

// Power reads the first battery: its charge, whether it's charging, and how
// long it has. The time comes from the battery's own figures for what it
// holds and what's flowing (energy and power, or charge and current, as the
// firmware reports them), so it's only as good as the moment it's read.
func Power() PowerInfo {
	p := PowerInfo{Percent: -1, Minutes: -1}
	bats, _ := filepath.Glob(filepath.Join(sysRoot, "class/power_supply/BAT*"))
	if len(bats) == 0 {
		return p
	}
	b := bats[0]
	num := func(name string) float64 {
		v, err := strconv.ParseFloat(read(filepath.Join(b, name)), 64)
		if err != nil {
			return -1
		}
		return v
	}
	if n := num("capacity"); n >= 0 {
		p.Percent = int(n)
	}
	switch strings.ToLower(read(filepath.Join(b, "status"))) {
	case "charging":
		p.State = "charging"
	case "full":
		p.State = "full"
	case "not charging":
		p.State = "plugged" // held below full on purpose (a charge limit)
	default:
		p.State = "discharging"
	}
	now, full, rate := num("energy_now"), num("energy_full"), num("power_now")
	if now < 0 {
		now, full, rate = num("charge_now"), num("charge_full"), num("current_now")
	}
	if rate > 0 && now >= 0 {
		switch p.State {
		case "discharging":
			p.Minutes = int(now / rate * 60)
		case "charging":
			if full > now {
				p.Minutes = int((full - now) / rate * 60)
			}
		}
	}
	return p
}

func read(path string) string {
	b, _ := os.ReadFile(path)
	return strings.TrimSpace(string(b))
}

// Brightness is the screen's backlight in percent, or -1 with none (or no
// brightnessctl to ask). brightnessctl -m prints one machine-readable line:
// "intel_backlight,backlight,12000,50%,24000".
func Brightness() int {
	out, err := exec.Command("brightnessctl", "-m", "-c", "backlight").Output()
	if err != nil {
		return -1
	}
	return parseBrightness(string(out))
}

func parseBrightness(s string) int {
	f := strings.Split(strings.TrimSpace(strings.SplitN(s, "\n", 2)[0]), ",")
	if len(f) < 4 {
		return -1
	}
	n, err := strconv.Atoi(strings.TrimSuffix(f[3], "%"))
	if err != nil {
		return -1
	}
	return n
}

// Volume is the speakers' volume in percent and whether they're muted, or
// -1 with no PipeWire to ask. wpctl prints "Volume: 0.45" or
// "Volume: 0.45 [MUTED]".
func Volume() (int, bool) {
	out, err := exec.Command("wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@").Output()
	if err != nil {
		return -1, false
	}
	return parseVolume(string(out))
}

func parseVolume(s string) (int, bool) {
	f := strings.Fields(s)
	if len(f) < 2 || f[0] != "Volume:" {
		return -1, false
	}
	v, err := strconv.ParseFloat(f[1], 64)
	if err != nil {
		return -1, false
	}
	return int(v*100 + 0.5), strings.Contains(s, "[MUTED]")
}

// CanHibernate reports whether hibernating would work and come back: the
// kernel offers it, and the boot image knows which swap to resume from
// (lark-init refuses it otherwise, so Controls doesn't offer it).
func CanHibernate() bool {
	state := read(filepath.Join(sysRoot, "power/state"))
	resume := read(filepath.Join(sysRoot, "power/resume"))
	return strings.Contains(" "+state+" ", " disk ") && resume != "" && resume != "0:0"
}
