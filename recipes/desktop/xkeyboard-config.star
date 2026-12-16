# xkeyboard-config, translated from Platinum Linux's ports/desktop/xkeyboard-config/Pkgfile.

package(
    name = "xkeyboard-config",
    version = "2.48",
    description = "Keyboard layouts for X",
    homepage = "https://www.freedesktop.org/wiki/Software/XKeyboardConfig/",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/data/xkeyboard-config/xkeyboard-config-2.48.tar.xz",
            sha256 = "b77041324f0109f77161ee43743fe04baa485866af8460d31e476ad3f7648fd5",
        ),
    ],
    deps = ["xkbcomp"],
    build = pkgfile(r"""
build() {
	cd xkeyboard-config-$version
	mkdir build && cd build
	meson setup --prefix=/usr --buildtype=release ..
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
