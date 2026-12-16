# libsm, translated from Platinum Linux's ports/desktop/libsm/Pkgfile.

package(
    name = "libsm",
    version = "1.2.6",
    description = "X library: libSM",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libSM-1.2.6.tar.xz",
            sha256 = "be7c0abdb15cbfd29ac62573c1c82e877f9d4047ad15321e7ea97d1e43d835be",
        ),
    ],
    deps = ["libice"],
    build = pkgfile(r"""
build() {
	cd libSM-1.2.6
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
