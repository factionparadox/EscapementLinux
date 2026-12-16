# libelf, translated from Platinum Linux's ports/core/libelf/Pkgfile.

package(
    name = "libelf",
    version = "0.195",
    description = "ELF object file access (from elfutils)",
    homepage = "https://sourceware.org/elfutils/",
    sources = [
        fetch(
            "https://sourceware.org/ftp/elfutils/0.195/elfutils-0.195.tar.bz2",
            sha256 = "37629fdf7f1f3dc2818e138fca2b8094177d6c2d0f701d3bb650a561218dc026",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd elfutils-$version
	./configure --prefix=/usr --disable-debuginfod --enable-libdebuginfod=dummy
	make -C lib
	make -C libelf
	make -C libelf DESTDIR=$PKG install
	install -Dm644 config/libelf.pc $PKG/usr/lib/pkgconfig/libelf.pc
	rm -f $PKG/usr/lib/libelf.a
}
"""),
)
