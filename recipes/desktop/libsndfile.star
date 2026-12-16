# libsndfile, translated from Platinum Linux's ports/desktop/libsndfile/Pkgfile.

package(
    name = "libsndfile",
    version = "1.2.2",
    description = "Sound file library (pw-play plays Platinum's sounds with it)",
    homepage = "https://libsndfile.github.io/libsndfile/",
    sources = [
        fetch(
            "https://github.com/libsndfile/libsndfile/releases/download/1.2.2/libsndfile-1.2.2.tar.xz",
            sha256 = "3799ca9924d3125038880367bf1468e53a1b7e3686a934f098b7e1d286cdb80e",
        ),
    ],
    deps = ["flac", "libogg", "libvorbis", "opus"],
    build = pkgfile(r"""
build() {
	cd libsndfile-$version
	sed -i '/typedef enum/,/bool ;/d' src/ALAC/alac_{en,de}coder.c
	./configure --prefix=/usr --docdir=/usr/share/doc/libsndfile-$version --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
