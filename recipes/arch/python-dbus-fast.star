# python-dbus-fast, from Arch Linux's extra repository: https://archlinux.org/packages/extra/x86_64/python-dbus-fast/
#
# Arch's own package, used as built (as Artix's are): Artix doesn't carry
# it and the AUR doesn't have it. Written by tools/aur2star; add the line
# "# edited by hand" to keep your own changes when it runs again.

package(
    name = "python-dbus-fast",
    version = "5.2.0-1",
    description = "A faster version of dbus-next",
    binary = "https://geo.mirror.pkgbuild.com/extra/os/x86_64/python-dbus-fast-5.2.0-1-x86_64.pkg.tar.zst",
    mirrors = ["https://archive.archlinux.org/packages/p/python-dbus-fast/python-dbus-fast-5.2.0-1-x86_64.pkg.tar.zst"],
    sha256 = "96718211b9b37b383df6d12975d9c41ef06cc71860619f8de1542624e69e13ce",
    needs = ["cython", "dbus", "glib2", "glibc", "python"],
    build = pacman(),
)
