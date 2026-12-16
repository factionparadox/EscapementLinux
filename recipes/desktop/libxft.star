# libxft, translated from Platinum Linux's ports/desktop/libxft/Pkgfile.

package(
    name = "libxft",
    version = "2.3.9",
    description = "X library: libXft",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libXft-2.3.9.tar.xz",
            sha256 = "60a25b78945ed6932635b3bb1899a517d31df7456e69867ffba27f89ff3976f5",
        ),
    ],
    deps = ["libxrender", "fontconfig", "freetype"],
    build = pkgfile(r"""
build() {
	cd libXft-2.3.9
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
