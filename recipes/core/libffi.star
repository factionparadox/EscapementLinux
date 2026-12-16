# libffi, translated from Platinum Linux's ports/core/libffi/Pkgfile.

package(
    name = "libffi",
    version = "3.8.0",
    description = "Foreign function interface",
    homepage = "https://sourceware.org/libffi/",
    sources = [
        fetch(
            "https://github.com/libffi/libffi/releases/download/v3.8.0/libffi-3.8.0.tar.gz",
            sha256 = "7da3e2d9a171eb0a038f592ecad3ff2bb2550f3496d87b3b29ad0cf4430c0db4",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd libffi-$version
	./configure --prefix=/usr --disable-static --with-gcc-arch=x86-64-v3
	make
	make DESTDIR=$PKG install
}
"""),
)
