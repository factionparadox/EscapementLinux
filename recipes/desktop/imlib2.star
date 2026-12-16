# imlib2, translated from Platinum Linux's ports/desktop/imlib2/Pkgfile.

package(
    name = "imlib2",
    version = "1.12.6",
    description = "Image library (screenshots, the wallpaper)",
    homepage = "https://docs.enlightenment.org/api/imlib2/html/",
    sources = [
        fetch(
            "https://downloads.sourceforge.net/enlightenment/imlib2-1.12.6.tar.xz",
            sha256 = "b5397004446ce736f8745c10b535ce0b9e28f1929b76a676542995979cefc552",
        ),
    ],
    deps = [
        "libx11",
        "libxext",
        "freetype",
        "libpng",
        "libjpeg-turbo",
        "giflib",
    ],
    build = pkgfile(r"""
build() {
	cd imlib2-$version
	./configure --prefix=/usr --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
