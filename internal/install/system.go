package install

import (
	"bufio"
	"encoding/json"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"sort"
	"strconv"
	"strings"
)

// system.go reads facts from the live machine the installer is running on.
// Everything here only reads; nothing changes the system.

// lsblkOutput is the part of `lsblk --json --bytes` the installer reads.
// Model, FSType and Mountpoint are pointers because lsblk writes null for
// devices that don't have one.
type lsblkOutput struct {
	Blockdevices []lsblkDev `json:"blockdevices"`
}

type lsblkDev struct {
	Name       string     `json:"name"`
	Path       string     `json:"path"`
	Type       string     `json:"type"`
	Size       uint64     `json:"size"`
	Model      *string    `json:"model"`
	RM         bool       `json:"rm"`
	FSType     *string    `json:"fstype"`
	Mountpoint *string    `json:"mountpoint"`
	Label      *string    `json:"label"`
	PartLabel  *string    `json:"partlabel"`
	PTType     *string    `json:"pttype"`
	PartN      *int       `json:"partn"`    // the partition's number
	PartType   *string    `json:"parttype"` // its GPT type GUID
	UUID       *string    `json:"uuid"`     // its filesystem's UUID
	Children   []lsblkDev `json:"children"`
}

// espType is the GPT type GUID of an EFI system partition: the one the
// firmware starts systems from, which several systems can share.
const espType = "c12a7328-f81f-11d2-ba4b-00a0c93ec93b"

// str reads one of lsblk's maybe-null strings.
func str(p *string) string {
	if p == nil {
		return ""
	}
	return strings.TrimSpace(*p)
}

// ListDisks finds whole disks worth installing to. It leaves out loop and
// RAM devices, optical drives, and the disk the installer itself runs from.
func ListDisks() ([]Disk, error) {
	out, err := exec.Command("lsblk", "--json", "--bytes", "--output",
		"NAME,PATH,TYPE,SIZE,MODEL,RM,FSTYPE,MOUNTPOINT,LABEL,PARTLABEL,PTTYPE,PARTN,PARTTYPE,UUID").Output()
	if err != nil {
		return nil, fmt.Errorf("listing disks: %w", err)
	}
	disks, err := parseLsblk(out)
	if err != nil {
		return nil, err
	}
	// Where the free space is, for installing beside what's there.
	for i := range disks {
		if raw, err := exec.Command("sfdisk", "--json", disks[i].Path).Output(); err == nil {
			disks[i].FreeBytes, disks[i].NextNumbers = parseFree(raw)
		}
	}
	return disks, nil
}

// parseFree reads `sfdisk --json` and returns the largest stretch of
// unpartitioned space between the table's first and last usable sectors,
// and the three lowest partition numbers not in use.
func parseFree(raw []byte) (uint64, [3]int) {
	var t struct {
		Table struct {
			FirstLBA   uint64 `json:"firstlba"`
			LastLBA    uint64 `json:"lastlba"`
			SectorSize uint64 `json:"sectorsize"`
			Partitions []struct {
				Node  string `json:"node"`
				Start uint64 `json:"start"`
				Size  uint64 `json:"size"`
			} `json:"partitions"`
		} `json:"partitiontable"`
	}
	var next [3]int
	if json.Unmarshal(raw, &t) != nil || t.Table.LastLBA == 0 {
		return 0, next
	}
	sector := t.Table.SectorSize
	if sector == 0 {
		sector = 512
	}
	parts := t.Table.Partitions
	sort.Slice(parts, func(i, j int) bool { return parts[i].Start < parts[j].Start })
	var largest uint64
	at := t.Table.FirstLBA
	used := map[int]bool{}
	for _, p := range parts {
		if p.Start > at && p.Start-at > largest {
			largest = p.Start - at
		}
		if end := p.Start + p.Size; end > at {
			at = end
		}
		// The partition's number is the digits its node ends with.
		i := len(p.Node)
		for i > 0 && p.Node[i-1] >= '0' && p.Node[i-1] <= '9' {
			i--
		}
		if n, err := strconv.Atoi(p.Node[i:]); err == nil {
			used[n] = true
		}
	}
	if t.Table.LastLBA+1 > at && t.Table.LastLBA+1-at > largest {
		largest = t.Table.LastLBA + 1 - at
	}
	for n, k := 1, 0; k < 3; n++ {
		if !used[n] {
			next[k] = n
			k++
		}
	}
	return largest * sector, next
}

func parseLsblk(raw []byte) ([]Disk, error) {
	var l lsblkOutput
	if err := json.Unmarshal(raw, &l); err != nil {
		return nil, fmt.Errorf("reading lsblk: %w", err)
	}
	var disks []Disk
	for _, d := range l.Blockdevices {
		// Only whole disks (not partitions, loop devices, RAM disks or
		// optical drives), and none smaller than 16 GB: too small to hold
		// swap, a store and a few generations.
		if d.Type != "disk" || d.Size < 16*1000*1000*1000 {
			continue
		}
		if holdsLiveSystem(d) {
			continue
		}
		var parts []Part
		for _, c := range d.Children {
			label := str(c.Label)
			if label == "" {
				label = str(c.PartLabel)
			}
			n := 0
			if c.PartN != nil {
				n = *c.PartN
			}
			parts = append(parts, Part{Path: c.Path, Size: c.Size, FSType: str(c.FSType), Label: label,
				Num: n, ESP: strings.EqualFold(str(c.PartType), espType), UUID: str(c.UUID)})
		}
		disks = append(disks, Disk{
			Path:      d.Path,
			Model:     diskModel(d),
			Size:      d.Size,
			Systems:   countSystems(d),
			Removable: d.RM,
			Table:     str(d.PTType),
			Parts:     parts,
		})
	}
	return disks, nil
}

// diskModel is what the drive calls itself, or, for drives that don't say
// (virtual disks, some card readers), what kind of disk it is by its name.
func diskModel(d lsblkDev) string {
	if m := str(d.Model); m != "" {
		return m
	}
	switch {
	case strings.HasPrefix(d.Name, "vd"):
		return "Virtual disk"
	case strings.HasPrefix(d.Name, "mmcblk"):
		return "Memory card"
	case strings.HasPrefix(d.Name, "nvme"):
		return "NVMe drive"
	}
	return "Disk"
}

// holdsLiveSystem reports whether the installer is running from this disk,
// by looking for the live system's own mount points anywhere in its
// partitions. Offering to erase the stick you booted from would end badly.
func holdsLiveSystem(d lsblkDev) bool {
	var walk func(lsblkDev) bool
	walk = func(x lsblkDev) bool {
		if x.Mountpoint != nil {
			switch *x.Mountpoint {
			case "/", "/run/archiso/bootmnt", "/run/escapement/media", "/run/initramfs/live":
				return true
			}
		}
		for _, c := range x.Children {
			if walk(c) {
				return true
			}
		}
		return false
	}
	return walk(d)
}

// countSystems counts partitions that look like they hold an OS, judged by
// filesystem type. It is only a warning for the disk page, not a guarantee.
func countSystems(d lsblkDev) int {
	n := 0
	for _, c := range d.Children {
		if c.FSType == nil {
			continue
		}
		switch *c.FSType {
		case "ext4", "btrfs", "xfs", "zfs_member", "ntfs", "f2fs":
			n++
		}
	}
	return n
}

// MemoryGB reads installed RAM from /proc/meminfo, rounded to the nearest
// whole GiB. It returns 0 if it can't tell, which the callers treat as
// "small machine".
func MemoryGB() int {
	f, err := os.Open("/proc/meminfo")
	if err != nil {
		return 0
	}
	defer f.Close()
	sc := bufio.NewScanner(f)
	for sc.Scan() {
		fields := strings.Fields(sc.Text())
		if len(fields) >= 2 && fields[0] == "MemTotal:" {
			kb, _ := strconv.ParseUint(fields[1], 10, 64)
			return int((kb + 512*1024) / (1024 * 1024))
		}
	}
	return 0
}

// SwapForHibernation sizes swap to hold all of RAM, so the laptop can
// hibernate, with a floor for small machines.
func SwapForHibernation(ramGB int) int {
	if ramGB < 8 {
		return 8
	}
	return ramGB
}

// LocalTimezone reads the live system's zone, falling back to UTC. It is
// only the default shown on the "You" page; the person can change it.
// /etc/localtime is normally a symlink into /usr/share/zoneinfo, so the
// zone name is whatever follows "zoneinfo/" in its target.
func LocalTimezone() string {
	if tz := os.Getenv("TZ"); tz != "" {
		return tz
	}
	target, err := filepath.EvalSymlinks("/etc/localtime")
	if err == nil {
		if i := strings.Index(target, "zoneinfo/"); i >= 0 {
			return target[i+len("zoneinfo/"):]
		}
	}
	return "UTC"
}

// StickModels is where the live image keeps the voice it carries (the
// companion's model files; a test changes it).
var StickModels = "/usr/share/escapement/companion"

// OnStick reports whether a voice is on the stick, so installing it needs
// no network.
func OnStick(id string) bool {
	_, err := os.Stat(filepath.Join(StickModels, id+".gguf"))
	return id != "" && err == nil
}

// DefaultVoice is the voice the installer starts on: the one the stick
// carries, which installs with no network and is the one the live desktop
// has been talking with, unless the recommended one is on the stick too.
func DefaultVoice(ramGB int) string {
	rec := RecommendedModel(ramGB)
	if OnStick(rec) {
		return rec
	}
	for _, cm := range CompanionModels {
		if OnStick(cm.ID) {
			return cm.ID
		}
	}
	return rec
}

// RecommendedModel picks the companion voice to preselect for this much
// RAM. A model qualifies when the machine has at least twice what it needs,
// leaving the other half for everything else that's open. The largest that
// qualifies wins, except that 14B is never the default: it is noticeably
// slower to reply, so it's offered but has to be chosen on purpose.
func RecommendedModel(ramGB int) string {
	best := ""
	for _, m := range CompanionModels {
		if m.ID != "" && m.RAMGB*2 <= ramGB {
			best = m.ID
		}
	}
	// Prefer the 8B voice when it fits; 14B is a choice, not a default.
	if best == "companion-14b" {
		return "companion-8b"
	}
	return best
}
