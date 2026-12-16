# gperf, translated from Platinum Linux's ports/core/gperf/Pkgfile.

package(
    name = "gperf",
    version = "3.3",
    description = "Perfect hash function generator",
    homepage = "https://www.gnu.org/software/gperf/",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/gperf/gperf-3.3.tar.gz",
            sha256 = "fd87e0aba7e43ae054837afd6cd4db03a3f2693deb3619085e6ed9d8d9604ad8",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd gperf-$version
	./configure --prefix=/usr --docdir=/usr/share/doc/gperf-$version
	make
	make DESTDIR=$PKG install
}
"""),
)
