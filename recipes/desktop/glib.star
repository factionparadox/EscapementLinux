# glib, translated from Platinum Linux's ports/desktop/glib/Pkgfile.

package(
    name = "glib",
    version = "2.88.3",
    description = "GLib (for GTK, PipeWire, mc)",
    homepage = "https://gitlab.gnome.org/GNOME/glib",
    sources = [
        fetch(
            "https://download.gnome.org/sources/glib/2.88/glib-2.88.3.tar.xz",
            sha256 = "ab24d24e698dfa1e408b7bcdb508f4aafc906185a8b8ce72fdf79bbbdc9b383b",
        ),
    ],
    flags = ["introspection"],
    build = pkgfile(r"""
build() {
	cd glib-$version
	mkdir build && cd build
	meson setup .. --prefix=/usr --buildtype=release -D introspection=disabled \
		-D glib_debug=disabled -D man-pages=disabled -D sysprof=disabled -D tests=false
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
