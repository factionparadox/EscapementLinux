# lib32-libpciaccess, translated from Platinum Linux's ports/lib32/lib32-libpciaccess/Pkgfile.

package(
    name = "lib32-libpciaccess",
    version = "0.19",
    description = "PCI access library, 32-bit (for Steam)",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libpciaccess-0.19.tar.xz",
            sha256 = "3c55aa86c82e54a4e3109786f0463530d53b36b6d1cfd14616454f985dd2aa43",
        ),
    ],
    deps = ["lib32-zlib", "libpciaccess"],
    build = pkgfile(r"""
build() {
	. /usr/share/platinum/lib32.env
	cd libpciaccess-$version
	lib32_meson build
	ninja -C build
	DESTDIR=$PKG ninja -C build install
	lib32_tidy
}
"""),
)
