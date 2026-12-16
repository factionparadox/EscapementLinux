# lib32-libxfixes, translated from Platinum Linux's ports/lib32/lib32-libxfixes/Pkgfile.

package(
    name = "lib32-libxfixes",
    version = "6.0.2",
    description = "X Fixes extension library, 32-bit (for Steam)",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libXfixes-6.0.2.tar.xz",
            sha256 = "39f115d72d9c5f8111e4684164d3d68cc1fd21f9b27ff2401b08fddfc0f409ba",
        ),
    ],
    deps = ["lib32-libx11", "libxfixes"],
    build = pkgfile(r"""
build() {
	. /usr/share/platinum/lib32.env
	cd libXfixes-$version
	lib32_configure
	make
	make DESTDIR=$PKG install
	lib32_tidy
}
"""),
)
