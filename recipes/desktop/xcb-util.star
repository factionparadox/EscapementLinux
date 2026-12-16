# xcb-util, translated from Platinum Linux's ports/desktop/xcb-util/Pkgfile.

package(
    name = "xcb-util",
    version = "0.4.1",
    description = "XCB utility library",
    homepage = "https://xcb.freedesktop.org",
    sources = [
        fetch(
            "https://xcb.freedesktop.org/dist/xcb-util-0.4.1.tar.xz",
            sha256 = "5abe3bbbd8e54f0fa3ec945291b7e8fa8cfd3cccc43718f8758430f94126e512",
        ),
    ],
    deps = ["libxcb"],
    build = pkgfile(r"""
build() {
	cd xcb-util-$version
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
