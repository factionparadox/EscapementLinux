# python, translated from Platinum Linux's ports/core/python/Pkgfile.

package(
    name = "python",
    version = "3.14.7",
    release = 2,
    description = "Python 3",
    homepage = "https://www.python.org",
    sources = [
        fetch(
            "https://www.python.org/ftp/python/3.14.7/Python-3.14.7.tar.xz",
            sha256 = "3b48dac8fb59f62eaa67ac83c1eb12bda1b7a08406dd286e252c11a66be27f81",
        ),
        fetch(
            "https://www.linuxfromscratch.org/patches/lfs/13.1/Python-3.14.7-openssl_4-1.patch",
            sha256 = "707a0c457192ac2f3b5b8a51481bc5ebd12db22d57c1dbe0256138ee6e070792",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd Python-$version
	patch -Np1 -i $SRC/Python-3.14.7-openssl_4-1.patch
	./configure --prefix=/usr --enable-shared --with-system-expat \
		--enable-optimizations --without-static-libpython
	make
	make DESTDIR=$PKG install
	install -d $PKG/etc
	cat > $PKG/etc/pip.conf <<-EOF
		[global]
		root-user-action = ignore
		disable-pip-version-check = true
	EOF
	ln -sf python3 $PKG/usr/bin/python
	# Python's own test suite: 160 MB nothing runs
	rm -rf $PKG/usr/lib/python3.*/test $PKG/usr/lib/python3.*/idlelib/idle_test
}
"""),
)
