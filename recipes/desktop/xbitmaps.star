# xbitmaps, translated from Platinum Linux's ports/desktop/xbitmaps/Pkgfile.

package(
    name = "xbitmaps",
    version = "1.1.4",
    description = "X bitmaps",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/data/xbitmaps-1.1.4.tar.xz",
            sha256 = "895722f136e21e728c52f2d99fd2dae95018b9ddad1bac1f29d61bcd6593721d",
        ),
    ],
    deps = ["util-macros"],
    build = pkgfile(r"""
build() {
	cd xbitmaps-$version
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make DESTDIR=$PKG install
}
"""),
)
