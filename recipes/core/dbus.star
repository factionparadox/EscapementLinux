# dbus, translated from Platinum Linux's ports/core/dbus/Pkgfile.

package(
    name = "dbus",
    version = "1.16.2",
    description = "Message bus (for PipeWire, upower)",
    homepage = "https://www.freedesktop.org/wiki/Software/dbus",
    sources = [
        fetch(
            "https://dbus.freedesktop.org/releases/dbus/dbus-1.16.2.tar.xz",
            sha256 = "0ba2a1a4b16afe7bceb2c07e9ce99a8c2c3508e5dec290dbb643384bd6beb7e2",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd dbus-$version
	mkdir build && cd build
	meson setup --prefix=/usr --buildtype=release --wrap-mode=nofallback \
		-D systemd=disabled -D launchd=disabled -D x11_autolaunch=disabled \
		-D runtime_dir=/run -D session_socket_dir=/tmp ..
	ninja
	DESTDIR=$PKG ninja install
	install -d $PKG/var/lib/dbus
	ln -sf /etc/machine-id $PKG/var/lib/dbus/machine-id
}
"""),
)
