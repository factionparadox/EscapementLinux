# freetype, translated from Platinum Linux's ports/desktop/freetype/Pkgfile.

package(
    name = "freetype",
    version = "2.14.3",
    description = "Font rendering",
    homepage = "https://freetype.org",
    sources = [
        fetch(
            "https://downloads.sourceforge.net/freetype/freetype-2.14.3.tar.xz",
            sha256 = "db5daa7b4671c40d88c21bc532e7d2d4da7e756b0a5a965e3ff3e22cd1339c0e",
        ),
    ],
    deps = ["libpng"],
    build = pkgfile(r"""
build() {
	cd freetype-$version
	sed -ri "s:.*(AUX_MODULES.*valid):\1:" modules.cfg
	sed -r "s:.*(#.*SUBPIXEL_RENDERING) .*:\1:" -i include/freetype/config/ftoption.h
	./configure --prefix=/usr --disable-static --enable-freetype-config --with-harfbuzz=no
	make
	make DESTDIR=$PKG install
}
"""),
)
