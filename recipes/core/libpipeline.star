# libpipeline, translated from Platinum Linux's ports/core/libpipeline/Pkgfile.

package(
    name = "libpipeline",
    version = "1.5.8",
    description = "Pipeline library (for man-db)",
    homepage = "https://libpipeline.gitlab.io/libpipeline/",
    sources = [
        fetch(
            "https://download.savannah.gnu.org/releases/libpipeline/libpipeline-1.5.8.tar.gz",
            sha256 = "1b1203ca152ccd63983c3f2112f7fe6fa5afd453218ede5153d1b31e11bb8405",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd libpipeline-$version
	./configure --prefix=/usr
	make
	make DESTDIR=$PKG install
}
"""),
)
