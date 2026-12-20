package main

// systemd-detect-virt: is this a virtual machine, or a container, and
// which kind? Programs ask to choose drivers or settings (a guest's
// clipboard helper, a benchmark refusing to run in a VM). The answer comes
// from what the firmware says the machine is (/sys/class/dmi/id), the
// processor's hypervisor flag, and the marks containers leave, using
// systemd's own names for each kind. It prints the kind, or "none" (and
// exits 1) on real hardware.

import (
	"fmt"
	"os"
	"strings"
)

// The places it looks, which a test points elsewhere.
var (
	dmiDir      = "/sys/class/dmi/id"
	cpuinfoPath = "/proc/cpuinfo"
	rootDir     = "/"
)

// vmVendors are what the firmware's vendor or product name says on each
// kind of virtual machine, matched as the start of the text, and
// systemd's name for it.
var vmVendors = []struct{ prefix, kind string }{
	{"KVM", "kvm"},
	{"QEMU", "qemu"},
	{"VMware", "vmware"},
	{"VMW", "vmware"},
	{"innotek GmbH", "oracle"},
	{"VirtualBox", "oracle"},
	{"Oracle Corporation", "oracle"},
	{"Xen", "xen"},
	{"Bochs", "bochs"},
	{"Parallels", "parallels"},
	{"BHYVE", "bhyve"},
	{"Amazon EC2", "amazon"},
	{"Google Compute Engine", "google"},
	{"Apple Virtualization", "apple"},
}

func systemdDetectVirt(args []string) int {
	quiet, onlyVM, onlyContainer := false, false, false
	for _, a := range args {
		switch a {
		case "-q", "--quiet":
			quiet = true
		case "-v", "--vm":
			onlyVM = true
		case "-c", "--container":
			onlyContainer = true
		case "--list":
			fmt.Println("none\nkvm\nqemu\nvmware\nmicrosoft\noracle\nxen\nbochs\nparallels\nbhyve\namazon\ngoogle\napple\nvm-other\ndocker\npodman\nlxc\nsystemd-nspawn\nwsl\ncontainer-other")
			return 0
		}
	}
	kind := "none"
	if !onlyVM {
		kind = container()
	}
	if kind == "none" && !onlyContainer {
		kind = vm()
	}
	if !quiet {
		fmt.Println(kind)
	}
	if kind == "none" {
		return 1
	}
	return 0
}

// container recognises the marks containers leave: podman's
// /run/.containerenv, Docker's /.dockerenv, and the container= setting
// most give their first process.
func container() string {
	exists := func(p string) bool { _, err := os.Stat(rootDir + p); return err == nil }
	switch {
	case exists("run/.containerenv"):
		return "podman"
	case exists(".dockerenv"):
		return "docker"
	}
	if b, err := os.ReadFile(rootDir + "proc/1/environ"); err == nil {
		for _, kv := range strings.Split(string(b), "\x00") {
			if v, ok := strings.CutPrefix(kv, "container="); ok && v != "" {
				return v // lxc, systemd-nspawn, …: their own names
			}
		}
	}
	if b, err := os.ReadFile(rootDir + "proc/sys/kernel/osrelease"); err == nil && strings.Contains(strings.ToLower(string(b)), "microsoft") {
		return "wsl"
	}
	return "none"
}

// vm reads the firmware's names for the machine, then the processor's
// hypervisor flag (which a VM the list doesn't know still sets).
func vm() string {
	read := func(f string) string {
		b, _ := os.ReadFile(dmiDir + "/" + f)
		return strings.TrimSpace(string(b))
	}
	for _, f := range []string{"sys_vendor", "product_name", "board_vendor", "bios_vendor"} {
		v := read(f)
		for _, m := range vmVendors {
			if strings.HasPrefix(v, m.prefix) {
				return m.kind
			}
		}
		if v == "Microsoft Corporation" && strings.HasPrefix(read("product_name"), "Virtual Machine") {
			return "microsoft"
		}
	}
	if b, err := os.ReadFile(cpuinfoPath); err == nil {
		for _, line := range strings.Split(string(b), "\n") {
			if strings.HasPrefix(line, "flags") && strings.Contains(line+" ", " hypervisor ") {
				return "vm-other"
			}
		}
	}
	return "none"
}
