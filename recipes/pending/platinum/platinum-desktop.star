# platinum-desktop, translated from Platinum Linux's ports/platinum/platinum-desktop/Pkgfile.
# PENDING: couldn't download https://github.com/factionparadox/PlatinumLinux/archive/c62ded673f5ecfd1cc2cad102a1e4da2acb38873.tar.gz (HTTP 403)

package(
    name = "platinum-desktop",
    version = "1.0",
    description = "platinum-desktop: puts a picture behind the cards (fit, fill, centre or tile)",
    homepage = "https://github.com/factionparadox/PlatinumLinux",
    sources = [
        fetch(
            "https://github.com/factionparadox/PlatinumLinux/archive/c62ded673f5ecfd1cc2cad102a1e4da2acb38873.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
            name = "PlatinumLinux-c62ded673f5ecfd1cc2cad102a1e4da2acb38873.tar.gz",
        ),
    ],
    deps = ["libx11", "libpng", "libjpeg-turbo", "platinum-theme"],
    build = pkgfile(r"""
# Platinum's own repository, unpacked from the download above
PLATINUM="$SRC/PlatinumLinux-c62ded673f5ecfd1cc2cad102a1e4da2acb38873"

build() {
	cp -r ${PLATINUM:-/platinum}/desktop-picture desktop-picture && cd desktop-picture
	make clean >/dev/null 2>&1 || true
	make CFLAGS="$CFLAGS"
	make DESTDIR=$PKG PREFIX=/usr install
}
"""),
)
