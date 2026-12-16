# encodings, translated from Platinum Linux's ports/desktop/encodings/Pkgfile.

package(
    name = "encodings",
    version = "1.1.0",
    description = "X fonts: encodings",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/font/encodings-1.1.0.tar.xz",
            sha256 = "9ff13c621756cfa12e95f32ba48a5b23839e8f577d0048beda66c67dab4de975",
        ),
    ],
    deps = ["mkfontscale", "font-util"],
    build = pkgfile(r"""
build() {
	cd encodings-1.1.0
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
