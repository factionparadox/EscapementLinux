# xcb-util-image, translated from Platinum Linux's ports/desktop/xcb-util-image/Pkgfile.

package(
    name = "xcb-util-image",
    version = "0.4.1",
    description = "XCB utility library: xcb-util-image",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://xorg.freedesktop.org/archive/individual/lib/xcb-util-image-0.4.1.tar.xz",
            sha256 = "ccad8ee5dadb1271fd4727ad14d9bd77a64e505608766c4e98267d9aede40d3d",
        ),
    ],
    deps = ["xcb-util"],
    build = pkgfile(r"""
build() {
	cd xcb-util-image-0.4.1
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
