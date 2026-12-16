# util-linux, translated from Platinum Linux's ports/core/util-linux/Pkgfile.

package(
    name = "util-linux",
    version = "2.42.2",
    description = "Disk, mount and system programs (mount, fdisk, agetty, lsblk)",
    homepage = "https://github.com/util-linux/util-linux",
    sources = [
        fetch(
            "https://www.kernel.org/pub/linux/utils/util-linux/v2.42/util-linux-2.42.2.tar.xz",
            sha256 = "03a05d3adf9602ef128f2da05b84b3205ce60c351e5737c0370f74000679ce8a",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd util-linux-$version
	./configure --bindir=/usr/bin --libdir=/usr/lib --runstatedir=/run \
		--sbindir=/usr/sbin --disable-chfn-chsh --disable-login --disable-nologin \
		--disable-su --disable-setpriv --disable-runuser --disable-pylibmount \
		--disable-liblastlog2 --disable-static --without-python --without-systemd \
		--without-systemdsystemunitdir ADJTIME_PATH=/var/lib/hwclock/adjtime \
		--docdir=/usr/share/doc/util-linux-$version
	make
	make DESTDIR=$PKG install
}
"""),
)
