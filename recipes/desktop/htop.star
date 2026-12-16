# htop, translated from Platinum Linux's ports/desktop/htop/Pkgfile.

package(
    name = "htop",
    version = "3.5.3",
    description = "Process viewer",
    homepage = "https://htop.dev",
    sources = [
        fetch(
            "https://github.com/htop-dev/htop/releases/download/3.5.3/htop-3.5.3.tar.xz",
            sha256 = "a8b164386494cb85bb255a415a3f5f80afe7a0c4491da5d113b3a0f951087e65",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd htop-$version
	./configure --prefix=/usr --enable-unicode
	make
	make DESTDIR=$PKG install
}
"""),
)
