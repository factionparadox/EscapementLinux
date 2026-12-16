# vulkan-headers, translated from Platinum Linux's ports/desktop/vulkan-headers/Pkgfile.
# PENDING: couldn't download https://github.com/KhronosGroup/Vulkan-Headers/archive/vulkan-sdk-1.4.357.0/Vulkan-Headers-vulkan-sdk-1.4.357.0.tar.gz (HTTP 403)

package(
    name = "vulkan-headers",
    version = "1.4.357.0",
    description = "Vulkan's C headers (libplacebo includes them even with Vulkan off)",
    homepage = "https://github.com/KhronosGroup/Vulkan-Headers",
    sources = [
        fetch(
            "https://github.com/KhronosGroup/Vulkan-Headers/archive/vulkan-sdk-1.4.357.0/Vulkan-Headers-vulkan-sdk-1.4.357.0.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
        ),
    ],
    deps = ["cmake"],
    build = pkgfile(r"""
build() {
	cd Vulkan-Headers-vulkan-sdk-$version
	mkdir build && cd build
	cmake -D CMAKE_INSTALL_PREFIX=/usr -G Ninja ..
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
