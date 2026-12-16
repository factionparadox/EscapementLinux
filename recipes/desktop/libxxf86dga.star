# libxxf86dga, translated from Platinum Linux's ports/desktop/libxxf86dga/Pkgfile.

package(
    name = "libxxf86dga",
    version = "1.1.7",
    description = "X library: libXxf86dga",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libXxf86dga-1.1.7.tar.xz",
            sha256 = "b3be5b444d324cb6e0f4b5019a4972c99ea336ccb8ab7968eccefecd917ffde6",
        ),
    ],
    deps = ["libxext"],
    build = pkgfile(r"""
build() {
	cd libXxf86dga-1.1.7
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
