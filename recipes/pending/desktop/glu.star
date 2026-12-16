# glu, translated from Platinum Linux's ports/desktop/glu/Pkgfile.
# PENDING: depends on mesa, which isn't translated

package(
    name = "glu",
    version = "9.0.3",
    description = "The OpenGL utility library (MuPDF's viewer needs its headers)",
    homepage = "https://gitlab.freedesktop.org/mesa/glu",
    sources = [
        fetch(
            "https://archive.mesa3d.org/glu/glu-9.0.3.tar.xz",
            sha256 = "bd43fe12f374b1192eb15fe20e45ff456b9bc26ab57f0eee919f96ca0f8a330f",
        ),
    ],
    deps = ["mesa"],
    build = pkgfile(r"""
build() {
	cd glu-$version
	mkdir build && cd build
	meson setup .. --prefix=/usr --buildtype=release -D gl_provider=gl \
		--default-library=shared
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
