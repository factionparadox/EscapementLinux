package sysinfo

import (
	"os"
	"path/filepath"
	"testing"
)

// A battery reporting energy and power, discharging, then charging, then
// one reporting charge and current.
func TestPower(t *testing.T) {
	root := t.TempDir()
	sysRoot = root
	defer func() { sysRoot = "/sys" }()
	if p := Power(); p.Percent != -1 {
		t.Fatalf("no battery: %+v", p)
	}
	bat := filepath.Join(root, "class/power_supply/BAT1")
	os.MkdirAll(bat, 0o755)
	put := func(name, v string) { os.WriteFile(filepath.Join(bat, name), []byte(v+"\n"), 0o644) }
	put("capacity", "50")
	put("status", "Discharging")
	put("energy_now", "30000000")  // 30 Wh
	put("energy_full", "60000000") // 60 Wh
	put("power_now", "10000000")   // 10 W
	if p := Power(); p.Percent != 50 || p.State != "discharging" || p.Minutes != 180 {
		t.Errorf("discharging: %+v", p)
	}
	put("status", "Charging")
	put("power_now", "30000000")
	if p := Power(); p.State != "charging" || p.Minutes != 60 {
		t.Errorf("charging: %+v", p)
	}
	put("status", "Not charging")
	if p := Power(); p.State != "plugged" || p.Minutes != -1 {
		t.Errorf("held: %+v", p)
	}
	for _, n := range []string{"energy_now", "energy_full", "power_now"} {
		os.Remove(filepath.Join(bat, n))
	}
	put("status", "Discharging")
	put("charge_now", "2000000")
	put("charge_full", "4000000")
	put("current_now", "1000000")
	if p := Power(); p.Minutes != 120 {
		t.Errorf("charge and current: %+v", p)
	}
}

func TestParse(t *testing.T) {
	if n := parseBrightness("intel_backlight,backlight,12000,50%,24000\n"); n != 50 {
		t.Errorf("brightness %d", n)
	}
	if v, m := parseVolume("Volume: 0.45 [MUTED]\n"); v != 45 || !m {
		t.Errorf("volume %d %v", v, m)
	}
	if v, m := parseVolume("Volume: 1.00\n"); v != 100 || m {
		t.Errorf("volume %d %v", v, m)
	}
}

func TestCanHibernate(t *testing.T) {
	root := t.TempDir()
	sysRoot = root
	defer func() { sysRoot = "/sys" }()
	os.MkdirAll(filepath.Join(root, "power"), 0o755)
	put := func(name, v string) { os.WriteFile(filepath.Join(root, "power", name), []byte(v+"\n"), 0o644) }
	put("state", "freeze mem disk")
	put("resume", "0:0")
	if CanHibernate() {
		t.Error("nothing to resume from, but offered")
	}
	put("resume", "259:2")
	if !CanHibernate() {
		t.Error("should hibernate")
	}
	put("state", "freeze mem")
	if CanHibernate() {
		t.Error("the kernel can't, but offered")
	}
}
