# libepoxy, translated from Platinum Linux's ports/desktop/libepoxy/Pkgfile.
# PENDING: depends on mesa, which isn't translated

package(
    name = "libepoxy",
    version = "1.5.10",
    description = "OpenGL function loader (for X's glamor and GTK)",
    homepage = "https://github.com/anholt/libepoxy",
    sources = [
        fetch(
            "https://download.gnome.org/sources/libepoxy/1.5/libepoxy-1.5.10.tar.xz",
            sha256 = "072cda4b59dd098bba8c2363a6247299db1fa89411dc221c8b81b8ee8192e623",
        ),
    ],
    deps = ["mesa"],
    build = pkgfile(r"""
build() {
	cd libepoxy-$version
	mkdir build && cd build
	meson setup --prefix=/usr --buildtype=release -D docs=false -D tests=false ..
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
