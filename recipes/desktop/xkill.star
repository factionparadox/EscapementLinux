# xkill, translated from Platinum Linux's ports/desktop/xkill/Pkgfile.

package(
    name = "xkill",
    version = "1.0.7",
    description = "X program: xkill",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/app/xkill-1.0.7.tar.xz",
            sha256 = "5ff264bc4eebc0459255a92036dc8dc84b6d48caef8509f88a783beaadea750b",
        ),
    ],
    deps = ["libxmu"],
    build = pkgfile(r"""
build() {
	cd xkill-1.0.7
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
