# libass, translated from Platinum Linux's ports/desktop/libass/Pkgfile.

package(
    name = "libass",
    version = "0.17.5",
    description = "Subtitle rendering (for mpv)",
    homepage = "https://github.com/libass/libass",
    sources = [
        fetch(
            "https://github.com/libass/libass/releases/download/0.17.5/libass-0.17.5.tar.xz",
            sha256 = "2dca25c0e0c837ddf00b52011b3f82cac1e4ddd3ad018227806b0c2288864acc",
        ),
    ],
    deps = ["freetype", "fribidi", "harfbuzz", "fontconfig"],
    build = pkgfile(r"""
build() {
	cd libass-$version
	./configure --prefix=/usr --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
