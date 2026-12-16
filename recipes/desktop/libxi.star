# libxi, translated from Platinum Linux's ports/desktop/libxi/Pkgfile.

package(
    name = "libxi",
    version = "1.8.3",
    description = "X library: libXi",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libXi-1.8.3.tar.xz",
            sha256 = "7ad60056f01af4f786cfe93b3a7707447711626fc8da2637bec71a90409babe5",
        ),
    ],
    deps = ["libxext", "libxfixes"],
    build = pkgfile(r"""
build() {
	cd libXi-1.8.3
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
