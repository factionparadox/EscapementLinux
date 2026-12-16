# libclc, translated from Platinum Linux's ports/desktop/libclc/Pkgfile.
# PENDING: depends on spirv-llvm-translator, which isn't translated

package(
    name = "libclc",
    version = "22.1.8",
    description = "OpenCL C library (for Mesa's Intel driver)",
    homepage = "https://libclc.llvm.org",
    sources = [
        fetch(
            "https://github.com/llvm/llvm-project/releases/download/llvmorg-22.1.8/llvm-project-22.1.8.src.tar.xz",
            sha256 = "922f1817a0df7b1489272d18134ee0087a8b068828f87ac63b9861b1a9965888",
        ),
    ],
    deps = ["llvm", "spirv-llvm-translator"],
    build = pkgfile(r"""
build() {
	cd llvm-project-$version.src
	mkdir libclc/build && cd libclc/build
	cmake -D CMAKE_INSTALL_PREFIX=/usr -D CMAKE_BUILD_TYPE=Release -G Ninja ..
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
