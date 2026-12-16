# gcc, translated from Platinum Linux's ports/core/gcc/Pkgfile.

package(
    name = "gcc",
    version = "16.2.0",
    description = "The GNU compiler collection (C and C++)",
    homepage = "https://gcc.gnu.org",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/gcc/gcc-16.2.0/gcc-16.2.0.tar.xz",
            sha256 = "e6738e29597f733270731aa90600f37ffdc045079dfc27ec7e8192cc81085c3e",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd gcc-$version
	sed -e '/m64=/s/lib64/lib/' -i.orig gcc/config/i386/t-linux64
	mkdir build && cd build
	# the compiler itself built plainly; what it builds gets Platinum's flags
	CFLAGS="-O2 -pipe" CXXFLAGS="-O2 -pipe" \
	../configure --prefix=/usr LD=ld --enable-languages=c,c++ \
		--enable-default-pie --enable-default-ssp --enable-host-pie \
		--disable-multilib --disable-bootstrap --disable-fixincludes \
		--with-system-zlib
	make
	make DESTDIR=$PKG install
	ln -sr $PKG/usr/bin/cpp $PKG/usr/lib
	ln -s gcc.1 $PKG/usr/share/man/man1/cc.1
	ln -s gcc $PKG/usr/bin/cc
	mkdir -p $PKG/usr/lib/bfd-plugins
	ln -sf ../../libexec/gcc/x86_64-pc-linux-gnu/$version/liblto_plugin.so $PKG/usr/lib/bfd-plugins/
	mkdir -p $PKG/usr/share/gdb/auto-load/usr/lib
	mv $PKG/usr/lib/*gdb.py $PKG/usr/share/gdb/auto-load/usr/lib
}
"""),
)
