# giflib, translated from Platinum Linux's ports/desktop/giflib/Pkgfile.

package(
    name = "giflib",
    version = "6.1.3",
    description = "GIF images",
    homepage = "https://giflib.sourceforge.net",
    sources = [
        fetch(
            "https://sourceforge.net/projects/giflib/files/giflib-6.1.3.tar.gz",
            sha256 = "06121bc210c3ca82077f70bd7a522a7a592099193d006fcd411acb1d4eac63ff",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd giflib-$version
	make
	make PREFIX=/usr DESTDIR=$PKG install
	rm -f $PKG/usr/lib/libgif.a
}
"""),
)
