# opus, translated from Platinum Linux's ports/desktop/opus/Pkgfile.

package(
    name = "opus",
    version = "1.6.1",
    description = "Opus audio",
    homepage = "https://opus-codec.org",
    sources = [
        fetch(
            "https://downloads.xiph.org/releases/opus/opus-1.6.1.tar.gz",
            sha256 = "6ffcb593207be92584df15b32466ed64bbec99109f007c82205f0194572411a1",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd opus-$version
	mkdir build && cd build
	meson setup --prefix=/usr --buildtype=release -D docs=disabled -D tests=disabled ..
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
