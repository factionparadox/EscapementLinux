# font-util, translated from Platinum Linux's ports/desktop/font-util/Pkgfile.

package(
    name = "font-util",
    version = "1.4.2",
    description = "X fonts: font-util",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/font/font-util-1.4.2.tar.xz",
            sha256 = "02e4f8afdcf03cc8372ca9c37aa104b1e36b47722dbc79531be08f0a4c622999",
        ),
    ],
    deps = ["util-macros"],
    build = pkgfile(r"""
build() {
	cd font-util-1.4.2
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
