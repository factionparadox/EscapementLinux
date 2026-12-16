# zlib, translated from Platinum Linux's ports/core/zlib/Pkgfile.

package(
    name = "zlib",
    version = "1.3.2",
    description = "Compression library",
    homepage = "https://zlib.net",
    sources = [
        fetch(
            "https://zlib.net/fossils/zlib-1.3.2.tar.gz",
            sha256 = "bb329a0a2cd0274d05519d61c667c062e06990d72e125ee2dfa8de64f0119d16",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd zlib-$version
	./configure --prefix=/usr
	make
	make DESTDIR=$PKG install
	rm -f $PKG/usr/lib/libz.a
}
"""),
)
