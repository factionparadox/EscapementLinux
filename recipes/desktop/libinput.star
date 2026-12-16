# libinput, translated from Platinum Linux's ports/desktop/libinput/Pkgfile.

package(
    name = "libinput",
    version = "1.31.3",
    description = "Touchpad, keyboard and mouse handling",
    homepage = "https://www.freedesktop.org/wiki/Software/libinput/",
    sources = [
        fetch(
            "https://gitlab.freedesktop.org/libinput/libinput/-/archive/1.31.3/libinput-1.31.3.tar.gz",
            sha256 = "b6749bf6f1890f6631c0a70a027c35fec9d2e096a39f720548896e41474a9854",
        ),
    ],
    deps = ["libevdev", "mtdev"],
    build = pkgfile(r"""
build() {
	cd libinput-$version
	mkdir build && cd build
	meson setup .. --prefix=/usr --buildtype=release -D debug-gui=false -D tests=false \
		-D libwacom=false -D udev-dir=/usr/lib/udev -D documentation=false
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
