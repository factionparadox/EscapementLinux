# lib32-libdrm, translated from Platinum Linux's ports/lib32/lib32-libdrm/Pkgfile.

package(
    name = "lib32-libdrm",
    version = "2.4.134",
    description = "Direct rendering library, 32-bit (for Steam)",
    sources = [
        fetch(
            "https://dri.freedesktop.org/libdrm/libdrm-2.4.134.tar.xz",
            sha256 = "ac5e74d157830eb8bee44c6a6bf3ad49774ef0dd2a72bdad74a8f20308b52a95",
        ),
    ],
    deps = ["lib32-libpciaccess", "libdrm"],
    build = pkgfile(r"""
build() {
	. /usr/share/platinum/lib32.env
	cd libdrm-$version
	lib32_meson build -D udev=true -D valgrind=disabled -D tests=false -D man-pages=disabled
	ninja -C build
	DESTDIR=$PKG ninja -C build install
	lib32_tidy
}
"""),
)
