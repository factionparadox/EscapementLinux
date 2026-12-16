# startup, translated from Platinum Linux's ports/platinum/startup/Pkgfile.
# PENDING: couldn't download https://github.com/ncroxon/gnu-efi/archive/refs/tags/4.0.4.tar.gz (HTTP 403)

package(
    name = "startup",
    version = "1.0",
    description = "Startup: Platinum's boot loader. A Platinum window listing the kernels, saying what it loads and with which options",
    homepage = "https://github.com/factionparadox/PlatinumLinux",
    sources = [
        fetch(
            "https://github.com/ncroxon/gnu-efi/archive/refs/tags/4.0.4.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
        ),
        fetch(
            "https://github.com/factionparadox/PlatinumLinux/archive/c62ded673f5ecfd1cc2cad102a1e4da2acb38873.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
            name = "PlatinumLinux-c62ded673f5ecfd1cc2cad102a1e4da2acb38873.tar.gz",
        ),
    ],
    deps = ["freetype", "fonts-platinum"],
    build = pkgfile(r"""
# Platinum's own repository, unpacked from the download above
PLATINUM="$SRC/PlatinumLinux-c62ded673f5ecfd1cc2cad102a1e4da2acb38873"

# gnu-efi is only the headers and the start-up code Startup links against:
# built here, not installed
nostrip=1

build() {
	# firmware code: none of the system's -march or -O flags
	unset CFLAGS CXXFLAGS LDFLAGS
	make -C gnu-efi-4.0.4 ARCH=x86_64 lib gnuefi
	cp -r ${PLATINUM:-/platinum}/boot startup && cd startup
	make clean >/dev/null 2>&1 || true
	f=
	for x in /usr/share/fonts/TTF/ChicagoFLF*.ttf /usr/share/fonts/TTF/chicago*.ttf; do
		[ -f "$x" ] && { f=$x; break; }
	done
	[ -n "$f" ] || { echo "no Chicago font (fonts-platinum)"; return 1; }
	make GNUEFI=$SRC/gnu-efi-4.0.4 FONT="$f"
	make GNUEFI=$SRC/gnu-efi-4.0.4 FONT="$f" DESTDIR=$PKG install
}
"""),
)
