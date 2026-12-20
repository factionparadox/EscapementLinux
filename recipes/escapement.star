# Escapement itself: wind, lark-init and the installer, plus its own
# source and its mark, the skylark.
#
# It is built from the source tree this recipe sits in (local("..") is the
# repository's top directory). Escapement's programs are Go and built
# static, but they run other programs, so needs = […] lists the packages
# holding those, all from Artix (recipes/artix/): every generation gets
# them, whatever config.star lists.
#
# essential: every generation includes it, listed in config.star or not,
# because the init, wind and the boot menu's restore step all live here.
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
        "etmpfiles",     # systemd-tmpfiles, alone: the init runs it at boot
        "less",          # a pager: reading manuals (manual), long output
        "git",           # fetching git sources (recipes pinned to a commit)
        "opendoas",      # doas, for people in wheel to act as root
        "iwd",           # Wi-Fi
        "dhcpcd",        # wired networking, on the live image
        "networkmanager", # networking on an installed system (iwd under it)
        "dbus",          # the system bus, which iwd talks over
        "openresolv",    # /etc/resolv.conf, from both
        "iproute2",
        # our own kernel (recipes/kernel.star), and ZFS for it
        # (recipes/zfs.star): zfs-kmod is built against this kernel's
        # headers, so the two always match
        "kernel",
        "linux-firmware",
        "zfs",
        "zfs-kmod",
        "chronograph",   # the boot menu
        # the system typeface: TeX Gyre Heros, a free Helvetica
        "tex-gyre-fonts",
        # what wind and the installer run
        "dosfstools",    # mkfs.vfat for the EFI partition
        "gptfdisk",      # sgdisk
        "efibootmgr",
        # Titanium, the desktop: river is the compositor titanium manages,
        # seatd hands it the screen, Xwayland runs X11 programs, mesa draws
        "river",
        "seatd",
        "xorg-xwayland",
        "mesa",
        "pam",           # unix_chkpwd, which titanium-lock checks passwords with
        # Sound for the desktop: PipeWire, its session manager (wpctl, which
        # the volume keys use), and PipeWire standing in for PulseAudio and
        # ALSA, so Firefox, Discord and the rest play through it
        "pipewire",
        "wireplumber",
        "pipewire-pulse",
        "pipewire-alsa",
        # The brightness keys; screenshots of a region (Super+Shift+S),
        # copied to the clipboard
        "brightnessctl",
        "grim",
        "slurp",
        "wl-clipboard",
        # Titanium's look in other programs: Qt's through qt6ct, and
        # Adwaita's icons for any symbolic one Titanium doesn't draw
        "qt6ct",
        "adwaita-icon-theme",
        # fastfetch, with the skylark (its config is installed below)
        "fastfetch",
        # Crystal, Titanium's terminal (crystal/): kitty underneath, set in
        # IBM Plex Mono (the Nerd Fonts' BlexMono)
        "kitty",
        "ttf-ibmplex-mono-nerd",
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
# Go stamps programs with the source's git state by running git on it.
# The source here is a copy of someone's checkout, built as root, and git
# refuses a repository owned by another user, so the stamp would fail the
# build; and a stamp would make the same source build differently on
# different machines. So: none.
export GOFLAGS=-buildvcs=false
mkdir -p "$OUT/usr/bin" "$OUT/usr/share/escapement"
CGO_ENABLED=0 go build -trimpath -ldflags='-s -w' -o "$OUT/usr/bin/" ./cmd/wind ./cmd/lark-init ./cmd/escapement-install ./cmd/titanium-icons ./cmd/titanium ./cmd/titanium-lock ./cmd/scrape ./cmd/jewel ./tools/aur2star
# reboot, poweroff and halt are lark-init itself, which acts on its
# name; dracut and other tools look for them in /usr/bin.
for n in reboot poweroff halt; do ln -s lark-init "$OUT/usr/bin/$n"; done
# The live image's installer on the console, for machines with no graphics
# (on the desktop, Titanium opens it in a window), and its entry in the
# search, which Titanium shows on the live image only.
install -Dm755 live/session/escapement-live "$OUT/usr/bin/escapement-live"
install -Dm755 live/session/escapement-install-window "$OUT/usr/bin/escapement-install-window"
install -Dm644 live/session/escapement-install.desktop "$OUT/usr/share/applications/escapement-install.desktop"
# The skylark: Escapement's mark (brand/README.md), for anything that
# shows it, and as the icon os-release's LOGO=escapement names
install -Dm644 brand/skylark.svg "$OUT/usr/share/escapement/brand/skylark.svg"
install -Dm644 brand/skylark.png "$OUT/usr/share/escapement/brand/skylark.png"
install -Dm644 brand/skylark.ansi "$OUT/usr/share/escapement/brand/skylark.ansi"
install -Dm644 brand/skylark-crystal.png "$OUT/usr/share/escapement/brand/skylark-crystal.png"
install -Dm644 brand/skylark-crystal-dark.png "$OUT/usr/share/escapement/brand/skylark-crystal-dark.png"
install -Dm644 brand/skylark.svg "$OUT/usr/share/icons/hicolor/scalable/apps/escapement.svg"
# fastfetch: the system-wide config draws the skylark in block characters;
# the escapement-image preset draws the picture, for sixel terminals
install -Dm644 brand/fastfetch/config.jsonc "$OUT/etc/xdg/fastfetch/config.jsonc"
install -Dm644 brand/fastfetch/escapement-image.jsonc "$OUT/usr/share/fastfetch/presets/escapement-image.jsonc"
# Crystal, Titanium's terminal: the command, kitty's config and themes,
# its menu entry, and the readout each new window opens with
install -Dm755 crystal/crystal "$OUT/usr/bin/crystal"
for f in kitty.conf light-theme.auto.conf dark-theme.auto.conf no-preference-theme.auto.conf; do
    install -Dm644 "crystal/$f" "$OUT/usr/share/escapement/crystal/$f"
done
install -Dm644 crystal/crystal.desktop "$OUT/usr/share/applications/crystal.desktop"
install -Dm644 crystal/crystal.bashrc "$OUT/etc/bash/bashrc.d/crystal.bashrc"
# Who this system is (/etc/os-release links here), and its shell prompt:
# Artix's are left out of every profile (internal/store/upstream.go).
# wind update's package-list reader (tools/artix2star), out of PATH
CGO_ENABLED=0 go build -trimpath -ldflags='-s -w' -o "$OUT/usr/lib/escapement/lists" ./tools/artix2star
install -Dm644 brand/os-release "$OUT/usr/lib/os-release"
install -Dm644 brand/escapement.bashrc "$OUT/etc/bash/bashrc.d/escapement.bashrc"
# Titanium, the desktop: titanium (built above) and its session, which
# logging in on the first console starts
install -Dm755 titanium/titanium-session "$OUT/usr/bin/titanium-session"
# The manuals (docs/), and manual, which reads them in the terminal.
for f in docs/*.md; do
    install -Dm644 "$f" "$OUT/usr/share/doc/escapement/$(basename "$f")"
done
install -Dm755 docs/manual "$OUT/usr/bin/manual"
# Jewel (built above) is the editor for config.star, and what EDITOR
# opens, unless the person has chosen another.
install -Dm644 docs/editor.sh "$OUT/etc/profile.d/editor.sh"
# Scrape, the file manager (built above): its entry, which also makes it
# what opens folders (inode/directory).
install -Dm644 scrape/scrape.desktop "$OUT/usr/share/applications/scrape.desktop"
install -Dm644 titanium/titanium.sh "$OUT/etc/profile.d/titanium.sh"
# Silkscreen, the companion's voice (SIL Open Font License, beside it)
install -Dm644 brand/fonts/Silkscreen-Regular.ttf "$OUT/usr/share/fonts/silkscreen/Silkscreen-Regular.ttf"
install -Dm644 brand/fonts/Silkscreen-OFL.txt "$OUT/usr/share/licenses/silkscreen/OFL.txt"
# Titanium, the icon theme (drawn by titanium-icons; each generation adds
# tiles for its apps), its cursors in the same folder, and the GTK and Qt
# themes, all from the desktop's own palette
"$OUT/usr/bin/titanium-icons" theme "$OUT/usr/share/icons/Titanium"
"$OUT/usr/bin/titanium-icons" cursors "$OUT/usr/share/icons/Titanium"
"$OUT/usr/bin/titanium-icons" gtk "$OUT/usr/share/themes/Titanium"
"$OUT/usr/bin/titanium-icons" qt "$OUT/usr/share/qt6ct/colors"
# The source travels with the system (recipes included, in src/recipes,
# which is where wind reads them from), so a running machine can build and
# switch generations without a copy of the repository, and this recipe,
# read from there, finds the same source and comes to the same hash.
cp -a . "$OUT/usr/share/escapement/src"
rm -rf "$OUT/usr/share/escapement/src/.git"
"""),
)
