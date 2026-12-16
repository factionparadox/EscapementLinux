# lib32-binutils, translated from Platinum Linux's ports/lib32/lib32-binutils/Pkgfile.

package(
    name = "lib32-binutils",
    version = "2.47",
    description = "The assembler and linker for 32-bit programs (the first step to Steam)",
    homepage = "https://www.gnu.org/software/binutils/",
    sources = [
        fetch(
            "https://sourceware.org/pub/binutils/releases/binutils-2.47.tar.xz",
            sha256 = "154ab23b60070e8f27013c22977f1129425d67d1e8acd6e13010e617811e4cff",
        ),
    ],
    build = pkgfile(r"""
# The lib32 tier: what Steam needs to run 32-bit programs, built only if
# you install Steam. Its compiler is i686-pc-linux-gnu-gcc; it sees
# /usr/lib32/sysroot as its /, where usr/lib leads back to /usr/lib32 and
# usr/include holds the 32-bit C library's headers. The 64-bit system,
# and its compiler, are never touched.

build() {
	cd binutils-$version
	mkdir build && cd build
	../configure --prefix=/usr --target=i686-pc-linux-gnu \
		--with-sysroot=/usr/lib32/sysroot --disable-nls --disable-werror \
		--disable-multilib --enable-new-dtags --enable-default-hash-style=gnu \
		--enable-gprofng=no --with-system-zlib
	make
	make DESTDIR=$PKG install
	# the 64-bit binutils already has the manuals and libraries
	rm -rf $PKG/usr/share $PKG/usr/lib $PKG/usr/include

	# the 32-bit compiler's /
	install -d $PKG/usr/lib32/sysroot/usr
	ln -s /usr/lib32 $PKG/usr/lib32/sysroot/usr/lib
	ln -s /usr/lib32 $PKG/usr/lib32/sysroot/usr/lib32
	ln -s /usr/lib32 $PKG/usr/lib32/sysroot/lib
}
"""),
)
