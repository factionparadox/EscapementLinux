# json-c, translated from Platinum Linux's ports/desktop/json-c/Pkgfile.

package(
    name = "json-c",
    version = "0.19",
    description = "JSON library (for cryptsetup)",
    homepage = "https://github.com/json-c/json-c",
    sources = [
        fetch(
            "https://s3.amazonaws.com/json-c_releases/releases/json-c-0.19.tar.gz",
            sha256 = "37ad0249902e301bd9052bf712e511fcc6acff4ecaad4b5900aad9ce564e26de",
        ),
    ],
    deps = ["cmake"],
    build = pkgfile(r"""
build() {
	cd json-c-$version
	mkdir build && cd build
	cmake -D CMAKE_INSTALL_PREFIX=/usr -D CMAKE_BUILD_TYPE=Release -D BUILD_STATIC_LIBS=OFF ..
	make
	make DESTDIR=$PKG install
}
"""),
)
