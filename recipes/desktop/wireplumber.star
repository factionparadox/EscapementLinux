# wireplumber, translated from Platinum Linux's ports/desktop/wireplumber/Pkgfile.

package(
    name = "wireplumber",
    version = "0.5.15",
    description = "PipeWire's session manager",
    homepage = "https://pipewire.pages.freedesktop.org/wireplumber/",
    sources = [
        fetch(
            "https://gitlab.freedesktop.org/pipewire/wireplumber/-/archive/0.5.15/wireplumber-0.5.15.tar.bz2",
            sha256 = "fb192f5d884155aedd6f01438e94cc12b263f482f0f39e5706c1e2cff9ad0c6d",
        ),
    ],
    deps = ["pipewire", "glib", "lua"],
    build = pkgfile(r"""
build() {
	cd wireplumber-$version
	mkdir build && cd build
	meson setup --prefix=/usr --buildtype=release -D system-lua=true -D systemd=disabled \
		-D elogind=disabled -D introspection=disabled -D doc=disabled -D tests=false ..
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
