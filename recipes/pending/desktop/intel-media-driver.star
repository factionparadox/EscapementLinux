# intel-media-driver, translated from Platinum Linux's ports/desktop/intel-media-driver/Pkgfile.
# PENDING: couldn't download https://github.com/lfs-book/intel-media-driver/archive/v26.2.4/intel-media-driver-26.2.4.tar.gz (HTTP 403)

package(
    name = "intel-media-driver",
    version = "26.2.4",
    description = "Intel's video decoding driver (VA-API) for recent GPUs",
    homepage = "https://github.com/intel/media-driver",
    sources = [
        fetch(
            "https://github.com/lfs-book/intel-media-driver/archive/v26.2.4/intel-media-driver-26.2.4.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
        ),
    ],
    deps = ["cmake", "gmmlib", "libva"],
    build = pkgfile(r"""
build() {
	cd intel-media-driver-$version
	mkdir build && cd build
	cmake -D CMAKE_INSTALL_PREFIX=/usr -D CMAKE_POLICY_VERSION_MINIMUM=3.5 \
		-D INSTALL_DRIVER_SYSCONF=OFF -D BUILD_TYPE=Release -D MEDIA_BUILD_FATAL_WARNINGS=OFF \
		-G Ninja -W no-author ..
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
