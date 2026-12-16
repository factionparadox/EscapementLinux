# xtrans, translated from Platinum Linux's ports/desktop/xtrans/Pkgfile.

package(
    name = "xtrans",
    version = "1.6.0",
    description = "X library: xtrans",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/xtrans-1.6.0.tar.xz",
            sha256 = "faafea166bf2451a173d9d593352940ec6404145c5d1da5c213423ce4d359e92",
        ),
    ],
    deps = ["util-macros"],
    build = pkgfile(r"""
build() {
	cd xtrans-1.6.0
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
