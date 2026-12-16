# pipewire, translated from Platinum Linux's ports/desktop/pipewire/Pkgfile.

package(
    name = "pipewire",
    version = "1.6.8",
    description = "Sound (and the PulseAudio and ALSA bridges)",
    homepage = "https://pipewire.org",
    sources = [
        fetch(
            "https://gitlab.freedesktop.org/pipewire/pipewire/-/archive/1.6.8/pipewire-1.6.8.tar.bz2",
            sha256 = "efbaedf80450e5b08bb3196a4ca7ea17850d4a71ec1a8ae321e8937a7c95779e",
        ),
    ],
    deps = ["alsa-lib", "libsndfile", "pulseaudio"],
    build = pkgfile(r"""
build() {
	cd pipewire-$version
	mkdir build && cd build
	meson setup .. --prefix=/usr --buildtype=release -D session-managers="[]" \
		-D libsystemd=disabled -D logind=disabled -D systemd-system-service=disabled \
		-D systemd-user-service=disabled -D examples=disabled -D tests=disabled -D man=disabled \
		-D gstreamer=disabled -D bluez5=disabled -D libcamera=disabled -D jack=disabled \
		-D pipewire-jack=disabled -D selinux=disabled -D pipewire-alsa=enabled -D sndfile=enabled
	ninja
	DESTDIR=$PKG ninja install
	# ALSA programs play through PipeWire too
	install -d $PKG/etc/alsa/conf.d
	ln -sf /usr/share/alsa/alsa.conf.d/50-pipewire.conf $PKG/etc/alsa/conf.d/50-pipewire.conf
	ln -sf /usr/share/alsa/alsa.conf.d/99-pipewire-default.conf $PKG/etc/alsa/conf.d/99-pipewire-default.conf
}
"""),
)
