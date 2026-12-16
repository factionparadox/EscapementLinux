# acl, translated from Platinum Linux's ports/core/acl/Pkgfile.

package(
    name = "acl",
    version = "2.4.0",
    description = "Access control lists",
    homepage = "https://savannah.nongnu.org/projects/acl",
    sources = [
        fetch(
            "https://download.savannah.gnu.org/releases/acl/acl-2.4.0.tar.xz",
            sha256 = "e661131456d2708a01c614a0f400e11d7d1bfaeb6f3e74b75bb980b72f0161a3",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd acl-$version
	./configure --prefix=/usr --disable-static --docdir=/usr/share/doc/acl-$version
	make
	make DESTDIR=$PKG install
}
"""),
)
