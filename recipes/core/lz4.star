# lz4, translated from Platinum Linux's ports/core/lz4/Pkgfile.

package(
    name = "lz4",
    version = "1.10.0",
    description = "LZ4 compression",
    homepage = "https://lz4.org",
    sources = [
        fetch(
            "https://github.com/lz4/lz4/releases/download/v1.10.0/lz4-1.10.0.tar.gz",
            sha256 = "537512904744b35e232912055ccf8ec66d768639ff3abe5788d90d792ec5f48b",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd lz4-$version
	make BUILD_STATIC=no PREFIX=/usr
	make BUILD_STATIC=no PREFIX=/usr DESTDIR=$PKG install
}
"""),
)
