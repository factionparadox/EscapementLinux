# bzip2, translated from Platinum Linux's ports/core/bzip2/Pkgfile.

package(
    name = "bzip2",
    version = "1.0.8",
    description = "bzip2 compression",
    homepage = "https://sourceware.org/bzip2/",
    sources = [
        fetch(
            "https://www.sourceware.org/pub/bzip2/bzip2-1.0.8.tar.gz",
            sha256 = "ab5a03176ee106d3f0fa90e381da478ddae405918153cca248e682cd0c4a2269",
        ),
        fetch(
            "https://www.linuxfromscratch.org/patches/lfs/13.1/bzip2-1.0.8-install_docs-1.patch",
            sha256 = "35e3bbd9642af51fef2a8a83afba040d272da42d7e3a251d8e43255a7b496702",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd bzip2-$version
	patch -Np1 -i $SRC/bzip2-1.0.8-install_docs-1.patch
	sed -i 's@\(ln -s -f \)$(PREFIX)/bin/@\1@' Makefile
	sed -i "s@(PREFIX)/man@(PREFIX)/share/man@g" Makefile
	make -f Makefile-libbz2_so CFLAGS="$CFLAGS -fPIC -D_FILE_OFFSET_BITS=64"
	make clean
	make CFLAGS="$CFLAGS -D_FILE_OFFSET_BITS=64"
	make PREFIX=$PKG/usr install
	cp -a libbz2.so.* $PKG/usr/lib
	ln -sf libbz2.so.1.0.8 $PKG/usr/lib/libbz2.so
	ln -sf libbz2.so.1.0.8 $PKG/usr/lib/libbz2.so.1
	cp bzip2-shared $PKG/usr/bin/bzip2
	for i in bzcat bunzip2; do ln -sf bzip2 $PKG/usr/bin/$i; done
	rm -f $PKG/usr/lib/libbz2.a
}
"""),
)
