# at-spi2-core, translated from Platinum Linux's ports/desktop/at-spi2-core/Pkgfile.

package(
    name = "at-spi2-core",
    version = "2.60.6",
    description = "Accessibility (GTK needs it)",
    homepage = "https://gitlab.gnome.org/GNOME/at-spi2-core",
    sources = [
        fetch(
            "https://download.gnome.org/sources/at-spi2-core/2.60/at-spi2-core-2.60.6.tar.xz",
            sha256 = "a89b64a8b217a8042bdf0e35cbfab629ceee35640dba75df578afde9aa789d57",
        ),
    ],
    deps = ["glib", "libx11", "libxtst", "libxi"],
    build = pkgfile(r"""
build() {
	cd at-spi2-core-$version
	mkdir build && cd build
	meson setup .. --prefix=/usr --buildtype=release -D gtk2_atk_adaptor=false \
		-D introspection=disabled -D use_systemd=false
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
