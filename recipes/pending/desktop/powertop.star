# powertop, translated from Platinum Linux's ports/desktop/powertop/Pkgfile.
# PENDING: couldn't download https://github.com/fenrus75/powertop/archive/v2.16.1/powertop-2.16.1.tar.gz (HTTP 403)

package(
    name = "powertop",
    version = "2.16.1",
    description = "Shows what is using power, and what keeps waking the machine",
    homepage = "https://github.com/fenrus75/powertop",
    sources = [
        fetch(
            "https://github.com/fenrus75/powertop/archive/v2.16.1/powertop-2.16.1.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
        ),
    ],
    deps = ["libtracefs", "libnl"],
    build = pkgfile(r"""
build() {
	cd powertop-$version
	mkdir build && cd build
	meson setup .. --prefix=/usr --buildtype=release
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
