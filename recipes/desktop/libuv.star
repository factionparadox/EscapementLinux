# libuv, translated from Platinum Linux's ports/desktop/libuv/Pkgfile.

package(
    name = "libuv",
    version = "1.52.1",
    description = "Asynchronous I/O library (for CMake)",
    homepage = "https://libuv.org",
    sources = [
        fetch(
            "https://dist.libuv.org/dist/v1.52.1/libuv-v1.52.1.tar.gz",
            sha256 = "66d511b9e6e334c0e62279eb234fbfb2b3110b1479c09b95b44c7afca8cff9e7",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd libuv-v$version
	sh autogen.sh
	./configure --prefix=/usr --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
