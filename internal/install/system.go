package install

import (
	"bufio"
	"encoding/json"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"strconv"
	"strings"
)

// lsblkOutput is the part of `lsblk --json --bytes` the installer reads.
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
	Children   []lsblkDev `json:"children"`
}

// ListDisks finds whole disks worth installing to. It leaves out loop and
// RAM devices, optical drives, and the disk the installer itself runs from.
func ListDisks() ([]Disk, error) {
	out, err := exec.Command("lsblk", "--json", "--bytes", "--output",
		"NAME,PATH,TYPE,SIZE,MODEL,RM,FSTYPE,MOUNTPOINT").Output()
	if err != nil {
		return nil, fmt.Errorf("listing disks: %w", err)
	}
	return parseLsblk(out)
}

func parseLsblk(raw []byte) ([]Disk, error) {
	var l lsblkOutput
	if err := json.Unmarshal(raw, &l); err != nil {
		return nil, fmt.Errorf("reading lsblk: %w", err)
	}
	var disks []Disk
	for _, d := range l.Blockdevices {
		if d.Type != "disk" || d.Size < 16*1000*1000*1000 {
			continue
		}
		if holdsLiveSystem(d) {
			continue
		}
		model := ""
		if d.Model != nil {
			model = strings.TrimSpace(*d.Model)
		}
		disks = append(disks, Disk{
			Path:      d.Path,
			Model:     model,
			Size:      d.Size,
			Systems:   countSystems(d),
			Removable: d.RM,
		})
	}
	return disks, nil
}

// holdsLiveSystem reports whether the installer is running from this disk.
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

// countSystems counts partitions that look like they hold an OS.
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

// MemoryGB reads installed RAM, rounded to whole gigabytes.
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

// LocalTimezone reads the live system's zone, falling back to UTC.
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

// RecommendedModel picks the largest companion voice that leaves room for
// everything else on this much RAM.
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
