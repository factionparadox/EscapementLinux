# gdbm, translated from Platinum Linux's ports/core/gdbm/Pkgfile.

package(
    name = "gdbm",
    version = "1.26",
    description = "GNU database manager",
    homepage = "https://www.gnu.org/software/gdbm/",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/gdbm/gdbm-1.26.tar.gz",
            sha256 = "6a24504a14de4a744103dcb936be976df6fbe88ccff26065e54c1c47946f4a5e",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd gdbm-$version
	./configure --prefix=/usr --disable-static --enable-libgdbm-compat
	make
	make DESTDIR=$PKG install
}
"""),
)
