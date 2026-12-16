# gtksourceview4, translated from Platinum Linux's ports/desktop/gtksourceview4/Pkgfile.
# PENDING: depends on gtk3, which isn't translated

package(
    name = "gtksourceview4",
    version = "4.8.4",
    description = "The text view with syntax colouring that Mousepad is built on",
    homepage = "https://wiki.gnome.org/Projects/GtkSourceView",
    sources = [
        fetch(
            "https://download.gnome.org/sources/gtksourceview/4.8/gtksourceview-4.8.4.tar.xz",
            sha256 = "7ec9d18fb283d1f84a3a3eff3b7a72b09a10c9c006597b3fbabbb5958420a87d",
        ),
    ],
    deps = ["gtk3", "libxml2"],
    build = pkgfile(r"""
build() {
	cd gtksourceview-$version
	mkdir build && cd build
	meson setup .. --prefix=/usr --buildtype=release -D gir=false -D vapi=false \
		-D gtk_doc=false -D glade_catalog=false -D install_tests=false
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
