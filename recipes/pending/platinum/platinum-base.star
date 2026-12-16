# platinum-base, translated from Platinum Linux's ports/platinum/platinum-base/Pkgfile.
# PENDING: couldn't download https://github.com/factionparadox/PlatinumLinux/archive/c62ded673f5ecfd1cc2cad102a1e4da2acb38873.tar.gz (HTTP 403)

package(
    name = "platinum-base",
    version = "1.0",
    description = "Platinum Linux itself: its scripts and settings, the session, power policy, the platinum helper",
    homepage = "https://github.com/factionparadox/PlatinumLinux",
    sources = [
        fetch(
            "https://github.com/factionparadox/PlatinumLinux/archive/c62ded673f5ecfd1cc2cad102a1e4da2acb38873.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
            name = "PlatinumLinux-c62ded673f5ecfd1cc2cad102a1e4da2acb38873.tar.gz",
        ),
    ],
    build = pkgfile(r"""
# Platinum's own repository, unpacked from the download above
PLATINUM="$SRC/PlatinumLinux-c62ded673f5ecfd1cc2cad102a1e4da2acb38873"

build() {
	cp -a ${PLATINUM:-/platinum}/system/. $PKG/
	chown -R root:root $PKG
	find $PKG -type d -exec chmod 755 {} +
	find $PKG -type f -exec chmod 644 {} +
	chmod 755 $PKG/usr/bin/* $PKG/usr/lib/platinum/* $PKG/etc/platinum/rc.local $PKG/etc/acpi/*.sh \
		$PKG/usr/share/platinum/session
	# doas refuses a rules file anyone else could change
	chmod 400 $PKG/etc/doas.conf
	chmod 600 $PKG/etc/wpa_supplicant/wpa_supplicant.conf
}
"""),
)
