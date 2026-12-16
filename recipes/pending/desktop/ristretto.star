# ristretto, translated from Platinum Linux's ports/desktop/ristretto/Pkgfile.
# PENDING: depends on libxfce4ui, which isn't translated

package(
    name = "ristretto",
    version = "0.14.0",
    description = "Ristretto, a picture viewer with a strip of thumbnails",
    homepage = "https://docs.xfce.org/apps/ristretto/start",
    sources = [
        fetch(
            "https://archive.xfce.org/src/apps/ristretto/0.14/ristretto-0.14.0.tar.xz",
            sha256 = "502cf1577de14b38132dc89e56884c5e10f86f6a028d8dde379a8839110fda55",
        ),
    ],
    deps = [
        "libexif",
        "libxfce4ui",
        "libxfce4util",
        "xfconf",
        "exo",
        "gtk3",
        "cairo",
        "libx11",
    ],
    build = pkgfile(r"""
build() {
	cd ristretto-$version
	mkdir build && cd build
	meson setup .. --prefix=/usr --buildtype=release -D libx11=enabled
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
