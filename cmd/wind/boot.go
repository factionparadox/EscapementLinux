package main

import (
	"errors"
	"flag"
	"fmt"
	"io"
	"os"
	"os/exec"
	"path/filepath"
	"strings"

	"github.com/factionparadox/EscapementLinux/internal/zfsgen"
)

// efiCandidates are the places the Chronograph (the boot menu) is looked
// for, in order: where the chronograph package puts it (in every
// generation and on the live image), then where other distributions put
// ZFSBootMenu, which it is made from.
var efiCandidates = []string{
	"/usr/share/chronograph/chronograph.efi",
	"/usr/share/zfsbootmenu/zfsbootmenu.EFI",
	"/usr/lib/zfsbootmenu/zfsbootmenu.EFI",
	"/boot/efi/EFI/zbm/vmlinuz.EFI",
}

// bootInstall puts the boot menu on the EFI system partition.
//
// The image is copied to two places:
//
//	EFI/BOOT/BOOTX64.EFI          the fallback path every UEFI firmware tries
//	                              when it has no boot entries, so the machine
//	                              boots without needing efibootmgr at all;
//	EFI/escapement/chronograph.efi a stable, named copy for a firmware boot
//	                              entry to point at later.
//
// The Chronograph (ZFSBootMenu, renamed) needs no configuration file: it
// finds the pool, reads the
// bootfs property (the default generation) and lists every boot
// environment, with each generation's escapement:summary as its label.
func bootInstall(args []string) error {
	fs := flag.NewFlagSet("boot install", flag.ExitOnError)
	esp := fs.String("esp", "/boot/efi", "where the EFI system partition is mounted")
	efi := fs.String("efi", "", "the boot menu's EFI image (searched for if not given)")
	dry := fs.Bool("dry-run", false, "show what would happen, change nothing")
	disk := fs.String("disk", "", "the disk the EFI partition is on, for the firmware boot entry")
	part := fs.Int("part", 0, "the EFI partition's number on that disk")
	// On an EFI partition shared with another system, its fallback loader
	// (EFI/BOOT/BOOTX64.EFI) may be what starts that system: leave it.
	keepFallback := fs.Bool("keep-fallback", false, "don't replace an existing EFI/BOOT/BOOTX64.EFI")
	fs.Parse(args)

	src := *efi
	if src == "" {
		for _, c := range efiCandidates {
			if _, err := os.Stat(c); err == nil {
				src = c
				break
			}
		}
	}
	if src == "" {
		return errors.New("couldn't find the Chronograph (the boot menu's EFI image); give one with --efi")
	}

	fallback := filepath.Join(*esp, "EFI", "BOOT", "BOOTX64.EFI")
	targets := []string{filepath.Join(*esp, "EFI", "escapement", "chronograph.efi")}
	if _, err := os.Stat(fallback); !*keepFallback || err != nil {
		targets = append([]string{fallback}, targets...)
	}
	var actions []zfsgen.Action
	for _, dst := range targets {
		dst := dst // each closure needs its own copy of the loop variable
		actions = append(actions, zfsgen.Action{
			Title:    "Installing the boot menu to " + dst,
			Fn:       func() error { return copyFile(src, dst) },
			Describe: fmt.Sprintf("copy %s → %s", src, dst),
		})
	}
	// Kernel options the Chronograph passes to whichever generation it starts.
	// Set on rpool/ROOT so every generation inherits them.
	//
	// spl_hostid is this machine's host ID, the one the pool was made
	// with: ZFS records which host last used a pool and won't import it
	// for a different one without being forced. Generations have no
	// /etc/hostid of their own (one generation can boot on any machine),
	// so it comes from here instead.
	cmdline := "rw quiet loglevel=3"
	if out, err := exec.Command("hostid").Output(); err == nil {
		if id := strings.TrimSpace(string(out)); id != "" {
			cmdline += " spl_hostid=0x" + id
		}
	}
	cmdline += resumeArgs()
	actions = append(actions, zfsgen.Action{
		Title: "Setting how generations are started",
		Args:  []string{"zfs", "set", "org.zfsbootmenu:commandline=" + cmdline, zfsgen.Pool + "/ROOT"},
	})

	// A firmware boot entry for the Chronograph, first in the boot order.
	// The fallback path above is only used by firmware with nothing else to
	// start; a machine that already has an entry (Windows, an earlier
	// system) keeps starting that one unless Escapement has its own.
	if *disk != "" && *part > 0 {
		actions = append(actions, zfsgen.Action{
			Title:    "Adding Escapement to the firmware's boot list",
			Fn:       func() error { return firmwareEntry(*disk, *part) },
			Describe: fmt.Sprintf("efibootmgr --create --disk %s --part %d --label Escapement --loader %s", *disk, *part, chronographLoader),
		})
	}

	r := zfsgen.Runner{DryRun: *dry, Out: os.Stdout}
	return r.Run(actions, nil)
}

// chronographLoader is the Chronograph's path on the EFI partition, as the
// firmware writes paths.
const chronographLoader = `\EFI\escapement\chronograph.efi`

// firmwareEntry replaces any earlier "Escapement" boot entries with one
// for the Chronograph on disk's partition part, which efibootmgr puts
// first in the boot order. It never fails the install: some firmware
// won't accept new entries, and the fallback path still boots those.
func firmwareEntry(disk string, part int) error {
	// efibootmgr talks to the firmware through efivarfs; mount it if the
	// live system hasn't.
	vars := "/sys/firmware/efi/efivars"
	if entries, err := os.ReadDir(vars); err == nil && len(entries) == 0 {
		_ = exec.Command("mount", "-t", "efivarfs", "efivarfs", vars).Run()
	}
	out, err := exec.Command("efibootmgr").Output()
	if err != nil {
		fmt.Println("  (the firmware's boot list can't be read; the fallback path will boot Escapement)")
		return nil
	}
	// Lines look like "Boot0003* Escapement\tHD(…)": remove each of ours.
	for _, line := range strings.Split(string(out), "\n") {
		num, rest, ok := strings.Cut(strings.TrimPrefix(line, "Boot"), "* ")
		if !ok || !strings.HasPrefix(line, "Boot") || len(num) != 4 {
			continue
		}
		if label, _, _ := strings.Cut(rest, "\t"); strings.TrimSpace(label) == "Escapement" {
			_ = exec.Command("efibootmgr", "--quiet", "--bootnum", num, "--delete-bootnum").Run()
		}
	}
	if err := exec.Command("efibootmgr", "--quiet", "--create", "--disk", disk, "--part", fmt.Sprint(part),
		"--label", "Escapement", "--loader", chronographLoader).Run(); err != nil {
		fmt.Println("  (the firmware didn't accept a boot entry; the fallback path will boot Escapement)")
	}
	return nil
}

// copyFile copies src to dst, making dst's directory if needed. It writes
// to a temporary name and renames, so the firmware never finds half a file
// if the power goes during the copy.
func copyFile(src, dst string) error {
	in, err := os.Open(src)
	if err != nil {
		return err
	}
	defer in.Close()
	if err := os.MkdirAll(filepath.Dir(dst), 0o755); err != nil {
		return err
	}
	tmp := dst + ".new"
	out, err := os.Create(tmp)
	if err != nil {
		return err
	}
	if _, err := io.Copy(out, in); err != nil {
		out.Close()
		return err
	}
	// Sync before rename: FAT (the EFI partition) is not forgiving.
	if err := out.Sync(); err != nil {
		out.Close()
		return err
	}
	if err := out.Close(); err != nil {
		return err
	}
	return os.Rename(tmp, dst)
}

// swapLabel is the swap partition's GPT name (internal/install.SwapLabel),
// which the boot image finds it by.
const swapLabel = "escapement-swap"

// resumeArgs are the kernel options that bring a hibernated system back:
// which swap holds the saved memory. Without them the boot image never
// looks, and a hibernated machine starts afresh, losing everything that
// was open. Plain swap is named by its partition's label; encrypted swap
// is unlocked by the boot image first (asking for the passphrase), then
// resumed from as dracut names it, luks-UUID. No swap partition, no
// options (and Titanium offers no Hibernate).
func resumeArgs() string {
	dev := "/dev/disk/by-partlabel/" + swapLabel
	if _, err := os.Stat(dev); err != nil {
		return ""
	}
	out, err := exec.Command("blkid", "-o", "export", dev).Output()
	if err != nil {
		return ""
	}
	return resumeFor(string(out))
}

// resumeFor turns blkid's description of the swap partition into the
// options (split out to be tested without a disk).
func resumeFor(blkid string) string {
	fields := map[string]string{}
	for _, line := range strings.Split(blkid, "\n") {
		if k, v, ok := strings.Cut(line, "="); ok {
			fields[k] = v
		}
	}
	switch fields["TYPE"] {
	case "swap":
		return " resume=PARTLABEL=" + swapLabel
	case "crypto_LUKS":
		if u := fields["UUID"]; u != "" {
			return " rd.luks.uuid=" + u + " resume=/dev/mapper/luks-" + u
		}
	}
	return ""
}
