# libfontenc, translated from Platinum Linux's ports/desktop/libfontenc/Pkgfile.

package(
    name = "libfontenc",
    version = "1.1.9",
    description = "X library: libfontenc",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libfontenc-1.1.9.tar.xz",
            sha256 = "9d8392705cb10803d5fe1d27d236cbab3f664e26841ce01916bbbe430cf273e2",
        ),
    ],
    deps = ["xorgproto"],
    build = pkgfile(r"""
build() {
	cd libfontenc-1.1.9
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
