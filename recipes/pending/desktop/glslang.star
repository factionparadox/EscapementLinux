# glslang, translated from Platinum Linux's ports/desktop/glslang/Pkgfile.
# PENDING: couldn't download https://github.com/KhronosGroup/glslang/archive/vulkan-sdk-1.4.357.0/glslang-vulkan-sdk-1.4.357.0.tar.gz (HTTP 403)

package(
    name = "glslang",
    version = "1.4.357.0",
    description = "Khronos's GLSL shader compiler (Mesa needs it to build its Vulkan driver)",
    homepage = "https://github.com/KhronosGroup/glslang",
    sources = [
        fetch(
            "https://github.com/KhronosGroup/glslang/archive/vulkan-sdk-1.4.357.0/glslang-vulkan-sdk-1.4.357.0.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
        ),
    ],
    deps = ["cmake", "spirv-tools"],
    build = pkgfile(r"""
# the release matching spirv-tools (both from the same Vulkan SDK)

build() {
	cd glslang-vulkan-sdk-$version
	mkdir build && cd build
	cmake -D CMAKE_INSTALL_PREFIX=/usr -D CMAKE_BUILD_TYPE=Release \
		-D ALLOW_EXTERNAL_SPIRV_TOOLS=ON -D BUILD_SHARED_LIBS=ON \
		-D GLSLANG_TESTS=OFF -G Ninja ..
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
