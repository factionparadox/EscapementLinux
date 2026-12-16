# firefox, translated from Platinum Linux's ports/desktop/firefox/Pkgfile.
# PENDING: depends on gtk3, which isn't translated

package(
    name = "firefox",
    version = "161.0.1",
    description = "Firefox, Mozilla's own build (optimised by Mozilla; British English)",
    homepage = "https://www.mozilla.org/firefox/",
    sources = [
        fetch(
            "https://ftp.mozilla.org/pub/firefox/releases/161.0.1/linux-x86_64/en-GB/firefox-161.0.1.tar.xz",
            sha256 = "5e603b87b2a552a91cd3919acd715ddc745ce173dcc6d9c569bb9764a0fd4499",
        ),
    ],
    deps = [
        "gtk3",
        "alsa-lib",
        "pulseaudio",
        "libx11",
        "libxcb",
        "dejavu-fonts",
    ],
    build = pkgfile(r"""
nostrip=1

build() {
	install -d $PKG/usr/lib $PKG/usr/bin
	cp -a firefox $PKG/usr/lib/firefox
	ln -s ../lib/firefox/firefox $PKG/usr/bin/firefox
	# Mozilla's updater is switched off in /etc/firefox/policies (platinum-base);
	# a new Firefox comes with platinum update
}
"""),
)
