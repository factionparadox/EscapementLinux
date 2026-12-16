# autoconf, translated from Platinum Linux's ports/core/autoconf/Pkgfile.

package(
    name = "autoconf",
    version = "2.73",
    description = "Generates configure scripts",
    homepage = "https://www.gnu.org/software/autoconf/",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/autoconf/autoconf-2.73.tar.xz",
            sha256 = "9fd672b1c8425fac2fa67fa0477b990987268b90ff36d5f016dae57be0d6b52e",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd autoconf-$version
	./configure --prefix=/usr
	make
	make DESTDIR=$PKG install
}
"""),
)
