# discovery, translated from Platinum Linux's ports/platinum/discovery/Pkgfile.
# PENDING: couldn't download https://github.com/factionparadox/PlatinumLinux/archive/c62ded673f5ecfd1cc2cad102a1e4da2acb38873.tar.gz (HTTP 403)

package(
    name = "discovery",
    version = "0.1",
    description = "Discovery: Platinum's file manager, after the Mac OS 9 Finder. Spatial folder windows on a desktop, and the Trash",
    homepage = "https://github.com/factionparadox/PlatinumLinux",
    sources = [
        fetch(
            "https://github.com/factionparadox/PlatinumLinux/archive/c62ded673f5ecfd1cc2cad102a1e4da2acb38873.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
            name = "PlatinumLinux-c62ded673f5ecfd1cc2cad102a1e4da2acb38873.tar.gz",
        ),
    ],
    deps = [
        "libx11",
        "libxft",
        "libxrender",
        "libpng",
        "fontconfig",
        "fonts-platinum",
        "platinum-theme",
    ],
    build = pkgfile(r"""
# Platinum's own repository, unpacked from the download above
PLATINUM="$SRC/PlatinumLinux-c62ded673f5ecfd1cc2cad102a1e4da2acb38873"

build() {
	cp -r ${PLATINUM:-/platinum}/discovery discovery && cd discovery
	make clean >/dev/null 2>&1 || true
	make CFLAGS="$CFLAGS"
	make DESTDIR=$PKG PREFIX=/usr install
}
"""),
)
