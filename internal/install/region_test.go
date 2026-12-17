package install

import (
	"os"
	"path/filepath"
	"strings"
	"testing"
)

func TestLists(t *testing.T) {
	dir := t.TempDir()
	write := func(name, body string) string {
		p := filepath.Join(dir, name)
		os.MkdirAll(filepath.Dir(p), 0o755)
		os.WriteFile(p, []byte(body), 0o644)
		return p
	}
	SupportedLocales = write("SUPPORTED", "en_GB.UTF-8 UTF-8\nen_GB ISO-8859-1\nfr_CA.UTF-8 UTF-8\n")
	LocaleSources = dir + "/locales"
	write("locales/en_GB", "LC_IDENTIFICATION\ntitle      \"English locale for Britain\"\n")
	langs := Languages()
	if len(langs) != 2 || langs[0].Label != "English, Britain" || langs[1].Label != "fr_CA.UTF-8" {
		t.Errorf("languages = %v", langs)
	}

	ZoneTable = write("zone1970.tab", "# comment\nGB\t+513030-0000731\tEurope/London\nUS\t+404251-0740023\tAmerica/New_York\n")
	tz := Timezones()
	if len(tz) != 3 || tz[0].Value != "UTC" || tz[1].Label != "America / New York" {
		t.Errorf("zones = %v", tz)
	}

	XKBRules = []string{write("base.lst", "! model\n  pc105  Generic\n\n! layout\n  us              English (US)\n  gb              English (UK)\n\n! variant\n  x  y\n")}
	kb := Keyboards()
	if len(kb) != 2 || kb[0].Value != "gb" {
		t.Errorf("keyboards = %v", kb)
	}

	ConsoleKeymaps = dir + "/kbd"
	write("kbd/i386/qwerty/de.map.gz", "")
	if ConsoleKeymap("gb") != "uk" || ConsoleKeymap("de") != "de" || ConsoleKeymap("zz") != "us" {
		t.Errorf("console keymaps: %s %s %s", ConsoleKeymap("gb"), ConsoleKeymap("de"), ConsoleKeymap("zz"))
	}
}

func TestNetworks(t *testing.T) {
	table := "\x1b[1;90m                               Available networks\x1b[0m\n" +
		"--------------------------------------------------------------------------------\n" +
		"      Network name                      Security            Signal\n" +
		"--------------------------------------------------------------------------------\n" +
		"  \x1b[1;90m>\x1b[0m   Home                              psk                 ****\n" +
		"      Cafe Guest WiFi                   open                **\n"
	got := parseNetworks(table)
	if len(got) != 2 || got[0].SSID != "Home" || got[0].Signal != 4 || got[1].SSID != "Cafe Guest WiFi" || got[1].Secured() {
		t.Fatalf("%+v", got)
	}
	name, body := IwdNetworkFile(got[0], "hunter2hunter")
	if name != "Home.psk" || body != "[Security]\nPassphrase=hunter2hunter\n\n[Settings]\nAutoConnect=true\n" {
		t.Errorf("%q %q", name, body)
	}
	if name, _ := IwdNetworkFile(Network{SSID: "Café", Security: "psk"}, "x"); name != "=436166c3a9.psk" {
		t.Errorf("hex name = %q", name)
	}

	dir := t.TempDir()
	routeTable = filepath.Join(dir, "route")
	os.WriteFile(routeTable, []byte("Iface\tDestination\tGateway\nlo\t00000000\t0\neth0\t0002000A\t0\n"), 0o644)
	if Online() {
		t.Error("no default route, but online")
	}
	os.WriteFile(routeTable, []byte("Iface\tDestination\tGateway\neth0\t00000000\t0202000A\n"), 0o644)
	if !Online() {
		t.Error("default route, but offline")
	}
}

// A Framework 13 with an Intel CPU, Intel graphics and Intel audio.
func TestDetectHardware(t *testing.T) {
	dir := t.TempDir()
	put := func(p, s string) {
		os.MkdirAll(filepath.Dir(filepath.Join(dir, p)), 0o755)
		os.WriteFile(filepath.Join(dir, p), []byte(s), 0o644)
	}
	put("cpuinfo", "processor\t: 0\nvendor_id\t: GenuineIntel\n")
	put("dmi/sys_vendor", "Framework\n")
	put("dmi/product_name", "Laptop 13 Pro\n")
	put("dmi/chassis_type", "10\n")
	put("pci/0000:00:02.0/class", "0x030000\n")
	put("pci/0000:00:02.0/vendor", "0x8086\n")
	put("pci/0000:00:1f.3/class", "0x040380\n")
	put("pci/0000:00:1f.3/vendor", "0x8086\n")
	cpuinfo, dmiDir, pciDevDir = filepath.Join(dir, "cpuinfo"), filepath.Join(dir, "dmi"), filepath.Join(dir, "pci")

	h := DetectHardware()
	if h.Machine != "Framework Laptop 13 Pro" {
		t.Errorf("machine = %q", h.Machine)
	}
	var names []string
	for _, p := range h.Packages {
		names = append(names, p.Name)
	}
	want := "alsa-ucm-conf fprintd iio-sensor-proxy intel-media-driver intel-ucode sof-firmware vulkan-intel"
	if got := strings.Join(names, " "); got != want {
		t.Errorf("packages = %s\nwant       %s", got, want)
	}
}

// A 256 GB disk with Windows' three partitions at the start and 150 GB
// free after them.
func TestParseFree(t *testing.T) {
	raw := `{"partitiontable":{"label":"gpt","device":"/dev/nvme0n1","unit":"sectors",
	  "firstlba":34,"lastlba":500118158,"sectorsize":512,"partitions":[
	   {"node":"/dev/nvme0n1p1","start":2048,"size":204800},
	   {"node":"/dev/nvme0n1p2","start":206848,"size":32768},
	   {"node":"/dev/nvme0n1p3","start":239616,"size":209715200}]}}`
	free, next := parseFree([]byte(raw))
	want := uint64(500118158+1-(239616+209715200)) * 512
	if free != want {
		t.Errorf("free = %d, want %d", free, want)
	}
	if next != [3]int{4, 5, 6} {
		t.Errorf("next = %v", next)
	}
	d := Disk{Path: "/dev/nvme0n1", Table: "gpt", FreeBytes: free, NextNumbers: next}
	if !d.CanGoAlongside() {
		t.Error("150 GB free on GPT should allow alongside")
	}
	d.Table = "dos"
	if d.CanGoAlongside() {
		t.Error("MBR disks mustn't be offered alongside")
	}
}

// MarkMissing finds packages by their store entry, and doesn't take a
// longer name that starts the same way for the package itself.
func TestMarkMissing(t *testing.T) {
	seed := t.TempDir()
	for _, e := range []string{"0123abcd-amd-ucode-20261124-1", "4567cdef-intel-ucode-tools-1.0"} {
		os.Mkdir(filepath.Join(seed, e), 0o755)
	}
	h := Hardware{Packages: []HardwarePackage{{Name: "amd-ucode"}, {Name: "intel-ucode"}}}
	h.MarkMissing(seed)
	if h.Packages[0].Later || !h.Packages[1].Later {
		t.Errorf("got %+v", h.Packages)
	}
}
