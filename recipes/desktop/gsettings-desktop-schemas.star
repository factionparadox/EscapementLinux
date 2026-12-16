# gsettings-desktop-schemas, translated from Platinum Linux's ports/desktop/gsettings-desktop-schemas/Pkgfile.

package(
    name = "gsettings-desktop-schemas",
    version = "50.1",
    description = "Shared desktop settings that GVfs reads",
    homepage = "https://gitlab.gnome.org/GNOME/gsettings-desktop-schemas",
    sources = [
        fetch(
            "https://download.gnome.org/sources/gsettings-desktop-schemas/50/gsettings-desktop-schemas-50.1.tar.xz",
            sha256 = "0a2aa25082672585d16fcdab61c7b0e33f035fb87476505c794f29565afa485b",
        ),
    ],
    deps = ["glib"],
    build = pkgfile(r"""
build() {
	cd gsettings-desktop-schemas-$version
	sed -i -r 's:"(/system):"/org/gnome\1:g' schemas/*.in
	mkdir build && cd build
	meson setup .. --prefix=/usr --buildtype=release -D introspection=false
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
