# xprop, translated from Platinum Linux's ports/desktop/xprop/Pkgfile.

package(
    name = "xprop",
    version = "1.2.8",
    description = "X program: xprop",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/app/xprop-1.2.8.tar.xz",
            sha256 = "d689e2adb7ef7b439f6469b51cda8a7daefc83243854c2a3b8f84d0f029d67ee",
        ),
    ],
    deps = ["libx11", "libxmu"],
    build = pkgfile(r"""
build() {
	cd xprop-1.2.8
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
