# dosfstools, translated from Platinum Linux's ports/desktop/dosfstools/Pkgfile.

package(
    name = "dosfstools",
    version = "4.2",
    description = "FAT file system tools (for the EFI partition)",
    homepage = "https://github.com/dosfstools/dosfstools",
    sources = [
        fetch(
            "https://github.com/dosfstools/dosfstools/releases/download/v4.2/dosfstools-4.2.tar.gz",
            sha256 = "64926eebf90092dca21b14259a5301b7b98e7b1943e8a201c7d726084809b527",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd dosfstools-$version
	./configure --prefix=/usr --enable-compat-symlinks --mandir=/usr/share/man --docdir=/usr/share/doc/dosfstools-$version
	make
	make DESTDIR=$PKG install
}
"""),
)
