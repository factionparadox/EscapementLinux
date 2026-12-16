# libtool, translated from Platinum Linux's ports/core/libtool/Pkgfile.

package(
    name = "libtool",
    version = "2.6.2",
    description = "Generic library support script",
    homepage = "https://www.gnu.org/software/libtool/",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/libtool/libtool-2.6.2.tar.xz",
            sha256 = "2ef1067c16c97db930fd740cc9bc3d3ba9a583804ae5ac42cc3e8719e49e191e",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd libtool-$version
	./configure --prefix=/usr
	make
	make DESTDIR=$PKG install
	rm -f $PKG/usr/lib/libltdl.a
}
"""),
)
