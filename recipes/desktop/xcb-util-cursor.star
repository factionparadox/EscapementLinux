# xcb-util-cursor, translated from Platinum Linux's ports/desktop/xcb-util-cursor/Pkgfile.

package(
    name = "xcb-util-cursor",
    version = "0.1.6",
    description = "XCB utility library: xcb-util-cursor",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://xorg.freedesktop.org/archive/individual/lib/xcb-util-cursor-0.1.6.tar.xz",
            sha256 = "fdeb8bd127873519be5cc70dcd0d3b5d33b667877200f9925a59fdcad8f7a933",
        ),
    ],
    deps = ["xcb-util-image", "xcb-util-renderutil"],
    build = pkgfile(r"""
build() {
	cd xcb-util-cursor-0.1.6
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
