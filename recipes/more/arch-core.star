# Arch Linux's "core" repository: the packages Artix doesn't carry.
# 2 packages, as prebuilt binaries.
#
# Written by tools/artix2star (go run ./tools/artix2star; on a running
# system, doas wind update); edits here are lost the next time it runs.
# To change a package, write your own recipe for it in
# /etc/escapement/recipes.
#
# Every recipe here is a fallback: a package of the same name from Artix,
# or any recipe of your own, is used instead. A need on systemd is met by
# Escapement's systemd-compat. systemd itself, kernels, and packages
# needing something that isn't here were left out (REPORT.md says which). Each downloads the repository's own
# .pkg.tar.zst, checks it against the SHA-256 the repository published,
# and unpacks it into the store; pacman itself is never used.
#
# Arch's archive keeps every version ever published, so these download
# for as long as it exists, and an old generation can always be rebuilt.

FOLDERS = ["https://geo.mirror.pkgbuild.com/core/os/x86_64"]
ARCHIVE = "https://archive.archlinux.org/packages"

def arch(name, version, sha256, arch = "x86_64", file = None, needs = [], description = "", extra = ""):
    """One package. file is only given where the repository's file name
    isn't the usual name-version-arch.pkg.tar.zst."""
    if file == None:
        file = "%s-%s-%s.pkg.tar.zst" % (name, version, arch)
    package(
        name = name,
        version = version,
        description = description,
        binary = "%s/%s" % (FOLDERS[0], file),
        mirrors = ["%s/%s" % (f, file) for f in FOLDERS[1:]] + ["%s/%s/%s/%s" % (ARCHIVE, name[0], name, file)],
        sha256 = sha256,
        needs = needs,
        build = pacman(extra = extra),
        fallback = True,
    )

arch("pacman-mirrorlist", "20260610-1", "f6008b33d950a4e4eb5930fe3852cceb0fe1fa5fdaff36125583201531fe4ae9", arch = "any",
    description = "Arch Linux mirror list for use by pacman")
arch("systemd-libs", "262.2-1", "82c6dd9412435fd1df971419554fd1c156cf0dca541cf1d34a7b0017cbf264d3",
    needs = ["glibc", "libgcc", "libgcrypt", "lz4", "xz", "zstd"],
    description = "systemd client libraries",
    extra = "rm -rf usr/lib/libudev.so* usr/lib/libnss_* usr/lib/pkgconfig/libudev.pc usr/include/libudev.h usr/share/man")
