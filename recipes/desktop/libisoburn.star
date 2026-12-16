# libisoburn, translated from Platinum Linux's ports/desktop/libisoburn/Pkgfile.

package(
    name = "libisoburn",
    version = "1.5.8.pl02",
    description = "xorriso, which makes the ISO",
    homepage = "https://dev.lovelyhq.com/libburnia",
    sources = [
        fetch(
            "https://files.libburnia-project.org/releases/libisoburn-1.5.8.pl02.tar.gz",
            sha256 = "a977b03dc3686d9fdca600458b1578f9cac2b875609bd5ec21f5ada55f20ec50",
        ),
    ],
    deps = ["libburn", "libisofs"],
    build = pkgfile(r"""
build() {
	cd libisoburn-1.5.8*/
	./configure --prefix=/usr --disable-static --enable-pkg-check-modules
	make
	make DESTDIR=$PKG install
}
"""),
)
