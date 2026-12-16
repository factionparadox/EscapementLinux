# xwininfo, translated from Platinum Linux's ports/desktop/xwininfo/Pkgfile.

package(
    name = "xwininfo",
    version = "1.1.7",
    description = "X program: xwininfo",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/app/xwininfo-1.1.7.tar.xz",
            sha256 = "bee14d594cc86cc59aae1015c1b452a71bf60c304131e2716ca1cf0df733b4ac",
        ),
    ],
    deps = ["libxcb"],
    build = pkgfile(r"""
build() {
	cd xwininfo-1.1.7
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
