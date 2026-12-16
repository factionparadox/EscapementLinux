# libevent, translated from Platinum Linux's ports/desktop/libevent/Pkgfile.

package(
    name = "libevent",
    version = "2.1.13",
    description = "Event library (for tmux)",
    homepage = "https://libevent.org",
    sources = [
        fetch(
            "https://github.com/libevent/libevent/releases/download/release-2.1.13-stable/libevent-2.1.13-stable.tar.gz",
            sha256 = "f7e9383b8c0baa81b687e5b5eecc01beefaf1b19b64151d95ed61647fe7a315c",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd libevent-$version-stable
	sed -i 's/python/&3/' event_rpcgen.py
	./configure --prefix=/usr --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
