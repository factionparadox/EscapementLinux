# mpfr, translated from Platinum Linux's ports/core/mpfr/Pkgfile.

package(
    name = "mpfr",
    version = "4.2.2",
    description = "Multiple-precision floating point",
    homepage = "https://www.mpfr.org",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/mpfr/mpfr-4.2.2.tar.xz",
            sha256 = "b67ba0383ef7e8a8563734e2e889ef5ec3c3b898a01d00fa0a6869ad81c6ce01",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd mpfr-$version
	./configure --prefix=/usr --disable-static --enable-thread-safe --docdir=/usr/share/doc/mpfr-$version
	make
	make DESTDIR=$PKG install
}
"""),
)
