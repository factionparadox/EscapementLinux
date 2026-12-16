# libunistring, translated from Platinum Linux's ports/desktop/libunistring/Pkgfile.

package(
    name = "libunistring",
    version = "1.4.2",
    description = "Unicode string library",
    homepage = "https://www.gnu.org/software/libunistring/",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/libunistring/libunistring-1.4.2.tar.xz",
            sha256 = "5b46e74377ed7409c5b75e7a96f95377b095623b689d8522620927964a41499c",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd libunistring-$version
	./configure --prefix=/usr --disable-static --docdir=/usr/share/doc/libunistring-$version
	make
	make DESTDIR=$PKG install
}
"""),
)
