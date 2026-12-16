# xss-lock, translated from Platinum Linux's ports/desktop/xss-lock/Pkgfile.
# PENDING: couldn't download https://bitbucket.org/raymonad/xss-lock/get/1e158fb20108.tar.gz (HTTP 410)

package(
    name = "xss-lock",
    version = "0.3.0",
    description = "Starts the lock screen when the screen blanks or the laptop goes to sleep",
    homepage = "https://bitbucket.org/raymonad/xss-lock",
    sources = [
        fetch(
            "https://bitbucket.org/raymonad/xss-lock/get/1e158fb20108.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
        ),
    ],
    deps = ["glib", "libxcb", "xcb-util"],
    build = pkgfile(r"""
_commit=1e158fb20108

build() {
	cd raymonad-xss-lock-$_commit
	# the manual page needs docutils; leave it out
	sed -i '/add_subdirectory(doc)/d' CMakeLists.txt
	cmake -B build -DCMAKE_INSTALL_PREFIX=/usr -DCMAKE_BUILD_TYPE=Release \
		-DCMAKE_C_FLAGS_RELEASE="$CFLAGS" -DCMAKE_POLICY_VERSION_MINIMUM=3.5
	cmake --build build
	DESTDIR=$PKG cmake --install build
	rm -rf $PKG/usr/share/bash-completion $PKG/usr/share/zsh $PKG/usr/share/doc
}
"""),
)
