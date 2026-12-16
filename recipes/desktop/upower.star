# upower, translated from Platinum Linux's ports/desktop/upower/Pkgfile.

package(
    name = "upower",
    version = "1.91.3",
    description = "Battery information",
    homepage = "https://upower.freedesktop.org",
    sources = [
        fetch(
            "https://gitlab.freedesktop.org/upower/upower/-/archive/v1.91.3/upower-v1.91.3.tar.bz2",
            sha256 = "12227b3dcd34c5097bbda25984b192ea0bd5e11dce479358d9ef70415a38e4b6",
        ),
    ],
    deps = ["libgudev", "libusb", "glib"],
    build = pkgfile(r"""
build() {
	cd upower-v$version
	mkdir build && cd build
	meson setup .. --prefix=/usr --buildtype=release -D gtk-doc=false -D man=false \
		-D introspection=disabled -D systemdsystemunitdir=no -D polkit=disabled
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
