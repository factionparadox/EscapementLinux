# gdk-pixbuf, translated from Platinum Linux's ports/desktop/gdk-pixbuf/Pkgfile.

package(
    name = "gdk-pixbuf",
    version = "2.44.7",
    description = "Image loading for GTK",
    homepage = "https://gitlab.gnome.org/GNOME/gdk-pixbuf",
    sources = [
        fetch(
            "https://download.gnome.org/sources/gdk-pixbuf/2.44/gdk-pixbuf-2.44.7.tar.xz",
            sha256 = "172f80e3626ec31520a970400f1a3694e04718f6c2cd2885f75250fb5a6995a4",
        ),
    ],
    deps = ["glib", "libpng", "libjpeg-turbo", "shared-mime-info"],
    build = pkgfile(r"""
build() {
	cd gdk-pixbuf-$version
	mkdir build && cd build
	meson setup .. --prefix=/usr --buildtype=release -D png=enabled -D jpeg=enabled \
		-D gif=disabled -D tiff=disabled -D thumbnailer=disabled -D introspection=disabled \
		-D man=false -D glycin=disabled --wrap-mode=nofallback
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
