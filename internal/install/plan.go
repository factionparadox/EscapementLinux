package install

import (
	"fmt"
	"strings"
	"time"
)

// Root is where the new system is assembled before first boot.
const Root = "/mnt"

// Pool is the ZFS pool name every Escapement system uses.
const Pool = "rpool"

// Step is one thing the installer does. Exactly one of Args or File is set.
type Step struct {
	Title string // shown to the person, in plain words

	Args  []string // a command to run
	Stdin string   // fed to the command; never logged
	// Secret marks Stdin as a passphrase, so logs show only that one was given.
	Secret bool

	File     string // a file to write, under Root unless Abs is set
	Abs      bool   // File is an absolute path on the live system, not under Root
	Contents string
	Mode     uint32
}

// Command renders the step as a shell-like line for logs and dry runs.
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

// Plan builds the ordered list of steps for an install. It does nothing by
// itself: Run carries it out, and a dry run only prints it.
func Plan(c Choices, now time.Time) ([]Step, error) {
	if err := c.Check(); err != nil {
		return nil, err
	}
	d := c.Disk
	boot, swap, zfsPart := d.Partition(1), d.Partition(2), d.Partition(3)
	swapGB := c.SwapGB
	if swapGB <= 0 {
		swapGB = 8
	}

	var s []Step
	add := func(title string, args ...string) { s = append(s, Step{Title: title, Args: args}) }

	// 1. Disk
	add("Clearing old signatures from "+d.Path, "wipefs", "--all", d.Path)
	add("Removing the old partition table", "sgdisk", "--zap-all", d.Path)
	add("Making the boot, swap and ZFS partitions", "sgdisk",
		"-n1:1M:+512M", "-t1:EF00", "-c1:BOOT",
		fmt.Sprintf("-n2:0:+%dG", swapGB), "-t2:8200", "-c2:swap",
		"-n3:0:0", "-t3:BF00", "-c3:escapement",
		d.Path)
	add("Telling the kernel about the new partitions", "partx", "--update", d.Path)
	add("Formatting the boot partition", "mkfs.vfat", "-F", "32", "-n", "BOOT", boot)

	// 2. Swap, encrypted with the same passphrase when the pool is.
	swapDev := swap
	if c.Encrypt {
		s = append(s,
			Step{Title: "Encrypting swap", Args: []string{"cryptsetup", "luksFormat", "--batch-mode", "--key-file=-", swap}, Stdin: c.Passphrase, Secret: true},
			Step{Title: "Unlocking swap", Args: []string{"cryptsetup", "open", "--key-file=-", swap, "swap"}, Stdin: c.Passphrase, Secret: true},
		)
		swapDev = "/dev/mapper/swap"
	}
	add("Preparing swap for hibernation", "mkswap", "--label", "swap", swapDev)

	// 3. Pool
	create := []string{"zpool", "create", "-f",
		"-o", "ashift=12", "-o", "autotrim=on",
		"-O", "compression=zstd", "-O", "acltype=posixacl", "-O", "xattr=sa",
		"-O", "relatime=on", "-O", "normalization=formD",
		"-O", "mountpoint=none", "-O", "canmount=off",
	}
	if c.Encrypt {
		// The key goes through a file in RAM so nothing depends on how zpool
		// reads a prompt without a terminal; it is deleted straight after,
		// and the pool is switched to asking at boot.
		s = append(s, Step{Title: "Holding the passphrase in memory", File: keyFile, Abs: true, Contents: c.Passphrase, Mode: 0o600, Secret: true})
		create = append(create, "-O", "encryption=aes-256-gcm", "-O", "keyformat=passphrase", "-O", "keylocation=file://"+keyFile)
	}
	create = append(create, "-R", Root, Pool, zfsPart)
	add("Creating the ZFS pool", create...)
	if c.Encrypt {
		add("Asking for the passphrase at boot from now on", "zfs", "set", "keylocation=prompt", Pool)
		add("Forgetting the passphrase", "rm", "-f", keyFile)
	}

	// 4. Datasets: the store is shared, each generation gets a boot environment,
	// state is snapshotted per generation, logs are never rolled back.
	add("Making the boot environments dataset", "zfs", "create", "-o", "mountpoint=none", Pool+"/ROOT")
	add("Making generation 1", "zfs", "create", "-o", "mountpoint=/", "-o", "canmount=noauto", Pool+"/ROOT/gen-1")
	add("Mounting generation 1", "zfs", "mount", Pool+"/ROOT/gen-1")
	add("Making the package store", "zfs", "create", "-o", "mountpoint=/store", Pool+"/store")
	add("Making system state (/var)", "zfs", "create", "-o", "mountpoint=/var", Pool+"/var")
	add("Making logs (/var/log, never rolled back)", "zfs", "create", "-o", "mountpoint=/var/log", Pool+"/log")
	add("Making your home", "zfs", "create", "-o", "mountpoint=/home", Pool+"/home")
	add("Choosing generation 1 to start from", "zpool", "set", "bootfs="+Pool+"/ROOT/gen-1", Pool)

	// 5. Boot partition
	add("Making the boot mount point", "mkdir", "-p", Root+"/boot/efi")
	add("Mounting the boot partition", "mount", boot, Root+"/boot/efi")

	// 6. Config, then generation 1 built from it.
	s = append(s, Step{
		Title:    "Writing your config",
		File:     "/etc/escapement/config.star",
		Contents: RenderConfig(c, now),
		Mode:     0o644,
	})
	add("Building generation 1 from your config", "sys", "install", "--root", Root, "--config", Root+"/etc/escapement/config.star")
	add("Installing the boot menu", "sys", "boot", "install", "--esp", Root+"/boot/efi")

	// 7. Pair state with the first generation.
	add("Snapshotting system state for generation 1", "zfs", "snapshot", Pool+"/var@gen-1")
	add("Snapshotting your home for generation 1", "zfs", "snapshot", Pool+"/home@gen-1")

	// 8. Let go of everything so first boot finds it clean.
	add("Unmounting", "umount", "--recursive", Root)
	if c.Encrypt {
		add("Locking swap", "cryptsetup", "close", "swap")
	}
	add("Exporting the pool", "zpool", "export", Pool)

	return s, nil
}

// keyFile lives on the live system's /run, which is in RAM.
const keyFile = "/run/escapement-pool.key"
