# python-proton-core, from Arch Linux's extra repository: https://archlinux.org/packages/extra/any/python-proton-core/
#
# Arch's own package, used as built (as Artix's are): Artix doesn't carry
# it and the AUR doesn't have it. Written by tools/aur2star; add the line
# "# edited by hand" to keep your own changes when it runs again.

package(
    name = "python-proton-core",
    version = "0.7.4-1",
    description = "The proton-core component contains core logic used by the other Proton components.",
    binary = "https://geo.mirror.pkgbuild.com/extra/os/x86_64/python-proton-core-0.7.4-1-any.pkg.tar.zst",
    mirrors = ["https://archive.archlinux.org/packages/p/python-proton-core/python-proton-core-0.7.4-1-any.pkg.tar.zst"],
    sha256 = "5844f4329be14e13f2c8c7ae59f9821067c8975b8fa55534ca2ccc6922575615",
    needs = [
        "python-aiohttp",
        "python-bcrypt",
        "python-gnupg",
        "python-importlib-metadata",
        "python-pyopenssl",
        "python-requests",
    ],
    build = pacman(),
)
