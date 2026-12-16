# kbd, translated from Platinum Linux's ports/core/kbd/Pkgfile.

package(
    name = "kbd",
    version = "2.10.0",
    description = "Console keyboard maps and fonts",
    homepage = "https://kbd-project.org",
    sources = [
        fetch(
            "https://www.kernel.org/pub/linux/utils/kbd/kbd-2.10.0.tar.xz",
            sha256 = "6e5ca4f8d76ee9e3a8db700b667f13e12aac9933828a64e1aaad93d26be9b479",
        ),
        fetch(
            "https://www.linuxfromscratch.org/patches/lfs/13.1/kbd-2.10.0-backspace-1.patch",
            sha256 = "8be28dcb11420624a500f2ea4fe975f771174bffee50e54ec8cd295a2dec104e",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd kbd-$version
	patch -Np1 -i $SRC/kbd-2.10.0-backspace-1.patch
	sed -i '/RESIZECONS_PROGS=/s/yes/no/' configure
	sed -i 's/resizecons.8 //' docs/man/man8/Makefile.in
	./configure --prefix=/usr --disable-vlock
	make
	make DESTDIR=$PKG install
}
"""),
)
