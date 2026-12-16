# tmux, translated from Platinum Linux's ports/desktop/tmux/Pkgfile.

package(
    name = "tmux",
    version = "3.8",
    description = "Terminal multiplexer (the Home card)",
    homepage = "https://github.com/tmux/tmux",
    sources = [
        fetch(
            "https://github.com/tmux/tmux/releases/download/3.8/tmux-3.8.tar.gz",
            sha256 = "e79c699c7e949dccd0a4a125e17b8d1261e311b16979dbc8eb34542f3966d82e",
        ),
    ],
    deps = ["libevent"],
    build = pkgfile(r"""
build() {
	cd tmux-$version
	./configure --prefix=/usr
	make
	make DESTDIR=$PKG install
}
"""),
)
