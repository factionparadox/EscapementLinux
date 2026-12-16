# e2fsprogs, translated from Platinum Linux's ports/core/e2fsprogs/Pkgfile.

package(
    name = "e2fsprogs",
    version = "1.47.4",
    description = "ext2/3/4 file system tools",
    homepage = "https://e2fsprogs.sourceforge.net",
    sources = [
        fetch(
            "https://downloads.sourceforge.net/project/e2fsprogs/e2fsprogs/v1.47.4/e2fsprogs-1.47.4.tar.gz",
            sha256 = "2cec05f39c20ee621f14926195664e66e6017190ac8e4bbdb16d86082e43c5da",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd e2fsprogs-$version
	mkdir build && cd build
	../configure --prefix=/usr --sysconfdir=/etc --enable-elf-shlibs \
		--disable-libblkid --disable-libuuid --disable-uuidd --disable-fsck \
		--with-systemd-unit-dir=no --with-udev-rules-dir=no --with-crond-dir=no
	make
	make DESTDIR=$PKG install
	rm -f $PKG/usr/lib/{libcom_err,libe2p,libext2fs,libss}.a
	sed 's/metadata_csum_seed,//' -i $PKG/etc/mke2fs.conf
}
"""),
)
