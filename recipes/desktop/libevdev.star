# libevdev, translated from Platinum Linux's ports/desktop/libevdev/Pkgfile.

package(
    name = "libevdev",
    version = "1.13.6",
    description = "Input event library",
    homepage = "https://www.freedesktop.org/wiki/Software/libevdev/",
    sources = [
        fetch(
            "https://www.freedesktop.org/software/libevdev/libevdev-1.13.6.tar.xz",
            sha256 = "73f215eccbd8233f414737ac06bca2687e67c44b97d2d7576091aa9718551110",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd libevdev-$version
	mkdir build && cd build
	meson setup .. --prefix=/usr --buildtype=release -D documentation=disabled -D tests=disabled
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
