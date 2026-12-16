# lib32-libxshmfence, translated from Platinum Linux's ports/lib32/lib32-libxshmfence/Pkgfile.

package(
    name = "lib32-libxshmfence",
    version = "1.3.3",
    description = "X shared memory fences, 32-bit (for Steam)",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libxshmfence-1.3.3.tar.xz",
            sha256 = "d4a4df096aba96fea02c029ee3a44e11a47eb7f7213c1a729be83e85ec3fde10",
        ),
    ],
    deps = ["lib32-gcc", "libxshmfence"],
    build = pkgfile(r"""
build() {
	. /usr/share/platinum/lib32.env
	cd libxshmfence-$version
	lib32_configure
	make
	make DESTDIR=$PKG install
	lib32_tidy
}
"""),
)
