# libisofs, translated from Platinum Linux's ports/desktop/libisofs/Pkgfile.

package(
    name = "libisofs",
    version = "1.5.8.pl02",
    description = "ISO 9660 library (for xorriso)",
    homepage = "https://dev.lovelyhq.com/libburnia",
    sources = [
        fetch(
            "https://files.libburnia-project.org/releases/libisofs-1.5.8.pl02.tar.gz",
            sha256 = "10bd584d8f00d8091e814902b9f0a3e209f16e938f510fc23ba05f3fa469db5a",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd libisofs-1.5.8*/
	./configure --prefix=/usr --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
