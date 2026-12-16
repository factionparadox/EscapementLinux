# xset, translated from Platinum Linux's ports/desktop/xset/Pkgfile.

package(
    name = "xset",
    version = "1.2.6",
    description = "X program: xset",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/app/xset-1.2.6.tar.xz",
            sha256 = "623837349ea887bc003f01ee2e4b6b8ddd9c2774f632c6d70eead1b56306b695",
        ),
    ],
    deps = ["libxmu"],
    build = pkgfile(r"""
build() {
	cd xset-1.2.6
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
