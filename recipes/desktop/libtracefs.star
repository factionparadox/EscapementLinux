# libtracefs, translated from Platinum Linux's ports/desktop/libtracefs/Pkgfile.

package(
    name = "libtracefs",
    version = "1.8.4",
    description = "Reads the kernel's tracing filesystem (for powertop)",
    homepage = "https://git.kernel.org/pub/scm/libs/libtrace/libtracefs.git",
    sources = [
        fetch(
            "https://git.kernel.org/pub/scm/libs/libtrace/libtracefs.git/snapshot/libtracefs-1.8.4.tar.gz",
            sha256 = "75187bad93e622c94c4a691173e45f08948d38b9a28e9b855b54a3e956d289a6",
        ),
    ],
    deps = ["libtraceevent"],
    build = pkgfile(r"""
build() {
	cd libtracefs-$version
	mkdir build && cd build
	meson setup .. --prefix=/usr --buildtype=release -D doc=false -D samples=false -D utest=false
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
