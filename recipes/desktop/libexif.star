# libexif, translated from Platinum Linux's ports/desktop/libexif/Pkgfile.

package(
    name = "libexif",
    version = "0.6.26",
    description = "Reads the EXIF data cameras write into photos (for Ristretto and Thunar)",
    homepage = "https://libexif.github.io",
    sources = [
        fetch(
            "https://github.com/libexif/libexif/releases/download/v0.6.26/libexif-0.6.26.tar.bz2",
            sha256 = "0830ed253fceeb60444fb309598bc8a9491d3007dc054aad3a50a347c5597c57",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd libexif-$version
	./configure --prefix=/usr --disable-static --disable-docs
	make
	make DESTDIR=$PKG install
}
"""),
)
