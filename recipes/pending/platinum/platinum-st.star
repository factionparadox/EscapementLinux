# platinum-st, translated from Platinum Linux's ports/platinum/platinum-st/Pkgfile.
# PENDING: couldn't download https://github.com/factionparadox/PlatinumLinux/archive/c62ded673f5ecfd1cc2cad102a1e4da2acb38873.tar.gz (HTTP 403)

package(
    name = "platinum-st",
    version = "0.9.3",
    description = "st, the suckless terminal, in Platinum's font and colours",
    homepage = "https://st.suckless.org",
    sources = [
        fetch(
            "https://dl.suckless.org/st/st-0.9.3.tar.gz",
            sha256 = "9ed9feabcded713d4ded38c8cebf36a3b08f0042ef7934a0e2b2409da56e649b",
        ),
        fetch(
            "https://github.com/factionparadox/PlatinumLinux/archive/c62ded673f5ecfd1cc2cad102a1e4da2acb38873.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
            name = "PlatinumLinux-c62ded673f5ecfd1cc2cad102a1e4da2acb38873.tar.gz",
        ),
    ],
    deps = ["libx11", "libxft", "fontconfig", "freetype"],
    build = pkgfile(r"""
# Platinum's own repository, unpacked from the download above
PLATINUM="$SRC/PlatinumLinux-c62ded673f5ecfd1cc2cad102a1e4da2acb38873"

build() {
	cd st-$version
	sh ${PLATINUM:-/platinum}/theme/st-platinum.sh config.def.h > config.h
	make CC=cc CFLAGS="$CFLAGS" X11INC=/usr/include X11LIB=/usr/lib
	make DESTDIR=$PKG PREFIX=/usr MANPREFIX=/usr/share/man TERMINFO=$PKG/usr/share/terminfo install
	# ncurses already has st's terminfo entries
	rm -rf $PKG/usr/share/terminfo
}
"""),
)
