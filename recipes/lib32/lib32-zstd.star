# lib32-zstd, translated from Platinum Linux's ports/lib32/lib32-zstd/Pkgfile.

package(
    name = "lib32-zstd",
    version = "1.5.7",
    description = "Zstandard compression, 32-bit (for Steam)",
    sources = [
        fetch(
            "https://github.com/facebook/zstd/releases/download/v1.5.7/zstd-1.5.7.tar.gz",
            sha256 = "eb33e51f49a15e023950cd7825ca74a4a2b43db8354825ac24fc1b7ee09e6fa3",
        ),
    ],
    deps = ["lib32-gcc"],
    build = pkgfile(r"""
build() {
	. /usr/share/platinum/lib32.env
	cd zstd-$version
	make -C lib prefix=/usr LIBDIR=/usr/lib32 libdir=/usr/lib32 libzstd libzstd.pc
	make -C lib prefix=/usr LIBDIR=/usr/lib32 libdir=/usr/lib32 DESTDIR=$PKG install-shared install-pc
	lib32_tidy
}
"""),
)
