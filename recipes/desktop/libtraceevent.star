# libtraceevent, translated from Platinum Linux's ports/desktop/libtraceevent/Pkgfile.

package(
    name = "libtraceevent",
    version = "1.9.1",
    description = "Reads the kernel's trace events (for powertop)",
    homepage = "https://git.kernel.org/pub/scm/libs/libtrace/libtraceevent.git",
    sources = [
        fetch(
            "https://git.kernel.org/pub/scm/libs/libtrace/libtraceevent.git/snapshot/libtraceevent-1.9.1.tar.gz",
            sha256 = "3bc19dd940914260ba591b5276723bf84bb43f82c7c3d4267622bee4d016ea55",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd libtraceevent-$version
	mkdir build && cd build
	meson setup .. --prefix=/usr --buildtype=release -D doc=false
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
