# iproute2, translated from Platinum Linux's ports/core/iproute2/Pkgfile.

package(
    name = "iproute2",
    version = "7.1.0",
    description = "Network configuration (ip)",
    homepage = "https://wiki.linuxfoundation.org/networking/iproute2",
    sources = [
        fetch(
            "https://www.kernel.org/pub/linux/utils/net/iproute2/iproute2-7.1.0.tar.xz",
            sha256 = "fd9fa1b95809417157ca83dd72957e3261bdbce896353cb936f80af0b33a4b5c",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd iproute2-$version
	sed -i /ARPD/d Makefile
	rm -f man/man8/arpd.8
	make NETNS_RUN_DIR=/run/netns
	make SBINDIR=/usr/sbin DESTDIR=$PKG install
}
"""),
)
