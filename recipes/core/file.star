# file, translated from Platinum Linux's ports/core/file/Pkgfile.

package(
    name = "file",
    version = "5.48",
    description = "Tells what kind of file a file is",
    homepage = "https://www.darwinsys.com/file/",
    sources = [
        fetch(
            "https://astron.com/pub/file/file-5.48.tar.gz",
            sha256 = "ed14656883b23a364b4057c05595d93252da9bc473d30106519519d0da141283",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd file-$version
	./configure --prefix=/usr
	make
	make DESTDIR=$PKG install
}
"""),
)
