# libxt, translated from Platinum Linux's ports/desktop/libxt/Pkgfile.

package(
    name = "libxt",
    version = "1.3.1",
    description = "X library: libXt",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libXt-1.3.1.tar.xz",
            sha256 = "e0a774b33324f4d4c05b199ea45050f87206586d81655f8bef4dba434d931288",
        ),
    ],
    deps = ["libsm", "libx11"],
    build = pkgfile(r"""
build() {
	cd libXt-1.3.1
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static --with-appdefaultdir=/etc/X11/app-defaults
	make
	make DESTDIR=$PKG install
}
"""),
)
