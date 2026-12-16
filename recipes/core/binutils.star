# binutils, translated from Platinum Linux's ports/core/binutils/Pkgfile.

package(
    name = "binutils",
    version = "2.47",
    description = "The linker, assembler and other tools for object files",
    homepage = "https://www.gnu.org/software/binutils/",
    sources = [
        fetch(
            "https://sourceware.org/pub/binutils/releases/binutils-2.47.tar.xz",
            sha256 = "154ab23b60070e8f27013c22977f1129425d67d1e8acd6e13010e617811e4cff",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd binutils-$version
	mkdir build && cd build
	../configure --prefix=/usr --sysconfdir=/etc --enable-ld=default \
		--enable-plugins --enable-shared --disable-werror --enable-64-bit-bfd \
		--enable-new-dtags --with-system-zlib --with-lib-path=/usr/lib \
		--enable-default-hash-style=gnu --enable-gprofng=no
	make tooldir=/usr
	make tooldir=/usr DESTDIR=$PKG install
	rm -rf $PKG/usr/lib/lib{bfd,ctf,ctf-nobfd,gprofng,opcodes,sframe}.a $PKG/usr/share/doc/gprofng
}
"""),
)
