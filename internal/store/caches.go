package store

import (
	"bytes"
	"fmt"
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
// When running as root, and the profile has a shell, the script runs
// inside the profile itself: in a private mount namespace, a scratch root
// is made whose /usr is the profile's usr (and /bin, /lib and /lib64 point
// into it, as on the running system), with the store bound onto its
// logical path so the profile's links resolve, and the script is chrooted
// into it. The tools then run with the generation's own libraries, not the
// machine's (an Escapement install from a live USB of another distribution
// would otherwise mix the two), and write paths exactly as the running
// system will see them. Nobody else sees those mounts, and they go when
// the script ends.
//
// Otherwise (tests, or a profile with no shell) the script runs on the
// machine with $P pointing at the profile.
func (s *Store) buildCaches(dir string, hooks []Hook) []string {
	profile := dir
	script := cacheScript
	for _, h := range hooks {
		// Each hook runs in its own subshell, so one that exits or cds
		// doesn't affect the next.
		script += fmt.Sprintf("\n# post_install from %s\n( %s\n) || fail %q\n", h.Package, h.Script, h.Package+"'s post_install")
	}

	logical := s.Logical
	if logical == "" {
		logical = s.Root
	}
	_, shErr := os.Lstat(filepath.Join(dir, "usr", "bin", "sh"))
	inside := os.Geteuid() == 0 && haveTool("unshare") && haveTool("chroot") && shErr == nil

	argv := []string{"sh", "-c", script}
	env := []string{"P=" + profile, "PROFILE=" + profile}
	switch {
	case inside:
		rel, err := filepath.Rel(s.Root, dir)
		if err != nil {
			return []string{err.Error()}
		}
		// The scratch root lives in the store's own scratch space and is
		// removed afterwards (by Profile, with the rest of .tmp's stale
		// entries, if this is interrupted).
		jail, err := s.TempDir("caches-root")
		if err != nil {
			return []string{err.Error()}
		}
		defer os.RemoveAll(jail)
		usr := filepath.Join(logical, rel, "usr")
		argv = []string{"unshare", "--mount", "--", "sh", "-c", `set -e
mount --make-rprivate /
J="$JAIL"
mkdir -p "$J$LOGICAL" "$J/tmp" "$J/dev" "$J/proc"
mount --bind "$ROOT" "$J$LOGICAL"
mount --bind /dev "$J/dev"
mount -t proc proc "$J/proc"
ln -s "$USRDIR" "$J/usr"
for d in bin sbin; do ln -s usr/bin "$J/$d"; done
for d in lib lib64; do ln -s usr/lib "$J/$d"; done
exec chroot "$J" /usr/bin/sh -c "$SCRIPT"`}
		// Inside, the profile is / and every path is already right.
		env = []string{"P=", "PROFILE=/", "JAIL=" + jail, "USRDIR=" + usr, "PATH=/usr/bin:/usr/sbin"}
	case s.Logical != "" && s.Logical != s.Root:
		if os.Geteuid() != 0 || !haveTool("unshare") {
			return []string{"caches not built: the store isn't at " + s.Logical + " and this isn't root, so the profile's links can't be followed"}
		}
		rel, err := filepath.Rel(s.Root, dir)
		if err != nil {
			return []string{err.Error()}
		}
		profile = filepath.Join(s.Logical, rel)
		env = []string{"P=" + profile, "PROFILE=" + profile}
		// --make-rprivate stops the bind mount leaking back out to the
		// rest of the system; mkdir -p covers an installer host with no
		// /store of its own.
		argv = []string{"unshare", "--mount", "--", "sh", "-c",
			`mount --make-rprivate / && mkdir -p "$LOGICAL" && mount --bind "$ROOT" "$LOGICAL" && exec sh -c "$SCRIPT"`}
	}

	cmd := exec.Command(argv[0], argv[1:]...)
	cmd.Env = append(os.Environ(), append(env, "ROOT="+s.Root, "LOGICAL="+logical, "SCRIPT="+script)...)
	var errs bytes.Buffer
	cmd.Stderr = &errs
	if err := cmd.Run(); err != nil {
		return []string{fmt.Sprintf("caches: %v %s", err, strings.TrimSpace(errs.String()))}
	}
	var out []string
	for _, line := range strings.Split(errs.String(), "\n") {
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
