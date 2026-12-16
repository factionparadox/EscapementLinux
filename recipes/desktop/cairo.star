# cairo, translated from Platinum Linux's ports/desktop/cairo/Pkgfile.

package(
    name = "cairo",
    version = "1.18.4",
    description = "2D graphics",
    homepage = "https://www.cairographics.org",
    sources = [
        fetch(
            "https://www.cairographics.org/releases/cairo-1.18.4.tar.xz",
            sha256 = "445ed8208a6e4823de1226a74ca319d3600e83f6369f99b14265006599c32ccb",
        ),
    ],
    deps = [
        "libpng",
        "pixman",
        "fontconfig",
        "freetype",
        "libx11",
        "libxext",
        "libxrender",
    ],
    build = pkgfile(r"""
build() {
	cd cairo-$version
	mkdir build && cd build
	meson setup --prefix=/usr --buildtype=release -D tests=disabled ..
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
