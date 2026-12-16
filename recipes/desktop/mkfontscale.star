# mkfontscale, translated from Platinum Linux's ports/desktop/mkfontscale/Pkgfile.

package(
    name = "mkfontscale",
    version = "1.2.4",
    description = "X program: mkfontscale",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/app/mkfontscale-1.2.4.tar.xz",
            sha256 = "a01492a17a9b6c0ee3f92ee578850e305315b9f298da5f006a1cd4b51db01a5e",
        ),
    ],
    deps = ["libfontenc", "freetype"],
    build = pkgfile(r"""
build() {
	cd mkfontscale-1.2.4
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
