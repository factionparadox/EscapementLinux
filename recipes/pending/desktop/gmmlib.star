# gmmlib, translated from Platinum Linux's ports/desktop/gmmlib/Pkgfile.
# PENDING: couldn't download https://github.com/lfs-book/gmmlib/archive/v22.10.0/gmmlib-22.10.0.tar.gz (HTTP 403)

package(
    name = "gmmlib",
    version = "22.10.0",
    description = "Intel graphics memory library (for the media driver)",
    homepage = "https://github.com/intel/gmmlib",
    sources = [
        fetch(
            "https://github.com/lfs-book/gmmlib/archive/v22.10.0/gmmlib-22.10.0.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
        ),
    ],
    deps = ["cmake"],
    build = pkgfile(r"""
build() {
	cd gmmlib-$version
	mkdir build && cd build
	cmake -D CMAKE_INSTALL_PREFIX=/usr -D BUILD_TYPE=Release -G Ninja -W no-author ..
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
