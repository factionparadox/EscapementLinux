# libxxf86vm, translated from Platinum Linux's ports/desktop/libxxf86vm/Pkgfile.

package(
    name = "libxxf86vm",
    version = "1.1.7",
    description = "X library: libXxf86vm",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libXxf86vm-1.1.7.tar.xz",
            sha256 = "ae50c0f669e0af5a67cc4cd0f54f21d64a64d2660af883e80e95d3fe51b945d8",
        ),
    ],
    deps = ["libxext"],
    build = pkgfile(r"""
build() {
	cd libXxf86vm-1.1.7
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
