# lib32-expat, translated from Platinum Linux's ports/lib32/lib32-expat/Pkgfile.

package(
    name = "lib32-expat",
    version = "2.8.3",
    description = "XML parser, 32-bit (for Steam)",
    sources = [
        fetch(
            "https://github.com/libexpat/libexpat/releases/download/R_2_8_3/expat-2.8.3.tar.xz",
            sha256 = "f6256df90c906773d344da084402b7d3e4f22ed41b1a59c989098a83d3ea0c85",
        ),
    ],
    deps = ["lib32-gcc"],
    build = pkgfile(r"""
build() {
	. /usr/share/platinum/lib32.env
	cd expat-$version
	lib32_configure --without-docbook --without-examples --without-tests
	make
	make DESTDIR=$PKG install
	lib32_tidy
}
"""),
)
