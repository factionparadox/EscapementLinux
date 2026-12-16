# libidn2, translated from Platinum Linux's ports/desktop/libidn2/Pkgfile.

package(
    name = "libidn2",
    version = "2.3.8",
    description = "Internationalised domain names",
    homepage = "https://www.gnu.org/software/libidn/",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/libidn/libidn2-2.3.8.tar.gz",
            sha256 = "f557911bf6171621e1f72ff35f5b1825bb35b52ed45325dcdee931e5d3c0787a",
        ),
    ],
    deps = ["libunistring"],
    build = pkgfile(r"""
build() {
	cd libidn2-$version
	./configure --prefix=/usr --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
