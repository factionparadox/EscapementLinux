# mpdecimal, translated from Platinum Linux's ports/core/mpdecimal/Pkgfile.

package(
    name = "mpdecimal",
    version = "4.0.1",
    description = "Decimal arithmetic (for Python)",
    homepage = "https://www.bytereef.org/mpdecimal/",
    sources = [
        fetch(
            "https://www.bytereef.org/software/mpdecimal/releases/mpdecimal-4.0.1.tar.gz",
            sha256 = "96d33abb4bb0070c7be0fed4246cd38416188325f820468214471938545b1ac8",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd mpdecimal-$version
	./configure --prefix=/usr --disable-static --docdir=/usr/share/doc/mpdecimal-$version
	make
	make DESTDIR=$PKG install
}
"""),
)
