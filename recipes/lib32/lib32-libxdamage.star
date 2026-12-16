# lib32-libxdamage, translated from Platinum Linux's ports/lib32/lib32-libxdamage/Pkgfile.

package(
    name = "lib32-libxdamage",
    version = "1.1.7",
    description = "X Damage extension library, 32-bit (for Steam)",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libXdamage-1.1.7.tar.xz",
            sha256 = "127067f521d3ee467b97bcb145aeba1078e2454d448e8748eb984d5b397bde24",
        ),
    ],
    deps = ["lib32-libxfixes", "libxdamage"],
    build = pkgfile(r"""
build() {
	. /usr/share/platinum/lib32.env
	cd libXdamage-$version
	lib32_configure
	make
	make DESTDIR=$PKG install
	lib32_tidy
}
"""),
)
