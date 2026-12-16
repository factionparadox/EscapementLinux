# libxres, translated from Platinum Linux's ports/desktop/libxres/Pkgfile.

package(
    name = "libxres",
    version = "1.2.3",
    description = "X library: libXres",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libXres-1.2.3.tar.xz",
            sha256 = "d2de8f5401d6c86a8992791654547eb8def585dfdc0c08cc16e24ef6aeeb69dc",
        ),
    ],
    deps = ["libxext"],
    build = pkgfile(r"""
build() {
	cd libXres-1.2.3
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
