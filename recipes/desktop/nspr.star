# nspr, translated from Platinum Linux's ports/desktop/nspr/Pkgfile.

package(
    name = "nspr",
    version = "4.41",
    description = "NSPR, Mozilla's portable runtime, which NSS needs",
    homepage = "https://firefox-source-docs.mozilla.org/nspr/",
    sources = [
        fetch(
            "https://archive.mozilla.org/pub/nspr/releases/v4.41/src/nspr-4.41.tar.gz",
            sha256 = "c562b8ddfe93704b7dc077be013f01448fdc6c124b1821c0f10471a71cb2e9e6",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd nspr-$version/nspr
	# no compat scripts, no static libraries (as BLFS)
	sed -i '/^RELEASE/s|^|#|' pr/src/misc/Makefile.in
	sed -i 's|$(LIBRARY) ||' config/rules.mk
	./configure --prefix=/usr --with-mozilla --with-pthreads --enable-64bit
	make
	make DESTDIR=$PKG install
}
"""),
)
