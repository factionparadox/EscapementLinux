# libxext, translated from Platinum Linux's ports/desktop/libxext/Pkgfile.

package(
    name = "libxext",
    version = "1.3.7",
    description = "X library: libXext",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libXext-1.3.7.tar.xz",
            sha256 = "6c643c7035cdacf67afd68f25d01b90ef889d546c9fcd7c0adf7c2cf91e3a32d",
        ),
    ],
    deps = ["libx11"],
    build = pkgfile(r"""
build() {
	cd libXext-1.3.7
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
