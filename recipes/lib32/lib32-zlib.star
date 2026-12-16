# lib32-zlib, translated from Platinum Linux's ports/lib32/lib32-zlib/Pkgfile.

package(
    name = "lib32-zlib",
    version = "1.3.2",
    description = "Compression library, 32-bit (for Steam)",
    sources = [
        fetch(
            "https://zlib.net/fossils/zlib-1.3.2.tar.gz",
            sha256 = "bb329a0a2cd0274d05519d61c667c062e06990d72e125ee2dfa8de64f0119d16",
        ),
    ],
    deps = ["lib32-gcc"],
    build = pkgfile(r"""
build() {
	. /usr/share/platinum/lib32.env
	cd zlib-$version
	CHOST=i686-pc-linux-gnu ./configure --prefix=/usr --libdir=/usr/lib32
	make
	make DESTDIR=$PKG install
	rm -f $PKG/usr/lib32/libz.a
	lib32_tidy
}
"""),
)
