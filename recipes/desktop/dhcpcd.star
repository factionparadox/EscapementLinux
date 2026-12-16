# dhcpcd, translated from Platinum Linux's ports/desktop/dhcpcd/Pkgfile.

package(
    name = "dhcpcd",
    version = "10.5.3",
    description = "Gets an address from the network (DHCP)",
    homepage = "https://github.com/NetworkConfiguration/dhcpcd",
    sources = [
        fetch(
            "https://github.com/NetworkConfiguration/dhcpcd/releases/download/v10.5.3/dhcpcd-10.5.3.tar.xz",
            sha256 = "d6ed68a8ab4abe8759c5ec35545d2b3e4abbb9bf3c184d2c7a88eb4cac887fe1",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd dhcpcd-$version
	./configure --prefix=/usr --sysconfdir=/etc --libexecdir=/usr/lib/dhcpcd \
		--dbdir=/var/lib/dhcpcd --runstatedir=/run --disable-privsep
	make
	make DESTDIR=$PKG install
}
"""),
)
