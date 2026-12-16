# lvm2, translated from Platinum Linux's ports/desktop/lvm2/Pkgfile.

package(
    name = "lvm2",
    version = "2.03.42",
    description = "Device mapper (for encrypted disks) and LVM",
    homepage = "https://sourceware.org/lvm2/",
    sources = [
        fetch(
            "https://sourceware.org/ftp/lvm2/LVM2.2.03.42.tgz",
            sha256 = "352703ef5b72ebb22d4f250284a29b89fe64d4049c6bf64c693f9af486c8081e",
        ),
    ],
    deps = ["libaio"],
    build = pkgfile(r"""
build() {
	cd LVM2.$version
	PATH+=:/usr/sbin ./configure --prefix=/usr --enable-cmdlib --enable-pkgconfig --enable-udev_sync \
		--with-thin-check= --with-thin-dump= --with-thin-repair= --with-thin-restore= \
		--with-cache-check= --with-cache-dump= --with-cache-repair= --with-cache-restore=
	make
	make DESTDIR=$PKG install
	sed -e '/locking_dir =/{s/#//;s/var/run/}' -i $PKG/etc/lvm/lvm.conf
}
"""),
)
