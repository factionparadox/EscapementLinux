# xclip, translated from Platinum Linux's ports/desktop/xclip/Pkgfile.
# PENDING: couldn't download https://github.com/astrand/xclip/archive/0.13/xclip-0.13.tar.gz (HTTP 403)

package(
    name = "xclip",
    version = "0.13",
    description = "Copies to and from the X clipboard from the command line (screenshots go there)",
    homepage = "https://github.com/astrand/xclip",
    sources = [
        fetch(
            "https://github.com/astrand/xclip/archive/0.13/xclip-0.13.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
        ),
    ],
    deps = ["libxmu"],
    build = pkgfile(r"""
build() {
	cd xclip-$version
	autoreconf -fi
	./configure --prefix=/usr
	make
	make DESTDIR=$PKG install
}
"""),
)
