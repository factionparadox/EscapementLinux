# scrot, translated from Platinum Linux's ports/desktop/scrot/Pkgfile.

package(
    name = "scrot",
    version = "2.0.0",
    description = "Screenshots",
    homepage = "https://github.com/resurrecting-open-source-projects/scrot",
    sources = [
        fetch(
            "https://github.com/resurrecting-open-source-projects/scrot/releases/download/2.0.0/scrot-2.0.0.tar.gz",
            sha256 = "1b4b3acadfe07bf89234838675d1d23508a9a6810cb64584f1d9610103d6cdfa",
        ),
    ],
    deps = ["imlib2", "libxcomposite", "libxfixes"],
    build = pkgfile(r"""
build() {
	cd scrot-$version
	./configure --prefix=/usr
	make
	make DESTDIR=$PKG install
}
"""),
)
