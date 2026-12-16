# libxfce4util, translated from Platinum Linux's ports/desktop/libxfce4util/Pkgfile.

package(
    name = "libxfce4util",
    version = "4.20.1",
    description = "Xfce's basic library (Thunar, Mousepad and Ristretto need it)",
    homepage = "https://www.xfce.org",
    sources = [
        fetch(
            "https://archive.xfce.org/src/xfce/libxfce4util/4.20/libxfce4util-4.20.1.tar.bz2",
            sha256 = "84bfc4daab9e466193540c3665eee42b2cf4d24e3f38fc3e8d1e0a2bebe3b8f1",
        ),
    ],
    deps = ["glib"],
    build = pkgfile(r"""
build() {
	cd libxfce4util-$version
	./configure --prefix=/usr --disable-static --disable-introspection --disable-vala
	make
	make DESTDIR=$PKG install
}
"""),
)
