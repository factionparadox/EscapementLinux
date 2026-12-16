# nghttp2, translated from Platinum Linux's ports/desktop/nghttp2/Pkgfile.

package(
    name = "nghttp2",
    version = "1.70.0",
    description = "HTTP/2 library (for curl)",
    homepage = "https://nghttp2.org",
    sources = [
        fetch(
            "https://github.com/nghttp2/nghttp2/releases/download/v1.70.0/nghttp2-1.70.0.tar.xz",
            sha256 = "e05cb1388eaca3830aded4ccf20044b6e1ac1a61411dcca11b0437c4285c8bc2",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd nghttp2-$version
	./configure --prefix=/usr --disable-static --enable-lib-only
	make
	make DESTDIR=$PKG install
}
"""),
)
