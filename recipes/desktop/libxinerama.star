# libxinerama, translated from Platinum Linux's ports/desktop/libxinerama/Pkgfile.

package(
    name = "libxinerama",
    version = "1.1.6",
    description = "X library: libXinerama",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libXinerama-1.1.6.tar.xz",
            sha256 = "d00fc1599c303dc5cbc122b8068bdc7405d6fcb19060f4597fc51bd3a8be51d7",
        ),
    ],
    deps = ["libxext"],
    build = pkgfile(r"""
build() {
	cd libXinerama-1.1.6
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
