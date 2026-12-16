# libarchive, translated from Platinum Linux's ports/core/libarchive/Pkgfile.

package(
    name = "libarchive",
    version = "3.8.11",
    description = "Archive library and bsdtar (what packages are made and installed with)",
    homepage = "https://www.libarchive.org",
    sources = [
        fetch(
            "https://www.libarchive.org/downloads/libarchive-3.8.11.tar.xz",
            sha256 = "a3dc0872b1b39da34dc18ef1b944f0f11ffd37425d70ae04be679279f1cf43d2",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd libarchive-$version
	./configure --prefix=/usr --disable-static --without-xml2 --without-expat
	make
	make DESTDIR=$PKG install
}
"""),
)
