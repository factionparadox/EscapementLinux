# bc, translated from Platinum Linux's ports/core/bc/Pkgfile.

package(
    name = "bc",
    version = "7.0.3",
    description = "Arbitrary-precision calculator",
    homepage = "https://git.gavinhoward.com/gavin/bc",
    sources = [
        fetch(
            "https://github.com/gavinhoward/bc/releases/download/7.0.3/bc-7.0.3.tar.xz",
            sha256 = "91eb74caed0ee6655b669711a4f350c25579778694df248e28363318e03c7fc4",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd bc-$version
	CC="gcc -std=c99" ./configure --prefix=/usr -G -O3 -r
	make
	make DESTDIR=$PKG install
}
"""),
)
