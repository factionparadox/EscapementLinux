# pulseaudio, translated from Platinum Linux's ports/desktop/pulseaudio/Pkgfile.

package(
    name = "pulseaudio",
    version = "17.0",
    description = "The PulseAudio client library only (Firefox talks to PipeWire through it)",
    homepage = "https://www.freedesktop.org/wiki/Software/PulseAudio/",
    sources = [
        fetch(
            "https://www.freedesktop.org/software/pulseaudio/releases/pulseaudio-17.0.tar.xz",
            sha256 = "053794d6671a3e397d849e478a80b82a63cb9d8ca296bd35b73317bb5ceb87b5",
        ),
    ],
    deps = [
        "libsndfile",
        "alsa-lib",
        "glib",
        "libx11",
        "libice",
        "libsm",
        "libxtst",
    ],
    build = pkgfile(r"""
build() {
	cd pulseaudio-$version
	mkdir build && cd build
	meson setup --prefix=/usr --buildtype=release -D daemon=false -D doxygen=false \
		-D man=false -D tests=false -D database=simple -D bluez5=disabled \
		-D systemd=disabled -D x11=disabled -D gtk=disabled ..
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
