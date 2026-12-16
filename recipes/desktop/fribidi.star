# fribidi, translated from Platinum Linux's ports/desktop/fribidi/Pkgfile.

package(
    name = "fribidi",
    version = "1.0.16",
    description = "Bidirectional text",
    homepage = "https://github.com/fribidi/fribidi",
    sources = [
        fetch(
            "https://github.com/fribidi/fribidi/releases/download/v1.0.16/fribidi-1.0.16.tar.xz",
            sha256 = "1b1cde5b235d40479e91be2f0e88a309e3214c8ab470ec8a2744d82a5a9ea05c",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd fribidi-$version
	mkdir build && cd build
	meson setup --prefix=/usr --buildtype=release -D docs=false -D tests=false ..
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
