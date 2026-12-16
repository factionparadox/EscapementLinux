# libxkbcommon, translated from Platinum Linux's ports/desktop/libxkbcommon/Pkgfile.
# PENDING: couldn't download https://github.com/xkbcommon/libxkbcommon/archive/xkbcommon-1.13.3.tar.gz (HTTP 403)

package(
    name = "libxkbcommon",
    version = "1.13.3",
    description = "libxkbcommon, keyboard maps for programs that don't use Xlib's (Vesktop's Electron)",
    homepage = "https://xkbcommon.org",
    sources = [
        fetch(
            "https://github.com/xkbcommon/libxkbcommon/archive/xkbcommon-1.13.3.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
            name = "libxkbcommon-1.13.3.tar.gz",
        ),
    ],
    deps = ["libxcb", "xkeyboard-config"],
    build = pkgfile(r"""
build() {
	cd libxkbcommon-xkbcommon-$version
	meson setup build --prefix=/usr --buildtype=release -D enable-docs=false \
		-D enable-wayland=false -D enable-xkbregistry=false -D enable-tools=false \
		-D enable-bash-completion=false
	ninja -C build
	DESTDIR=$PKG ninja -C build install
}
"""),
)
