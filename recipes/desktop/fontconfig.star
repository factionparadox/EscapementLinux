# fontconfig, translated from Platinum Linux's ports/desktop/fontconfig/Pkgfile.

package(
    name = "fontconfig",
    version = "2.18.3",
    description = "Finds and configures fonts",
    homepage = "https://www.freedesktop.org/wiki/Software/fontconfig/",
    sources = [
        fetch(
            "https://gitlab.freedesktop.org/api/v4/projects/890/packages/generic/fontconfig/2.18.3/fontconfig-2.18.3.tar.xz",
            sha256 = "4f7b554a38cdf78c033f666c8871f3749e14a094f65a07f630c91ed0b43d35e3",
        ),
    ],
    deps = ["freetype"],
    build = pkgfile(r"""
build() {
	cd fontconfig-$version
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-docs \
		--docdir=/usr/share/doc/fontconfig-$version
	make
	make DESTDIR=$PKG install
}
"""),
)
