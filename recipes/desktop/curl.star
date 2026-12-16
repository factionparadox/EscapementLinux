# curl, translated from Platinum Linux's ports/desktop/curl/Pkgfile.

package(
    name = "curl",
    version = "8.21.0",
    description = "Downloads things over HTTP(S) and more",
    homepage = "https://curl.se",
    sources = [
        fetch(
            "https://curl.se/download/curl-8.21.0.tar.xz",
            sha256 = "aa1b66a70eace83dc624508745646c08ae561de512ab403adffb93ac87fc72e6",
        ),
    ],
    deps = ["ca-certificates", "libpsl", "nghttp2", "libidn2"],
    build = pkgfile(r"""
build() {
	cd curl-$version
	./configure --prefix=/usr --disable-static --with-openssl \
		--with-ca-bundle=/etc/ssl/certs/ca-certificates.crt --with-ca-path=/etc/ssl/certs
	make
	make DESTDIR=$PKG install
}
"""),
)
