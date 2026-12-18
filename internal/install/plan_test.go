package install

import (
	"bytes"
	"strings"
	"testing"
	"time"
)

func sample() Choices {
	return Choices{
		Disk:           Disk{Path: "/dev/nvme0n1", Model: "WD SN850X", Size: 1_000_204_886_016},
		Encrypt:        true,
		Passphrase:     "correct horse",
		FullName:       "Ada Lovelace",
		Username:       "ada",
		Password:       "hunter22",
		Hostname:       "engine",
		Timezone:       "Europe/London",
		Keyboard:       "gb",
		Companion:      true,
		CompanionModel: "companion-8b",
		SwapGB:         32,
	}
}

var when = time.Date(2026, 12, 16, 18, 0, 0, 0, time.UTC)

func TestPartitionNames(t *testing.T) {
	cases := map[string]string{
		"/dev/nvme0n1": "/dev/nvme0n1p3",
		"/dev/mmcblk0": "/dev/mmcblk0p3",
		"/dev/sda":     "/dev/sda3",
		"/dev/vdb":     "/dev/vdb3",
	}
	for disk, want := range cases {
		if got := (Disk{Path: disk}).Partition(3); got != want {
			t.Errorf("%s partition 3 = %s, want %s", disk, got, want)
		}
	}
}

func TestPlanOrderAndTargets(t *testing.T) {
	steps, err := Plan(sample(), when)
	if err != nil {
		t.Fatal(err)
	}
	var lines []string
	for _, s := range steps {
		lines = append(lines, s.Command())
	}
	all := strings.Join(lines, "\n")

	// Everything destructive aims at the chosen disk and its partitions only.
	for _, s := range steps {
		for _, a := range s.Args {
			if strings.HasPrefix(a, "/dev/") && !strings.HasPrefix(a, "/dev/nvme0n1") && a != "/dev/mapper/swap" {
				t.Errorf("step %q touches %s", s.Title, a)
			}
		}
	}

	order := []string{
		"wipefs --all /dev/nvme0n1",
		"sgdisk --zap-all",
		"mkfs.vfat",
		"cryptsetup luksFormat",
		"mkswap",
		"zpool create",
		"rpool/ROOT/gen-1",
		"bootfs=rpool/ROOT/gen-1",
		"config.star",
		"wind install",
		"rpool/var@gen-1",
		"rpool/home@gen-1",
		"zpool export rpool",
	}
	pos := -1
	for _, want := range order {
		i := strings.Index(all, want)
		if i < 0 {
			t.Fatalf("plan is missing %q\n%s", want, all)
		}
		if i < pos {
			t.Errorf("%q comes too early", want)
		}
		pos = i
	}
}

func TestPassphraseNeverLogged(t *testing.T) {
	c := sample()
	steps, err := Plan(c, when)
	if err != nil {
		t.Fatal(err)
	}
	var log bytes.Buffer
	r := Runner{DryRun: true, Log: &log}
	for _, s := range steps {
		if _, err := r.Do(s); err != nil {
			t.Fatal(err)
		}
	}
	for _, secret := range []string{c.Passphrase, c.Password} {
		if strings.Contains(log.String(), secret) {
			t.Fatalf("log contains a secret:\n%s", log.String())
		}
	}
}

func TestPoolKeyIsRemovedAndPromptRestored(t *testing.T) {
	steps, _ := Plan(sample(), when)
	all := ""
	for _, s := range steps {
		all += s.Command() + "\n"
	}
	for _, want := range []string{"keylocation=file:///run/escapement-pool.key", "keylocation=prompt", "rm -f /run/escapement-pool.key"} {
		if !strings.Contains(all, want) {
			t.Errorf("missing %q", want)
		}
	}
}

func TestUnencryptedPlanHasNoCrypto(t *testing.T) {
	c := sample()
	c.Encrypt = false
	c.Passphrase = ""
	steps, err := Plan(c, when)
	if err != nil {
		t.Fatal(err)
	}
	for _, s := range steps {
		cmd := s.Command()
		if strings.Contains(cmd, "cryptsetup") || strings.Contains(cmd, "encryption=") || s.Secret {
			t.Errorf("unexpected encryption step: %s", cmd)
		}
	}
}

func TestConfigReadsWell(t *testing.T) {
	cfg := RenderConfig(sample(), when)
	for _, want := range []string{
		`hostname = "engine"`,
		`timezone = "Europe/London"`,
		`user("ada",`,
		`full_name = "Ada Lovelace"`,
		`password_hash = "$6$`,
		`encrypted = True`,
		`swap = "32G"`,
		`compositor = "river"`,
		`model = "companion-8b"`,
		"Written by the installer on 16 December 2026",
	} {
		if !strings.Contains(cfg, want) {
			t.Errorf("config missing %q\n%s", want, cfg)
		}
	}
	if strings.Contains(cfg, "hunter22") {
		t.Fatal("config contains the plain password")
	}
}

func TestQuotingSurvivesAwkwardNames(t *testing.T) {
	c := sample()
	c.FullName = `Zoë "Z" O'Brien`
	cfg := RenderConfig(c, when)
	if !strings.Contains(cfg, `full_name = "Zoë \"Z\" O'Brien"`) {
		t.Errorf("bad quoting:\n%s", cfg)
	}
}

func TestChecks(t *testing.T) {
	c := sample()
	c.Passphrase = "short"
	if c.Check() == nil {
		t.Error("short passphrase accepted")
	}
	c = sample()
	c.Username = "Root"
	if c.Check() == nil {
		t.Error("bad user name accepted")
	}
	c = sample()
	c.Username = "root"
	if c.Check() == nil {
		t.Error("reserved user name accepted")
	}
	c = sample()
	c.Hostname = "my laptop"
	if c.Check() == nil {
		t.Error("bad host name accepted")
	}
	if SuggestUsername("Ada Lovelace") != "ada" || SuggestUsername("  Zoë-Anne Smith") != "zoanne" {
		t.Error("username suggestion")
	}
}

func TestLsblkSkipsLiveMediaAndSmallDisks(t *testing.T) {
	raw := []byte(`{"blockdevices":[
 {"name":"nvme0n1","path":"/dev/nvme0n1","type":"disk","size":1000204886016,"model":"WD SN850X","rm":false,"fstype":null,"mountpoint":null,
  "children":[{"name":"nvme0n1p1","path":"/dev/nvme0n1p1","type":"part","size":1,"model":null,"rm":false,"fstype":"vfat","mountpoint":null},
              {"name":"nvme0n1p2","path":"/dev/nvme0n1p2","type":"part","size":1,"model":null,"rm":false,"fstype":"btrfs","mountpoint":null},
              {"name":"nvme0n1p3","path":"/dev/nvme0n1p3","type":"part","size":1,"model":null,"rm":false,"fstype":"ext4","mountpoint":null}]},
 {"name":"sda","path":"/dev/sda","type":"disk","size":64000000000,"model":"SanDisk USB","rm":true,"fstype":null,"mountpoint":null,
  "children":[{"name":"sda1","path":"/dev/sda1","type":"part","size":1,"model":null,"rm":true,"fstype":"iso9660","mountpoint":"/run/escapement/media"}]},
 {"name":"loop0","path":"/dev/loop0","type":"loop","size":900000000,"model":null,"rm":false,"fstype":"squashfs","mountpoint":null},
 {"name":"sdb","path":"/dev/sdb","type":"disk","size":8000000000,"model":"Tiny","rm":true,"fstype":null,"mountpoint":null}
]}`)
	disks, err := parseLsblk(raw)
	if err != nil {
		t.Fatal(err)
	}
	if len(disks) != 1 || disks[0].Path != "/dev/nvme0n1" || disks[0].Systems != 2 {
		t.Fatalf("got %+v", disks)
	}
	if disks[0].SizeText() != "1.0 TB" {
		t.Errorf("size text %q", disks[0].SizeText())
	}
}

func TestModelAndSwapSizing(t *testing.T) {
	if RecommendedModel(31) != "companion-8b" {
		t.Errorf("31 GB → %s", RecommendedModel(31))
	}
	if RecommendedModel(8) != "companion-3b" {
		t.Errorf("8 GB → %s", RecommendedModel(8))
	}
	if RecommendedModel(4) != "" {
		t.Errorf("4 GB → %s", RecommendedModel(4))
	}
	if SwapForHibernation(31) != 31 || SwapForHibernation(4) != 8 {
		t.Error("swap sizing")
	}
}

// Beside Windows: no wiping, partitions 4–6 in the free space, the boot
// entry on partition 4, and the Wi-Fi network remembered.
func TestPlanAlongside(t *testing.T) {
	c := sample()
	c.Disk = Disk{Path: "/dev/nvme0n1", Size: 256e9, Table: "gpt", FreeBytes: 150e9, NextNumbers: [3]int{4, 5, 6}}
	c.Alongside = true
	c.Wifi = &Network{SSID: "Home", Security: "psk"}
	c.WifiPassphrase = "hunter2hunter"
	steps, err := Plan(c, time.Now())
	if err != nil {
		t.Fatal(err)
	}
	var all []string
	for _, s := range steps {
		all = append(all, s.Command())
	}
	joined := strings.Join(all, "\n")
	for _, bad := range []string{"wipefs", "--zap-all", "nvme0n1p1", "nvme0n1p2 ", "nvme0n1p3"} {
		if strings.Contains(joined, bad) {
			t.Errorf("alongside install touches %q:\n%s", bad, joined)
		}
	}
	for _, want := range []string{"-n4:0:+512M", "-t6:BF00", "mkfs.vfat -F 32 -n BOOT /dev/nvme0n1p4",
		"/dev/nvme0n1p6", "--disk /dev/nvme0n1 --part 4", "/var/lib/NetworkManager/system-connections/Home.nmconnection (passphrase"} {
		if !strings.Contains(joined, want) {
			t.Errorf("missing %q:\n%s", want, joined)
		}
	}
}
