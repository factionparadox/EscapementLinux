# libxfce4ui, translated from Platinum Linux's ports/desktop/libxfce4ui/Pkgfile.
# PENDING: depends on gtk3, which isn't translated

package(
    name = "libxfce4ui",
    version = "4.20.2",
    description = "Xfce's GTK widgets and keyboard-shortcut library",
    homepage = "https://www.xfce.org",
    sources = [
        fetch(
            "https://archive.xfce.org/src/xfce/libxfce4ui/4.20/libxfce4ui-4.20.2.tar.bz2",
            sha256 = "5d3d67b1244a10cee0e89b045766c05fe1035f7938f0410ac6a3d8222b5df907",
        ),
    ],
    deps = ["gtk3", "xfconf", "libxfce4util", "libgudev"],
    build = pkgfile(r"""
build() {
	cd libxfce4ui-$version
	./configure --prefix=/usr --sysconfdir=/etc --disable-static \
		--disable-introspection --disable-vala
	make
	make DESTDIR=$PKG install
}
"""),
)
