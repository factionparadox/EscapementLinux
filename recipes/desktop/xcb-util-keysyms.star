# xcb-util-keysyms, translated from Platinum Linux's ports/desktop/xcb-util-keysyms/Pkgfile.

package(
    name = "xcb-util-keysyms",
    version = "0.4.1",
    description = "XCB utility library: xcb-util-keysyms",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://xorg.freedesktop.org/archive/individual/lib/xcb-util-keysyms-0.4.1.tar.xz",
            sha256 = "7c260a5294412aed429df1da2f8afd3bd07b7cba3fec772fba15a613a6d5c638",
        ),
    ],
    deps = ["libxcb"],
    build = pkgfile(r"""
build() {
	cd xcb-util-keysyms-0.4.1
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
