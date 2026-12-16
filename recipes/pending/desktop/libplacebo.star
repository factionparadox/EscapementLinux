# libplacebo, translated from Platinum Linux's ports/desktop/libplacebo/Pkgfile.
# PENDING: couldn't download https://github.com/haasn/libplacebo/archive/v7.360.1/libplacebo-7.360.1.tar.gz (HTTP 403)

package(
    name = "libplacebo",
    version = "7.360.1",
    description = "Video rendering (for mpv)",
    homepage = "https://code.videolan.org/videolan/libplacebo",
    sources = [
        fetch(
            "https://github.com/haasn/libplacebo/archive/v7.360.1/libplacebo-7.360.1.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
        ),
    ],
    deps = ["glad", "vulkan-headers"],
    build = pkgfile(r"""
build() {
	cd libplacebo-$version
	mkdir build && cd build
	meson setup .. --prefix=/usr --buildtype=release -D tests=false -D demos=false -D vulkan=disabled
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
