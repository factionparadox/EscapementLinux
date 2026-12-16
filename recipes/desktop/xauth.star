# xauth, translated from Platinum Linux's ports/desktop/xauth/Pkgfile.

package(
    name = "xauth",
    version = "1.1.5",
    description = "X program: xauth",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/app/xauth-1.1.5.tar.xz",
            sha256 = "a4000e2f441facebf569026bedecc23ba262cc6927be52070abe0002625cfbe0",
        ),
    ],
    deps = ["libxmu", "libxau"],
    build = pkgfile(r"""
build() {
	cd xauth-1.1.5
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
