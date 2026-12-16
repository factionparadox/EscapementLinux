# tar, translated from Platinum Linux's ports/core/tar/Pkgfile.

package(
    name = "tar",
    version = "1.35",
    description = "GNU tar",
    homepage = "https://www.gnu.org/software/tar/",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/tar/tar-1.35.tar.xz",
            sha256 = "4d62ff37342ec7aed748535323930c7cf94acf71c3591882b26a7ea50f3edc16",
        ),
        fetch(
            "https://www.linuxfromscratch.org/patches/lfs/13.1/tar-1.35-acl_fix-1.patch",
            sha256 = "51cadccfcb2f29cfdb4ec18015360100aa167179a72ece040a6a8612aeec5081",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd tar-$version
	patch -Np1 -i $SRC/tar-1.35-acl_fix-1.patch
	FORCE_UNSAFE_CONFIGURE=1 ./configure --prefix=/usr
	make
	make DESTDIR=$PKG install
}
"""),
)
