# udev, translated from Platinum Linux's ports/core/udev/Pkgfile.
# PENDING: couldn't download https://github.com/systemd/systemd/archive/v261.2/systemd-261.2.tar.gz (HTTP 403)

package(
    name = "udev",
    version = "261.2",
    description = "Device manager, taken from systemd's source (no systemd)",
    homepage = "https://github.com/systemd/systemd",
    sources = [
        fetch(
            "https://github.com/systemd/systemd/archive/v261.2/systemd-261.2.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
        ),
        fetch(
            "https://anduin.linuxfromscratch.org/LFS/udev-lfs-20230818.tar.xz",
            sha256 = "104cdde52a898c648ce346a9ed1fbe9297514656534636a6584132cf2d7428d9",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd systemd-$version
	sed -i '/systemd-sysctl/s/^/#/' rules.d/99-systemd.rules.in
	sed -e '/NETWORK_DIRS/s/systemd/udev/' -i src/libsystemd/sd-network/network-util.h
	mkdir -p build && cd build
	meson setup .. --prefix=/usr --buildtype=release -D mode=release \
		-D dev-kvm-mode=0660 -D link-udev-shared=false -D logind=false \
		-D vconsole=false
	udev_helpers=$(grep "'name' :" ../src/udev/meson.build | awk '{print $3}' | tr -d ",'" | grep -v 'udevadm')
	ninja udevadm systemd-hwdb \
		$(ninja -n | grep -Eo '(src/(lib)?udev|rules.d|hwdb.d)/[^ ]*') \
		$(realpath libudev.so --relative-to .) \
		$udev_helpers
	install -d $PKG/{usr/lib,etc}/udev/{hwdb.d,rules.d,network}
	install -d $PKG/usr/{lib,share}/pkgconfig $PKG/usr/bin $PKG/usr/sbin $PKG/usr/include
	install -m755 udevadm $PKG/usr/bin/
	install -m755 systemd-hwdb $PKG/usr/bin/udev-hwdb
	ln -sfn ../bin/udevadm $PKG/usr/sbin/udevd
	cp -a libudev.so{,*[0-9]} $PKG/usr/lib/
	install -m644 ../src/libudev/libudev.h $PKG/usr/include/
	install -m644 src/libudev/*.pc $PKG/usr/lib/pkgconfig/
	install -m644 src/udev/*.pc $PKG/usr/share/pkgconfig/
	install -m644 ../src/udev/udev.conf $PKG/etc/udev/
	install -m644 rules.d/* ../rules.d/README $PKG/usr/lib/udev/rules.d/
	install -m644 $(find ../rules.d/*.rules -not -name '*power-switch*') $PKG/usr/lib/udev/rules.d/
	install -m644 hwdb.d/* ../hwdb.d/{*.hwdb,README} $PKG/usr/lib/udev/hwdb.d/
	install -m755 $udev_helpers $PKG/usr/lib/udev
	install -m644 ../network/99-default.link $PKG/usr/lib/udev/network
	# (pkgmk has unpacked udev-lfs into $SRC already)
	make -C $SRC -f udev-lfs-20230818/Makefile.lfs DESTDIR=$PKG install
}
"""),
)
