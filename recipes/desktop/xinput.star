# xinput, translated from Platinum Linux's ports/desktop/xinput/Pkgfile.

package(
    name = "xinput",
    version = "1.6.4",
    description = "X program: xinput",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/app/xinput-1.6.4.tar.xz",
            sha256 = "ad04d00d656884d133110eeddc34e9c69e626ebebbbab04dc95791c2907057c8",
        ),
    ],
    deps = ["libxi", "libxrandr", "libxinerama"],
    build = pkgfile(r"""
build() {
	cd xinput-1.6.4
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
