# lzo, translated from Platinum Linux's ports/desktop/lzo/Pkgfile.

package(
    name = "lzo",
    version = "2.10",
    description = "LZO compression (for btrfs-progs)",
    homepage = "https://www.oberhumer.com/opensource/lzo/",
    sources = [
        fetch(
            "https://www.oberhumer.com/opensource/lzo/download/lzo-2.10.tar.gz",
            sha256 = "c0f892943208266f9b6543b3ae308fab6284c5c90e627931446fb49b4221a072",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd lzo-$version
	./configure --prefix=/usr --enable-shared --disable-static --docdir=/usr/share/doc/lzo-$version
	make
	make DESTDIR=$PKG install
}
"""),
)
