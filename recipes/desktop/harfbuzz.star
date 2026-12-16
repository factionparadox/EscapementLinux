# harfbuzz, translated from Platinum Linux's ports/desktop/harfbuzz/Pkgfile.

package(
    name = "harfbuzz",
    version = "14.3.1",
    description = "Text shaping",
    homepage = "https://harfbuzz.github.io",
    sources = [
        fetch(
            "https://github.com/harfbuzz/harfbuzz/releases/download/14.3.1/harfbuzz-14.3.1.tar.xz",
            sha256 = "9dae9538aae2ffdf70cec31f2c27bf68e2aaeeae3112688467697d5faf6194f7",
        ),
    ],
    deps = ["glib", "freetype"],
    build = pkgfile(r"""
build() {
	cd harfbuzz-$version
	mkdir build && cd build
	meson setup .. --prefix=/usr --buildtype=release -D graphite2=disabled -D icu=disabled \
		-D introspection=disabled -D docs=disabled -D tests=disabled
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
