# automake, translated from Platinum Linux's ports/core/automake/Pkgfile.

package(
    name = "automake",
    version = "1.18.1",
    description = "Generates Makefiles",
    homepage = "https://www.gnu.org/software/automake/",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/automake/automake-1.18.1.tar.xz",
            sha256 = "168aa363278351b89af56684448f525a5bce5079d0b6842bd910fdd3f1646887",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd automake-$version
	./configure --prefix=/usr --docdir=/usr/share/doc/automake-$version
	make
	make DESTDIR=$PKG install
}
"""),
)
