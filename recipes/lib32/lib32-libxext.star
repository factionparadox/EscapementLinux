# lib32-libxext, translated from Platinum Linux's ports/lib32/lib32-libxext/Pkgfile.

package(
    name = "lib32-libxext",
    version = "1.3.7",
    description = "X extensions library, 32-bit (for Steam)",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libXext-1.3.7.tar.xz",
            sha256 = "6c643c7035cdacf67afd68f25d01b90ef889d546c9fcd7c0adf7c2cf91e3a32d",
        ),
    ],
    deps = ["lib32-libx11", "libxext"],
    build = pkgfile(r"""
build() {
	. /usr/share/platinum/lib32.env
	cd libXext-$version
	lib32_configure
	make
	make DESTDIR=$PKG install
	lib32_tidy
}
"""),
)
