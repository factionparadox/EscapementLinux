# mousepad, translated from Platinum Linux's ports/desktop/mousepad/Pkgfile.
# PENDING: depends on gtksourceview4, which isn't translated

package(
    name = "mousepad",
    version = "0.7.0",
    description = "Mousepad, a plain text editor (SimpleText's job)",
    homepage = "https://docs.xfce.org/apps/mousepad/start",
    sources = [
        fetch(
            "https://archive.xfce.org/src/apps/mousepad/0.7/mousepad-0.7.0.tar.xz",
            sha256 = "e86c59feb08126d4cace368432c16b2dee8e519aaca8a9d2b409ae1cdd200802",
        ),
    ],
    deps = ["gtksourceview4", "libxfce4ui", "gtk3"],
    build = pkgfile(r"""
build() {
	cd mousepad-$version
	mkdir build && cd build
	meson setup .. --prefix=/usr --buildtype=release -D gtksourceview4=enabled \
		-D polkit=disabled -D gspell-plugin=disabled -D shortcuts-plugin=enabled
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
