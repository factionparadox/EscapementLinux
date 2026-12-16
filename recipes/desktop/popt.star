# popt, translated from Platinum Linux's ports/desktop/popt/Pkgfile.

package(
    name = "popt",
    version = "1.19",
    description = "Command-line option parsing library",
    homepage = "https://github.com/rpm-software-management/popt",
    sources = [
        fetch(
            "https://ftp.osuosl.org/pub/rpm/popt/releases/popt-1.x/popt-1.19.tar.gz",
            sha256 = "c25a4838fc8e4c1c8aacb8bd620edb3084a3d63bf8987fdad3ca2758c63240f9",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd popt-$version
	./configure --prefix=/usr --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
