# libpng, translated from Platinum Linux's ports/desktop/libpng/Pkgfile.

package(
    name = "libpng",
    version = "1.6.58",
    description = "PNG images",
    homepage = "http://www.libpng.org/pub/png/libpng.html",
    sources = [
        fetch(
            "https://downloads.sourceforge.net/libpng/libpng-1.6.58.tar.xz",
            sha256 = "75e6f0b459deb0345a029e7cb0bd6db2eff9df69a9366925e7e0becb7acfa5bb",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd libpng-$version
	./configure --prefix=/usr --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
