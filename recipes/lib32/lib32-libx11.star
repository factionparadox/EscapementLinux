# lib32-libx11, translated from Platinum Linux's ports/lib32/lib32-libx11/Pkgfile.

package(
    name = "lib32-libx11",
    version = "1.8.13",
    description = "X11 client library, 32-bit (for Steam)",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libX11-1.8.13.tar.xz",
            sha256 = "69606f485c2c07c14ef64f75b7bb326d48587af33795d9ab3e607c0b5f94f11c",
        ),
    ],
    deps = ["lib32-libxcb", "libx11"],
    build = pkgfile(r"""
build() {
	. /usr/share/platinum/lib32.env
	cd libX11-$version
	lib32_configure
	make
	make DESTDIR=$PKG install
	lib32_tidy
}
"""),
)
