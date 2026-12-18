# proton-vpn-gtk-app, from Arch Linux's extra repository: https://archlinux.org/packages/extra/any/proton-vpn-gtk-app/
#
# Arch's own package, used as built (as Artix's are): Artix doesn't carry
# it and the AUR doesn't have it. Written by tools/aur2star; add the line
# "# edited by hand" to keep your own changes when it runs again.

package(
    name = "proton-vpn-gtk-app",
    version = "4.21.0-1",
    description = "ProtonVPN GTK app, Maintained by Community",
    binary = "https://geo.mirror.pkgbuild.com/extra/os/x86_64/proton-vpn-gtk-app-4.21.0-1-any.pkg.tar.zst",
    mirrors = ["https://archive.archlinux.org/packages/p/proton-vpn-gtk-app/proton-vpn-gtk-app-4.21.0-1-any.pkg.tar.zst"],
    sha256 = "5f2594b52e0b9299aaf22bf657036ef0528b1276728bb775bd518b3e4b04a29a",
    needs = [
        "gdk-pixbuf2",
        "glib2",
        "gtk4",
        "libnotify",
        "pango",
        "proton-vpn-daemon-openrc",
        "python",
        "python-cairo",
        "python-dbus",
        "python-distro",
        "python-gobject",
        "python-packaging",
        "python-proton-core",
        "python-proton-keyring-linux",
        "python-proton-vpn-api-core",
        "python-requests",
    ],
    build = pacman(),
)
