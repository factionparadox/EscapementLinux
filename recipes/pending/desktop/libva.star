# libva, translated from Platinum Linux's ports/desktop/libva/Pkgfile.
# PENDING: couldn't download https://github.com/intel/libva/archive/2.24.1/libva-2.24.1.tar.gz (HTTP 403)

package(
    name = "libva",
    version = "2.24.1",
    description = "Video decoding on the GPU (VA-API)",
    homepage = "https://github.com/intel/libva",
    sources = [
        fetch(
            "https://github.com/intel/libva/archive/2.24.1/libva-2.24.1.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
        ),
    ],
    deps = ["libdrm", "libx11", "libxext", "libxfixes", "mesa"],
    build = pkgfile(r"""
build() {
	cd libva-$version
	mkdir -p build && cd build
	meson setup --prefix=/usr --buildtype=release ..
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
