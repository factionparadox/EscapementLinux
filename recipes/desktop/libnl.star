# libnl, translated from Platinum Linux's ports/desktop/libnl/Pkgfile.

package(
    name = "libnl",
    version = "3.12.0",
    description = "Netlink library (for wpa_supplicant)",
    homepage = "https://github.com/thom311/libnl",
    sources = [
        fetch(
            "https://github.com/thom311/libnl/releases/download/libnl3_12_0/libnl-3.12.0.tar.gz",
            sha256 = "fc51ca7196f1a3f5fdf6ffd3864b50f4f9c02333be28be4eeca057e103c0dd18",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd libnl-$version
	./configure --prefix=/usr --sysconfdir=/etc --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
