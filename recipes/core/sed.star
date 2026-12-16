# sed, translated from Platinum Linux's ports/core/sed/Pkgfile.

package(
    name = "sed",
    version = "4.10",
    description = "Stream editor",
    homepage = "https://www.gnu.org/software/sed/",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/sed/sed-4.10.tar.xz",
            sha256 = "b8e72182b2ec96a3574e2998c47b7aaa64cc20ce000d8e9ac313cc07cecf28c7",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd sed-$version
	./configure --prefix=/usr
	make
	make DESTDIR=$PKG install
}
"""),
)
