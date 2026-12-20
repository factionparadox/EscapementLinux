package initd

import (
	"errors"
	"fmt"
	"github.com/factionparadox/EscapementLinux/internal/zfsgen"
	"os"
	"os/exec"
	"path/filepath"
	"strconv"
	"strings"
	"syscall"
	"unsafe"
)

// boot.go is the boot sequence: everything between the kernel starting
// PID 1 and the login prompt. The steps run in order; each is printed as
// it finishes, with ✓ or ✗. A step marked Critical stops the boot (and
// drops to an emergency shell) when it fails; the rest only warn, because
// a machine with no keymap set is still far more useful than no machine.

// step is one stage of boot.
type step struct {
	title    string
	critical bool
	run      func() error
}

// Boot brings the system up. It returns an error only if a critical step
// failed, in which case the caller should offer an emergency shell.
func (in *Init) Boot() error {
	fmt.Fprintln(in.Console, "\nEscapement is starting.")

	var rc map[string]string
	steps := []step{
		{"Mounting /proc", true, func() error {
			return mount("proc", "/proc", "proc", syscall.MS_NOSUID|syscall.MS_NODEV|syscall.MS_NOEXEC, "")
		}},
		{"Mounting /sys", true, func() error {
			return mount("sysfs", "/sys", "sysfs", syscall.MS_NOSUID|syscall.MS_NODEV|syscall.MS_NOEXEC, "")
		}},
		// The firmware's variables (its boot list among them), which
		// efibootmgr and `wind boot install` change. Only UEFI machines
		// have them, and Escapement only installs on those.
		{"Mounting the firmware's variables", false, func() error {
			if _, err := os.Stat("/sys/firmware/efi/efivars"); err != nil {
				return nil
			}
			return mount("efivarfs", "/sys/firmware/efi/efivars", "efivarfs", syscall.MS_NOSUID|syscall.MS_NODEV|syscall.MS_NOEXEC, "")
		}},
		{"Mounting /dev", true, func() error { return mount("devtmpfs", "/dev", "devtmpfs", syscall.MS_NOSUID, "mode=0755") }},
		// devpts gives terminals (ptys) to terminal emulators and ssh;
		// gid=5,mode=620 is the usual "tty" group arrangement.
		{"Mounting /dev/pts", false, func() error {
			return mountDir("devpts", "/dev/pts", "devpts", syscall.MS_NOSUID|syscall.MS_NOEXEC, "gid=5,mode=620,ptmxmode=666")
		}},
		{"Mounting /dev/shm", false, func() error {
			return mountDir("tmpfs", "/dev/shm", "tmpfs", syscall.MS_NOSUID|syscall.MS_NODEV, "mode=1777")
		}},
		// /run and /tmp are in RAM: they start empty every boot, and
		// nothing written there survives a power-off.
		{"Mounting /run", true, func() error { return mount("tmpfs", "/run", "tmpfs", syscall.MS_NOSUID|syscall.MS_NODEV, "mode=0755") }},
		{"Mounting /tmp", false, func() error { return mount("tmpfs", "/tmp", "tmpfs", syscall.MS_NOSUID|syscall.MS_NODEV, "mode=1777") }},
		{"Reading rc.conf", true, func() (err error) {
			rc, err = ReadSettingsFile(RCConf)
			in.Lid = rc["lid"]
			in.Saving = rc["power_saving"] == "yes"
			return err
		}},
		{"Setting the hostname", false, func() error { return syscall.Sethostname([]byte(rc["hostname"])) }},
		// The loopback interface (127.0.0.1), which programs talking to
		// themselves need whether or not there's a network.
		{"Bringing up the loopback", false, loopbackUp},
		// Every program, this init's helpers included, lives in /store:
		// /usr is a link into it. The initramfs mounted only the
		// generation itself, so the store comes next, before anything is
		// run. It is mounted by the kernel directly (zfsutil lets mount(2)
		// take a dataset whose mountpoint ZFS manages), since the zfs
		// program is itself in the store.
		{"Mounting the store", true, func() error {
			if rc["live"] == "yes" {
				return nil // the live image's store is inside the image
			}
			return mountStore()
		}},
		{"Starting the device manager", false, in.startDevices},
		// The live image has no pool, swap or state: it runs from the
		// image in RAM, so these three are only for an installed system.
		// Must come before /var is mounted: see zfsgen.RestoreState.
		{"Restoring state, if asked", false, func() error {
			if rc["live"] == "yes" {
				return nil
			}
			return in.run("wind", "boot", "restore-state")
		}},
		// Mounts every dataset whose canmount allows it: /store, /var,
		// /var/log and /home. The running generation is already at /.
		{"Mounting ZFS datasets", true, func() error {
			if rc["live"] == "yes" {
				return nil
			}
			return in.run("zfs", "mount", "-a")
		}},
		// Each person's home folder, the first time they're in the config
		// (generations make /etc/passwd, but /home is its own dataset,
		// kept apart from them, so nothing else makes the folder).
		{"Making home folders", false, makeHomes},
		// Each person's runtime folder, where their desktop session keeps
		// its sockets (Wayland's among them). With no logind to make them
		// at login, the init makes them at boot, in /run, so they start
		// empty every time.
		{"Making runtime folders", false, func() error { return makeRuntimeDirs("/etc/passwd", "/run/user") }},
		// /var/run and /var/lock are the old names for /run and
		// /run/lock, and plenty of programs still use them (iwd looks for
		// the system bus at /var/run/dbus). /var is its own dataset,
		// shared by every generation, so the links are made here.
		{"Linking /var/run to /run", false, varRunLinks},
		// What packages ask to have in place at boot, in their tmpfiles.d
		// files: folders under /var and /run their programs expect
		// (/var/lib/NAME, /run/NAME), and /tmp's X11 folders. /var is
		// mounted by now, and no service has started.
		{"Making what packages ask for (tmpfiles.d)", false, in.makeTmpfiles},
		{"Turning on swap", false, func() error {
			if rc["live"] == "yes" || rc["swap"] == "no" {
				return nil
			}
			return in.swapOn(rc["swap_encrypted"] == "yes")
		}},
		{"Setting the keyboard layout", false, func() error {
			if rc["keymap"] == "" || !have("loadkeys") {
				return nil
			}
			return in.run("loadkeys", rc["keymap"])
		}},
	}
	for _, s := range steps {
		err := s.run()
		mark := "✓"
		if err != nil {
			mark = "✗"
		}
		fmt.Fprintf(in.Console, "  %s %s", mark, s.title)
		if err != nil {
			fmt.Fprintf(in.Console, ": %v", err)
		}
		fmt.Fprintln(in.Console)
		if err != nil && s.critical {
			return fmt.Errorf("%s: %w", s.title, err)
		}
	}

	in.startServices(rc)
	// Passed before the logins start, so its line comes before the login
	// prompt rather than in the middle of it.
	if rc["live"] != "yes" {
		in.passTrial()
	}
	in.startLogins(rc["live"] == "yes")
	fmt.Fprintln(in.Console, "\nEscapement is up.")
	return nil
}

// passTrial tells the Chronograph that this generation started properly.
// A new generation's first boot is a trial (zfsgen.PropTrial): the
// Chronograph marks it "booting" as it starts it, and if it finds that
// mark still there at the next boot, the boot never got this far, so it
// starts the generation it grew from instead. Getting here, with every
// boot step done and the services started, is what "started properly"
// means. A failure to mark is only reported: the worst it does
// is send the next boot back to the previous generation.
func (in *Init) passTrial() {
	ds := zfsgen.RunningDataset()
	if ds == "" {
		return
	}
	passed, err := zfsgen.PassTrial(ds)
	switch {
	case err != nil:
		fmt.Fprintf(in.Console, "  ✗ Marking this generation as started properly: %v\n", err)
	case passed:
		fmt.Fprintln(in.Console, "  ✓ This generation started properly; it's no longer on trial")
	}
}

// run is a boot step that runs a command, output to the console. A non-zero
// exit is an error.
func (in *Init) run(argv ...string) error {
	con, _ := in.Console.(*os.File)
	ws, err := in.Reaper.Run(argv, [3]*os.File{nil, con, con})
	if err != nil {
		return err
	}
	if !ws.Exited() || ws.ExitStatus() != 0 {
		return errors.New(describeExit(ws))
	}
	return nil
}

// mount mounts a filesystem, treating "already mounted" as success: the
// initramfs often mounts /proc, /sys, /dev and /run itself and moves them
// across before starting us.
func mount(source, target, fstype string, flags uintptr, data string) error {
	err := syscall.Mount(source, target, fstype, flags, data)
	if errors.Is(err, syscall.EBUSY) {
		return nil
	}
	return err
}

// mountDir is mount for a mount point that may not exist yet (the ones
// inside /dev, which starts empty).
func mountDir(source, target, fstype string, flags uintptr, data string) error {
	if err := os.MkdirAll(target, 0o755); err != nil {
		return err
	}
	return mount(source, target, fstype, flags, data)
}

// startDevices starts udevd, which loads drivers and creates device nodes
// as hardware appears, then asks it to process everything already present
// and waits until it has. Without it, most hardware beyond the basics the
// kernel sets up alone (Wi-Fi firmware, input devices' permissions) won't
// work. udevd is run as a supervised service in the foreground, rather
// than forking itself into the background, so it is restarted if it dies.
func (in *Init) startDevices() error {
	path, err := lookPath("udevd")
	if err != nil {
		// Some systems install it under /usr/lib/udev.
		path = "/usr/lib/udev/udevd"
		if _, err := os.Stat(path); err != nil {
			return errors.New("udevd isn't installed")
		}
	}
	in.Add(ServiceSpec{Name: "udevd", Script: path, User: "root", Restart: "always", RestartDelay: "1s"})
	for _, args := range [][]string{
		{"udevadm", "trigger", "--action=add", "--type=subsystems"},
		{"udevadm", "trigger", "--action=add", "--type=devices"},
		{"udevadm", "settle", "--timeout=30"},
	} {
		if err := in.run(args...); err != nil {
			return err
		}
	}
	return nil
}

// swapPartitions are where the installer's swap partition can be, found by
// its GPT partition name so it doesn't matter which disk it ended up on:
// "escapement-swap" (a name no other system uses, so one installed beside
// another system's swap is never confused with it), then "swap", the name
// earlier installers gave it. Variables, so tests can point them elsewhere.
var swapPartitions = []string{"/dev/disk/by-partlabel/escapement-swap", "/dev/disk/by-partlabel/swap"}

// swapPartition returns the first of swapPartitions that exists, or the
// first one if none do (swapon then says what's missing).
func swapPartition() string {
	for _, p := range swapPartitions {
		if _, err := os.Stat(p); err == nil {
			return p
		}
	}
	return swapPartitions[0]
}

// swapOn turns swap on. Encrypted swap is normally unlocked already, by
// the boot image (which needs it open to resume from hibernation, and
// names it luks-UUID); only if it isn't does cryptsetup ask for the
// passphrase here, on the console.
func (in *Init) swapOn(encrypted bool) error {
	dev := swapPartition()
	if encrypted {
		if open := unlockedAs(dev); open != "" {
			dev = open
		} else {
			if err := in.runInteractive("cryptsetup", "open", dev, "swap"); err != nil {
				return err
			}
			dev = "/dev/mapper/swap"
		}
	}
	return in.run("swapon", dev)
}

// unlockedAs is where an encrypted partition is already open, by the
// name the boot image gives it (/dev/mapper/luks-UUID), or "".
func unlockedAs(dev string) string {
	out, err := exec.Command("blkid", "-s", "UUID", "-o", "value", dev).Output()
	if err != nil {
		return ""
	}
	m := "/dev/mapper/luks-" + strings.TrimSpace(string(out))
	if _, err := os.Stat(m); err != nil {
		return ""
	}
	return m
}

// runInteractive runs a command with the console as its stdin too, for the
// rare boot step that has to ask the person something.
func (in *Init) runInteractive(argv ...string) error {
	con, _ := in.Console.(*os.File)
	ws, err := in.Reaper.Run(argv, [3]*os.File{con, con, con})
	if err != nil {
		return err
	}
	if !ws.Exited() || ws.ExitStatus() != 0 {
		return errors.New(describeExit(ws))
	}
	return nil
}

// startServices starts the services rc.conf lists, in its order (wind has
// already put each one after everything in its "after" list).
func (in *Init) startServices(rc map[string]string) {
	names := strings.Fields(rc["services"])
	if len(names) > 0 {
		fmt.Fprintln(in.Console, "\nStarting services:")
	}
	for _, name := range names {
		spec, err := ReadService(ServicesDir, name)
		if err != nil {
			fmt.Fprintf(in.Console, "  ✗ %s: %v\n", name, err)
			continue
		}
		in.Add(spec)
		fmt.Fprintf(in.Console, "  ✓ %s\n", name)
	}
	// cron runs config.star's timers. It is started whenever /etc/crontab
	// has a job in it, so a timer() needs no service() alongside it.
	if hasJobs("/etc/crontab") && have("crond") {
		path, _ := lookPath("crond")
		// -n keeps crond in the foreground, so it can be supervised.
		in.Add(ServiceSpec{Name: "crond", Script: path, Args: []string{"-n"}, User: "root", Restart: "always", RestartDelay: "1s"})
		fmt.Fprintln(in.Console, "  ✓ crond (for timers)")
	}
}

// hasJobs reports whether a crontab has any line that isn't a comment.
func hasJobs(path string) bool {
	b, err := os.ReadFile(path)
	if err != nil {
		return false
	}
	for _, l := range strings.Split(string(b), "\n") {
		if l = strings.TrimSpace(l); l != "" && !strings.HasPrefix(l, "#") {
			return true
		}
	}
	return false
}

// startLogins puts a login prompt on the first three virtual consoles
// (ctrl+alt+F1 to F3). Each is a service that restarts whenever someone
// logs out, which is what makes the prompt come back.
//
// On the live image there is nobody to log in as: the first console runs
// the installer straight away (and again if it is quit), and the other two
// are root shells, for anyone who wants to look around first.
func (in *Init) startLogins(live bool) {
	getty := ""
	for _, g := range []string{"agetty", "getty"} {
		if p, err := lookPath(g); err == nil {
			getty = p
			break
		}
	}
	if getty == "" {
		fmt.Fprintln(in.Console, "  ✗ no getty installed: there will be no login prompt")
		return
	}
	for _, tty := range []string{"tty1", "tty2", "tty3"} {
		// --noclear keeps the boot messages on tty1 visible above the
		// prompt; "linux" is the terminal type of the kernel console.
		args := []string{"--noclear", tty, "linux"}
		if live {
			// --autologin skips the prompt. On tty1 it's the person
			// trying Escapement, whose login starts Titanium with the
			// installer open (or the installer alone on the console, with
			// no graphics: see titanium.sh); tty2 and 3 are root shells.
			who := "root"
			if p := livePerson("/etc/passwd"); tty == "tty1" && p != "" {
				who = p
			}
			args = append([]string{"--autologin", who}, args...)
		}
		in.Add(ServiceSpec{
			Name:         "login-" + tty,
			Script:       getty,
			Args:         args,
			User:         "root",
			Restart:      "always",
			RestartDelay: "0s",
		})
	}

	// A serial console, if the kernel was told to use one
	// (console=ttyS0,115200): servers, and virtual machines being
	// tested. On the live image it logs in as root, as tty2 and 3 do.
	if dev, baud := serialConsole(); dev != "" {
		args := []string{"--keep-baud", baud, dev, "vt100"}
		if live {
			args = append([]string{"--autologin", "root"}, args...)
		}
		in.Add(ServiceSpec{Name: "login-" + dev, Script: getty, Args: args, User: "root", Restart: "always", RestartDelay: "1s"})
	}
}

// livePerson is the live image's person: the first account in passwd
// with a person's number (1000 and up), "" if there's none.
func livePerson(passwd string) string {
	b, err := os.ReadFile(passwd)
	if err != nil {
		return ""
	}
	for _, line := range strings.Split(string(b), "\n") {
		f := strings.Split(line, ":")
		if len(f) < 7 {
			continue
		}
		if uid, err := strconv.Atoi(f[2]); err == nil && uid >= 1000 && uid < 60000 {
			return f[0]
		}
	}
	return ""
}

// serialConsole returns the serial console named on the kernel command
// line (console=ttyS0,115200 gives "ttyS0", "115200"), or "" if none is.
func serialConsole() (dev, baud string) {
	b, err := os.ReadFile("/proc/cmdline")
	if err != nil {
		return "", ""
	}
	for _, f := range strings.Fields(string(b)) {
		v, ok := strings.CutPrefix(f, "console=")
		if !ok || !strings.HasPrefix(v, "ttyS") {
			continue
		}
		dev, baud, _ = strings.Cut(v, ",")
		if i := strings.IndexAny(baud, "nNoOeE"); i > 0 {
			baud = baud[:i] // "115200n8": the speed only
		}
		if baud == "" {
			baud = "115200"
		}
	}
	return dev, baud
}

// mountStore mounts POOL/store at /store, POOL being the pool the running
// generation is in (from /proc/self/mountinfo).
func mountStore() error {
	root := zfsgen.RunningDataset()
	if root == "" {
		return errors.New("/ isn't a ZFS dataset, so there's no pool to find the store in")
	}
	pool, _, _ := strings.Cut(root, "/")
	return mount(pool+"/store", "/store", "zfs", 0, "zfsutil")
}

// makeHomes makes the home folder of every person in /etc/passwd (UIDs
// 1000 to 59999) that doesn't have one yet: theirs alone (0700), owned by
// them and their own group.
func makeHomes() error {
	b, err := os.ReadFile("/etc/passwd")
	if err != nil {
		return err
	}
	for _, line := range strings.Split(string(b), "\n") {
		f := strings.Split(line, ":")
		if len(f) < 7 {
			continue
		}
		uid, err1 := strconv.Atoi(f[2])
		gid, err2 := strconv.Atoi(f[3])
		home := f[5]
		if err1 != nil || err2 != nil || uid < 1000 || uid >= 60000 || !strings.HasPrefix(home, "/home/") {
			continue
		}
		if _, err := os.Lstat(home); err == nil {
			continue
		}
		if err := os.Mkdir(home, 0o700); err != nil {
			return err
		}
		if err := os.Chown(home, uid, gid); err != nil {
			return err
		}
	}
	return nil
}

// makeRuntimeDirs makes /run/user/<uid> for everyone with a login (user
// IDs from 1000), owned by them and private to them, as XDG_RUNTIME_DIR
// expects.
func makeRuntimeDirs(passwd, base string) error {
	b, err := os.ReadFile(passwd)
	if err != nil {
		return err
	}
	if err := os.MkdirAll(base, 0o755); err != nil {
		return err
	}
	for _, line := range strings.Split(string(b), "\n") {
		f := strings.Split(line, ":")
		if len(f) < 7 {
			continue
		}
		uid, err1 := strconv.Atoi(f[2])
		gid, err2 := strconv.Atoi(f[3])
		if err1 != nil || err2 != nil || uid < 1000 || uid >= 60000 {
			continue
		}
		dir := filepath.Join(base, f[2])
		if err := os.MkdirAll(dir, 0o700); err != nil {
			return err
		}
		if err := os.Chown(dir, uid, gid); err != nil {
			return err
		}
	}
	return nil
}

// loopbackUp sets lo up with an ioctl, so it needs no program from the
// store (which isn't mounted yet).
func loopbackUp() error {
	fd, err := syscall.Socket(syscall.AF_INET, syscall.SOCK_DGRAM, 0)
	if err != nil {
		return err
	}
	defer syscall.Close(fd)
	// struct ifreq: the name (16 bytes), then the flags (a short).
	var req [40]byte
	copy(req[:], "lo")
	if _, _, e := syscall.Syscall(syscall.SYS_IOCTL, uintptr(fd), syscall.SIOCGIFFLAGS, uintptr(unsafe.Pointer(&req[0]))); e != 0 {
		return e
	}
	flags := uint16(req[16]) | uint16(req[17])<<8
	flags |= syscall.IFF_UP | syscall.IFF_RUNNING
	req[16], req[17] = byte(flags), byte(flags>>8)
	if _, _, e := syscall.Syscall(syscall.SYS_IOCTL, uintptr(fd), syscall.SIOCSIFFLAGS, uintptr(unsafe.Pointer(&req[0]))); e != 0 {
		return e
	}
	return nil
}

// varRunLinks makes /var/run → /run and /var/lock → /run/lock, if they
// aren't there already.
func varRunLinks() error {
	if err := os.MkdirAll("/run/lock", 0o755); err != nil {
		return err
	}
	for link, target := range map[string]string{"/var/run": "/run", "/var/lock": "/run/lock"} {
		if _, err := os.Lstat(link); err == nil {
			continue
		}
		if err := os.Symlink(target, link); err != nil {
			return err
		}
	}
	return nil
}

// tmpfilesLog is where etmpfiles' complaints go: one line it can't carry
// out is common (a package naming a group this system doesn't have), so
// they're kept out of the boot screen and kept for reading.
var tmpfilesLog = "/var/log/tmpfiles.log"

// tmpfilesArgs are what etmpfiles is run with at boot. It's Artix's build
// of systemd-tmpfiles: --create makes what the files ask for, --remove
// empties what they mark for emptying at boot, --boot includes the lines
// meant only for boot (marked "!"). Nothing in /etc, /usr, /boot or /dev
// is touched: /etc and /usr are the generation's, written by wind and
// read-only in the store, /boot is the boot menu's, and /dev is udev's.
var tmpfilesArgs = []string{
	"--create", "--remove", "--boot",
	"--exclude-prefix=/etc", "--exclude-prefix=/usr", "--exclude-prefix=/boot",
	"--exclude-prefix=/dev", "--exclude-prefix=/proc", "--exclude-prefix=/sys",
}

// makeTmpfiles runs etmpfiles over every package's tmpfiles.d files, if
// it's installed (it comes with the escapement package). Lines it can't
// carry out are written to tmpfilesLog and reported, but don't stop the
// boot: the rest are still made.
func (in *Init) makeTmpfiles() error {
	path, err := lookPath("etmpfiles")
	if err != nil {
		return nil
	}
	log, err := os.OpenFile(tmpfilesLog, os.O_CREATE|os.O_WRONLY|os.O_TRUNC, 0o644)
	if err != nil {
		log = nil // /var/log not writable: complaints go nowhere
	}
	if log != nil {
		defer log.Close()
	}
	ws, err := in.Reaper.Run(append([]string{path}, tmpfilesArgs...), [3]*os.File{nil, log, log})
	if err != nil {
		return err
	}
	if !ws.Exited() || ws.ExitStatus() != 0 {
		return fmt.Errorf("some couldn't be made (%s says which)", tmpfilesLog)
	}
	return nil
}
