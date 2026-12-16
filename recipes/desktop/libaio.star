# libaio, translated from Platinum Linux's ports/desktop/libaio/Pkgfile.

package(
    name = "libaio",
    version = "0.3.113",
    description = "Asynchronous I/O library (for LVM2)",
    homepage = "https://pagure.io/libaio",
    sources = [
        fetch(
            "https://deb.debian.org/debian/pool/main/liba/libaio/libaio_0.3.113.orig.tar.gz",
            sha256 = "2c44d1c5fd0d43752287c9ae1eb9c023f04ef848ea8d4aafa46e9aedb678200b",
            name = "libaio-0.3.113.tar.gz",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd libaio-$version
	sed -i '/install.*libaio.a/s/^/#/' src/Makefile
	make
	make DESTDIR=$PKG install
}
"""),
)
