# libxcrypt, translated from Platinum Linux's ports/core/libxcrypt/Pkgfile.

package(
    name = "libxcrypt",
    version = "4.5.2",
    description = "Password hashing",
    homepage = "https://github.com/besser82/libxcrypt",
    sources = [
        fetch(
            "https://github.com/besser82/libxcrypt/releases/download/v4.5.2/libxcrypt-4.5.2.tar.xz",
            sha256 = "71513a31c01a428bccd5367a32fd95f115d6dac50fb5b60c779d5c7942aec071",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd libxcrypt-$version
	sed -i '/strchr/s/const//' lib/crypt-{sm3,gost}-yescrypt.c
	./configure --prefix=/usr --enable-hashes=strong,glibc --enable-obsolete-api=no \
		--disable-static --disable-failure-tokens
	make
	make DESTDIR=$PKG install
	make distclean
	./configure --prefix=/usr --enable-hashes=strong,glibc --enable-obsolete-api=glibc \
		--disable-static --disable-failure-tokens
	make
	cp -a --remove-destination .libs/libcrypt.so.1* $PKG/usr/lib
}
"""),
)
