# pkgconf, translated from Platinum Linux's ports/core/pkgconf/Pkgfile.

package(
    name = "pkgconf",
    version = "3.0.5",
    description = "Finds compiler and linker flags for libraries (pkg-config)",
    homepage = "https://github.com/pkgconf/pkgconf",
    sources = [
        fetch(
            "https://distfiles.ariadne.space/pkgconf/pkgconf-3.0.5.tar.xz",
            sha256 = "3acd3a8a3cce65a8d620321855d92fb602e026cbe8e13ee36bdec58483b59ace",
        ),
        fetch(
            "https://github.com/mesonbuild/meson/releases/download/1.12.0/meson-1.12.0.tar.gz",
            sha256 = "88afe0c20e52030218924ac37d0c81c59b4b5f3ae3752c8c6d7470c7d365886c",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd pkgconf-$version
	mkdir build && cd build
	python3 $SRC/meson-1.12.0/meson.py setup --prefix=/usr --buildtype=release ..
	ninja
	DESTDIR=$PKG ninja install
	ln -s pkgconf $PKG/usr/bin/pkg-config
	ln -s pkgconf.1 $PKG/usr/share/man/man1/pkg-config.1
}
"""),
)
