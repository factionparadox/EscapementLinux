# groff, translated from Platinum Linux's ports/core/groff/Pkgfile.

package(
    name = "groff",
    version = "1.24.1",
    description = "Text formatter (for man pages)",
    homepage = "https://www.gnu.org/software/groff/",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/groff/groff-1.24.1.tar.gz",
            sha256 = "74e2819795b6aff431aeac983d63a9c8968eeaba2a2eba7df8ba4c7b41e7cfd8",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd groff-$version
	PAGE=A4 ./configure --prefix=/usr
	make -j1
	make DESTDIR=$PKG install
}
"""),
)
