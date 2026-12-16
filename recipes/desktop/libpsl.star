# libpsl, translated from Platinum Linux's ports/desktop/libpsl/Pkgfile.

package(
    name = "libpsl",
    version = "0.23.3",
    description = "Public suffix list library (for curl)",
    homepage = "https://github.com/rockdaboot/libpsl",
    sources = [
        fetch(
            "https://github.com/rockdaboot/libpsl/releases/download/0.23.3/libpsl-0.23.3.tar.gz",
            sha256 = "93941f85a1e7bd593fa94f299233cb5dfc91cd144fd9a78a6ceb75001c5b03be",
        ),
    ],
    deps = ["libidn2", "libunistring"],
    build = pkgfile(r"""
build() {
	cd libpsl-$version
	mkdir build && cd build
	meson setup --prefix=/usr --buildtype=release ..
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
