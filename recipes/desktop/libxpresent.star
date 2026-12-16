# libxpresent, translated from Platinum Linux's ports/desktop/libxpresent/Pkgfile.

package(
    name = "libxpresent",
    version = "1.0.2",
    description = "X library: libXpresent",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libXpresent-1.0.2.tar.xz",
            sha256 = "4e5b21b4812206a4b223013606ae31170502c1043038777a1ef8f70c09d37602",
        ),
    ],
    deps = ["libxfixes", "libxrandr"],
    build = pkgfile(r"""
build() {
	cd libXpresent-1.0.2
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
