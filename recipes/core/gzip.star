# gzip, translated from Platinum Linux's ports/core/gzip/Pkgfile.

package(
    name = "gzip",
    version = "1.14",
    description = "gzip compression",
    homepage = "https://www.gnu.org/software/gzip/",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/gzip/gzip-1.14.tar.xz",
            sha256 = "01a7b881bd220bfdf615f97b8718f80bdfd3f6add385b993dcf6efd14e8c0ac6",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd gzip-$version
	./configure --prefix=/usr
	make
	make DESTDIR=$PKG install
}
"""),
)
