# libxscrnsaver, translated from Platinum Linux's ports/desktop/libxscrnsaver/Pkgfile.

package(
    name = "libxscrnsaver",
    version = "1.2.5",
    description = "X library: libXScrnSaver",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libXScrnSaver-1.2.5.tar.xz",
            sha256 = "5057365f847253e0e275871441e10ff7846c8322a5d88e1e187d326de1cd8d00",
        ),
    ],
    deps = ["libxext"],
    build = pkgfile(r"""
build() {
	cd libXScrnSaver-1.2.5
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
