# fastfetch, translated from Platinum Linux's ports/desktop/fastfetch/Pkgfile.
# PENDING: couldn't download https://github.com/fastfetch-cli/fastfetch/archive/refs/tags/2.72.0.tar.gz (HTTP 403)

package(
    name = "fastfetch",
    version = "2.72.0",
    description = "System information at a glance",
    homepage = "https://github.com/fastfetch-cli/fastfetch",
    sources = [
        fetch(
            "https://github.com/fastfetch-cli/fastfetch/archive/refs/tags/2.72.0.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
            name = "fastfetch-2.72.0.tar.gz",
        ),
    ],
    deps = ["cmake"],
    build = pkgfile(r"""
build() {
	cd fastfetch-$version
	cmake -B build -D CMAKE_INSTALL_PREFIX=/usr -D CMAKE_BUILD_TYPE=Release -D BUILD_TESTS=OFF
	cmake --build build
	DESTDIR=$PKG cmake --install build
}
"""),
)
