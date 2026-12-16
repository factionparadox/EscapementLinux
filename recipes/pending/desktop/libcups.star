# libcups, translated from Platinum Linux's ports/desktop/libcups/Pkgfile.
# PENDING: couldn't download https://www.linuxfromscratch.org/patches/blfs/svn/cups-2.4.20-upstream_fix-1.patch (HTTP 404)

package(
    name = "libcups",
    version = "2.4.20",
    description = "CUPS's library only (no printing service): Vesktop's Electron won't start without libcups.so.2",
    homepage = "https://openprinting.github.io/cups/",
    sources = [
        fetch(
            "https://github.com/OpenPrinting/cups/releases/download/v2.4.20/cups-2.4.20-source.tar.gz",
            sha256 = "ab4d9cd7f3e58060091d2b24972223d6401675f11c49b65abf4f6ef31dea22ff",
        ),
        fetch(
            "https://www.linuxfromscratch.org/patches/blfs/svn/cups-2.4.20-upstream_fix-1.patch",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
        ),
    ],
    deps = ["openssl", "zlib"],
    build = pkgfile(r"""
build() {
	cd cups-$version
	# builds without Avahi (DNS-SD)
	patch -Np1 -i $SRC/cups-$version-upstream_fix-1.patch
	./configure --prefix=/usr --libdir=/usr/lib --with-tls=openssl --with-dnssd=no \
		--disable-libusb --disable-pam --disable-dbus --without-rcdir
	make libs
	make BUILDROOT=$PKG install-libs
	make BUILDROOT=$PKG -C cups install-headers
}
"""),
)
