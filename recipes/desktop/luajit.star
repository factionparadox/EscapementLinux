# luajit, translated from Platinum Linux's ports/desktop/luajit/Pkgfile.

package(
    name = "luajit",
    version = "20260213",
    description = "LuaJIT (mpv's scripts)",
    homepage = "https://luajit.org",
    sources = [
        fetch(
            "https://anduin.linuxfromscratch.org/BLFS/luajit/luajit-20260213.tar.xz",
            sha256 = "fb81576bb22649178e6c31eff041acb5ba60e408d39b01df483f39d304c95009",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd luajit-$version 2>/dev/null || cd LuaJIT-*
	make PREFIX=/usr amalg
	make PREFIX=/usr DESTDIR=$PKG install
	rm -f $PKG/usr/lib/libluajit-5.1.a
}
"""),
)
