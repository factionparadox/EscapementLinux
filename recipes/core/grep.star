# grep, translated from Platinum Linux's ports/core/grep/Pkgfile.

package(
    name = "grep",
    version = "3.12",
    description = "Searches text",
    homepage = "https://www.gnu.org/software/grep/",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/grep/grep-3.12.tar.xz",
            sha256 = "2649b27c0e90e632eadcd757be06c6e9a4f48d941de51e7c0f83ff76408a07b9",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd grep-$version
	sed -i "s/echo/#echo/" src/egrep.sh
	./configure --prefix=/usr
	make
	make DESTDIR=$PKG install
}
"""),
)
