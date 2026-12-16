# libxpm, translated from Platinum Linux's ports/desktop/libxpm/Pkgfile.

package(
    name = "libxpm",
    version = "3.5.19",
    description = "X library: libXpm",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libXpm-3.5.19.tar.xz",
            sha256 = "ad3576d689221a39dc728f0e0dc02ca7bb6a0d724c9a77fd1bfa1e9af83be900",
        ),
    ],
    deps = ["libxt", "libxext"],
    build = pkgfile(r"""
build() {
	cd libXpm-3.5.19
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static --disable-open-zfile
	make
	make DESTDIR=$PKG install
}
"""),
)
