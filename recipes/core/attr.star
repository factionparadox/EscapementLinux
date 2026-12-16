# attr, translated from Platinum Linux's ports/core/attr/Pkgfile.

package(
    name = "attr",
    version = "2.6.0",
    description = "Extended file attributes",
    homepage = "https://savannah.nongnu.org/projects/attr",
    sources = [
        fetch(
            "https://download.savannah.gnu.org/releases/attr/attr-2.6.0.tar.gz",
            sha256 = "d42fa374513180bb48cb11a46696f488240e5124ff1e6ad88b0abff706985612",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd attr-$version
	./configure --prefix=/usr --disable-static --sysconfdir=/etc --docdir=/usr/share/doc/attr-$version
	make
	make DESTDIR=$PKG install
}
"""),
)
