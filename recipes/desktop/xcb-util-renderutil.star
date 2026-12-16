# xcb-util-renderutil, translated from Platinum Linux's ports/desktop/xcb-util-renderutil/Pkgfile.

package(
    name = "xcb-util-renderutil",
    version = "0.3.10",
    description = "XCB utility library: xcb-util-renderutil",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://xorg.freedesktop.org/archive/individual/lib/xcb-util-renderutil-0.3.10.tar.xz",
            sha256 = "3e15d4f0e22d8ddbfbb9f5d77db43eacd7a304029bf25a6166cc63caa96d04ba",
        ),
    ],
    deps = ["libxcb"],
    build = pkgfile(r"""
build() {
	cd xcb-util-renderutil-0.3.10
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
