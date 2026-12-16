# libxvmc, translated from Platinum Linux's ports/desktop/libxvmc/Pkgfile.

package(
    name = "libxvmc",
    version = "1.0.15",
    description = "X library: libXvMC",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/lib/libXvMC-1.0.15.tar.xz",
            sha256 = "4f518afde3d7fd435346af7b368d2f73517f3d5f82647c962caf3f7bb8ff7078",
        ),
    ],
    deps = ["libxv"],
    build = pkgfile(r"""
build() {
	cd libXvMC-1.0.15
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
