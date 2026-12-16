# patch, translated from Platinum Linux's ports/core/patch/Pkgfile.

package(
    name = "patch",
    version = "2.8",
    description = "Applies patches",
    homepage = "https://savannah.gnu.org/projects/patch/",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/patch/patch-2.8.tar.xz",
            sha256 = "f87cee69eec2b4fcbf60a396b030ad6aa3415f192aa5f7ee84cad5e11f7f5ae3",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd patch-$version
	./configure --prefix=/usr
	make
	make DESTDIR=$PKG install
}
"""),
)
