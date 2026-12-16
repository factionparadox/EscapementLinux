# libvorbis, translated from Platinum Linux's ports/desktop/libvorbis/Pkgfile.

package(
    name = "libvorbis",
    version = "1.3.7",
    description = "Vorbis audio (Platinum's sounds are Ogg Vorbis)",
    homepage = "https://xiph.org",
    sources = [
        fetch(
            "https://downloads.xiph.org/releases/vorbis/libvorbis-1.3.7.tar.xz",
            sha256 = "b33cc4934322bcbf6efcbacf49e3ca01aadbea4114ec9589d1b1e9d20f72954b",
        ),
    ],
    deps = ["libogg"],
    build = pkgfile(r"""
build() {
	cd libvorbis-$version
	./configure --prefix=/usr --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
