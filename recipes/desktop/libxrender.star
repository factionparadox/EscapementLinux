# libxrender, translated from Platinum Linux's ports/desktop/libxrender/Pkgfile.

package(
    name = "libxrender",
    version = "0.9.12",
    description = "X library: libXrender",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libXrender-0.9.12.tar.xz",
            sha256 = "b832128da48b39c8d608224481743403ad1691bf4e554e4be9c174df171d1b97",
        ),
    ],
    deps = ["libx11"],
    build = pkgfile(r"""
build() {
	cd libXrender-0.9.12
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
