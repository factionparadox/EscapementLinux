# ZFSBootMenu, Escapement's boot menu: it finds the pool, lists every
# generation (each one a boot environment, labelled with its summary) and
# starts the one chosen, the default being the pool's bootfs.
#
# This is ZFSBootMenu's own release image, one EFI file with its own kernel
# and OpenZFS 2.4.0 inside, so the boot menu doesn't depend on which kernel
# a generation has. OpenZFS 2.4.5 (recipes/zfs.star) makes pools it reads.
# sys boot install copies it to the EFI system partition.
package(
    name = "zfsbootmenu",
    version = "3.1.0",
    description = "The boot menu: lists the generations and starts one",
    homepage = "https://zfsbootmenu.org",
    binary = "https://github.com/zbm-dev/zfsbootmenu/releases/download/v3.1.0/zfsbootmenu-release-x86_64-v3.1.0-linux6.18.EFI",
    sha256 = "0a2a192de90be4935c21a810f9e5281f0cbf625a76b2d6e9125c39c13becfe83",
    build = script("""
install -Dm644 zfsbootmenu-release-x86_64-v3.1.0-linux6.18.EFI "$OUT/usr/share/zfsbootmenu/zfsbootmenu.EFI"
"""),
)
