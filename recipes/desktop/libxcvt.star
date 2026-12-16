# libxcvt, translated from Platinum Linux's ports/desktop/libxcvt/Pkgfile.

package(
    name = "libxcvt",
    version = "0.1.3",
    description = "Display timing calculator (for X)",
    homepage = "https://gitlab.freedesktop.org/xorg/lib/libxcvt",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libxcvt-0.1.3.tar.xz",
            sha256 = "a929998a8767de7dfa36d6da4751cdbeef34ed630714f2f4a767b351f2442e01",
        ),
    ],
    deps = ["util-macros"],
    build = pkgfile(r"""
build() {
	cd libxcvt-$version
	mkdir build && cd build
	meson setup --prefix=/usr --buildtype=release ..
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
