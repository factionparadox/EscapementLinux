# libxfixes, translated from Platinum Linux's ports/desktop/libxfixes/Pkgfile.

package(
    name = "libxfixes",
    version = "6.0.2",
    description = "X library: libXfixes",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libXfixes-6.0.2.tar.xz",
            sha256 = "39f115d72d9c5f8111e4684164d3d68cc1fd21f9b27ff2401b08fddfc0f409ba",
        ),
    ],
    deps = ["libx11"],
    build = pkgfile(r"""
build() {
	cd libXfixes-6.0.2
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
