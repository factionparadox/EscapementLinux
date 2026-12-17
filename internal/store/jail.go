package store

import (
	"fmt"
	"io"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
)

// A jail is a throwaway root filesystem made from a profile, for running
// programs with exactly that profile's tools and libraries and nothing of
// the machine's. Escapement uses one for three jobs:
//
//   - the build root, where packages that expect to run inside an Arch
//     system (PKGBUILDs) are built, with their deps as the whole system;
//   - each generation's caches (icons, module lists, the initramfs), made
//     with the generation's own tools;
//   - making the live image, with the image tools from the store, so the
//     machine making it needs nothing but sys.
//
// Inside, / looks like a running Escapement system: /usr is the profile's
// usr, /etc its etc, /bin, /sbin, /lib and /lib64 point into /usr as on the
// running system, the store is at its logical path (/store) so every link
// in the profile resolves, and /dev, /proc, /sys and a fresh /tmp are
// there. It is all done in a private mount namespace (unshare --mount), so
// nothing mounted for it is seen outside, and everything goes when the
// program ends.
//
// Jails need root, chroot and util-linux's unshare.

// Jail describes one run in a jail.
type Jail struct {
	// Profile is the profile's directory, by its path inside the jail
	// (its logical path: /store/<hash>-profile).
	Profile string
	// Binds are directories from the machine to bind into the jail at the
	// same path, writable (the live image's output folder, say).
	Binds []string
	// Net leaves the network reachable. Builds run without it.
	Net bool
	// Env is the whole environment inside; nothing of wind's own leaks in.
	Env []string
	// Dir is the working directory inside.
	Dir string
	// Marker creates /.escapement-buildroot, so recipes that want a build
	// root (see InBuildRoot) are allowed to build inside it.
	Marker bool
}

// CanJail reports whether this machine can make jails.
func CanJail() bool {
	return os.Geteuid() == 0 && haveTool("unshare") && haveTool("chroot")
}

// jailSetup makes the jail at $J and then runs the command in it. The
// command and its environment arrive as "$@": env -i VARS… sh -c … DIR
// ARGV…, so nothing has to be quoted into the script itself.
const jailSetup = `set -e
mount --make-rprivate /
mkdir -p "$J$LOGICAL" "$J/dev" "$J/proc" "$J/sys" "$J/tmp" "$J/run" "$J/var/tmp" "$J/root"
mount --bind "$ROOT" "$J$LOGICAL"
mount --rbind /dev "$J/dev"
mount -t proc proc "$J/proc"
mount --rbind /sys "$J/sys"
mount -t tmpfs tmpfs "$J/tmp"
mount -t tmpfs tmpfs "$J/run"
# The machine's folders asked for, at the same paths, one per line
printf '%s\n' "$BINDS" | while IFS= read -r b; do
	[ -n "$b" ] || continue
	mkdir -p "$J$b"
	mount --bind "$b" "$J$b"
done
ln -s "$PROFILE/usr" "$J/usr"
if [ -d "$J$PROFILE/etc" ]; then ln -s "$PROFILE/etc" "$J/etc"; else mkdir -p "$J/etc"; fi
mkdir -p "$J$PROFILE/boot" 2>/dev/null || true
ln -s "$PROFILE/boot" "$J/boot"
for d in bin sbin; do ln -s usr/bin "$J/$d"; done
for d in lib lib64; do ln -s usr/lib "$J/$d"; done
[ -z "$MARKER" ] || : > "$J/.escapement-buildroot"
exec chroot "$J" "$@"
`

// RunJailed runs argv in a jail made from j.Profile, sending its output to
// stdout and stderr.
func (s *Store) RunJailed(j Jail, argv []string, stdout, stderr io.Writer) error {
	if !CanJail() {
		return fmt.Errorf("making a jail needs root, chroot and unshare")
	}
	dir, err := s.TempDir("jail")
	if err != nil {
		return err
	}
	// The jail's own folder holds only links and empty mount points (the
	// mounts went with the namespace), so removing it is safe.
	defer os.RemoveAll(dir)

	logical := s.Logical
	if logical == "" {
		logical = s.Root
	}
	unshare := []string{"unshare", "--mount"}
	if !j.Net {
		unshare = append(unshare, "--net")
	}
	wd := j.Dir
	if wd == "" {
		wd = "/"
	}
	// Inside: a clean environment, then a shell that moves to the working
	// directory and becomes the command.
	inner := append([]string{"/usr/bin/env", "-i"}, j.Env...)
	inner = append(inner, "/usr/bin/sh", "-c", `cd "$1" && shift && exec "$@"`, "sh", wd)
	inner = append(inner, argv...)

	full := append(unshare, "--", "sh", "-c", jailSetup, "jail")
	full = append(full, inner...)
	cmd := exec.Command(full[0], full[1:]...)
	marker := ""
	if j.Marker {
		marker = "1"
	}
	cmd.Env = []string{
		"PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin",
		"J=" + dir,
		"ROOT=" + s.Root,
		"LOGICAL=" + logical,
		"PROFILE=" + j.Profile,
		"BINDS=" + strings.Join(j.Binds, "\n"),
		"MARKER=" + marker,
	}
	cmd.Stdout, cmd.Stderr = stdout, stderr
	return cmd.Run()
}

// InJail turns a path in the store, as reachable now, into its path inside
// a jail (where the store is at its logical path).
func (s *Store) InJail(p string) string {
	if s.Logical == "" || s.Logical == s.Root {
		return p
	}
	if rel, err := filepath.Rel(s.Root, p); err == nil && !strings.HasPrefix(rel, "..") {
		return filepath.Join(s.Logical, rel)
	}
	return p
}
