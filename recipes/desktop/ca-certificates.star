# ca-certificates, translated from Platinum Linux's ports/desktop/ca-certificates/Pkgfile.

package(
    name = "ca-certificates",
    version = "20261203",
    description = "The certificate authorities that HTTPS trusts (Mozilla's list, as curl publishes it)",
    homepage = "https://curl.se/docs/caextract.html",
    sources = [
        fetch(
            "https://curl.se/ca/cacert-2026-12-03.pem",
            sha256 = "e356a5219f234da64b8589947e3a6f1ed9fc0906358c8d354d804bf3c0ff2f12",
        ),
    ],
    build = pkgfile(r"""
build() {
	install -Dm644 $SRC/cacert-2026-12-03.pem $PKG/etc/ssl/certs/ca-certificates.crt
	ln -s certs/ca-certificates.crt $PKG/etc/ssl/cert.pem
}
"""),
)
