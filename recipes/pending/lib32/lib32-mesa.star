# lib32-mesa, translated from Platinum Linux's ports/lib32/lib32-mesa/Pkgfile.
# PENDING: depends on mesa, which isn't translated

package(
    name = "lib32-mesa",
    version = "26.1.7",
    description = "OpenGL and Vulkan for the Intel graphics, 32-bit (for Steam)",
    sources = [
        fetch(
            "https://mesa.freedesktop.org/archive/mesa-26.1.7.tar.xz",
            sha256 = "25e0a669e6638c3563e7be32a0a09f1888317e6eed0d047dc41d49dc8de26c7d",
        ),
    ],
    deps = [
        "mesa",
        "glslang",
        "lib32-libdrm",
        "lib32-libx11",
        "lib32-libxext",
        "lib32-libxfixes",
        "lib32-libxshmfence",
        "lib32-libxxf86vm",
        "lib32-libxrandr",
        "lib32-libxdamage",
        "lib32-expat",
        "lib32-zlib",
        "lib32-zstd",
    ],
    build = pkgfile(r"""
build() {
	. /usr/share/platinum/lib32.env
	cd mesa-$version
	# the shader compilers come from the 64-bit mesa (mesa_clc, vtn_bindgen2),
	# so no 32-bit LLVM is needed
	lib32_meson build -D platforms=x11 -D gallium-drivers=iris,softpipe \
		-D vulkan-drivers=intel -D vulkan-layers=[] -D glx=dri -D egl=enabled \
		-D gbm=enabled -D gles1=disabled -D llvm=disabled -D valgrind=disabled \
		-D libunwind=disabled -D lmsensors=disabled -D video-codecs=[] \
		-D gallium-va=disabled -D intel-rt=disabled -D build-tests=false \
		-D mesa-clc=system -D precomp-compiler=system
	ninja -C build
	DESTDIR=$PKG ninja -C build install
	# keep the 32-bit Vulkan driver's description; the rest of share/ is mesa's
	mv $PKG/usr/share/vulkan $SRC/vulkan
	lib32_tidy
	install -d $PKG/usr/share
	mv $SRC/vulkan $PKG/usr/share/vulkan
}
"""),
)
