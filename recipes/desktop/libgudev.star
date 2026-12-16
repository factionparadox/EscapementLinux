# libgudev, translated from Platinum Linux's ports/desktop/libgudev/Pkgfile.

package(
    name = "libgudev",
    version = "238",
    description = "GLib wrapper for udev (for upower)",
    homepage = "https://gitlab.gnome.org/GNOME/libgudev",
    sources = [
        fetch(
            "https://download.gnome.org/sources/libgudev/238/libgudev-238.tar.xz",
            sha256 = "61266ab1afc9d73dbc60a8b2af73e99d2fdff47d99544d085760e4fa667b5dd1",
        ),
    ],
    deps = ["glib"],
    build = pkgfile(r"""
build() {
	cd libgudev-$version
	mkdir build && cd build
	meson setup --prefix=/usr --buildtype=release -D introspection=disabled -D vapi=disabled -D tests=disabled ..
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
