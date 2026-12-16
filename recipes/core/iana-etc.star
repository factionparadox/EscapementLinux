# iana-etc, translated from Platinum Linux's ports/core/iana-etc/Pkgfile.

package(
    name = "iana-etc",
    version = "20260805",
    description = "Network service and protocol names (/etc/services, /etc/protocols)",
    homepage = "https://www.iana.org/protocols",
    sources = [
        fetch(
            "https://github.com/Mic92/iana-etc/releases/download/20260805/iana-etc-20260805.tar.gz",
            sha256 = "29270860664e324107537f32ea476a333ca52d71b59c74bc06ecc3b0fa9cf490",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd iana-etc-$version
	install -d $PKG/etc
	cp services protocols $PKG/etc
}
"""),
)
