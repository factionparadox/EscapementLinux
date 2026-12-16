# libdrm, translated from Platinum Linux's ports/desktop/libdrm/Pkgfile.

package(
    name = "libdrm",
    version = "2.4.134",
    description = "Direct rendering library",
    homepage = "https://dri.freedesktop.org",
    sources = [
        fetch(
            "https://dri.freedesktop.org/libdrm/libdrm-2.4.134.tar.xz",
            sha256 = "ac5e74d157830eb8bee44c6a6bf3ad49774ef0dd2a72bdad74a8f20308b52a95",
        ),
    ],
    deps = ["libpciaccess"],
    build = pkgfile(r"""
build() {
	cd libdrm-$version
	mkdir build && cd build
	meson setup --prefix=/usr --buildtype=release -D udev=true -D valgrind=disabled ..
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
