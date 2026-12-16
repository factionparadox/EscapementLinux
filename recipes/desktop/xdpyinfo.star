# xdpyinfo, translated from Platinum Linux's ports/desktop/xdpyinfo/Pkgfile.

package(
    name = "xdpyinfo",
    version = "1.4.0",
    description = "X program: xdpyinfo",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/app/xdpyinfo-1.4.0.tar.xz",
            sha256 = "dc1de6e6e091ed46c4837b0ae9811e8182f7be0d2af638cab3e530ff081a48b6",
        ),
    ],
    deps = ["libx11", "libxext", "libxi", "libxrandr", "libxinerama"],
    build = pkgfile(r"""
build() {
	cd xdpyinfo-1.4.0
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
