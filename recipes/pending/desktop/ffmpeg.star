# ffmpeg, translated from Platinum Linux's ports/desktop/ffmpeg/Pkgfile.
# PENDING: depends on libva, which isn't translated

package(
    name = "ffmpeg",
    version = "9.0.1",
    description = "Audio and video codecs (decoding, for mpv)",
    homepage = "https://ffmpeg.org",
    sources = [
        fetch(
            "https://ffmpeg.org/releases/ffmpeg-9.0.1.tar.xz",
            sha256 = "cf38e0e28c7e5605942c4a77755349b0145804a397af37eb1fb4c77cb237f635",
        ),
    ],
    deps = [
        "nasm",
        "dav1d",
        "libass",
        "freetype",
        "fontconfig",
        "fribidi",
        "harfbuzz",
        "opus",
        "libvorbis",
        "libva",
        "libdrm",
        "alsa-lib",
        "pulseaudio",
        "libx11",
        "libxcb",
    ],
    build = pkgfile(r"""
build() {
	cd ffmpeg-$version
	./configure --prefix=/usr --enable-gpl --enable-version3 --disable-static --enable-shared \
		--disable-debug --disable-doc --enable-libdav1d --enable-libopus --enable-libvorbis \
		--enable-libfreetype --enable-libass --enable-openssl --enable-vaapi --enable-libpulse \
		--cpu=x86-64-v3
	make
	make DESTDIR=$PKG install
}
"""),
)
