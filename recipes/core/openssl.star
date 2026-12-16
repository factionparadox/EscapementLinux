# openssl, translated from Platinum Linux's ports/core/openssl/Pkgfile.

package(
    name = "openssl",
    version = "4.0.1",
    description = "TLS and cryptography",
    homepage = "https://www.openssl.org",
    sources = [
        fetch(
            "https://github.com/openssl/openssl/releases/download/openssl-4.0.1/openssl-4.0.1.tar.gz",
            sha256 = "2db3f3a0d6ea4b59e1f094ace2c8cd536dffb87cdc39084c5afa1e6f7f37dd09",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd openssl-$version
	./config --prefix=/usr --openssldir=/etc/ssl --libdir=lib shared zlib-dynamic
	make
	make DESTDIR=$PKG INSTALL_LIBS= MANSUFFIX=ssl install
}
"""),
)
