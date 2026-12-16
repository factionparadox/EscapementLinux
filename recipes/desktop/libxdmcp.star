# libxdmcp, translated from Platinum Linux's ports/desktop/libxdmcp/Pkgfile.

package(
    name = "libxdmcp",
    version = "1.1.5",
    description = "X display manager protocol library",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libXdmcp-1.1.5.tar.xz",
            sha256 = "d8a5222828c3adab70adf69a5583f1d32eb5ece04304f7f8392b6a353aa2228c",
        ),
    ],
    deps = ["xorgproto"],
    build = pkgfile(r"""
build() {
	cd libXdmcp-$version
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
