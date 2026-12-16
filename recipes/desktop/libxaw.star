# libxaw, translated from Platinum Linux's ports/desktop/libxaw/Pkgfile.

package(
    name = "libxaw",
    version = "1.0.16",
    description = "X library: libXaw",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libXaw-1.0.16.tar.xz",
            sha256 = "731d572b54c708f81e197a6afa8016918e2e06dfd3025e066ca642a5b8c39c8f",
        ),
    ],
    deps = ["libxmu", "libxpm"],
    build = pkgfile(r"""
build() {
	cd libXaw-1.0.16
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
