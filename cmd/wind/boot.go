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

	targets := []string{
		filepath.Join(*esp, "EFI", "BOOT", "BOOTX64.EFI"),
		filepath.Join(*esp, "EFI", "escapement", "chronograph.efi"),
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
	actions = append(actions, zfsgen.Action{
		Title: "Setting how generations are started",
		Args:  []string{"zfs", "set", "org.zfsbootmenu:commandline=" + cmdline, zfsgen.Pool + "/ROOT"},
	})

	r := zfsgen.Runner{DryRun: *dry, Out: os.Stdout}
	return r.Run(actions, nil)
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
