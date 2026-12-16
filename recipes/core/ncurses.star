# ncurses, translated from Platinum Linux's ports/core/ncurses/Pkgfile.

package(
    name = "ncurses",
    version = "6.6",
    description = "Terminal handling library",
    homepage = "https://invisible-island.net/ncurses/",
    sources = [
        fetch(
            "https://invisible-mirror.net/archives/ncurses/ncurses-6.6.tar.gz",
            sha256 = "355b4cbbed880b0381a04c46617b7656e362585d52e9cf84a67e2009b749ff11",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd ncurses-$version
	./configure --prefix=/usr --mandir=/usr/share/man --with-shared \
		--without-debug --without-normal --with-cxx-shared --enable-pc-files \
		--with-pkg-config-libdir=/usr/lib/pkgconfig
	make
	make DESTDIR=$PKG install
	sed -e 's/^#if.*XOPEN.*$/#if 1/' -i $PKG/usr/include/curses.h
	for lib in ncurses form panel menu; do
		ln -sf lib${lib}w.so $PKG/usr/lib/lib${lib}.so
		ln -sf ${lib}w.pc $PKG/usr/lib/pkgconfig/${lib}.pc
	done
	ln -sf libncursesw.so $PKG/usr/lib/libcurses.so
}
"""),
)
