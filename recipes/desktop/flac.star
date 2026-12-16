# flac, translated from Platinum Linux's ports/desktop/flac/Pkgfile.

package(
    name = "flac",
    version = "1.5.0",
    description = "FLAC audio",
    homepage = "https://xiph.org/flac/",
    sources = [
        fetch(
            "https://github.com/xiph/flac/releases/download/1.5.0/flac-1.5.0.tar.xz",
            sha256 = "f2c1c76592a82ffff8413ba3c4a1299b6c7ab06c734dee03fd88630485c2b920",
        ),
    ],
    deps = ["libogg"],
    build = pkgfile(r"""
build() {
	cd flac-$version
	./configure --prefix=/usr --disable-thorough-tests --docdir=/usr/share/doc/flac-$version
	make
	make DESTDIR=$PKG install
}
"""),
)
