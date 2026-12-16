# findutils, translated from Platinum Linux's ports/core/findutils/Pkgfile.

package(
    name = "findutils",
    version = "4.11.0",
    description = "find, xargs, locate",
    homepage = "https://www.gnu.org/software/findutils/",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/findutils/findutils-4.11.0.tar.xz",
            sha256 = "bfd19cb06cc71f3352d567e90284d8cdac02ac89774bbeadf0b533b0c11432fd",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd findutils-$version
	./configure --prefix=/usr --localstatedir=/var/lib/locate
	make
	make DESTDIR=$PKG install
}
"""),
)
