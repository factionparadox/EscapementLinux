# xcursorgen, translated from Platinum Linux's ports/desktop/xcursorgen/Pkgfile.

package(
    name = "xcursorgen",
    version = "1.0.9",
    description = "X program: xcursorgen",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/app/xcursorgen-1.0.9.tar.xz",
            sha256 = "0cc9e156ac84ca16ea902710af35e0faffa51d13797071e3b4b6cc7cbd493bbc",
        ),
    ],
    deps = ["libxcursor", "libpng"],
    build = pkgfile(r"""
build() {
	cd xcursorgen-1.0.9
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
