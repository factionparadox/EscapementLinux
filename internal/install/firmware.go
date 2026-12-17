package install

import (
	"os"
	"path/filepath"
)

// firmware.go answers the two questions about the machine's firmware that
// decide whether Escapement can start on it at all.

// EFIDir is where the kernel shows UEFI firmware's variables. It exists
// only when the machine was started through UEFI. A variable, for tests.
var EFIDir = "/sys/firmware/efi"

// Firmware is what the installer found out about the firmware.
type Firmware struct {
	// UEFI is whether the machine was started through UEFI. The
	// Chronograph is a UEFI program, so without it nothing can boot.
	UEFI bool
	// SecureBoot is whether UEFI Secure Boot is on. The Chronograph isn't
	// signed with a key the firmware trusts, so with Secure Boot on the
	// firmware will refuse to start it.
	SecureBoot bool
}

// secureBootVar is the standard UEFI variable that says whether Secure
// Boot is being enforced: its name, then the global variable GUID.
const secureBootVar = "SecureBoot-8be4df61-93ca-11d2-aa0d-00e098032b8c"

// CheckFirmware reads the firmware's state from /sys.
func CheckFirmware() Firmware {
	var f Firmware
	if _, err := os.Stat(EFIDir); err != nil {
		return f
	}
	f.UEFI = true
	// The variable's contents are four bytes of attributes, then one byte
	// of value: 1 when Secure Boot is on.
	b, err := os.ReadFile(filepath.Join(EFIDir, "efivars", secureBootVar))
	if err == nil && len(b) >= 5 && b[4] == 1 {
		f.SecureBoot = true
	}
	return f
}
