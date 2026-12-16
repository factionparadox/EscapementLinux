# platinum-init, translated from Platinum Linux's ports/platinum/platinum-init/Pkgfile.
# PENDING: couldn't download https://github.com/factionparadox/PlatinumLinux/archive/c62ded673f5ecfd1cc2cad102a1e4da2acb38873.tar.gz (HTTP 403)

package(
    name = "platinum-init",
    version = "1.0",
    description = "platinum-init: Platinum's PID 1, one small C file; with halt, poweroff and reboot",
    homepage = "https://github.com/factionparadox/PlatinumLinux",
    sources = [
        fetch(
            "https://github.com/factionparadox/PlatinumLinux/archive/c62ded673f5ecfd1cc2cad102a1e4da2acb38873.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
            name = "PlatinumLinux-c62ded673f5ecfd1cc2cad102a1e4da2acb38873.tar.gz",
        ),
    ],
    build = pkgfile(r"""
# Platinum's own repository, unpacked from the download above
PLATINUM="$SRC/PlatinumLinux-c62ded673f5ecfd1cc2cad102a1e4da2acb38873"

build() {
	F=${PLATINUM:-/platinum}
	mkdir init && cp $F/init/Makefile $F/init/*.c init/
	make -C init CFLAGS="$CFLAGS"
	make -C init DESTDIR=$PKG install
	# the boot, console and shutdown scripts
	install -d $PKG/etc/platinum
	install -m755 $F/init/etc/rc.boot $F/init/etc/rc.console $F/init/etc/rc.shutdown $PKG/etc/platinum/
}
"""),
)
