# lib32-glibc, translated from Platinum Linux's ports/lib32/lib32-glibc/Pkgfile.

package(
    name = "lib32-glibc",
    version = "2.44",
    description = "The C library for 32-bit programs, in /usr/lib32 (for Steam)",
    homepage = "https://www.gnu.org/software/libc/",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/glibc/glibc-2.44.tar.xz",
            sha256 = "37f600f2bef3c5e8300147059568b2a2e40a7ad6ccc65ce942556d49429cc667",
        ),
        fetch(
            "https://www.linuxfromscratch.org/patches/lfs/13.1/glibc-fhs-1.patch",
            sha256 = "643552db030e2f2d7ffde4f558e0f5f83d3fabf34a2e0e56ebdb49750ac27b0d",
        ),
        fetch(
            "https://www.linuxfromscratch.org/patches/lfs/13.1/glibc-2.44-upstream_fixes-1.patch",
            sha256 = "500567ff0a22e295bfe3b55e9b397796f71a19f01e1ff7fb29c9189482ee1809",
        ),
        fetch(
            "https://ftpmirror.gnu.org/gcc/gcc-16.2.0/gcc-16.2.0.tar.xz",
            sha256 = "e6738e29597f733270731aa90600f37ffdc045079dfc27ec7e8192cc81085c3e",
        ),
    ],
    deps = ["lib32-binutils"],
    flags = ["nls"],
    build = pkgfile(r"""
_gcc=16.2.0
# the 64-bit recipe's sources, less the time zones; plus gcc, for a
# throwaway 32-bit C compiler that compiles glibc and is then thrown away

build() {
	T=$SRC/tools
	export PATH=$T/bin:$PATH
	mkdir gcc-build && cd gcc-build
	CFLAGS="-O2 -pipe" CXXFLAGS="-O2 -pipe" \
	../gcc-$_gcc/configure --prefix=$T --target=i686-pc-linux-gnu \
		--with-sysroot=/usr/lib32/sysroot \
		--with-as=/usr/bin/i686-pc-linux-gnu-as --with-ld=/usr/bin/i686-pc-linux-gnu-ld \
		--with-newlib --without-headers --enable-languages=c \
		--disable-nls --disable-shared --disable-multilib --disable-threads \
		--disable-libatomic --disable-libgomp --disable-libquadmath --disable-libssp \
		--disable-libvtv --disable-libstdcxx --disable-libsanitizer --disable-fixincludes \
		--enable-default-pie --enable-default-ssp --with-arch=i686 --with-tune=generic
	make all-gcc all-target-libgcc
	make install-gcc install-target-libgcc

	cd $SRC/glibc-$version
	patch -Np1 -i $SRC/glibc-fhs-1.patch
	patch -Np1 -i $SRC/glibc-$version-upstream_fixes-1.patch
	mkdir build && cd build
	# locales are shared with the 64-bit glibc (the archive is the same)
	printf '%s\n' rootsbindir=/usr/sbin slibdir=/usr/lib32 rtlddir=/usr/lib32 \
		complocaledir=/usr/lib/locale > configparms
	CC=i686-pc-linux-gnu-gcc CXX=false CFLAGS="-O2 -march=i686 -mtune=generic -pipe" \
	../configure --prefix=/usr --host=i686-pc-linux-gnu --build=x86_64-pc-linux-gnu \
		--libdir=/usr/lib32 --libexecdir=/usr/lib32 libc_cv_slibdir=/usr/lib32 \
		--with-headers=/usr/include --disable-werror --disable-nscd \
		--enable-stack-protector=strong --enable-kernel=5.10
	make
	sed '/test-installation/s@$(PERL)@echo not running@' -i ../Makefile
	make DESTDIR=$PKG install

	# the headers go where the 32-bit compiler looks; everything that isn't
	# a 32-bit library is the 64-bit glibc's already
	mkdir -p $PKG/usr/lib32/sysroot/usr
	mv $PKG/usr/include $PKG/usr/lib32/sysroot/usr/include
	rm -rf $PKG/etc $PKG/sbin $PKG/var $PKG/usr/bin $PKG/usr/sbin $PKG/usr/share $PKG/usr/lib
	# 32-bit programs ask for /lib/ld-linux.so.2
	install -d $PKG/usr/lib
	ln -s ../lib32/ld-linux.so.2 $PKG/usr/lib/ld-linux.so.2
	install -d $PKG/etc/ld.so.conf.d
	echo /usr/lib32 > $PKG/etc/ld.so.conf.d/lib32.conf
}
"""),
)
