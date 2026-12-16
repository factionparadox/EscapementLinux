# exo, translated from Platinum Linux's ports/desktop/exo/Pkgfile.
# PENDING: depends on gtk3, which isn't translated

package(
    name = "exo",
    version = "4.20.0",
    description = "Xfce's application library (Thunar and Ristretto)",
    homepage = "https://www.xfce.org",
    sources = [
        fetch(
            "https://archive.xfce.org/src/xfce/exo/4.20/exo-4.20.0.tar.bz2",
            sha256 = "4277f799245f1efde01cd917fd538ba6b12cf91c9f8a73fe2035fd5456ec078d",
        ),
    ],
    deps = ["gtk3", "libxfce4ui", "libxfce4util"],
    build = pkgfile(r"""
build() {
	cd exo-$version
	./configure --prefix=/usr --sysconfdir=/etc --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
