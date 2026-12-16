# xmodmap, translated from Platinum Linux's ports/desktop/xmodmap/Pkgfile.

package(
    name = "xmodmap",
    version = "1.0.12",
    description = "X program: xmodmap",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/app/xmodmap-1.0.12.tar.xz",
            sha256 = "fc54b9b5bbf2ae58ba8f9d42bd051c41c7438377400c42c17d7496d19e1bb3ce",
        ),
    ],
    deps = ["libx11"],
    build = pkgfile(r"""
build() {
	cd xmodmap-1.0.12
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
