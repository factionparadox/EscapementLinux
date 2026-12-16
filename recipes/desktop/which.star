# which, translated from Platinum Linux's ports/desktop/which/Pkgfile.

package(
    name = "which",
    version = "2.25",
    description = "Shows where a command is",
    homepage = "https://www.gnu.org/software/which/",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/which/which-2.25.tar.gz",
            sha256 = "1cb83e4f702e60b8211ab5ec4c2afbab1b1dec80209456a7d2faf7584ed225ea",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd which-$version
	./configure --prefix=/usr
	make
	make DESTDIR=$PKG install
}
"""),
)
