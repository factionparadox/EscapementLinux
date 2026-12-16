# mpv, translated from Platinum Linux's ports/desktop/mpv/Pkgfile.
# PENDING: couldn't download https://github.com/mpv-player/mpv/archive/v0.41.0/mpv-0.41.0.tar.gz (HTTP 403)

package(
    name = "mpv",
    version = "0.41.0",
    description = "mpv, the video and music player",
    homepage = "https://mpv.io",
    sources = [
        fetch(
            "https://github.com/mpv-player/mpv/archive/v0.41.0/mpv-0.41.0.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
        ),
    ],
    deps = [
        "ffmpeg",
        "libass",
        "libplacebo",
        "luajit",
        "mesa",
        "alsa-lib",
        "pulseaudio",
        "pipewire",
        "libx11",
        "libxext",
        "libxinerama",
        "libxrandr",
        "libxscrnsaver",
        "libxpresent",
        "libva",
    ],
    build = pkgfile(r"""
build() {
	cd mpv-$version
	# X11 only: Platinum has no Wayland. Hardware decoding through VA-API.
	meson setup build --prefix=/usr --buildtype=release \
		-Dlibmpv=false -Dlua=luajit -Dmanpage-build=disabled \
		-Dx11=enabled -Dwayland=disabled -Dvulkan=disabled -Dvaapi=enabled \
		-Dpipewire=enabled -Djavascript=disabled -Dcdda=disabled -Ddvdnav=disabled
	ninja -C build
	DESTDIR=$PKG ninja -C build install
}
"""),
)
