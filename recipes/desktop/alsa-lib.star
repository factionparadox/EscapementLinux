# alsa-lib, translated from Platinum Linux's ports/desktop/alsa-lib/Pkgfile.

package(
    name = "alsa-lib",
    version = "1.2.16.1",
    description = "ALSA sound library",
    homepage = "https://www.alsa-project.org",
    sources = [
        fetch(
            "https://www.alsa-project.org/files/pub/lib/alsa-lib-1.2.16.1.tar.bz2",
            sha256 = "f740db7f488255944ffd4428416ee3390a96742856916433df468c281436480e",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd alsa-lib-$version
	./configure --prefix=/usr
	make
	make DESTDIR=$PKG install
}
"""),
)
