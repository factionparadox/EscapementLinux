package store

import (
	"bytes"
	"fmt"
	"io"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
)

// Some files can't come from any one package because they describe all of
// them together: GLib's compiled settings schemas, the icon caches, the
// MIME database, the lists of image loaders and input methods, the udev
// hardware database. On a mutable system each package's post-install hook
// rebuilds them in place. Escapement builds them once per profile, after
// its links are made, so each generation carries caches that match exactly
// the packages it has.
//
// The tools that build them come from the profile itself (the glib in the
// generation builds that generation's schemas). Tools that aren't in the
// profile are skipped: no gtk3, no GTK caches to make.

// cacheScript rebuilds every cache. It runs with $P set to the profile's
// path, or to nothing when it runs inside the profile (see buildCaches),
// and never stops at a failure (set +e): a missing cache only makes
// a program slower or plainer, and is reported, not fatal.
//
// Generated files are first removed if a package provided them, because
// that copy is a link into the package's read-only store entry, and the
// tools would otherwise try to write through it.
const cacheScript = `set +e
export PATH="$P/usr/bin:$P/usr/sbin:$PATH"
fail() { echo "cache: $*" >&2; }

# GLib settings schemas (glib, gsettings-desktop-schemas, gtk3, …)
if [ -d "$P/usr/share/glib-2.0/schemas" ] && command -v glib-compile-schemas >/dev/null; then
	rm -f "$P/usr/share/glib-2.0/schemas/gschemas.compiled"
	glib-compile-schemas "$P/usr/share/glib-2.0/schemas" || fail "GLib schemas"
fi

# GIO modules (gvfs, dconf, …)
if [ -d "$P/usr/lib/gio/modules" ] && command -v gio-querymodules >/dev/null; then
	rm -f "$P/usr/lib/gio/modules/giomodule.cache"
	gio-querymodules "$P/usr/lib/gio/modules" || fail "GIO modules"
fi

# Titanium's tiles: every app Titanium has no icon for gets one, so each
# generation's tiles match exactly its apps. Before the icon caches, which
# must include them.
if [ -z "$P" ] && command -v titanium-icons >/dev/null; then
	titanium-icons tiles / >/dev/null || fail "Titanium's app tiles"
fi

# One icon cache per icon theme
if command -v gtk-update-icon-cache >/dev/null; then
	for d in "$P"/usr/share/icons/*/; do
		[ -f "$d/index.theme" ] || continue
		rm -f "$d/icon-theme.cache"
		gtk-update-icon-cache -q -t -f "$d" || fail "icon cache for $d"
	done
fi

# The MIME database: everything in share/mime except the packages/
# definitions it is built from
if [ -d "$P/usr/share/mime/packages" ] && command -v update-mime-database >/dev/null; then
	find "$P/usr/share/mime" -mindepth 1 -type l ! -path "$P/usr/share/mime/packages/*" -delete
	update-mime-database "$P/usr/share/mime" || fail "MIME database"
fi

# Image loaders. The cache lists each loader by path, as the tool found it
# (under $P); the running system sees the profile as /, so $P is cut out.
# Inside the profile, $P is empty and the paths are already right.
if command -v gdk-pixbuf-query-loaders >/dev/null; then
	for d in "$P"/usr/lib/gdk-pixbuf-2.0/*/; do
		[ -d "$d/loaders" ] || continue
		rm -f "$d/loaders.cache"
		GDK_PIXBUF_MODULEDIR="$d/loaders" gdk-pixbuf-query-loaders > "$d/loaders.cache" &&
			{ [ -z "$P" ] || sed -i "s|$P||g" "$d/loaders.cache"; } || fail "image loaders"
	done
fi

# GTK 3 input methods, the same way
if command -v gtk-query-immodules-3.0 >/dev/null; then
	for d in "$P"/usr/lib/gtk-3.0/*/; do
		[ -d "$d/immodules" ] || continue
		rm -f "$d/immodules.cache"
		gtk-query-immodules-3.0 "$d"/immodules/*.so > "$d/immodules.cache" &&
			{ [ -z "$P" ] || sed -i "s|$P||g" "$d/immodules.cache"; } || fail "input methods"
	done
fi

# Kernel module lists. Each kernel package ships its own, but a module from
# another package (ZFS's) has to be added to them, so they are made again
# from every module the generation has. Only inside the profile, where
# depmod's idea of / is the generation's.
if [ -z "$P" ] && command -v depmod >/dev/null; then
	for d in /usr/lib/modules/*/; do
		[ -f "$d/modules.order" ] || continue
		v=$(basename "$d")
		find "$d" -maxdepth 1 -type l -name 'modules.*' ! -name modules.order \
			! -name modules.builtin ! -name modules.builtin.modinfo -delete
		depmod "$v" || fail "module lists for $v"
	done
fi

# The initramfs for each kernel, made by dracut from the generation's own
# kernel modules, ZFS and udev, so it can import the pool and mount the
# generation the Chronograph chose (root=zfs:…). It goes beside the kernel in
# boot/, named so the Chronograph pairs the two. Not host-only: the same
# generation must boot on any machine its pool is moved to. Only inside
# the profile, since dracut reads the system it is run on.
#
# resume wakes a hibernated system: it finds the swap the kernel command
# line's resume= names (wind boot install sets it) and loads the saved
# memory from it, before ZFS's hooks import the pool. crypt unlocks
# encrypted swap first, so there's something to resume from.
if [ -z "$P" ] && command -v dracut >/dev/null; then
	mods="zfs resume"
	command -v cryptsetup >/dev/null && mods="$mods crypt"
	for d in /usr/lib/modules/*/; do
		[ -f "$d/vmlinuz" ] || continue   # a kernel, not just headers
		v=$(basename "$d")
		rm -f "/boot/initramfs-$v.img"
		dracut --quiet --force --no-hostonly --no-hostonly-cmdline \
			--add "$mods" --omit "plymouth network" --compress zstd \
			--kver "$v" "/boot/initramfs-$v.img" || fail "initramfs for $v"
	done
fi

# udev's hardware database, kept under /usr so it belongs to the generation
if [ -d "$P/usr/lib/udev/hwdb.d" ]; then
	rm -f "$P/usr/lib/udev/hwdb.bin"
	if command -v udev-hwdb >/dev/null; then
		udev-hwdb --root="${P:-/}" --usr update || fail "hardware database"
	elif command -v udevadm >/dev/null; then
		udevadm hwdb --update --root="${P:-/}" --usr || fail "hardware database"
	fi
fi
true
`

// buildCaches runs cacheScript, then each package's own post_install hook,
// in a profile being built at dir (a scratch directory inside the store).
// It returns a line for each thing that went wrong.
//
// Where it can (as root, with a shell in the profile), the script runs in
// a jail made from the profile itself (see jail.go): the tools run with
// the generation's own libraries, not the machine's, and write paths
// exactly as the running system will see them. Otherwise (tests, or a
// profile with no shell) it runs on the machine with $P pointing at the
// profile.
func (s *Store) buildCaches(dir string, hooks []Hook) []string {
	profile := dir
	script := cacheScript
	for _, h := range hooks {
		// Each hook runs in its own subshell, so one that exits or cds
		// doesn't affect the next.
		script += fmt.Sprintf("\n# post_install from %s\n( %s\n) || fail %q\n", h.Package, h.Script, h.Package+"'s post_install")
	}

	_, shErr := os.Lstat(filepath.Join(dir, "usr", "bin", "sh"))
	var errs bytes.Buffer
	switch {
	case CanJail() && shErr == nil:
		// Inside the profile, the profile is / and every path is already
		// right, so P is empty.
		err := s.RunJailed(Jail{
			Profile: s.InJail(dir),
			Env:     []string{"P=", "PROFILE=/", "PATH=/usr/bin", "TMPDIR=/tmp", "HOME=/root", "LANG=C.UTF-8"},
		}, []string{"/usr/bin/sh", "-c", script}, io.Discard, &errs)
		if err != nil {
			return []string{fmt.Sprintf("caches: %v %s", err, strings.TrimSpace(errs.String()))}
		}
		return cacheFailures(errs.String())
	case s.Logical != "" && s.Logical != s.Root:
		return []string{"caches not built: the store isn't at " + s.Logical + " and this machine can't make a jail to follow the profile's links"}
	}

	// On the machine itself (tests, or a profile with no shell), with P
	// pointing at the profile.
	cmd := exec.Command("sh", "-c", script)
	cmd.Env = append(os.Environ(), "P="+profile, "PROFILE="+profile)
	cmd.Stderr = &errs
	if err := cmd.Run(); err != nil {
		return []string{fmt.Sprintf("caches: %v %s", err, strings.TrimSpace(errs.String()))}
	}
	return cacheFailures(errs.String())
}

// cacheFailures picks the "cache: …" lines out of the script's errors.
func cacheFailures(errs string) []string {
	var out []string
	for _, line := range strings.Split(errs, "\n") {
		if strings.HasPrefix(line, "cache: ") {
			out = append(out, strings.TrimPrefix(line, "cache: ")+" failed")
		}
	}
	return out
}

// Hook is one package's post_install script, run in each profile that
// includes the package.
type Hook struct {
	Package string
	Script  string
}
