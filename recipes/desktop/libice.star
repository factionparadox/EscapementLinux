# libice, translated from Platinum Linux's ports/desktop/libice/Pkgfile.

package(
    name = "libice",
    version = "1.1.2",
    description = "X library: libICE",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libICE-1.1.2.tar.xz",
            sha256 = "974e4ed414225eb3c716985df9709f4da8d22a67a2890066bc6dfc89ad298625",
        ),
    ],
    deps = ["xtrans", "xorgproto"],
    build = pkgfile(r"""
build() {
	cd libICE-1.1.2
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
