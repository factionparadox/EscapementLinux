# xf86-input-libinput, translated from Platinum Linux's ports/desktop/xf86-input-libinput/Pkgfile.
# PENDING: depends on xorg-server, which isn't translated

package(
    name = "xf86-input-libinput",
    version = "1.5.0",
    description = "libinput for X",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/driver/xf86-input-libinput-1.5.0.tar.xz",
            sha256 = "2524c35f196554ea11aef3bba1cf324759454e1d49f98ac026ace2f6003580e6",
        ),
    ],
    deps = ["xorg-server", "libinput"],
    build = pkgfile(r"""
build() {
	cd xf86-input-libinput-$version
	./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
