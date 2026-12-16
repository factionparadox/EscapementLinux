# platinum-sounds, translated from Platinum Linux's ports/platinum/platinum-sounds/Pkgfile.
# PENDING: couldn't download https://github.com/garrisonr/omarchy-bondi-theme/archive/c6e0f6cbbbaf21b6fb374280a90736cdffebb907.tar.gz (HTTP 403)

package(
    name = "platinum-sounds",
    version = "20261012",
    description = "Mac OS 8/9 system sounds (startup chime, Wild Eep, Sosumi, Quack, Droplet, Indigo) from the Bondi sound theme, and platinum-bell, which plays the alert for every X bell",
    homepage = "https://github.com/garrisonr/omarchy-bondi-theme",
    sources = [
        fetch(
            "https://github.com/garrisonr/omarchy-bondi-theme/archive/c6e0f6cbbbaf21b6fb374280a90736cdffebb907.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
        ),
        fetch(
            "https://github.com/factionparadox/PlatinumLinux/archive/c62ded673f5ecfd1cc2cad102a1e4da2acb38873.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
            name = "PlatinumLinux-c62ded673f5ecfd1cc2cad102a1e4da2acb38873.tar.gz",
        ),
    ],
    build = pkgfile(r"""
# Platinum's own repository, unpacked from the download above
PLATINUM="$SRC/PlatinumLinux-c62ded673f5ecfd1cc2cad102a1e4da2acb38873"

# The sounds are Apple's, collected by the Bondi theme. They're fetched
# when you build, for your own machine; this repository doesn't carry them.
# Only Bondi's Mac OS 8/9 sounds are kept, not its Mac OS X ones.
_commit=c6e0f6cbbbaf21b6fb374280a90736cdffebb907

build() {
	local t=$PKG/usr/share/sounds/platinum s=omarchy-bondi-theme-$_commit/sounds/bondi/stereo
	install -d $t/stereo
	# startup chime, Wild Eep, Droplet, Quack, Sosumi, Indigo
	for n in desktop-login bell dialog-information dialog-warning dialog-error dialog-question; do
		install -m644 $s/$n.ogg $t/stereo/
	done
	printf '[Sound Theme]\nName=Platinum\nComment=Mac OS 8/9 sounds, from the Bondi theme\nDirectories=stereo\n\n[stereo]\nOutputProfile=stereo\n' > $t/index.theme

	cp -r ${PLATINUM:-/platinum}/sound bell && cd bell
	make clean >/dev/null 2>&1 || true
	make CFLAGS="$CFLAGS"
	make DESTDIR=$PKG PREFIX=/usr install
}
"""),
)
