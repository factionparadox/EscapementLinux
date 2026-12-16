# libxau, translated from Platinum Linux's ports/desktop/libxau/Pkgfile.

package(
    name = "libxau",
    version = "1.0.12",
    description = "X authorisation library",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libXau-1.0.12.tar.xz",
            sha256 = "74d0e4dfa3d39ad8939e99bda37f5967aba528211076828464d2777d477fc0fb",
        ),
    ],
    deps = ["xorgproto"],
    build = pkgfile(r"""
build() {
	cd libXau-$version
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
