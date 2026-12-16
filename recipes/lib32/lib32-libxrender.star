# lib32-libxrender, translated from Platinum Linux's ports/lib32/lib32-libxrender/Pkgfile.

package(
    name = "lib32-libxrender",
    version = "0.9.12",
    description = "X Render extension library, 32-bit (for Steam)",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libXrender-0.9.12.tar.xz",
            sha256 = "b832128da48b39c8d608224481743403ad1691bf4e554e4be9c174df171d1b97",
        ),
    ],
    deps = ["lib32-libx11", "libxrender"],
    build = pkgfile(r"""
build() {
	. /usr/share/platinum/lib32.env
	cd libXrender-$version
	lib32_configure
	make
	make DESTDIR=$PKG install
	lib32_tidy
}
"""),
)
