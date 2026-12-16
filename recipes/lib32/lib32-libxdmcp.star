# lib32-libxdmcp, translated from Platinum Linux's ports/lib32/lib32-libxdmcp/Pkgfile.

package(
    name = "lib32-libxdmcp",
    version = "1.1.5",
    description = "X display manager protocol library, 32-bit (for Steam)",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libXdmcp-1.1.5.tar.xz",
            sha256 = "d8a5222828c3adab70adf69a5583f1d32eb5ece04304f7f8392b6a353aa2228c",
        ),
    ],
    deps = ["lib32-gcc", "libxdmcp"],
    build = pkgfile(r"""
build() {
	. /usr/share/platinum/lib32.env
	cd libXdmcp-$version
	lib32_configure
	make
	make DESTDIR=$PKG install
	lib32_tidy
}
"""),
)
