# libxcursor, translated from Platinum Linux's ports/desktop/libxcursor/Pkgfile.

package(
    name = "libxcursor",
    version = "1.2.3",
    description = "X library: libXcursor",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libXcursor-1.2.3.tar.xz",
            sha256 = "fde9402dd4cfe79da71e2d96bb980afc5e6ff4f8a7d74c159e1966afb2b2c2c0",
        ),
    ],
    deps = ["libxrender", "libxfixes"],
    build = pkgfile(r"""
build() {
	cd libXcursor-1.2.3
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
