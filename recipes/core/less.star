# less, translated from Platinum Linux's ports/core/less/Pkgfile.

package(
    name = "less",
    version = "704",
    description = "Pager",
    homepage = "https://www.greenwoodsoftware.com/less/",
    sources = [
        fetch(
            "https://www.greenwoodsoftware.com/less/less-704.tar.gz",
            sha256 = "20a0b0a2bb2525fa53c7eee9beb854b4c9cf172eabb209af7020743547bfe9fb",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd less-$version
	./configure --prefix=/usr --sysconfdir=/etc
	make
	make DESTDIR=$PKG install
}
"""),
)
