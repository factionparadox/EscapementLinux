# setxkbmap, translated from Platinum Linux's ports/desktop/setxkbmap/Pkgfile.

package(
    name = "setxkbmap",
    version = "1.3.5",
    description = "X program: setxkbmap",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/app/setxkbmap-1.3.5.tar.xz",
            sha256 = "360193cecc93f906d8383a8fb5c1f3a7eed35e6ced0e118a64ee56ae13c88cac",
        ),
    ],
    deps = ["libxkbfile"],
    build = pkgfile(r"""
build() {
	cd setxkbmap-1.3.5
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
