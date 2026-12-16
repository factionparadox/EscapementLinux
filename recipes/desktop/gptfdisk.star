# gptfdisk, translated from Platinum Linux's ports/desktop/gptfdisk/Pkgfile.

package(
    name = "gptfdisk",
    version = "1.0.10",
    description = "GPT partitioning (sgdisk, gdisk)",
    homepage = "https://www.rodsbooks.com/gdisk/",
    sources = [
        fetch(
            "https://downloads.sourceforge.net/gptfdisk/gptfdisk-1.0.10.tar.gz",
            sha256 = "321eb95c5c46a62c3a26af7c09dcdff6ddace73b58a9b8bae5d65a064991195e",
        ),
        fetch(
            "https://www.linuxfromscratch.org/patches/blfs/13.1/gptfdisk-1.0.10-convenience-1.patch",
            sha256 = "1827d4597bec8822ac1d9018d6e4d9720b5dc733adccf1724cf22cad107b4c65",
        ),
    ],
    deps = ["popt"],
    build = pkgfile(r"""
build() {
	cd gptfdisk-$version
	patch -Np1 -i $SRC/gptfdisk-1.0.10-convenience-1.patch
	sed -i 's|ncursesw/||' gptcurses.cc
	sed -i 's|sbin|usr/sbin|' Makefile
	make
	make DESTDIR=$PKG install
}
"""),
)
