package initd

import (
	"fmt"
	"os"
	"path/filepath"
	"strings"
	"time"
)

// saving.go is config.star's power(saving = True): on battery, the
// processor and the firmware are asked to save power; plugged in, to
// balance it with speed. With saving = False the kernel's own settings are
// left as they are.
//
// Two places in /sys say how hard the machine works:
//
//   - each CPU's energy_performance_preference (AMD's and Intel's own
//     drivers, amd-pstate-epp and intel_pstate): "power" leans on the
//     efficient cores and low clocks, "balance_performance" is the usual;
//   - the firmware's platform_profile (Framework's and most laptops'):
//     "low-power" or "balanced", which also sets fans and power limits.
//
// Each is written only if the machine has it and offers that value, so a
// VM or an older machine is simply left alone. lark-init looks at the
// power supply every five seconds and changes them when it's plugged in or
// out.

// sysRoot is where /sys is; a test changes it.
var sysRoot = "/sys"

// Profiles for the two places: on battery, and on mains.
var (
	batteryProfile = profile{epp: "power", platform: "low-power"}
	mainsProfile   = profile{epp: "balance_performance", platform: "balanced"}
)

type profile struct{ epp, platform string }

// WatchSaving applies the battery or mains profile, and again whenever the
// machine is plugged in or out, while saving is on. Saving starts as
// rc.conf says and the desktop can switch it (SetSaving).
func (in *Init) WatchSaving() {
	in.savingNow.Store(in.Saving)
	for {
		in.checkSaving(false)
		time.Sleep(5 * time.Second)
	}
}

// SetSaving switches power saving on or off until the next boot, and
// applies it at once. Switched off, the machine goes back to the mains
// profile, the usual balance (the kernel's own setting on most laptops).
func (in *Init) SetSaving(on bool) {
	was := in.savingNow.Swap(on)
	if was && !on {
		if err := applyProfile(mainsProfile); err != nil {
			fmt.Fprintf(in.Console, "  ✗ power saving: %v\n", err)
		}
	}
	in.checkSaving(on && !was)
}

// checkSaving applies the profile for the power supply if saving is on and
// it has changed since last time (or force).
func (in *Init) checkSaving(force bool) {
	in.savingMu.Lock()
	defer in.savingMu.Unlock()
	if !in.savingNow.Load() {
		in.savingApplied = false
		return
	}
	mains := onMains()
	if !force && in.savingApplied && mains == in.savingMains {
		return
	}
	p := batteryProfile
	if mains {
		p = mainsProfile
	}
	if err := applyProfile(p); err != nil {
		fmt.Fprintf(in.Console, "  ✗ power saving: %v\n", err)
	}
	in.savingApplied, in.savingMains = true, mains
}

// onMains reports whether the machine is plugged in: any "Mains" supply
// online. A machine with no battery at all (a desktop) counts as plugged in.
func onMains() bool {
	supplies, _ := filepath.Glob(filepath.Join(sysRoot, "class/power_supply/*"))
	battery := false
	for _, s := range supplies {
		switch readTrim(filepath.Join(s, "type")) {
		case "Mains":
			if readTrim(filepath.Join(s, "online")) == "1" {
				return true
			}
		case "Battery":
			battery = true
		}
	}
	return !battery
}

// applyProfile writes p wherever the machine takes it.
func applyProfile(p profile) error {
	var errs []string
	cpus, _ := filepath.Glob(filepath.Join(sysRoot, "devices/system/cpu/cpu[0-9]*/cpufreq"))
	for _, c := range cpus {
		if offers(filepath.Join(c, "energy_performance_available_preferences"), p.epp) {
			if err := os.WriteFile(filepath.Join(c, "energy_performance_preference"), []byte(p.epp), 0); err != nil {
				errs = append(errs, err.Error())
			}
		}
	}
	dir := filepath.Join(sysRoot, "firmware/acpi")
	if offers(filepath.Join(dir, "platform_profile_choices"), p.platform) {
		if err := os.WriteFile(filepath.Join(dir, "platform_profile"), []byte(p.platform), 0); err != nil {
			errs = append(errs, err.Error())
		}
	}
	if len(errs) > 0 {
		return fmt.Errorf("%s", errs[0]) // one is enough to say; they're alike
	}
	return nil
}

// offers reports whether a space-separated list of choices in a file
// includes want.
func offers(path, want string) bool {
	for _, c := range strings.Fields(readTrim(path)) {
		if c == want {
			return true
		}
	}
	return false
}

// readTrim reads a small /sys file, or "" if it can't.
func readTrim(path string) string {
	b, err := os.ReadFile(path)
	if err != nil {
		return ""
	}
	return strings.TrimSpace(string(b))
}
