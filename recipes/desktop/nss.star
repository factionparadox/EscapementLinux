# nss, translated from Platinum Linux's ports/desktop/nss/Pkgfile.

package(
    name = "nss",
    version = "3.135",
    description = "NSS, Mozilla's security libraries; Vesktop's Electron needs them",
    homepage = "https://firefox-source-docs.mozilla.org/security/nss/",
    sources = [
        fetch(
            "https://archive.mozilla.org/pub/security/nss/releases/NSS_3_135_RTM/src/nss-3.135.tar.gz",
            sha256 = "47d7eee0f01d71180545ab3f20b55bbfafca7420ae764b2e0ef3cf5fbf93f819",
        ),
        fetch(
            "https://www.linuxfromscratch.org/patches/blfs/13.1/nss-standalone-1.patch",
            sha256 = "87bb1af0b11fd41311b9899187f6e4b3fca9940651123c7bc836ec7497d2da84",
        ),
    ],
    deps = ["nspr", "sqlite", "zlib"],
    build = pkgfile(r"""
build() {
	cd nss-$version
	patch -Np1 -i $SRC/nss-standalone-1.patch
	cd nss
	# NSS's makefiles don't build in parallel
	make -j1 BUILD_OPT=1 NSPR_INCLUDE_DIR=/usr/include/nspr USE_SYSTEM_ZLIB=1 ZLIB_LIBS=-lz \
		NSS_ENABLE_WERROR=0 NSS_USE_SYSTEM_SQLITE=1 NSS_DISABLE_GTESTS=1 USE_64=1
	cd ../dist
	install -d $PKG/usr/lib/pkgconfig $PKG/usr/include/nss $PKG/usr/bin
	install -m755 Linux*/lib/*.so $PKG/usr/lib
	install -m644 Linux*/lib/*.chk $PKG/usr/lib
	cp -RL public/nss/* private/nss/* $PKG/usr/include/nss
	install -m755 Linux*/bin/certutil Linux*/bin/nss-config Linux*/bin/pk12util $PKG/usr/bin
	install -m644 Linux*/lib/pkgconfig/nss.pc $PKG/usr/lib/pkgconfig
}
"""),
)
