# flex, translated from Platinum Linux's ports/core/flex/Pkgfile.

package(
    name = "flex",
    version = "2.6.4",
    description = "Fast lexical analyser generator",
    homepage = "https://github.com/westes/flex",
    sources = [
        fetch(
            "https://github.com/westes/flex/releases/download/v2.6.4/flex-2.6.4.tar.gz",
            sha256 = "e87aae032bf07c26f85ac0ed3250998c37621d95f8bd748b31f15b33c45ee995",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd flex-$version
	./configure --prefix=/usr --disable-static --docdir=/usr/share/doc/flex-$version
	make
	make DESTDIR=$PKG install
	ln -s flex $PKG/usr/bin/lex
}
"""),
)
