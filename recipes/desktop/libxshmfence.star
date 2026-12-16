# libxshmfence, translated from Platinum Linux's ports/desktop/libxshmfence/Pkgfile.

package(
    name = "libxshmfence",
    version = "1.3.3",
    description = "X library: libxshmfence",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libxshmfence-1.3.3.tar.xz",
            sha256 = "d4a4df096aba96fea02c029ee3a44e11a47eb7f7213c1a729be83e85ec3fde10",
        ),
    ],
    deps = ["xorgproto"],
    build = pkgfile(r"""
build() {
	cd libxshmfence-1.3.3
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
