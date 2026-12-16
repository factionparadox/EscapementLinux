# libx11, translated from Platinum Linux's ports/desktop/libx11/Pkgfile.

package(
    name = "libx11",
    version = "1.8.13",
    description = "X library: libX11",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libX11-1.8.13.tar.xz",
            sha256 = "69606f485c2c07c14ef64f75b7bb326d48587af33795d9ab3e607c0b5f94f11c",
        ),
    ],
    deps = ["libxcb", "xtrans", "xorgproto"],
    build = pkgfile(r"""
build() {
	cd libX11-1.8.13
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
