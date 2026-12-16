# diffutils, translated from Platinum Linux's ports/core/diffutils/Pkgfile.

package(
    name = "diffutils",
    version = "3.12",
    description = "diff, cmp",
    homepage = "https://www.gnu.org/software/diffutils/",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/diffutils/diffutils-3.12.tar.xz",
            sha256 = "7c8b7f9fc8609141fdea9cece85249d308624391ff61dedaf528fcb337727dfd",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd diffutils-$version
	./configure --prefix=/usr
	make
	make DESTDIR=$PKG install
}
"""),
)
