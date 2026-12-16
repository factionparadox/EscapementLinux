# zstd, translated from Platinum Linux's ports/core/zstd/Pkgfile.

package(
    name = "zstd",
    version = "1.5.7",
    description = "Zstandard compression",
    homepage = "https://facebook.github.io/zstd/",
    sources = [
        fetch(
            "https://github.com/facebook/zstd/releases/download/v1.5.7/zstd-1.5.7.tar.gz",
            sha256 = "eb33e51f49a15e023950cd7825ca74a4a2b43db8354825ac24fc1b7ee09e6fa3",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd zstd-$version
	make prefix=/usr
	make prefix=/usr DESTDIR=$PKG install
	rm -f $PKG/usr/lib/libzstd.a
}
"""),
)
