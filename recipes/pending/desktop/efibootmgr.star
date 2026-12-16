# efibootmgr, translated from Platinum Linux's ports/desktop/efibootmgr/Pkgfile.
# PENDING: couldn't download https://github.com/rhboot/efibootmgr/archive/18/efibootmgr-18.tar.gz (HTTP 403)

package(
    name = "efibootmgr",
    version = "18",
    description = "Sets up the computer's boot menu entries (the installer uses it)",
    homepage = "https://github.com/rhboot/efibootmgr",
    sources = [
        fetch(
            "https://github.com/rhboot/efibootmgr/archive/18/efibootmgr-18.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
        ),
    ],
    deps = ["efivar", "popt"],
    build = pkgfile(r"""
build() {
	cd efibootmgr-$version
	make EFIDIR=platinum EFI_LOADER=vmlinuz.efi
	make install EFIDIR=platinum DESTDIR=$PKG
}
"""),
)
