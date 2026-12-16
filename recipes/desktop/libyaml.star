# libyaml, translated from Platinum Linux's ports/desktop/libyaml/Pkgfile.

package(
    name = "libyaml",
    version = "0.2.5",
    description = "YAML library",
    homepage = "https://pyyaml.org",
    sources = [
        fetch(
            "https://github.com/yaml/libyaml/releases/download/0.2.5/yaml-0.2.5.tar.gz",
            sha256 = "c642ae9b75fee120b2d96c712538bd2cf283228d2337df2cf2988e3c02678ef4",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd yaml-$version
	./configure --prefix=/usr --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
