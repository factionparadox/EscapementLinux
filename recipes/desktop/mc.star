# mc, translated from Platinum Linux's ports/desktop/mc/Pkgfile.

package(
    name = "mc",
    version = "4.8.33",
    description = "Midnight Commander (the Home card)",
    homepage = "https://midnight-commander.org",
    sources = [
        fetch(
            "http://ftp.midnight-commander.org/mc-4.8.33.tar.xz",
            sha256 = "cae149d42f844e5185d8c81d7db3913a8fa214c65f852200a9d896b468af164c",
        ),
    ],
    deps = ["glib"],
    build = pkgfile(r"""
build() {
	cd mc-$version
	./configure --prefix=/usr --sysconfdir=/etc --enable-charset --with-screen=ncurses
	make
	make DESTDIR=$PKG install
}
"""),
)
