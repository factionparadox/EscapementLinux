# python-proton-keyring-linux, from Arch Linux's extra repository: https://archlinux.org/packages/extra/any/python-proton-keyring-linux/
#
# Arch's own package, used as built (as Artix's are): Artix doesn't carry
# it and the AUR doesn't have it. Written by tools/aur2star; add the line
# "# edited by hand" to keep your own changes when it runs again.

package(
    name = "python-proton-keyring-linux",
    version = "0.2.3-1",
    description = "The proton-keyring-linux component.",
    binary = "https://geo.mirror.pkgbuild.com/extra/os/x86_64/python-proton-keyring-linux-0.2.3-1-any.pkg.tar.zst",
    mirrors = ["https://archive.archlinux.org/packages/p/python-proton-keyring-linux/python-proton-keyring-linux-0.2.3-1-any.pkg.tar.zst"],
    sha256 = "058e7738dc454f631db1484ea62a71d1a463500ea02d99928960aa7405db1810",
    needs = ["gnome-keyring", "python", "python-keyring", "python-proton-core"],
    build = pacman(),
)
