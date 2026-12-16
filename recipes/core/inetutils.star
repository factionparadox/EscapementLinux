# inetutils, translated from Platinum Linux's ports/core/inetutils/Pkgfile.

package(
    name = "inetutils",
    version = "2.8",
    description = "Basic network programs (ping, hostname, ftp, telnet)",
    homepage = "https://www.gnu.org/software/inetutils/",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/inetutils/inetutils-2.8.tar.gz",
            sha256 = "57b3cf4f77555992881e5ba2a09a63b05aa2c56342a60ed4305b5f45938390b5",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd inetutils-$version
	sed -i 's/def HAVE_TERMCAP_TGETENT/ 1/' telnet/telnet.c
	./configure --prefix=/usr --bindir=/usr/bin --localstatedir=/var \
		--disable-logger --disable-whois --disable-rcp --disable-rexec \
		--disable-rlogin --disable-rsh --disable-servers
	make
	make DESTDIR=$PKG install
	if [ -e $PKG/usr/bin/ifconfig ]; then mkdir -p $PKG/usr/sbin; mv $PKG/usr/bin/ifconfig $PKG/usr/sbin/; fi
}
"""),
)
