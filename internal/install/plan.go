package install

// plan.go turns the person's choices into the exact list of commands the
// installer will run. Keeping the plan as plain data, rather than running
// commands as we go, buys three things:
//
//   - a dry run is just "print the plan", so it can never drift from the
//     real thing;
//   - the tests can check the whole install (which disk is touched, what
//     order things happen in, that no secret leaks) without a real disk;
//   - the progress screen knows every step in advance and can show them.

import (
	"fmt"
	"strings"
	"time"
)

// Root is where the new system is mounted and assembled before its first
// boot. zpool create's -R (altroot) puts every dataset under here, so a
// dataset whose mountpoint is "/home" appears at /mnt/home during install
// and at /home once the machine boots from it.
const Root = "/mnt"

// Pool is the ZFS pool name every Escapement system uses. Fixing it means
// wind, the boot menu and the docs can all say "rpool" without looking it up.
const Pool = "rpool"

// SwapLabel is the GPT name of the swap partition, which lark-init finds
// it by at boot. Distinctive, so it is never confused with the swap of a
// system installed beside Escapement.
const SwapLabel = "escapement-swap"

// keyFile holds the encryption passphrase for the few seconds zpool needs
// it. /run on the live system is a tmpfs, so the file only ever exists in
// RAM and is gone at power-off even if the rm step never runs.
const keyFile = "/run/escapement-pool.key"

// Step is one thing the installer does: either run a command or write a
// file. Exactly one of Args or File is set.
type Step struct {
	// Title is what the person sees on the progress screen, in plain words.
	Title string

	// Args is the command and its arguments, run directly (no shell), so
	// nothing in a disk model or a user's name can be read as shell syntax.
	Args []string
	// Stdin is fed to the command. It is never written to the log.
	Stdin string
	// Secret marks the step as carrying a passphrase, in Stdin or Contents,
	// so the log says "passphrase" instead of showing anything about it.
	Secret bool

	// File is the path to write. It is relative to Root (the new system)
	// unless Abs is set, in which case it is a path on the live system.
	File     string
	Abs      bool
	Contents string
	Mode     uint32
}

// Command renders the step as one readable line, for the log and for dry
// runs. It is the only way a step is ever shown, which is what keeps
// secrets out: this function never prints Stdin or a secret file's contents.
func (s Step) Command() string {
	if s.File != "" {
		where := s.File
		if !s.Abs {
			where = Root + s.File
		}
		if s.Secret {
			return fmt.Sprintf("write %s (passphrase, mode %o)", where, s.Mode)
		}
		return fmt.Sprintf("write %s (%d bytes, mode %o)", where, len(s.Contents), s.Mode)
	}
	line := strings.Join(s.Args, " ")
	if s.Stdin != "" {
		if s.Secret {
			line += "   ← passphrase on stdin"
		} else {
			line += "   ← input on stdin"
		}
	}
	return line
}

// configText is the config to install: the person's own edit of it, or
// the one made from their answers.
func configText(c Choices, now time.Time) string {
	if c.ConfigText != "" {
		return c.ConfigText
	}
	return RenderConfig(c, now)
}

// Plan builds the ordered list of steps for an install. It changes nothing
// itself: Runner.Do carries the steps out one at a time, and a dry run only
// prints them. now is passed in (rather than read here) so tests get the
// same config file every time.
func Plan(c Choices, now time.Time) ([]Step, error) {
	if err := c.Check(); err != nil {
		return nil, err
	}

	d := c.Disk
	// The three partitions' numbers: 1, 2 and 3 on an erased disk, or the
	// lowest numbers free when installing beside what's already there.
	nums := [3]int{1, 2, 3}
	if c.Alongside {
		nums = d.NextNumbers
	}
	boot, swap, zfsPart := d.Partition(nums[0]), d.Partition(nums[1]), d.Partition(nums[2])
	bootNum := nums[0]
	// On partitions the person chose, those are the paths, whatever their
	// numbers; swap may be none at all.
	pick := c.Picked
	if pick != nil {
		boot, swap, zfsPart, bootNum = pick.Boot.Path, pick.Swap.Path, pick.Pool.Path, pick.Boot.Num
	}
	sharedBoot := pick != nil && pick.SharedBoot()

	// Swap is sized to hold all of RAM so the laptop can hibernate. The
	// installer fills SwapGB from /proc/meminfo; 8 GB is only a fallback for
	// callers (like tests) that leave it out.
	swapGB := c.SwapGB
	if swapGB <= 0 {
		swapGB = 8
	}

	var s []Step
	add := func(title string, args ...string) { s = append(s, Step{Title: title, Args: args}) }

	// ── 1. The disk ──────────────────────────────────────────────────────
	//
	// Before anything on the disk changes: is all that's needed to finish
	// here? The live image's store has to be whole, since the new system
	// is copied from it, and the drivers for the pool and the boot
	// partition have to load. (An install once erased its partition and
	// only then found the boot partition's driver missing.)
	add("Checking nothing is missing from the stick", "wind", "verify", "--store", SeedStore)
	add("Loading the disk's drivers", "modprobe", "--all", "zfs", "vfat")
	switch {
	case pick != nil:
		// Only the chosen partitions are touched. wipefs clears each one's
		// old filesystem signature (an old Btrfs or ZFS label left behind
		// can confuse whatever reads the partition later); a shared EFI
		// partition is left alone.
		add("Clearing "+zfsPart+" for Escapement", "wipefs", "--all", zfsPart)
		if !sharedBoot {
			add("Clearing "+boot+" for the boot menu", "wipefs", "--all", boot)
		}
		if swap != "" {
			add("Clearing "+swap+" for swap", "wipefs", "--all", swap)
		}
		// Then their types and names in the partition table, in one sgdisk
		// call: the pool's as Solaris/ZFS, swap's named escapement-swap
		// (how lark-init finds it at boot). Other partitions' entries are
		// left exactly as they are.
		args := []string{"sgdisk", fmt.Sprintf("-t%d:BF00", pick.Pool.Num), fmt.Sprintf("-c%d:escapement", pick.Pool.Num)}
		if !sharedBoot {
			args = append(args, fmt.Sprintf("-t%d:EF00", bootNum), fmt.Sprintf("-c%d:Escapement boot", bootNum))
		}
		if swap != "" {
			args = append(args, fmt.Sprintf("-t%d:8200", pick.Swap.Num), fmt.Sprintf("-c%d:%s", pick.Swap.Num, SwapLabel))
		}
		add("Marking the chosen partitions as Escapement's", append(args, d.Path)...)
	case c.Alongside:
		// Three partitions, in one sgdisk call so the table is written
		// once. Escapement still gets an EFI partition of its own:
		// Windows' is usually 100 MB, too small for the Chronograph, and
		// nothing of theirs is touched. sgdisk's default start (0) is the
		// start of the largest free block, and its default end (0) that
		// block's end: so the three go one after another into the free
		// space the disk page measured.
		add(fmt.Sprintf("Making Escapement's partitions in the free space on %s", d.Path), "sgdisk",
			fmt.Sprintf("-n%d:0:+512M", nums[0]), fmt.Sprintf("-t%d:EF00", nums[0]), fmt.Sprintf("-c%d:Escapement boot", nums[0]),
			fmt.Sprintf("-n%d:0:+%dG", nums[1], swapGB), fmt.Sprintf("-t%d:8200", nums[1]), fmt.Sprintf("-c%d:%s", nums[1], SwapLabel),
			fmt.Sprintf("-n%d:0:0", nums[2]), fmt.Sprintf("-t%d:BF00", nums[2]), fmt.Sprintf("-c%d:escapement", nums[2]),
			d.Path)
	default:
		// wipefs removes filesystem, RAID and ZFS labels first. Without
		// it, an old ZFS label at the end of the disk can make the new
		// pool's import ambiguous later.
		add("Clearing old signatures from "+d.Path, "wipefs", "--all", d.Path)
		// --zap-all destroys both the main and backup GPT and any MBR.
		add("Removing the old partition table", "sgdisk", "--zap-all", d.Path)
		// Three partitions:
		//   boot  512 MB  EFI system partition (type EF00), holds the boot menu
		//   swap          Linux swap (8200), sized for hibernation
		//   zfs   rest    Solaris/ZFS (BF00), the whole pool
		// "1M" as the first start aligns everything to 1 MiB, which suits
		// both 4K-sector and SSD erase blocks.
		add("Making the boot, swap and ZFS partitions", "sgdisk",
			"-n1:1M:+512M", "-t1:EF00", "-c1:BOOT",
			fmt.Sprintf("-n2:0:+%dG", swapGB), "-t2:8200", "-c2:"+SwapLabel,
			"-n3:0:0", "-t3:BF00", "-c3:escapement",
			d.Path)
	}
	// partx re-reads the table so /dev/…p1 etc. exist (and have their new
	// names) before we use them. (partprobe would also do, but partx is in
	// util-linux, which is already needed for wipefs and mount.)
	add("Telling the kernel about the partitions", "partx", "--update", d.Path)
	if !sharedBoot {
		add("Formatting the boot partition", "mkfs.vfat", "-F", "32", "-n", "BOOT", boot)
	}

	// ── 2. Swap ──────────────────────────────────────────────────────────
	//
	// Hibernation writes the whole of RAM to swap, so on an encrypted
	// system an unencrypted swap would leak everything that was open. When
	// the pool is encrypted, swap is put inside LUKS with the same
	// passphrase. --key-file=- makes cryptsetup read the key from stdin
	// exactly as given (no trailing newline), which matches what the person
	// will type at boot.
	//
	// A swap partition another system already uses keeps its UUID when it
	// isn't encrypted, so that system (which finds it by UUID) goes on
	// using it too.
	swapDev := swap
	if swap != "" && c.Encrypt {
		s = append(s,
			Step{Title: "Encrypting swap", Args: []string{"cryptsetup", "luksFormat", "--batch-mode", "--key-file=-", swap}, Stdin: c.Passphrase, Secret: true},
			Step{Title: "Unlocking swap", Args: []string{"cryptsetup", "open", "--key-file=-", swap, "swap"}, Stdin: c.Passphrase, Secret: true},
		)
		swapDev = "/dev/mapper/swap"
	}
	if swap != "" {
		mk := []string{"mkswap", "--label", "swap"}
		if pick != nil && !c.Encrypt && pick.Swap.FSType == "swap" && pick.Swap.UUID != "" {
			mk = append(mk, "--uuid", pick.Swap.UUID)
		}
		add("Preparing swap for hibernation", append(mk, swapDev)...)
	}

	// ── 3. The pool ──────────────────────────────────────────────────────
	//
	// Pool properties (-o):
	//   ashift=12      4 KiB sectors; right for every modern SSD, and
	//                  can't be changed after creation
	//   autotrim=on    pass TRIM to the SSD as space is freed
	// Dataset defaults inherited by everything (-O):
	//   compression=zstd     smaller and usually faster than uncompressed
	//   acltype=posixacl,
	//   xattr=sa             Linux ACLs, stored efficiently in the dnode
	//   relatime=on          don't write on every read
	//   normalization=formD  "é" typed two ways is one file name, not two
	//   mountpoint=none,
	//   canmount=off         the pool root holds nothing; datasets below do
	create := []string{"zpool", "create", "-f",
		"-o", "ashift=12", "-o", "autotrim=on",
		"-O", "compression=zstd", "-O", "acltype=posixacl", "-O", "xattr=sa",
		"-O", "relatime=on", "-O", "normalization=formD",
		"-O", "mountpoint=none", "-O", "canmount=off",
	}
	if c.Encrypt {
		// ZFS native encryption on the pool root, so every dataset under it
		// inherits it. The key is given through a file in RAM rather than a
		// prompt, because zpool's behaviour when its prompt has no terminal
		// isn't something to bet a disk on. Straight after creation the pool
		// is switched to keylocation=prompt, which is what the boot menu
		// uses to ask for the passphrase, and the file is deleted.
		s = append(s, Step{Title: "Holding the passphrase in memory", File: keyFile, Abs: true, Contents: c.Passphrase, Mode: 0o600, Secret: true})
		create = append(create, "-O", "encryption=aes-256-gcm", "-O", "keyformat=passphrase", "-O", "keylocation=file://"+keyFile)
	}
	create = append(create, "-R", Root, Pool, zfsPart)
	add("Creating the ZFS pool", create...)
	if c.Encrypt {
		add("Asking for the passphrase at boot from now on", "zfs", "set", "keylocation=prompt", Pool)
		add("Forgetting the passphrase", "rm", "-f", keyFile)
	}

	// ── 4. Datasets ──────────────────────────────────────────────────────
	//
	// The layout is the heart of Escapement's design:
	//
	//   ROOT/gen-N  one boot environment per generation. Holds /etc and the
	//               generated rc scripts, all pointing into the store. Small.
	//               canmount=noauto because only the one being booted should
	//               mount at /, never all of them at once.
	//   store       the package store, shared by every generation. Paths are
	//               only ever added, so it never needs rolling back.
	//   var         system state. Snapshotted as @gen-N when generation N is
	//               made, so going back to N also brings back N's state.
	//   log         /var/log, kept apart from var so a rollback never loses
	//               the logs explaining why you rolled back.
	//   home        your files. Snapshotted with each generation, but only
	//               ever restored when you ask; never rolled back on its own.
	add("Making the boot environments dataset", "zfs", "create", "-o", "mountpoint=none", Pool+"/ROOT")
	add("Making generation 1", "zfs", "create", "-o", "mountpoint=/", "-o", "canmount=noauto", Pool+"/ROOT/gen-1")
	// noauto means it won't mount itself, so mount it explicitly for install.
	add("Mounting generation 1", "zfs", "mount", Pool+"/ROOT/gen-1")
	add("Making the package store", "zfs", "create", "-o", "mountpoint=/store", Pool+"/store")
	add("Making system state (/var)", "zfs", "create", "-o", "mountpoint=/var", Pool+"/var")
	add("Making logs (/var/log, never rolled back)", "zfs", "create", "-o", "mountpoint=/var/log", Pool+"/log")
	add("Making your home", "zfs", "create", "-o", "mountpoint=/home", Pool+"/home")
	// The Wi-Fi network the installer joined, so the new system joins it
	// by itself on first boot: a NetworkManager connection, which it
	// keeps in /var/lib/NetworkManager, on the var dataset just made.
	if c.Wifi != nil {
		name, contents := NetworkManagerFile(*c.Wifi, c.WifiPassphrase)
		s = append(s, Step{Title: "Remembering the Wi-Fi network " + c.Wifi.SSID,
			File: "/var/lib/NetworkManager/system-connections/" + name, Contents: contents, Mode: 0o600, Secret: c.Wifi.Secured()})
	}
	// bootfs is the pool property the boot menu reads to know which boot
	// environment to start by default. Switching generations is, at heart,
	// changing this one property.
	add("Choosing generation 1 to start from", "zpool", "set", "bootfs="+Pool+"/ROOT/gen-1", Pool)

	// ── 5. The boot partition ────────────────────────────────────────────
	add("Making the boot mount point", "mkdir", "-p", Root+"/boot/efi")
	add("Mounting the boot partition", "mount", boot, Root+"/boot/efi")

	// ── 6. Config, then generation 1 built from it ───────────────────────
	//
	// The config is written first and generation 1 is built *from* it by
	// wind, exactly as every later generation will be. There is no special
	// "installed" state that differs from what the config describes.
	s = append(s, Step{
		Title:    "Writing your config",
		File:     "/etc/escapement/config.star",
		Contents: configText(c, now),
		Mode:     0o644,
	})
	// --seed /store: every package the live image itself runs from is
	// copied from its store rather than downloaded, which is all of them
	// for an install like the image's own. Anything else is downloaded.
	add("Building generation 1 from your config", "wind", "install", "--root", Root, "--config", Root+"/etc/escapement/config.star", "--seed", SeedStore)
	// --disk and --part also give the firmware a boot entry for it, first
	// in its boot order.
	// On a shared EFI partition, --keep-fallback leaves the other
	// system's EFI/BOOT/BOOTX64.EFI where it is; the firmware entry
	// starts Escapement instead.
	bootArgs := []string{"wind", "boot", "install", "--esp", Root + "/boot/efi", "--disk", d.Path, "--part", fmt.Sprint(bootNum)}
	if sharedBoot {
		bootArgs = append(bootArgs, "--keep-fallback")
	}
	add("Installing the boot menu", bootArgs...)

	// ── 7. Pair state with the first generation ──────────────────────────
	//
	// Every generation N has a matching var@gen-N (and home@gen-N). Taking
	// them here means generation 1 has its pair like all the rest.
	add("Snapshotting system state for generation 1", "zfs", "snapshot", Pool+"/var@gen-1")
	add("Snapshotting your home for generation 1", "zfs", "snapshot", Pool+"/home@gen-1")

	// ── 8. Let go of everything ──────────────────────────────────────────
	//
	// Exporting the pool marks it cleanly closed. A pool that was not
	// exported looks "in use by another system" on first boot and would
	// need a forced import.
	add("Unmounting", "umount", "--recursive", Root)
	if c.Encrypt && swap != "" {
		add("Locking swap", "cryptsetup", "close", "swap")
	}
	add("Exporting the pool", "zpool", "export", Pool)

	return s, nil
}
