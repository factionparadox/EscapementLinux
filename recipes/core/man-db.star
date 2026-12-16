# man-db, translated from Platinum Linux's ports/core/man-db/Pkgfile.

package(
    name = "man-db",
    version = "2.13.1",
    description = "The man command",
    homepage = "https://www.nongnu.org/man-db/",
    sources = [
        fetch(
            "https://download.savannah.gnu.org/releases/man-db/man-db-2.13.1.tar.xz",
            sha256 = "8afebb6f7eb6bb8542929458841f5c7e6f240e30c86358c1fbcefbea076c87d9",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd man-db-$version
	./configure --prefix=/usr --docdir=/usr/share/doc/man-db-$version --sysconfdir=/etc \
		--disable-setuid --enable-cache-owner=bin --with-systemdtmpfilesdir= \
		--with-systemdsystemunitdir=
	make
	make DESTDIR=$PKG install
}
"""),
)
