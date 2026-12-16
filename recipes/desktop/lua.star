# lua, translated from Platinum Linux's ports/desktop/lua/Pkgfile.

package(
    name = "lua",
    version = "5.4.8",
    description = "Lua (WirePlumber's scripts)",
    homepage = "https://www.lua.org",
    sources = [
        fetch(
            "https://www.lua.org/ftp/lua-5.4.8.tar.gz",
            sha256 = "4f18ddae154e793e46eeab727c59ef1c0c0c2b744e7b94219710d76f530629ae",
        ),
        fetch(
            "https://www.linuxfromscratch.org/patches/blfs/13.1/lua-5.4.8-shared_library-1.patch",
            sha256 = "44324a802822f0a35d095aaad2f5f58fa7b1821ae87ae44dbcfc8a23fcd2e67e",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd lua-$version
	patch -Np1 -i $SRC/lua-5.4.8-shared_library-1.patch
	make linux MYCFLAGS="$CFLAGS"
	make INSTALL_TOP=$PKG/usr INSTALL_DATA="cp -d" INSTALL_MAN=$PKG/usr/share/man/man1 \
		TO_LIB="liblua.so liblua.so.5.4 liblua.so.5.4.8" install
	install -d $PKG/usr/lib/pkgconfig
	cat > $PKG/usr/lib/pkgconfig/lua.pc <<-"EOF"
		V=5.4
		R=5.4.8
		prefix=/usr
		exec_prefix=${prefix}
		libdir=${exec_prefix}/lib
		includedir=${prefix}/include
		Name: Lua
		Description: An Extensible Extension Language
		Version: ${R}
		Requires:
		Libs: -L${libdir} -llua -lm -ldl
		Cflags: -I${includedir}
	EOF
}
"""),
)
