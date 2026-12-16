# thunar, translated from Platinum Linux's ports/desktop/thunar/Pkgfile.
# PENDING: depends on libxfce4ui, which isn't translated

package(
    name = "thunar",
    version = "4.20.9",
    description = "Thunar, the file manager (the Finder's job)",
    homepage = "https://docs.xfce.org/xfce/thunar/start",
    sources = [
        fetch(
            "https://archive.xfce.org/src/xfce/thunar/4.20/thunar-4.20.9.tar.bz2",
            sha256 = "eb09869ce93b12ed285678967f55f243c833f2baf2fb10c9844ac7648d9270cb",
        ),
    ],
    deps = [
        "gvfs",
        "exo",
        "libxfce4ui",
        "libxfce4util",
        "xfconf",
        "gtk3",
        "gdk-pixbuf",
        "pango",
        "libgudev",
        "libexif",
        "hicolor-icon-theme",
    ],
    build = pkgfile(r"""
build() {
	cd thunar-$version
	./configure --prefix=/usr --sysconfdir=/etc --disable-static \
		--disable-introspection --docdir=/usr/share/doc/thunar-$version
	make
	make DESTDIR=$PKG install
}
"""),
)
