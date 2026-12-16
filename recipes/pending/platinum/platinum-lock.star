# platinum-lock, translated from Platinum Linux's ports/platinum/platinum-lock/Pkgfile.
# PENDING: couldn't download https://github.com/factionparadox/PlatinumLinux/archive/c62ded673f5ecfd1cc2cad102a1e4da2acb38873.tar.gz (HTTP 403)

package(
    name = "platinum-lock",
    version = "1.0",
    description = "platinum-lock: Platinum's lock screen, an OS 9-style password dialog",
    homepage = "https://github.com/factionparadox/PlatinumLinux",
    sources = [
        fetch(
            "https://github.com/factionparadox/PlatinumLinux/archive/c62ded673f5ecfd1cc2cad102a1e4da2acb38873.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
            name = "PlatinumLinux-c62ded673f5ecfd1cc2cad102a1e4da2acb38873.tar.gz",
        ),
    ],
    deps = ["libx11", "libxext", "libxrandr"],
    build = pkgfile(r"""
# Platinum's own repository, unpacked from the download above
PLATINUM="$SRC/PlatinumLinux-c62ded673f5ecfd1cc2cad102a1e4da2acb38873"

build() {
	cp -r ${PLATINUM:-/platinum}/lock lock && cd lock
	make clean >/dev/null 2>&1 || true
	# no fingerprint service yet, so the dialog doesn't mention the reader
	sed -i 's/usefingerprint = 1/usefingerprint = 0/' config.h
	make CFLAGS="$CFLAGS"
	make DESTDIR=$PKG PREFIX=/usr install
}
"""),
)
