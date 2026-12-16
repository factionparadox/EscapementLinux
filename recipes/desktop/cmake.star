# cmake, translated from Platinum Linux's ports/desktop/cmake/Pkgfile.

package(
    name = "cmake",
    version = "4.4.2",
    description = "The CMake build system",
    homepage = "https://cmake.org",
    sources = [
        fetch(
            "https://cmake.org/files/v4.4/cmake-4.4.2.tar.gz",
            sha256 = "1db9e61e60b6e0874c86386340b910382f3c5e75b9fbfb44d122063129a2789d",
        ),
    ],
    deps = ["curl", "libuv"],
    build = pkgfile(r"""
build() {
	cd cmake-$version
	sed -i '/"lib64"/s/64//' Modules/GNUInstallDirs.cmake
	./bootstrap --prefix=/usr --system-libs --mandir=/share/man --no-system-jsoncpp \
		--no-system-cppdap --no-system-librhash --docdir=/share/doc/cmake-$version \
		--parallel=$(nproc)
	make
	make DESTDIR=$PKG install
}
"""),
)
