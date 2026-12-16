# parted, translated from Platinum Linux's ports/desktop/parted/Pkgfile.

package(
    name = "parted",
    version = "3.7",
    description = "Partition editor",
    homepage = "https://www.gnu.org/software/parted/",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/parted/parted-3.7.tar.xz",
            sha256 = "008de57561a4f3c25a0648e66ed11e7b30be493889b64334a6d70f2c1951ef7b",
        ),
    ],
    deps = ["lvm2"],
    build = pkgfile(r"""
build() {
	cd parted-$version
	./configure --prefix=/usr --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
