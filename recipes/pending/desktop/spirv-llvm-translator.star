# spirv-llvm-translator, translated from Platinum Linux's ports/desktop/spirv-llvm-translator/Pkgfile.
# PENDING: couldn't download https://github.com/KhronosGroup/SPIRV-LLVM-Translator/archive/v22.1.5/SPIRV-LLVM-Translator-22.1.5.tar.gz (HTTP 403)

package(
    name = "spirv-llvm-translator",
    version = "22.1.5",
    description = "SPIR-V and LLVM converter (for Mesa's Intel driver)",
    homepage = "https://github.com/KhronosGroup/SPIRV-LLVM-Translator",
    sources = [
        fetch(
            "https://github.com/KhronosGroup/SPIRV-LLVM-Translator/archive/v22.1.5/SPIRV-LLVM-Translator-22.1.5.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
        ),
    ],
    deps = ["llvm", "spirv-tools", "libxml2"],
    build = pkgfile(r"""
build() {
	cd SPIRV-LLVM-Translator-$version
	mkdir build && cd build
	cmake -D CMAKE_INSTALL_PREFIX=/usr -D CMAKE_BUILD_TYPE=Release -D BUILD_SHARED_LIBS=ON \
		-D CMAKE_SKIP_INSTALL_RPATH=ON -D LLVM_EXTERNAL_SPIRV_HEADERS_SOURCE_DIR=/usr \
		-D LLVM_INCLUDE_TESTS=OFF -G Ninja ..
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
