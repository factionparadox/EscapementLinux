package initd

import (
	"os"
	"path/filepath"
	"testing"
)

// TestSaving builds a small /sys: two CPUs (one without EPP), a platform
// profile, a battery and a charger, and checks what's written as the
// charger comes and goes.
func TestSaving(t *testing.T) {
	root := t.TempDir()
	sysRoot = root
	defer func() { sysRoot = "/sys" }()
	put := func(rel, s string) {
		p := filepath.Join(root, rel)
		os.MkdirAll(filepath.Dir(p), 0o755)
		if err := os.WriteFile(p, []byte(s+"\n"), 0o644); err != nil {
			t.Fatal(err)
		}
	}
	get := func(rel string) string { return readTrim(filepath.Join(root, rel)) }

	cpu0 := "devices/system/cpu/cpu0/cpufreq/"
	put(cpu0+"energy_performance_available_preferences", "default performance balance_performance balance_power power")
	put(cpu0+"energy_performance_preference", "balance_performance")
	put("devices/system/cpu/cpu1/cpufreq/scaling_governor", "schedutil") // no EPP
	put("firmware/acpi/platform_profile_choices", "low-power balanced performance")
	put("firmware/acpi/platform_profile", "balanced")
	put("class/power_supply/BAT1/type", "Battery")
	put("class/power_supply/ACAD/type", "Mains")
	put("class/power_supply/ACAD/online", "0")

	if onMains() {
		t.Fatal("on mains with the charger out")
	}
	if err := applyProfile(batteryProfile); err != nil {
		t.Fatal(err)
	}
	if get(cpu0+"energy_performance_preference") != "power" || get("firmware/acpi/platform_profile") != "low-power" {
		t.Fatalf("battery: %q %q", get(cpu0+"energy_performance_preference"), get("firmware/acpi/platform_profile"))
	}
	if _, err := os.Stat(filepath.Join(root, "devices/system/cpu/cpu1/cpufreq/energy_performance_preference")); err == nil {
		t.Fatal("wrote EPP to a CPU without it")
	}

	put("class/power_supply/ACAD/online", "1")
	if !onMains() {
		t.Fatal("not on mains with the charger in")
	}
	applyProfile(mainsProfile)
	if get(cpu0+"energy_performance_preference") != "balance_performance" || get("firmware/acpi/platform_profile") != "balanced" {
		t.Fatal("mains not applied")
	}

	// A profile the firmware doesn't offer is left alone.
	put("firmware/acpi/platform_profile_choices", "quiet balanced")
	applyProfile(batteryProfile)
	if get("firmware/acpi/platform_profile") != "balanced" {
		t.Fatal("wrote a profile the firmware doesn't offer")
	}

	// No battery: a desktop, plugged in.
	os.RemoveAll(filepath.Join(root, "class/power_supply"))
	if !onMains() {
		t.Fatal("a machine without a battery isn't on mains")
	}
}
