# libxml2, translated from Platinum Linux's ports/desktop/libxml2/Pkgfile.

package(
    name = "libxml2",
    version = "2.15.3",
    description = "XML library",
    homepage = "https://gitlab.gnome.org/GNOME/libxml2",
    sources = [
        fetch(
            "https://download.gnome.org/sources/libxml2/2.15/libxml2-2.15.3.tar.xz",
            sha256 = "78262a6e7ac170d6528ebfe2efccdf220191a5af6a6cd61ea4a9a9a5042c7a07",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd libxml2-$version
	sed -i "/'git'/,+3d" meson.build
	mkdir build && cd build
	meson setup .. --prefix=/usr --buildtype=release -D history=enabled -D icu=disabled
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
