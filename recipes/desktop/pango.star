# pango, translated from Platinum Linux's ports/desktop/pango/Pkgfile.

package(
    name = "pango",
    version = "1.58.2",
    description = "Text layout",
    homepage = "https://pango.gnome.org",
    sources = [
        fetch(
            "https://download.gnome.org/sources/pango/1.58/pango-1.58.2.tar.xz",
            sha256 = "342385b6ca3b7c73455d7c80a13b7dbe4489e00bc3bd4c5bd6ed4dce421e374a",
        ),
    ],
    deps = ["cairo", "harfbuzz", "fribidi", "fontconfig", "glib", "libxft"],
    build = pkgfile(r"""
build() {
	cd pango-$version
	mkdir build && cd build
	meson setup --prefix=/usr --buildtype=release --wrap-mode=nofallback -D introspection=disabled ..
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
