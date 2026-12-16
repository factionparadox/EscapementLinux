# mtools, translated from Platinum Linux's ports/desktop/mtools/Pkgfile.

package(
    name = "mtools",
    version = "4.0.50",
    description = "FAT images without mounting them (for the ISO's EFI image)",
    homepage = "https://www.gnu.org/software/mtools/",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/mtools/mtools-4.0.50.tar.gz",
            sha256 = "7f078accae7551c6b3a316ccd8296357329f7bbbc09583dcd1a2bbaeb081a7a4",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd mtools-$version
	./configure --prefix=/usr --sysconfdir=/etc
	make
	make DESTDIR=$PKG install
}
"""),
)
