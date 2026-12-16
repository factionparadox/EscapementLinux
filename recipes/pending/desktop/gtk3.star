# gtk3, translated from Platinum Linux's ports/desktop/gtk3/Pkgfile.
# PENDING: depends on libepoxy, which isn't translated

package(
    name = "gtk3",
    version = "3.24.52",
    description = "GTK 3 (Firefox draws its windows with it)",
    homepage = "https://www.gtk.org",
    sources = [
        fetch(
            "https://download.gnome.org/sources/gtk/3.24/gtk-3.24.52.tar.xz",
            sha256 = "80931fa472a77b9a164f6740e3c0b444fac6770054632d35a7ff9d679e5e7b9f",
        ),
    ],
    deps = [
        "at-spi2-core",
        "gdk-pixbuf",
        "pango",
        "cairo",
        "libepoxy",
        "libxi",
        "libxinerama",
        "libxrandr",
        "libxcursor",
        "libxcomposite",
        "libxdamage",
        "libxfixes",
        "hicolor-icon-theme",
        "shared-mime-info",
    ],
    flags = ["wayland"],
    build = pkgfile(r"""
build() {
	cd gtk-$version
	mkdir build && cd build
	meson setup .. --prefix=/usr --buildtype=release -D man=false -D broadway_backend=false \
		-D x11_backend=true $(meson_bool wayland wayland_backend) -D introspection=false \
		-D colord=no -D print_backends=file -D tracker3=false -D examples=false -D tests=false \
		-D demos=false
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
