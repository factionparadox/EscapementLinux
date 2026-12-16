# libxtst, translated from Platinum Linux's ports/desktop/libxtst/Pkgfile.

package(
    name = "libxtst",
    version = "1.2.5",
    description = "X library: libXtst",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libXtst-1.2.5.tar.xz",
            sha256 = "b50d4c25b97009a744706c1039c598f4d8e64910c9fde381994e1cae235d9242",
        ),
    ],
    deps = ["libxi"],
    build = pkgfile(r"""
build() {
	cd libXtst-1.2.5
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
