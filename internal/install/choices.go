// Package install is the part of the installer that knows about disks, ZFS
// and config files. It has no user interface: the TUI collects Choices,
// Plan turns them into a list of Steps, and Runner carries the steps out.
//
// Files:
//
//	choices.go  what the person decides, and the rules for valid answers
//	plan.go     choices → the exact ordered commands of an install
//	config.go   choices → the first config.star of the new system
//	system.go   facts read from the live machine (disks, RAM, time zone)
//	run.go      carrying out one step, with logging that never shows secrets
package install

import (
	"fmt"
	"regexp"
	"strings"
)

// Disk is a whole disk the system could be installed on.
type Disk struct {
	Path  string // device path, e.g. /dev/nvme0n1
	Model string // what the drive calls itself, e.g. "WD SN850X"
	Size  uint64 // in bytes
	// Systems counts partitions that look like they hold an operating
	// system, so the disk page can warn "2 systems found" before erasing.
	Systems int
	// Removable is set for USB sticks and card readers, which are shown
	// (people do install to USB drives) but marked as removable.
	Removable bool
}

// SizeText gives the size in the units people read on a box.
func (d Disk) SizeText() string { return HumanSize(d.Size) }

// HumanSize formats bytes as GB or TB, decimal, like drive makers do.
func HumanSize(b uint64) string {
	const gb = 1000 * 1000 * 1000
	if b >= 1000*gb {
		return fmt.Sprintf("%.1f TB", float64(b)/float64(1000*gb))
	}
	return fmt.Sprintf("%d GB", b/gb)
}

// Partition returns the path of partition n on the disk, following the
// kernel's naming rule: a "p" goes between the name and the number when the
// name already ends in a digit (nvme0n1p1, mmcblk0p1, but sda1).
func (d Disk) Partition(n int) string {
	if d.Path != "" && strings.ContainsAny(d.Path[len(d.Path)-1:], "0123456789") {
		return fmt.Sprintf("%sp%d", d.Path, n)
	}
	return fmt.Sprintf("%s%d", d.Path, n)
}

// CompanionModels are the sizes of local language model the companion can
// use for its voice, smallest first. RAMGB is roughly what each needs while
// loaded; the model is only loaded while the person is talking to it, so
// this is a peak, not a constant cost. The first entry, with an empty ID,
// is a companion with no voice at all.
var CompanionModels = []CompanionModel{
	{ID: "", Label: "No voice", RAMGB: 0, Note: "Lives on the desktop, doesn't talk"},
	{ID: "companion-3b", Label: "Small voice (3B)", RAMGB: 3, Note: "Quick and light"},
	{ID: "companion-8b", Label: "Full voice (8B)", RAMGB: 6, Note: "Warm and coherent"},
	{ID: "companion-14b", Label: "Rich voice (14B)", RAMGB: 10, Note: "Most natural, slower"},
}

// CompanionModel is one size of local model for the companion's voice.
type CompanionModel struct {
	ID    string // package name in config.star; "" means no voice
	Label string // shown in the installer
	RAMGB int    // approximate memory while loaded
	Note  string // one-line description shown beside the label
}

// Choices is everything the person decides in the installer. The TUI fills
// it in page by page; Check says whether it is complete enough to install.
type Choices struct {
	Disk Disk

	// Encrypt turns on ZFS native encryption for the pool, and LUKS for
	// swap, both unlocked by the same Passphrase at boot.
	Encrypt    bool
	Passphrase string

	FullName string
	Username string
	Password string
	Hostname string
	Timezone string
	Keyboard string
	Locale   string

	// Companion turns the desktop creature on at all; CompanionModel picks
	// its voice, as an ID from CompanionModels ("" for no voice).
	Companion      bool
	CompanionModel string

	// SwapGB is the size of the swap partition, normally the size of RAM so
	// the machine can hibernate.
	SwapGB int
}

var (
	// usernameRe is the portable Unix rule (as used by useradd's default
	// NAME_REGEX): lower case, starts with a letter or _, at most 32 chars.
	usernameRe = regexp.MustCompile(`^[a-z_][a-z0-9_-]{0,31}$`)
	// hostnameRe is one DNS label (RFC 1123): letters, digits and hyphens,
	// not starting or ending with a hyphen, at most 63 chars. Lower case
	// only, so the name never changes depending on who reads it.
	hostnameRe = regexp.MustCompile(`^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$`)
)

// ValidUsername reports whether name is a safe Unix user name, and why not.
func ValidUsername(name string) error {
	if !usernameRe.MatchString(name) {
		return fmt.Errorf("use lower-case letters, digits, - or _, starting with a letter")
	}
	switch name {
	case "root", "daemon", "bin", "sys", "nobody":
		return fmt.Errorf("%q is reserved for the system", name)
	}
	return nil
}

// ValidHostname reports whether name is a valid single-label host name.
func ValidHostname(name string) error {
	if !hostnameRe.MatchString(name) {
		return fmt.Errorf("use lower-case letters, digits and -, up to 63 characters")
	}
	return nil
}

// SuggestUsername makes a user name from a full name: "Ada Lovelace" → "ada".
// It takes the first word and keeps only a–z and 0–9, so accented or
// punctuated names give something valid ("Zoë-Anne" → "zoanne"). The person
// can always overwrite it.
func SuggestUsername(full string) string {
	f := strings.Fields(strings.ToLower(full))
	if len(f) == 0 {
		return ""
	}
	var b strings.Builder
	for _, r := range f[0] {
		if (r >= 'a' && r <= 'z') || (r >= '0' && r <= '9') {
			b.WriteRune(r)
		}
	}
	return b.String()
}

// Check reports the first problem with the choices, or nil when they are
// complete enough to build a plan from.
func (c Choices) Check() error {
	switch {
	case c.Disk.Path == "":
		return fmt.Errorf("no disk chosen")
	case c.Encrypt && len(c.Passphrase) < 8:
		return fmt.Errorf("the encryption passphrase needs at least 8 characters")
	case c.Password == "":
		return fmt.Errorf("no password set")
	}
	if err := ValidUsername(c.Username); err != nil {
		return fmt.Errorf("user name: %w", err)
	}
	if err := ValidHostname(c.Hostname); err != nil {
		return fmt.Errorf("computer name: %w", err)
	}
	return nil
}
