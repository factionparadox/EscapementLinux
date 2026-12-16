# lib32-libxxf86vm, translated from Platinum Linux's ports/lib32/lib32-libxxf86vm/Pkgfile.

package(
    name = "lib32-libxxf86vm",
    version = "1.1.7",
    description = "X video mode extension library, 32-bit (for Steam)",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libXxf86vm-1.1.7.tar.xz",
            sha256 = "ae50c0f669e0af5a67cc4cd0f54f21d64a64d2660af883e80e95d3fe51b945d8",
        ),
    ],
    deps = ["lib32-libxext", "libxxf86vm"],
    build = pkgfile(r"""
build() {
	. /usr/share/platinum/lib32.env
	cd libXxf86vm-$version
	lib32_configure
	make
	make DESTDIR=$PKG install
	lib32_tidy
}
"""),
)
