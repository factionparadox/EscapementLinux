# lib32-libxcb, translated from Platinum Linux's ports/lib32/lib32-libxcb/Pkgfile.

package(
    name = "lib32-libxcb",
    version = "1.17.0",
    description = "X protocol C library, 32-bit (for Steam)",
    sources = [
        fetch(
            "https://xorg.freedesktop.org/archive/individual/lib/libxcb-1.17.0.tar.xz",
            sha256 = "599ebf9996710fea71622e6e184f3a8ad5b43d0e5fa8c4e407123c88a59a6d55",
        ),
    ],
    deps = ["lib32-libxau", "lib32-libxdmcp", "libxcb"],
    build = pkgfile(r"""
build() {
	. /usr/share/platinum/lib32.env
	cd libxcb-$version
	lib32_configure --without-doxygen
	LC_ALL=en_US.UTF-8 make
	make DESTDIR=$PKG install
	lib32_tidy
}
"""),
)
