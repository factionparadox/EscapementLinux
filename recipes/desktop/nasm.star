# nasm, translated from Platinum Linux's ports/desktop/nasm/Pkgfile.

package(
    name = "nasm",
    version = "3.02",
    description = "Assembler (for libjpeg-turbo, dav1d, ffmpeg)",
    homepage = "https://www.nasm.us",
    sources = [
        fetch(
            "https://www.nasm.us/pub/nasm/releasebuilds/3.02/nasm-3.02.tar.xz",
            sha256 = "87336eba53b4acfe917424ab5d500d2b0054d9f5148d35c2273ccf2cfb712f0d",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd nasm-$version
	./configure --prefix=/usr
	make
	make DESTDIR=$PKG install
}
"""),
)
