# m4, translated from Platinum Linux's ports/core/m4/Pkgfile.

package(
    name = "m4",
    version = "1.4.21",
    description = "GNU macro processor",
    homepage = "https://www.gnu.org/software/m4/",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/m4/m4-1.4.21.tar.xz",
            sha256 = "f25c6ab51548a73a75558742fb031e0625d6485fe5f9155949d6486a2408ab66",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd m4-$version
	./configure --prefix=/usr
	make
	make DESTDIR=$PKG install
}
"""),
)
