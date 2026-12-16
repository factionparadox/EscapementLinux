# xcb-util-wm, translated from Platinum Linux's ports/desktop/xcb-util-wm/Pkgfile.

package(
    name = "xcb-util-wm",
    version = "0.4.2",
    description = "XCB utility library: xcb-util-wm",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://xorg.freedesktop.org/archive/individual/lib/xcb-util-wm-0.4.2.tar.xz",
            sha256 = "62c34e21d06264687faea7edbf63632c9f04d55e72114aa4a57bb95e4f888a0b",
        ),
    ],
    deps = ["libxcb"],
    build = pkgfile(r"""
build() {
	cd xcb-util-wm-0.4.2
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
