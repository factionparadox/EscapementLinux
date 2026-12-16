# libjpeg-turbo, translated from Platinum Linux's ports/desktop/libjpeg-turbo/Pkgfile.

package(
    name = "libjpeg-turbo",
    version = "3.2.0",
    description = "JPEG images",
    homepage = "https://libjpeg-turbo.org",
    sources = [
        fetch(
            "https://github.com/libjpeg-turbo/libjpeg-turbo/releases/download/3.2.0/libjpeg-turbo-3.2.0.tar.gz",
            sha256 = "6f30092cef9fb839779646608f4ee14ae3cbac989c47fa05e841b0841f09878e",
        ),
    ],
    deps = ["cmake", "nasm"],
    build = pkgfile(r"""
build() {
	cd libjpeg-turbo-$version
	mkdir build && cd build
	cmake -D CMAKE_INSTALL_PREFIX=/usr -D CMAKE_BUILD_TYPE=RELEASE -D ENABLE_STATIC=FALSE \
		-D CMAKE_INSTALL_DEFAULT_LIBDIR=lib -D CMAKE_SKIP_INSTALL_RPATH=ON ..
	make
	make DESTDIR=$PKG install
}
"""),
)
