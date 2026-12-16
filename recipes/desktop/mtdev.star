# mtdev, translated from Platinum Linux's ports/desktop/mtdev/Pkgfile.

package(
    name = "mtdev",
    version = "1.1.7",
    description = "Multitouch protocol translation (for libinput)",
    homepage = "https://bitmath.org/code/mtdev/",
    sources = [
        fetch(
            "https://bitmath.org/code/mtdev/mtdev-1.1.7.tar.bz2",
            sha256 = "a107adad2101fecac54ac7f9f0e0a0dd155d954193da55c2340c97f2ff1d814e",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd mtdev-$version
	./configure --prefix=/usr --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
