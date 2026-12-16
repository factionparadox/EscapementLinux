# hicolor-icon-theme, translated from Platinum Linux's ports/desktop/hicolor-icon-theme/Pkgfile.

package(
    name = "hicolor-icon-theme",
    version = "0.18",
    description = "The base icon theme",
    homepage = "https://www.freedesktop.org/wiki/Software/icon-theme/",
    sources = [
        fetch(
            "https://icon-theme.freedesktop.org/releases/hicolor-icon-theme-0.18.tar.xz",
            sha256 = "db0e50a80aa3bf64bb45cbca5cf9f75efd9348cf2ac690b907435238c3cf81d7",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd hicolor-icon-theme-$version
	mkdir build && cd build
	meson setup --prefix=/usr --buildtype=release ..
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
