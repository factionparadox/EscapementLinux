# libxv, translated from Platinum Linux's ports/desktop/libxv/Pkgfile.

package(
    name = "libxv",
    version = "1.0.13",
    description = "X library: libXv",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libXv-1.0.13.tar.xz",
            sha256 = "7d34910958e1c1f8d193d828fea1b7da192297280a35437af0692f003ba03755",
        ),
    ],
    deps = ["libxext"],
    build = pkgfile(r"""
build() {
	cd libXv-1.0.13
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
