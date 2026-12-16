# xz, translated from Platinum Linux's ports/core/xz/Pkgfile.

package(
    name = "xz",
    version = "5.8.3",
    description = "XZ and LZMA compression",
    homepage = "https://tukaani.org/xz/",
    sources = [
        fetch(
            "https://github.com//tukaani-project/xz/releases/download/v5.8.3/xz-5.8.3.tar.xz",
            sha256 = "fff1ffcf2b0da84d308a14de513a1aa23d4e9aa3464d17e64b9714bfdd0bbfb6",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd xz-$version
	./configure --prefix=/usr --disable-static --docdir=/usr/share/doc/xz-$version
	make
	make DESTDIR=$PKG install
}
"""),
)
