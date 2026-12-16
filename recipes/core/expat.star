# expat, translated from Platinum Linux's ports/core/expat/Pkgfile.

package(
    name = "expat",
    version = "2.8.3",
    description = "XML parser",
    homepage = "https://libexpat.github.io",
    sources = [
        fetch(
            "https://github.com/libexpat/libexpat/releases/download/R_2_8_3/expat-2.8.3.tar.xz",
            sha256 = "f6256df90c906773d344da084402b7d3e4f22ed41b1a59c989098a83d3ea0c85",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd expat-$version
	./configure --prefix=/usr --disable-static --docdir=/usr/share/doc/expat-$version
	make
	make DESTDIR=$PKG install
}
"""),
)
