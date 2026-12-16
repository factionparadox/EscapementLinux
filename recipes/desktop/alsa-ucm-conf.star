# alsa-ucm-conf, translated from Platinum Linux's ports/desktop/alsa-ucm-conf/Pkgfile.

package(
    name = "alsa-ucm-conf",
    version = "1.2.16",
    description = "ALSA's sound profiles: which speaker, microphone and headphone socket is which on laptops like this one",
    homepage = "https://github.com/alsa-project/alsa-ucm-conf",
    sources = [
        fetch(
            "https://www.alsa-project.org/files/pub/lib/alsa-ucm-conf-1.2.16.tar.bz2",
            sha256 = "acbc972d6e71edfa345e76afdf10c399fd0f1f3cf90d84afdb4cf51bfc4a6548",
        ),
    ],
    deps = ["alsa-lib"],
    build = pkgfile(r"""
# kept at the version of alsa-lib

build() {
	cd alsa-ucm-conf-$version
	install -d $PKG/usr/share/alsa
	cp -r ucm2 $PKG/usr/share/alsa/
	find $PKG -type d -exec chmod 755 {} +
	find $PKG -type f -exec chmod 644 {} +
}
"""),
)
