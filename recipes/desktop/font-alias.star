# font-alias, translated from Platinum Linux's ports/desktop/font-alias/Pkgfile.

package(
    name = "font-alias",
    version = "1.0.6",
    description = "X fonts: font-alias",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/font/font-alias-1.0.6.tar.xz",
            sha256 = "f6a5e968b616e728a981fd1fd9ed5fe2ca0fe18fbe072b1888cb3f71b701e4c0",
        ),
    ],
    deps = ["font-util"],
    build = pkgfile(r"""
build() {
	cd font-alias-1.0.6
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
