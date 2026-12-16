# lib32-libxau, translated from Platinum Linux's ports/lib32/lib32-libxau/Pkgfile.

package(
    name = "lib32-libxau",
    version = "1.0.12",
    description = "X authorisation library, 32-bit (for Steam)",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libXau-1.0.12.tar.xz",
            sha256 = "74d0e4dfa3d39ad8939e99bda37f5967aba528211076828464d2777d477fc0fb",
        ),
    ],
    deps = ["lib32-gcc", "libxau"],
    build = pkgfile(r"""
build() {
	. /usr/share/platinum/lib32.env
	cd libXau-$version
	lib32_configure
	make
	make DESTDIR=$PKG install
	lib32_tidy
}
"""),
)
