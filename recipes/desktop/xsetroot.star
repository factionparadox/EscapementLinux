# xsetroot, translated from Platinum Linux's ports/desktop/xsetroot/Pkgfile.

package(
    name = "xsetroot",
    version = "1.1.4",
    description = "X program: xsetroot",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/app/xsetroot-1.1.4.tar.xz",
            sha256 = "1315a3f7e9abe06357363b93461e272601f67225ce0bc075c430cce35073362b",
        ),
    ],
    deps = ["libxmu", "libxcursor", "xbitmaps"],
    build = pkgfile(r"""
build() {
	cd xsetroot-1.1.4
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
