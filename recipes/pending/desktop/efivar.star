# efivar, translated from Platinum Linux's ports/desktop/efivar/Pkgfile.
# PENDING: couldn't download https://github.com/rhboot/efivar/archive/39/efivar-39.tar.gz (HTTP 403)

package(
    name = "efivar",
    version = "39",
    description = "EFI variable library (for efibootmgr)",
    homepage = "https://github.com/rhboot/efivar",
    sources = [
        fetch(
            "https://github.com/rhboot/efivar/archive/39/efivar-39.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
        ),
        fetch(
            "https://www.linuxfromscratch.org/patches/blfs/13.1/efivar-39-upstream_fixes-1.patch",
            sha256 = "5b53b8f151fbdb14a75b4b6548b6736f8bac01e1391bfa69b8247f31a12b0127",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd efivar-$version
	patch -Np1 -i $SRC/efivar-39-upstream_fixes-1.patch
	make ENABLE_DOCS=0
	make install ENABLE_DOCS=0 LIBDIR=/usr/lib DESTDIR=$PKG
}
"""),
)
