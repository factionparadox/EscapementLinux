# spirv-headers, translated from Platinum Linux's ports/desktop/spirv-headers/Pkgfile.
# PENDING: couldn't download https://github.com/KhronosGroup/SPIRV-Headers/archive/vulkan-sdk-1.4.357.0/SPIRV-Headers-vulkan-sdk-1.4.357.0.tar.gz (HTTP 403)

package(
    name = "spirv-headers",
    version = "1.4.357.0",
    description = "SPIR-V headers",
    homepage = "https://github.com/KhronosGroup/SPIRV-Headers",
    sources = [
        fetch(
            "https://github.com/KhronosGroup/SPIRV-Headers/archive/vulkan-sdk-1.4.357.0/SPIRV-Headers-vulkan-sdk-1.4.357.0.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
        ),
    ],
    deps = ["cmake"],
    build = pkgfile(r"""
build() {
	cd SPIRV-Headers-vulkan-sdk-$version
	mkdir build && cd build
	cmake -D CMAKE_INSTALL_PREFIX=/usr -G Ninja ..
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
