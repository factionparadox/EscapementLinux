# lib32-libxrandr, translated from Platinum Linux's ports/lib32/lib32-libxrandr/Pkgfile.

package(
    name = "lib32-libxrandr",
    version = "1.5.5",
    description = "X RandR extension library, 32-bit (for Steam)",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libXrandr-1.5.5.tar.xz",
            sha256 = "72b922c2e765434e9e9f0960148070bd4504b288263e2868a4ccce1b7cf2767a",
        ),
    ],
    deps = ["lib32-libxext", "lib32-libxrender", "libxrandr"],
    build = pkgfile(r"""
build() {
	. /usr/share/platinum/lib32.env
	cd libXrandr-$version
	lib32_configure
	make
	make DESTDIR=$PKG install
	lib32_tidy
}
"""),
)
