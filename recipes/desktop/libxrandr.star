# libxrandr, translated from Platinum Linux's ports/desktop/libxrandr/Pkgfile.

package(
    name = "libxrandr",
    version = "1.5.5",
    description = "X library: libXrandr",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libXrandr-1.5.5.tar.xz",
            sha256 = "72b922c2e765434e9e9f0960148070bd4504b288263e2868a4ccce1b7cf2767a",
        ),
    ],
    deps = ["libxext", "libxrender"],
    build = pkgfile(r"""
build() {
	cd libXrandr-1.5.5
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
