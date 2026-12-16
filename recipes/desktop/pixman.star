# pixman, translated from Platinum Linux's ports/desktop/pixman/Pkgfile.

package(
    name = "pixman",
    version = "0.46.4",
    description = "Pixel manipulation (for X and cairo)",
    homepage = "https://www.pixman.org",
    sources = [
        fetch(
            "https://www.cairographics.org/releases/pixman-0.46.4.tar.gz",
            sha256 = "d09c44ebc3bd5bee7021c79f922fe8fb2fb57f7320f55e97ff9914d2346a591c",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd pixman-$version
	mkdir build && cd build
	meson setup --prefix=/usr --buildtype=release ..
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
