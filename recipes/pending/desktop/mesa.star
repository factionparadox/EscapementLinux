# mesa, translated from Platinum Linux's ports/desktop/mesa/Pkgfile.
# PENDING: depends on libclc, which isn't translated

package(
    name = "mesa",
    version = "26.1.7",
    description = "OpenGL for the Intel graphics (iris), with llvmpipe as the software fallback",
    homepage = "https://mesa3d.org",
    sources = [
        fetch(
            "https://mesa.freedesktop.org/archive/mesa-26.1.7.tar.xz",
            sha256 = "25e0a669e6638c3563e7be32a0a09f1888317e6eed0d047dc41d49dc8de26c7d",
        ),
    ],
    deps = [
        "libdrm",
        "libx11",
        "libxext",
        "libxfixes",
        "libxshmfence",
        "libxxf86vm",
        "libxrandr",
        "libxdamage",
        "xcb-util-keysyms",
        "mako",
        "pyyaml",
        "llvm",
        "libclc",
        "spirv-llvm-translator",
        "glslang",
    ],
    flags = ["vulkan", "llvm"],
    build = pkgfile(r"""
build() {
	cd mesa-$version
	mkdir build && cd build
	gallium=iris,softpipe
	use llvm && gallium=iris,llvmpipe,softpipe
	vulkan="[]"
	use vulkan && vulkan=intel
	meson setup .. --prefix=/usr --buildtype=release -D platforms=x11 \
		-D gallium-drivers=$gallium -D vulkan-drivers=$vulkan -D valgrind=disabled \
		-D video-codecs=all -D libunwind=disabled -D glx=dri -D egl=enabled \
		-D gbm=enabled -D gles1=disabled $(meson_use llvm) \
		-D install-mesa-clc=true -D install-precomp-compiler=true
	ninja
	DESTDIR=$PKG ninja install
	# (mesa_clc and vtn_bindgen2 are installed for lib32-mesa, which
	# borrows them rather than needing a 32-bit LLVM)
}
"""),
)
