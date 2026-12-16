# libxkbfile, translated from Platinum Linux's ports/desktop/libxkbfile/Pkgfile.

package(
    name = "libxkbfile",
    version = "1.2.0",
    description = "X library: libxkbfile",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libxkbfile-1.2.0.tar.xz",
            sha256 = "7f71884e5faf56fb0e823f3848599cf9b5a9afce51c90982baeb64f635233ebf",
        ),
    ],
    deps = ["libx11"],
    build = pkgfile(r"""
build() {
	cd libxkbfile-1.2.0
	meson setup --prefix=/usr --buildtype=release build
	ninja -C build
	DESTDIR=$PKG ninja -C build install
}
"""),
)
