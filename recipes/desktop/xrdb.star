# xrdb, translated from Platinum Linux's ports/desktop/xrdb/Pkgfile.

package(
    name = "xrdb",
    version = "1.2.3",
    description = "X program: xrdb",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/app/xrdb-1.2.3.tar.xz",
            sha256 = "c88f560243278c896ce4fc92ae5a45a2b505a316ffa427fe55b02e5d5914c4e4",
        ),
    ],
    deps = ["libxmu"],
    build = pkgfile(r"""
build() {
	cd xrdb-1.2.3
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
