# platina, translated from Platinum Linux's ports/platinum/platina/Pkgfile.
# PENDING: couldn't download https://github.com/factionparadox/PlatinumLinux/archive/c62ded673f5ecfd1cc2cad102a1e4da2acb38873.tar.gz (HTTP 403)

package(
    name = "platina",
    version = "0.1",
    description = "platina: Platinum's terminal. xterm-compatible, with scrollback, a Mac OS 9 scroll bar and contextual menu, and drawn box and block characters",
    homepage = "https://github.com/factionparadox/PlatinumLinux",
    sources = [
        fetch(
            "https://github.com/factionparadox/PlatinumLinux/archive/c62ded673f5ecfd1cc2cad102a1e4da2acb38873.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
            name = "PlatinumLinux-c62ded673f5ecfd1cc2cad102a1e4da2acb38873.tar.gz",
        ),
    ],
    deps = ["libx11", "libxft", "fontconfig", "freetype", "fonts-platinum"],
    build = pkgfile(r"""
# Platinum's own repository, unpacked from the download above
PLATINUM="$SRC/PlatinumLinux-c62ded673f5ecfd1cc2cad102a1e4da2acb38873"

build() {
	cp -r ${PLATINUM:-/platinum}/platina platina && cd platina
	make clean >/dev/null 2>&1 || true
	make CFLAGS="$CFLAGS"
	make DESTDIR=$PKG PREFIX=/usr install
}
"""),
)
