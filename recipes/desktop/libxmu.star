# libxmu, translated from Platinum Linux's ports/desktop/libxmu/Pkgfile.

package(
    name = "libxmu",
    version = "1.3.1",
    description = "X library: libXmu",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libXmu-1.3.1.tar.xz",
            sha256 = "81a99e94c4501e81c427cbaa4a11748b584933e94b7a156830c3621256857bc4",
        ),
    ],
    deps = ["libxt", "libxext"],
    build = pkgfile(r"""
build() {
	cd libXmu-1.3.1
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
