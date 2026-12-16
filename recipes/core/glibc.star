# glibc, translated from Platinum Linux's ports/core/glibc/Pkgfile.

package(
    name = "glibc",
    version = "2.44",
    description = "The GNU C library, time zones and the locales Platinum uses",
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
            "https://www.iana.org/time-zones/repository/releases/tzdata2026c.tar.gz",
            sha256 = "e4a178a4477f3d0ea77cc31828ff72aa38feff8d61aa13e7e99e142e9d902be4",
        ),
    ],
    flags = ["nls"],
    build = pkgfile(r"""
build() {
	cd glibc-$version
	patch -Np1 -i $SRC/glibc-fhs-1.patch
	patch -Np1 -i $SRC/glibc-2.44-upstream_fixes-1.patch
	mkdir build && cd build
	echo "rootsbindir=/usr/sbin" > configparms
	# glibc picks its own optimisation; x86-64-v3 stays
	CFLAGS="-O2 -march=x86-64-v3 -mtune=pantherlake -pipe" CXXFLAGS="$CFLAGS" \
	../configure --prefix=/usr --disable-werror --disable-nscd \
		libc_cv_slibdir=/usr/lib --enable-stack-protector=strong \
		--enable-kernel=5.10
	make
	touch /etc/ld.so.conf
	sed '/test-installation/s@$(PERL)@echo not running@' -i ../Makefile
	make DESTDIR=$PKG install
	sed '/RTLDLIST=/s@/usr@@g' -i $PKG/usr/bin/ldd
	# gcc's own copies of these headers (from the temporary tools)
	DIR=$(dirname $(gcc -print-libgcc-file-name))
	[ -e $DIR/include/limits.h ]    || mv $DIR/include{-fixed,}/limits.h
	[ -e $DIR/include/syslimits.h ] || mv $DIR/include{-fixed,}/syslimits.h
	rm -rf $DIR/include-fixed/*
	# the locales Platinum uses
	mkdir -p $PKG/usr/lib/locale
	for l in C.UTF-8:C en_GB.UTF-8:en_GB en_US.UTF-8:en_US; do
		I18NPATH=$PKG/usr/share/i18n localedef --prefix=$PKG -i ${l#*:} -f UTF-8 ${l%%:*}
	done
	install -d $PKG/etc/ld.so.conf.d
	cat > $PKG/etc/nsswitch.conf <<-"EOF"
		# /etc/nsswitch.conf
		passwd: files
		group: files
		shadow: files
		hosts: files dns
		networks: files
		protocols: files
		services: files
		ethers: files
		rpc: files
	EOF
	cat > $PKG/etc/ld.so.conf <<-"EOF"
		# /etc/ld.so.conf
		/usr/local/lib
		/opt/lib
		include /etc/ld.so.conf.d/*.conf
	EOF
	# time zones
	# (the tzdata tarball unpacks straight into $SRC)
	cd $SRC
	ZONEINFO=$PKG/usr/share/zoneinfo
	mkdir -p $ZONEINFO/{posix,right}
	for tz in etcetera southamerica northamerica europe africa antarctica asia australasia backward; do
		zic -L /dev/null   -d $ZONEINFO       ${tz}
		zic -L /dev/null   -d $ZONEINFO/posix ${tz}
		zic -L leapseconds -d $ZONEINFO/right ${tz}
	done
	cp zone.tab zone1970.tab iso3166.tab $ZONEINFO
	zic -d $ZONEINFO -p America/New_York
}
"""),
)
