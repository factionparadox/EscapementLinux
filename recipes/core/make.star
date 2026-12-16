# make, translated from Platinum Linux's ports/core/make/Pkgfile.

package(
    name = "make",
    version = "4.4.1",
    description = "GNU make",
    homepage = "https://www.gnu.org/software/make/",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/make/make-4.4.1.tar.gz",
            sha256 = "dd16fb1d67bfab79a72f5e8390735c49e3e8e70b4945a15ab1f81ddb78658fb3",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd make-$version
	./configure --prefix=/usr
	make
	make DESTDIR=$PKG install
}
"""),
)
