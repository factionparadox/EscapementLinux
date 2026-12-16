# readline, translated from Platinum Linux's ports/core/readline/Pkgfile.

package(
    name = "readline",
    version = "8.3",
    description = "Line editing for command-line programs",
    homepage = "https://tiswww.case.edu/php/chet/readline/rltop.html",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/readline/readline-8.3.tar.gz",
            sha256 = "fe5383204467828cd495ee8d1d3c037a7eba1389c22bc6a041f627976f9061cc",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd readline-$version
	sed -i '/MV.*old/d' Makefile.in
	sed -i '/{OLDSUFF}/c:' support/shlib-install
	sed -i 's/-Wl,-rpath,[^ ]*//' support/shobj-conf
	sed -e '270a\
	     else\
	       chars_avail = 1;' \
	    -e '288i\   result = -1;' \
	    -i.orig input.c
	./configure --prefix=/usr --disable-static --with-curses --docdir=/usr/share/doc/readline-$version
	make SHLIB_LIBS="-lncursesw"
	make SHLIB_LIBS="-lncursesw" DESTDIR=$PKG install
}
"""),
)
