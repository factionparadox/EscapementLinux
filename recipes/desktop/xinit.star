# xinit, translated from Platinum Linux's ports/desktop/xinit/Pkgfile.

package(
    name = "xinit",
    version = "1.4.4",
    description = "startx",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/app/xinit-1.4.4.tar.xz",
            sha256 = "40a47c7a164c7f981ce3787b4b37f7e411fb43231dcde543d70094075dacfef9",
        ),
    ],
    deps = ["libx11", "xauth"],
    build = pkgfile(r"""
build() {
	cd xinit-$version
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static --with-xinitdir=/etc/X11/app-defaults
	make
	make DESTDIR=$PKG install
}
"""),
)
