package main

import (
	"errors"
	"flag"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"time"

	"github.com/factionparadox/EscapementLinux/internal/recipe"
	"github.com/factionparadox/EscapementLinux/internal/store"
)

// wind iso builds Escapement's live image: a USB stick or DVD image that
// boots (UEFI) into the installer.
//
// The live system is an ordinary generation, made from a config.star with
// system(live = True) (live/config.star in the repository), so it is built
// exactly as an installed system is: the same recipes, the same store, the
// same init. What differs is only how it is packed:
//
//	ESCAPEMENT.iso
//	├─ LiveOS/squashfs.img   the generation's whole root, store included,
//	│                        compressed; it runs from RAM with an overlay
//	│                        on top, so the live system can write anywhere
//	├─ boot/vmlinuz          the generation's kernel
//	├─ boot/initramfs.img    a dracut initramfs that finds the image by its
//	│                        label (ESCAPEMENT) and boots the squashfs
//	└─ (EFI partition)       GRUB, built as one EFI file, which starts them
//
// The live image's /store is also what the installer copies packages from
// (wind install --seed /store), so an install like the image's own needs no
// network at all.
//
// Everything is made with tools from the store (dracut from the live
// generation itself; squashfs-tools, xorriso, GRUB, dosfstools and mtools in
// a jail of their own), so the machine making the image needs nothing but
// wind, root, and a network connection for the first download.
func cmdISO(args []string) error {
	fs := flag.NewFlagSet("iso", flag.ExitOnError)
	path := fs.String("config", "live/config.star", "the live system's config.star")
	out := fs.String("out", "escapement.iso", "the image to write")
	work := fs.String("work", "", "scratch folder (default: a new one in the store's scratch space, removed afterwards)")
	label := fs.String("label", "ESCAPEMENT", "the image's volume label, which the initramfs looks for")
	serial := fs.Bool("serial", false, "also use the first serial port as a console (for virtual machines and servers)")
	sf := addStoreFlags(fs)
	fs.Parse(args)

	if !store.CanJail() {
		return errors.New("making the live image needs root (for chroot and unshare)")
	}
	now := time.Now()
	cfg, tree, err := load(*path, now)
	if err != nil {
		return err
	}
	if !cfg.System.Live {
		return fmt.Errorf("%s isn't a live system: its system() needs live = True", *path)
	}
	absOut, err := filepath.Abs(*out)
	if err != nil {
		return err
	}

	// ── The live generation's packages ─────────────────────────────────
	fmt.Println("Getting the live system's packages")
	plan, err := planPackages(cfg, sf)
	if err != nil {
		return err
	}
	st, err := openStore(*sf.store, "/store", cfg, sf.seeds(*sf.store))
	if err != nil {
		return err
	}
	boot, err := realise(st, plan)
	if err != nil {
		return err
	}
	kernel, kver := "", ""
	for _, b := range boot {
		if base := filepath.Base(b); strings.HasPrefix(base, "vmlinuz-") {
			kernel, kver = b, strings.TrimPrefix(base, "vmlinuz-")
		}
	}
	if kernel == "" {
		return errors.New("the live system has no kernel: add linux to its packages")
	}

	// ── The tools to pack it with ──────────────────────────────────────
	fmt.Println("Getting the image tools")
	toolsPlan, err := planPackageList(isoTools, sf)
	if err != nil {
		return err
	}
	if _, err := realise(st, toolsPlan); err != nil {
		return err
	}

	// ── Scratch space ──────────────────────────────────────────────────
	dir := *work
	if dir == "" {
		if dir, err = st.TempDir("iso"); err != nil {
			return err
		}
		defer os.RemoveAll(dir)
	}
	root := filepath.Join(dir, "root")  // the live system's /
	isoDir := filepath.Join(dir, "iso") // what goes on the image
	for _, d := range []string{root, filepath.Join(isoDir, "boot"), filepath.Join(isoDir, "LiveOS")} {
		if err := os.MkdirAll(d, 0o755); err != nil {
			return err
		}
	}

	// ── The live system's root: the generation and its store ───────────
	fmt.Println("Writing the live system")
	tree = withProfileFiles(tree.WithProfile(st.LogicalPath(plan.profile), boot).WithInit(initBinary(st, plan)), st, plan)
	tree = tree.WithManifest(1, 0, now.UTC().Format(time.RFC3339), cfg.Packages)
	if err := tree.Write(root); err != nil {
		return err
	}
	liveStore := filepath.Join(root, "store")
	if err := os.MkdirAll(liveStore, 0o755); err != nil {
		return err
	}
	entries := plan.entries()

	// Packages the config carries ride along in the image's store, outside
	// its profile, for the installer to copy (the hardware packages it
	// adds, say), so those installs need no network either.
	if len(cfg.Carry) > 0 {
		fmt.Println("Getting the packages it carries for the installer")
		carryPlan, err := planPackageList(cfg.Carry, sf)
		if err != nil {
			return err
		}
		if _, err := realise(st, carryPlan); err != nil {
			return err
		}
		have := map[string]bool{}
		for _, e := range entries {
			have[e] = true
		}
		for _, r := range carryPlan.order {
			if r.InProfile && !have[r.Name] {
				have[r.Name] = true
				entries = append(entries, r.Name)
			}
		}
	}
	for _, e := range entries {
		if err := run("cp", "-a", st.Path(e), filepath.Join(liveStore, e)); err != nil {
			return fmt.Errorf("copying %s into the image: %w", e, err)
		}
	}

	// Everything on the image must be whole by itself: a link to a package
	// this machine has but the image doesn't works here, and nowhere else.
	if err := checkStore(liveStore, "/store"); err != nil {
		return fmt.Errorf("the image would be missing files, so it wasn't made: %w", err)
	}

	// ── The live initramfs, made by the live system's own dracut ───────
	// dmsquash-live finds the device labelled ESCAPEMENT, mounts
	// LiveOS/squashfs.img from it, puts an overlay in RAM on top and
	// starts /sbin/init (lark-init) from there.
	fmt.Println("Making the live initramfs")
	jailDir := st.InJail(dir)
	var workBind []string
	if !strings.HasPrefix(dir+"/", st.Root+"/") {
		workBind = []string{dir}
	}
	err = st.RunJailed(store.Jail{
		Profile: st.LogicalPath(plan.profile),
		Binds:   workBind,
		Env:     []string{"PATH=/usr/bin", "TMPDIR=/tmp", "HOME=/root", "LANG=C.UTF-8"},
	}, []string{"/usr/bin/dracut", "--force", "--quiet", "--no-hostonly", "--no-hostonly-cmdline",
		"--add", "dmsquash-live", "--omit", "zfs plymouth network",
		"--compress", "zstd", "--kver", kver, jailDir + "/iso/boot/initramfs.img"}, os.Stdout, os.Stderr)
	if err != nil {
		return fmt.Errorf("making the live initramfs: %w", err)
	}
	if err := run("cp", kernel, filepath.Join(isoDir, "boot", "vmlinuz")); err != nil {
		return err
	}

	// ── Pack it ────────────────────────────────────────────────────────
	fmt.Println("Packing the image (the squashfs takes a while)")
	extra := ""
	if *serial {
		// The serial port first and the screen last: the last console=
		// is the one the init writes to, and that stays the screen.
		extra = " console=ttyS0,115200 console=tty0"
	}
	grubCfg := fmt.Sprintf(grubConfig, *label, *label, extra)
	if err := os.WriteFile(filepath.Join(dir, "grub.cfg"), []byte(grubCfg), 0o644); err != nil {
		return err
	}
	// The output folder is bound into the jail; so is the scratch folder,
	// if --work put it outside the store (inside, the jail has it anyway).
	binds := []string{filepath.Dir(absOut)}
	if !strings.HasPrefix(dir+"/", st.Root+"/") {
		binds = append(binds, dir)
	}
	err = st.RunJailed(store.Jail{
		Profile: st.LogicalPath(toolsPlan.profile),
		Binds:   binds,
		Env: []string{"PATH=/usr/bin", "TMPDIR=/tmp", "HOME=/root", "LANG=C.UTF-8",
			"W=" + jailDir, "OUT=" + absOut, "LABEL=" + *label},
	}, []string{"/usr/bin/bash", "-e", "-c", packScript}, os.Stdout, os.Stderr)
	if err != nil {
		return fmt.Errorf("packing the image: %w", err)
	}
	fi, err := os.Stat(absOut)
	if err != nil {
		return err
	}
	fmt.Printf("Wrote %s (%.1f GB). Write it to a USB stick, or boot it in a virtual machine.\n", absOut, float64(fi.Size())/1e9)
	return nil
}

// isoTools are the packages the image is packed with.
var isoTools = []string{"bash", "coreutils", "grep", "squashfs-tools", "libisoburn", "grub", "dosfstools", "mtools"}

// grubConfig starts the live system. The label is searched for, as the
// image may be a DVD, a USB stick or a virtual machine's disk.
// rd.overlay puts the writable layer in RAM.
const grubConfig = `search --no-floppy --set=root --label %s
set timeout=3
set default=0
menuentry "Escapement" {
	linux /boot/vmlinuz root=live:CDLABEL=%s rd.live.image rd.overlay quiet loglevel=3%s
	initrd /boot/initramfs.img
}
`

// packScript runs in the tools jail with $W the scratch folder, $OUT the
// image and $LABEL its label.
const packScript = `
cd "$W"
# The whole live root, compressed. The store inside it is most of it.
mksquashfs root iso/LiveOS/squashfs.img -comp zstd -Xcompression-level 15 -noappend -quiet -no-progress

# GRUB as one EFI file, with its config inside it, and only the modules
# it needs to find the image and start Linux.
mods="part_gpt part_msdos iso9660 search search_label linux normal echo all_video configfile"
grub-mkstandalone -O x86_64-efi -o BOOTX64.EFI \
	--modules="$mods" --install-modules="$mods" \
	"boot/grub/grub.cfg=grub.cfg"

# The EFI system partition the firmware starts it from, sized to fit.
rm -f efiboot.img
kb=$(( $(stat -c %s BOOTX64.EFI) / 1024 + 1024 ))
mkfs.fat -C -n ESCAPEMENT efiboot.img "$kb" >/dev/null
mmd -i efiboot.img ::/EFI ::/EFI/BOOT
mcopy -i efiboot.img BOOTX64.EFI ::/EFI/BOOT/BOOTX64.EFI

# A hybrid image: a DVD (El Torito) and a disk (GPT, with the EFI
# partition appended), so the same file boots from either.
xorriso -as mkisofs -iso-level 3 -full-iso9660-filenames -joliet -joliet-long -rational-rock \
	-volid "$LABEL" -appid "Escapement live" -publisher "Escapement" \
	-partition_offset 16 \
	-append_partition 2 C12A7328-F81F-11D2-BA4B-00A0C93EC93B efiboot.img \
	-appended_part_as_gpt \
	-eltorito-alt-boot -e --interval:appended_partition_2:all:: -no-emul-boot \
	-output "$OUT" iso 2>&1 | grep -v '^xorriso : UPDATE' || true
test -s "$OUT"
`

// planPackageList resolves a list of package names, as planPackages does
// for a config.
func planPackageList(names []string, f storeFlags) (packagePlan, error) {
	set, err := recipe.LoadDirs(strings.Split(*f.recipes, ":")...)
	if err != nil {
		return packagePlan{}, err
	}
	order, err := set.ResolveExact(names)
	if err != nil {
		return packagePlan{}, err
	}
	var entries []string
	for _, r := range order {
		if r.InProfile {
			entries = append(entries, r.Name)
		}
	}
	return packagePlan{order: order, profile: store.ProfileName(entries)}, nil
}

// run runs a command, with its output going to the person.
func run(argv ...string) error {
	cmd := exec.Command(argv[0], argv[1:]...)
	cmd.Stdout, cmd.Stderr = os.Stdout, os.Stderr
	return cmd.Run()
}
