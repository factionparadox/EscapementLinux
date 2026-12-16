# xrandr, translated from Platinum Linux's ports/desktop/xrandr/Pkgfile.

package(
    name = "xrandr",
    version = "1.5.4",
    description = "X program: xrandr",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/app/xrandr-1.5.4.tar.xz",
            sha256 = "2cafccb2aaf2491a4068676117a0d4f90ab307724b96fffc54cd1da953779400",
        ),
    ],
    deps = ["libxrandr"],
    build = pkgfile(r"""
build() {
	cd xrandr-1.5.4
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
