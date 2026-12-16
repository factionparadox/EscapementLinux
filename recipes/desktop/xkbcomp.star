# xkbcomp, translated from Platinum Linux's ports/desktop/xkbcomp/Pkgfile.

package(
    name = "xkbcomp",
    version = "1.5.0",
    description = "X program: xkbcomp",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/app/xkbcomp-1.5.0.tar.xz",
            sha256 = "2ac31f26600776db6d9cd79b3fcd272263faebac7eb85fb2f33c7141b8486060",
        ),
    ],
    deps = ["libxkbfile"],
    build = pkgfile(r"""
build() {
	cd xkbcomp-1.5.0
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
