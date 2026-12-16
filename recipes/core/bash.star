# bash, translated from Platinum Linux's ports/core/bash/Pkgfile.

package(
    name = "bash",
    version = "5.3",
    description = "The Bourne-again shell",
    homepage = "https://www.gnu.org/software/bash/",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/bash/bash-5.3.tar.gz",
            sha256 = "0d5cd86965f869a26cf64f4b71be7b96f90a3ba8b3d74e27e8e9d9d5550f31ba",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd bash-$version
	./configure --prefix=/usr --without-bash-malloc --with-installed-readline \
		--docdir=/usr/share/doc/bash-$version
	make
	make DESTDIR=$PKG install
	ln -s bash $PKG/usr/bin/sh
}
"""),
)
