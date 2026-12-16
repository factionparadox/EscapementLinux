# dav1d, translated from Platinum Linux's ports/desktop/dav1d/Pkgfile.

package(
    name = "dav1d",
    version = "1.5.4",
    description = "AV1 video decoder",
    homepage = "https://code.videolan.org/videolan/dav1d",
    sources = [
        fetch(
            "https://code.videolan.org/videolan/dav1d/-/archive/1.5.4/dav1d-1.5.4.tar.gz",
            sha256 = "a1d5b63d2d38ec9bd03acf643caa51fa22edd1e89c5a109c4807717216bbec07",
        ),
    ],
    deps = ["nasm"],
    build = pkgfile(r"""
build() {
	cd dav1d-$version
	mkdir build && cd build
	meson setup --prefix=/usr --buildtype=release --wrap-mode=nofallback -D enable_tests=false ..
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
