# libxfont2, translated from Platinum Linux's ports/desktop/libxfont2/Pkgfile.

package(
    name = "libxfont2",
    version = "2.0.9",
    description = "X library: libXfont2",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libXfont2-2.0.9.tar.xz",
            sha256 = "f042a370666815e7b941e9b7019024755bd1c6c2954afbfa515af378251799e2",
        ),
    ],
    deps = ["libfontenc", "freetype", "xtrans"],
    build = pkgfile(r"""
build() {
	cd libXfont2-2.0.9
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static --disable-devel-docs
	make
	make DESTDIR=$PKG install
}
"""),
)
