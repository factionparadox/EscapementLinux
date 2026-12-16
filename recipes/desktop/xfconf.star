# xfconf, translated from Platinum Linux's ports/desktop/xfconf/Pkgfile.

package(
    name = "xfconf",
    version = "4.20.0",
    description = "Where Xfce programs keep their settings (started on demand over D-Bus)",
    homepage = "https://www.xfce.org",
    sources = [
        fetch(
            "https://archive.xfce.org/src/xfce/xfconf/4.20/xfconf-4.20.0.tar.bz2",
            sha256 = "8bc43c60f1716b13cf35fc899e2a36ea9c6cdc3478a8f051220eef0f53567efd",
        ),
    ],
    deps = ["libxfce4util", "glib"],
    build = pkgfile(r"""
build() {
	cd xfconf-$version
	./configure --prefix=/usr --disable-static --disable-introspection --disable-vala
	make
	make DESTDIR=$PKG install
}
"""),
)
