# libburn, translated from Platinum Linux's ports/desktop/libburn/Pkgfile.

package(
    name = "libburn",
    version = "1.5.8",
    description = "Optical disc library (for xorriso)",
    homepage = "https://dev.lovelyhq.com/libburnia",
    sources = [
        fetch(
            "https://files.libburnia-project.org/releases/libburn-1.5.8.tar.gz",
            sha256 = "8e24dd99f5b7cafbecf0116d61b619ee89098e20263e6f47c793aaf4a98d6473",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd libburn-$version
	./configure --prefix=/usr --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
