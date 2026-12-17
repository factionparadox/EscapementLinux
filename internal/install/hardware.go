package install

import (
	"bufio"
	"os"
	"path/filepath"
	"sort"
	"strings"
)

// hardware.go looks at the machine and adds the packages it needs beyond
// what every Escapement system has: the CPU's microcode updates, the
// graphics card's video-acceleration and Vulkan drivers, sound firmware
// for laptops whose audio needs it, and the extras for a Framework
// laptop's fingerprint reader and light sensor. The kernel, mesa and
// linux-firmware, which every machine needs, are already in every system.
// What it finds goes into the first config.star as a commented packages()
// line, so the person can see why each is there.

// Variables, so tests can point them at made-up machines.
var (
	cpuinfo   = "/proc/cpuinfo"
	dmiDir    = "/sys/class/dmi/id"
	pciDevDir = "/sys/bus/pci/devices"
)

// Hardware is what was found, and what it adds.
type Hardware struct {
	// Machine is the maker and model, e.g. "Framework Laptop 13 Pro".
	Machine string
	// Parts is one short phrase per thing found, for the summary page:
	// "Intel processor", "Intel graphics".
	Parts []string
	// Packages are the extra packages, each with the reason it's there.
	Packages []HardwarePackage
}

// HardwarePackage is one package added for the hardware, and why.
type HardwarePackage struct {
	Name, Why string
	// Later is set when the package isn't in the stick's store (see
	// MarkMissing). It's written into config.star commented out, to add
	// with a switch once online, so the install itself never needs the
	// network.
	Later bool
}

// SeedStore is the live image's own store, which the install copies
// packages from rather than downloading them.
const SeedStore = "/store"

// MarkMissing marks each package that isn't in the seed store (the live
// image's /store) as Later. A store entry is <hash>-<name>-<version>, and
// versions start with a digit, which keeps "intel-ucode" from matching an
// entry for some "intel-ucode-tools".
func (h *Hardware) MarkMissing(seed string) {
	for i, p := range h.Packages {
		h.Packages[i].Later = !inStore(seed, p.Name)
	}
}

// inStore reports whether the store at dir has an entry for package name.
func inStore(dir, name string) bool {
	matches, _ := filepath.Glob(filepath.Join(dir, "*-"+name+"-*"))
	for _, m := range matches {
		base := filepath.Base(m)
		dash := strings.IndexByte(base, '-')
		if dash < 0 || !strings.HasPrefix(base[dash+1:], name+"-") {
			continue
		}
		if rest := base[dash+1+len(name)+1:]; rest != "" && rest[0] >= '0' && rest[0] <= '9' {
			return true
		}
	}
	return false
}

// PCI vendor IDs of the graphics and audio makers that need something.
const (
	pciIntel  = "0x8086"
	pciAMD    = "0x1002"
	pciNvidia = "0x10de"
)

// DetectHardware reads the CPU, the PCI devices and the DMI tables.
func DetectHardware() Hardware {
	var h Hardware
	add := func(name, why string) {
		for _, p := range h.Packages {
			if p.Name == name {
				return
			}
		}
		h.Packages = append(h.Packages, HardwarePackage{Name: name, Why: why})
	}

	vendor := strings.TrimSpace(readFile(filepath.Join(dmiDir, "sys_vendor")))
	product := strings.TrimSpace(readFile(filepath.Join(dmiDir, "product_name")))
	h.Machine = strings.TrimSpace(vendor + " " + product)

	// ── The processor: its microcode updates, which fix bugs (some of
	// them security holes) in the CPU itself, loaded at every boot.
	switch cpuVendor() {
	case "GenuineIntel":
		h.Parts = append(h.Parts, "Intel processor")
		add("intel-ucode", "Intel processor: microcode updates")
	case "AuthenticAMD":
		h.Parts = append(h.Parts, "AMD processor")
		add("amd-ucode", "AMD processor: microcode updates")
	}

	// ── Graphics and audio, from the PCI devices' class and maker.
	graphics := map[string]bool{}
	intelAudio := false
	entries, _ := os.ReadDir(pciDevDir)
	for _, e := range entries {
		dir := filepath.Join(pciDevDir, e.Name())
		class := strings.TrimSpace(readFile(filepath.Join(dir, "class")))
		ven := strings.TrimSpace(readFile(filepath.Join(dir, "vendor")))
		switch {
		case strings.HasPrefix(class, "0x03"): // display controller
			graphics[ven] = true
		case strings.HasPrefix(class, "0x0401") || strings.HasPrefix(class, "0x0403"): // audio
			if ven == pciIntel {
				intelAudio = true
			}
		}
	}
	if graphics[pciIntel] {
		h.Parts = append(h.Parts, "Intel graphics")
		add("vulkan-intel", "Intel graphics: Vulkan")
		add("intel-media-driver", "Intel graphics: video decoding")
	}
	if graphics[pciAMD] {
		h.Parts = append(h.Parts, "AMD graphics")
		add("vulkan-radeon", "AMD graphics: Vulkan")
	}
	if graphics[pciNvidia] {
		// NVIDIA's own driver is a kernel module built for one kernel;
		// mesa's open driver works with ours out of the box.
		h.Parts = append(h.Parts, "NVIDIA graphics (open driver)")
	}

	// ── Laptop sound: recent Intel laptops route audio through a DSP that
	// needs Sound Open Firmware and its mixer settings, or stay silent.
	if intelAudio && isLaptop() {
		add("sof-firmware", "laptop sound: Sound Open Firmware")
		add("alsa-ucm-conf", "laptop sound: mixer settings")
	}

	// ── A Framework laptop's fingerprint reader and ambient light sensor.
	if strings.EqualFold(vendor, "Framework") {
		add("fprintd", "Framework: fingerprint reader")
		add("iio-sensor-proxy", "Framework: light sensor for screen brightness")
	}

	sort.SliceStable(h.Packages, func(i, j int) bool { return h.Packages[i].Name < h.Packages[j].Name })
	return h
}

// cpuVendor reads the first processor's vendor_id from /proc/cpuinfo.
func cpuVendor() string {
	f, err := os.Open(cpuinfo)
	if err != nil {
		return ""
	}
	defer f.Close()
	sc := bufio.NewScanner(f)
	for sc.Scan() {
		k, v, ok := strings.Cut(sc.Text(), ":")
		if ok && strings.TrimSpace(k) == "vendor_id" {
			return strings.TrimSpace(v)
		}
	}
	return ""
}

// isLaptop reads the DMI chassis type: 8 portable, 9 laptop, 10 notebook,
// 14 sub-notebook, 31 convertible, 32 detachable.
func isLaptop() bool {
	switch strings.TrimSpace(readFile(filepath.Join(dmiDir, "chassis_type"))) {
	case "8", "9", "10", "14", "31", "32":
		return true
	}
	return false
}

// readFile returns a file's contents, or "" if it can't be read.
func readFile(path string) string {
	b, err := os.ReadFile(path)
	if err != nil {
		return ""
	}
	return string(b)
}
