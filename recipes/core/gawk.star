# gawk, translated from Platinum Linux's ports/core/gawk/Pkgfile.

package(
    name = "gawk",
    version = "5.4.1",
    description = "GNU awk",
    homepage = "https://www.gnu.org/software/gawk/",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/gawk/gawk-5.4.1.tar.xz",
            sha256 = "07f6f7342b7febe4313fc2c2542ad93d64fe20ad8717200109f105a826f5fd37",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd gawk-$version
	sed -i 's/extras//' Makefile.in
	./configure --prefix=/usr
	make
	make DESTDIR=$PKG install
	rm -f $PKG/usr/bin/gawk-$version
}
"""),
)
