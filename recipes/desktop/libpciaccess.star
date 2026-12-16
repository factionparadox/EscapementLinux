# libpciaccess, translated from Platinum Linux's ports/desktop/libpciaccess/Pkgfile.

package(
    name = "libpciaccess",
    version = "0.19",
    description = "X library: libpciaccess",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libpciaccess-0.19.tar.xz",
            sha256 = "3c55aa86c82e54a4e3109786f0463530d53b36b6d1cfd14616454f985dd2aa43",
        ),
    ],
    deps = ["util-macros"],
    build = pkgfile(r"""
build() {
	cd libpciaccess-0.19
	meson setup --prefix=/usr --buildtype=release build
	ninja -C build
	DESTDIR=$PKG ninja -C build install
}
"""),
)
