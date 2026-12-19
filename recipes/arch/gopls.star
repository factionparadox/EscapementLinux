# gopls, from Arch Linux's extra repository: https://archlinux.org/packages/extra/x86_64/gopls/
#
# Arch's own package, used as built (as Artix's are): Artix doesn't carry
# it and the AUR doesn't have it. Written by tools/aur2star; add the line
# "# edited by hand" to keep your own changes when it runs again.

package(
    name = "gopls",
    version = "0.25.0-1",
    description = "Language server for Go programming language",
    binary = "https://geo.mirror.pkgbuild.com/extra/os/x86_64/gopls-0.25.0-1-x86_64.pkg.tar.zst",
    mirrors = ["https://archive.archlinux.org/packages/g/gopls/gopls-0.25.0-1-x86_64.pkg.tar.zst"],
    sha256 = "654dfc37a55f0983cb4ee9b421d15d130d81775a0512be33dc0a1264cc85ae11",
    needs = ["go"],
    build = pacman(),
)
