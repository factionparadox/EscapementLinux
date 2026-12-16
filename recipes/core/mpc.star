# mpc, translated from Platinum Linux's ports/core/mpc/Pkgfile.

package(
    name = "mpc",
    version = "1.4.1",
    description = "Complex-number arithmetic",
    homepage = "https://www.multiprecision.org/mpc/",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/mpc/mpc-1.4.1.tar.xz",
            sha256 = "91204cd32f164bd3b7c992d4a6a8ce6519511aadab30f78b6982d0bf8d73e931",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd mpc-$version
	./configure --prefix=/usr --disable-static --docdir=/usr/share/doc/mpc-$version
	make
	make DESTDIR=$PKG install
}
"""),
)
