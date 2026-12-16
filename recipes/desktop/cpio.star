# cpio, translated from Platinum Linux's ports/desktop/cpio/Pkgfile.

package(
    name = "cpio",
    version = "2.15",
    description = "cpio archives (for initramfs images)",
    homepage = "https://www.gnu.org/software/cpio/",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/cpio/cpio-2.15.tar.bz2",
            sha256 = "937610b97c329a1ec9268553fb780037bcfff0dcffe9725ebc4fd9c1aa9075db",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd cpio-$version
	sed -e "/^extern int (\*xstat)/s/()/(const char * restrict,  struct stat * restrict)/" -i src/extern.h
	sed -e "/^int (\*xstat)/s/()/(const char * restrict,  struct stat * restrict)/" -i src/global.c
	./configure --prefix=/usr --enable-mt --with-rmt=/usr/libexec/rmt
	make
	make DESTDIR=$PKG install
}
"""),
)
