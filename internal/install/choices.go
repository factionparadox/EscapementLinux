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

	// Table is the partition table: "gpt", "dos" (MBR) or "" for none.
	Table string
	// Parts is what's on the disk now, for the disk page to show before
	// anything is erased.
	Parts []Part
	// FreeBytes is the largest stretch of unpartitioned space, and
	// NextNumbers the three lowest partition numbers not in use: what an
	// install beside the existing systems would make its partitions with.
	FreeBytes   uint64
	NextNumbers [3]int
}

// Part is one existing partition.
type Part struct {
	Path   string
	Size   uint64
	FSType string // as blkid names it: "ntfs", "vfat", "ext4", …
	Label  string // the filesystem's label, or the partition's name
	Num    int    // its number on the disk (the 3 of nvme0n1p3)
	ESP    bool   // an EFI system partition, where systems' boot files go
	UUID   string // its filesystem's UUID, kept when it is reused as swap
}

// Picked is an install onto partitions the person chose, one by one, on a
// disk they want to keep the rest of. Nothing else on the disk is touched.
type Picked struct {
	// Pool is erased and becomes the ZFS pool: the system, the store and
	// the person's files.
	Pool Part
	// Boot is where the boot menu goes. An EFI system partition is shared:
	// the Chronograph is added beside what's there and nothing is removed.
	// Any other partition is erased and made into one.
	Boot Part
	// Swap is erased and used as swap; a Path of "" means no swap.
	Swap Part
}

// SharedBoot reports whether the boot partition is an existing EFI system
// partition, kept as it is, rather than one made fresh.
func (p Picked) SharedBoot() bool { return p.Boot.ESP && p.Boot.FSType == "vfat" }

// HasSwap reports whether the install makes swap: always, except on
// chosen partitions where the person picked none.
func (c Choices) HasSwap() bool { return c.Picked == nil || c.Picked.Swap.Path != "" }

// MinPoolBytes is the least a picked partition for the pool can be: room
// for the store and a few generations, and some for the person's files.
const MinPoolBytes = 20 * 1000 * 1000 * 1000

// MinBootBytes is the least an EFI partition needs for the boot menu,
// with room for whatever another system keeps there too.
const MinBootBytes = 200 * 1000 * 1000

// CheckPick says what's wrong, if anything, with using pool, boot and
// swap (which may be zero) on a disk. Its messages are shown as they are.
func (d Disk) CheckPick(p Picked) error {
	switch {
	case d.Table != "gpt":
		return fmt.Errorf("%s has an old-style (MBR) partition table; choosing partitions needs GPT", d.Path)
	case p.Pool.Path == "":
		return fmt.Errorf("choose a partition for Escapement")
	case p.Pool.Size < MinPoolBytes:
		return fmt.Errorf("%s is too small for Escapement: it needs at least %s", strings.TrimPrefix(p.Pool.Path, "/dev/"), HumanSize(MinPoolBytes))
	case p.Boot.Path == "":
		return fmt.Errorf("choose a partition to start from")
	case p.Boot.Path == p.Pool.Path:
		return fmt.Errorf("the boot partition can't also be Escapement's")
	case p.Boot.Size < MinBootBytes:
		return fmt.Errorf("%s is too small to start from: it needs at least %s", strings.TrimPrefix(p.Boot.Path, "/dev/"), HumanSize(MinBootBytes))
	case p.Swap.Path != "" && (p.Swap.Path == p.Pool.Path || p.Swap.Path == p.Boot.Path):
		return fmt.Errorf("swap needs a partition of its own")
	case p.Pool.Num == 0 || p.Boot.Num == 0 || (p.Swap.Path != "" && p.Swap.Num == 0):
		return fmt.Errorf("couldn't tell the partitions' numbers on %s", d.Path)
	}
	return nil
}

// What describes a partition in a few words, for the disk page.
func (p Part) What() string {
	kinds := map[string]string{
		"ntfs": "Windows (NTFS)", "BitLocker": "Windows, encrypted (BitLocker)",
		"vfat": "boot or data (FAT)", "exfat": "data (exFAT)",
		"ext4": "Linux (ext4)", "ext3": "Linux (ext3)", "btrfs": "Linux (Btrfs)",
		"xfs": "Linux (XFS)", "f2fs": "Linux (F2FS)", "zfs_member": "ZFS pool",
		"swap": "swap", "crypto_LUKS": "encrypted (LUKS)", "apfs": "macOS (APFS)",
		"hfsplus": "macOS (HFS+)",
	}
	k, ok := kinds[p.FSType]
	if !ok {
		k = "unformatted"
		if p.FSType != "" {
			k = p.FSType
		}
	}
	if p.Label != "" {
		k += " · " + p.Label
	}
	return k
}

// MinAlongsideBytes is the least free space an install beside other
// systems needs: boot, a small swap and room for the store and a few
// generations.
const MinAlongsideBytes = 24 * 1000 * 1000 * 1000

// CanGoAlongside reports whether Escapement can be installed into the
// disk's free space, keeping everything on it: there must be a GPT
// partition table (sgdisk would otherwise convert it, which is not a risk
// to take with someone else's system) and enough room.
func (d Disk) CanGoAlongside() bool {
	return d.Table == "gpt" && d.FreeBytes >= MinAlongsideBytes && d.NextNumbers[0] > 0
}

// SizeText gives the size in the units people read on a box.
func (d Disk) SizeText() string { return HumanSize(d.Size) }

// HumanSize formats bytes as GB or TB, decimal, like drive makers do.
func HumanSize(b uint64) string {
	const gb = 1000 * 1000 * 1000
	if b >= 1000*gb {
		return fmt.Sprintf("%.1f TB", float64(b)/float64(1000*gb))
	}
	// Small partitions (an EFI one is often 100 MB) would read as "0 GB".
	if b < gb {
		return fmt.Sprintf("%d MB", b/(1000*1000))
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
	// Alongside installs into the disk's free space and keeps what's
	// there, rather than erasing the whole disk.
	Alongside bool
	// Picked, when set, installs onto partitions the person chose on the
	// disk, and keeps every other partition as it is.
	Picked *Picked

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
	// CompanionLater is a voice chosen that isn't on the stick, with no
	// network to download it: CompanionModel is then the stick's voice, and
	// this one is written into config.star ready to switch to once online.
	CompanionLater string

	// ConfigText, when set, is config.star as the person edited it on the
	// summary page, installed as it is instead of one made from the rest.
	ConfigText string

	// DesktopLine is the desktop(…) line as the person wrote it on the
	// "Have a go" page, checked; "" keeps the installer's own.
	DesktopLine string

	// SwapGB is the size of the swap partition, normally the size of RAM so
	// the machine can hibernate.
	SwapGB int

	// Wifi is the network the live system joined, if any, and its
	// passphrase: the installed system is given it so it joins by itself.
	Wifi           *Network
	WifiPassphrase string

	// Hardware is what DetectHardware found; its packages go into the
	// first config.star.
	Hardware Hardware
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
	case c.Alongside && !c.Disk.CanGoAlongside():
		return fmt.Errorf("%s hasn't enough free space to install beside what's on it", c.Disk.Path)
	case c.Picked != nil && c.Alongside:
		return fmt.Errorf("choose partitions or free space, not both")
	case c.Picked != nil && c.Disk.CheckPick(*c.Picked) != nil:
		return c.Disk.CheckPick(*c.Picked)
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
