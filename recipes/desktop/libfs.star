# libfs, translated from Platinum Linux's ports/desktop/libfs/Pkgfile.

package(
    name = "libfs",
    version = "1.0.10",
    description = "X library: libFS",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libFS-1.0.10.tar.xz",
            sha256 = "9babbd3c86069c98563da044045fdc0ece4ec0c93dcdd2c68aa74eb34b4f3b77",
        ),
    ],
    deps = ["xtrans", "xorgproto"],
    build = pkgfile(r"""
build() {
	cd libFS-1.0.10
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
