# xev, translated from Platinum Linux's ports/desktop/xev/Pkgfile.

package(
    name = "xev",
    version = "1.2.7",
    description = "X program: xev",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/app/xev-1.2.7.tar.xz",
            sha256 = "95167895924de58e34b1013b2b0c8476e90d0888c6c39e7ae9bc35e3a19dba04",
        ),
    ],
    deps = ["libx11", "libxrandr"],
    build = pkgfile(r"""
build() {
	cd xev-1.2.7
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
