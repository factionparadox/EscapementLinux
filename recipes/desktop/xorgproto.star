# xorgproto, translated from Platinum Linux's ports/desktop/xorgproto/Pkgfile.

package(
    name = "xorgproto",
    version = "2025.1",
    description = "X protocol headers",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://xorg.freedesktop.org/archive/individual/proto/xorgproto-2025.1.tar.xz",
            sha256 = "56898c716c0578df8a2d828c9c3e5c528277705c0484381a81960fe1a67668e8",
        ),
    ],
    deps = ["util-macros"],
    build = pkgfile(r"""
build() {
	cd xorgproto-$version
	mkdir build && cd build
	meson setup --prefix=/usr ..
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
