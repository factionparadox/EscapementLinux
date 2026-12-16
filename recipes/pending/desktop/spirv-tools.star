# spirv-tools, translated from Platinum Linux's ports/desktop/spirv-tools/Pkgfile.
# PENDING: couldn't download https://github.com/KhronosGroup/SPIRV-Tools/archive/vulkan-sdk-1.4.357.0/SPIRV-Tools-vulkan-sdk-1.4.357.0.tar.gz (HTTP 403)

package(
    name = "spirv-tools",
    version = "1.4.357.0",
    description = "SPIR-V tools",
    homepage = "https://github.com/KhronosGroup/SPIRV-Tools",
    sources = [
        fetch(
            "https://github.com/KhronosGroup/SPIRV-Tools/archive/vulkan-sdk-1.4.357.0/SPIRV-Tools-vulkan-sdk-1.4.357.0.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
        ),
    ],
    deps = ["spirv-headers"],
    build = pkgfile(r"""
build() {
	cd SPIRV-Tools-vulkan-sdk-$version
	mkdir build && cd build
	cmake -D CMAKE_INSTALL_PREFIX=/usr -D CMAKE_BUILD_TYPE=Release -D SPIRV_WERROR=OFF \
		-D BUILD_SHARED_LIBS=ON -D SPIRV_TOOLS_BUILD_STATIC=OFF -D SPIRV-Headers_SOURCE_DIR=/usr \
		-D SPIRV_SKIP_TESTS=ON -G Ninja ..
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
