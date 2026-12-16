# xhost, translated from Platinum Linux's ports/desktop/xhost/Pkgfile.

package(
    name = "xhost",
    version = "1.0.10",
    description = "X program: xhost",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/app/xhost-1.0.10.tar.xz",
            sha256 = "a8afd70059479c712948b895e41c35a4a8bfcede3ba2d5a4b855c88bbb725be1",
        ),
    ],
    deps = ["libxmu"],
    build = pkgfile(r"""
build() {
	cd xhost-1.0.10
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
