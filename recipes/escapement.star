# Escapement itself: sys, the init and the installer, plus its own source.
#
# It is built from the source tree this recipe sits in (local("..") is the
# repository's top directory). Escapement's programs are Go and built
# static, but they run other programs, so needs = […] lists the packages
# holding those, all from Artix (recipes/artix/): every generation gets
# them, whatever config.star lists.
#
# essential: every generation includes it, listed in config.star or not,
# because the init, sys and the boot menu's restore step all live here.
package(
    name = "escapement",
    version = "dev",
    source = local(".."),
    deps = ["go"],
    needs = [
        # what the init runs while booting and shutting down
        "bash",          # sh, for rc scripts and services
        "coreutils",
        "util-linux",    # mount, swapon, agetty, login
        "shadow",        # passwd and the account tools
        "udev",          # udevd and udevadm
        "kmod",          # modprobe
        "kbd",           # loadkeys
        "cryptsetup",    # the encrypted swap
        "cronie",        # crond, for config.star's timers
        "procps-ng",
        "opendoas",      # doas, for people in wheel to act as root
        "iwd",           # Wi-Fi
        "dhcpcd",        # wired networking
        "dbus",          # the system bus, which iwd talks over
        "openresolv",    # /etc/resolv.conf, from both
        "iproute2",
        # the kernel, and ZFS for it (recipes/zfs.star): zfs-kmod is built
        # against this kernel's headers, so the two always match
        "linux",
        "linux-firmware",
        "zfs",
        "zfs-kmod",
        "chronograph",   # the boot menu
        # the system typeface: TeX Gyre Heros, a free Helvetica
        "tex-gyre-fonts",
        # what sys and the installer run
        "dosfstools",    # mkfs.vfat for the EFI partition
        "gptfdisk",      # sgdisk
        "efibootmgr",
        "tar",
        "gzip",
        "zstd",
        "findutils",
        "grep",
        "sed",
        "gawk",
    ],
    essential = True,
    build = script("""
mkdir -p "$OUT/usr/bin" "$OUT/usr/share/escapement"
CGO_ENABLED=0 go build -trimpath -ldflags='-s -w' -o "$OUT/usr/bin/" ./cmd/sys ./cmd/escapement-init ./cmd/escapement-install ./cmd/titanium-icons
# reboot, poweroff and halt are escapement-init itself, which acts on its
# name; dracut and other tools look for them in /usr/bin.
for n in reboot poweroff halt; do ln -s escapement-init "$OUT/usr/bin/$n"; done
# The live image's session: the installer full screen in sway and foot
install -Dm755 live/session/escapement-live "$OUT/usr/bin/escapement-live"
install -Dm644 live/session/sway.conf "$OUT/usr/share/escapement/live/sway.conf"
install -Dm644 live/session/foot.ini "$OUT/usr/share/escapement/live/foot.ini"
# Titanium, the icon theme (drawn by titanium-icons; each generation adds
# tiles for its apps)
"$OUT/usr/bin/titanium-icons" theme "$OUT/usr/share/icons/Titanium"
# The source travels with the system (recipes included, in src/recipes,
# which is where sys reads them from), so a running machine can build and
# switch generations without a copy of the repository, and this recipe,
# read from there, finds the same source and comes to the same hash.
cp -a . "$OUT/usr/share/escapement/src"
rm -rf "$OUT/usr/share/escapement/src/.git"
"""),
)
