# shared-mime-info, translated from Platinum Linux's ports/desktop/shared-mime-info/Pkgfile.

package(
    name = "shared-mime-info",
    version = "2.5.1",
    description = "File type database",
    homepage = "https://gitlab.freedesktop.org/xdg/shared-mime-info",
    sources = [
        fetch(
            "https://gitlab.freedesktop.org/xdg/shared-mime-info/-/archive/2.5.1/shared-mime-info-2.5.1.tar.gz",
            sha256 = "ea248ea157b7fa0165f4fe282c84919fa84c3f175553642f229c8f1ab7539128",
        ),
    ],
    deps = ["glib", "libxml2"],
    build = pkgfile(r"""
build() {
	cd shared-mime-info-$version
	mkdir build && cd build
	meson setup --prefix=/usr --buildtype=release -D update-mimedb=false -D build-tests=false -D build-spec=false ..
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
