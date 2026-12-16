# gmp, translated from Platinum Linux's ports/core/gmp/Pkgfile.

package(
    name = "gmp",
    version = "6.3.0",
    description = "Arbitrary-precision arithmetic",
    homepage = "https://gmplib.org",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/gmp/gmp-6.3.0.tar.xz",
            sha256 = "a3c2b80201b89e68616f4ad30bc66aee4927c3ce50e33929ca819d5c43538898",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd gmp-$version
	sed -i '/long long t1;/,+1s/()/(...)/' configure
	# gmp otherwise tunes itself for the computer doing the build
	./configure --prefix=/usr --enable-cxx --disable-static \
		--docdir=/usr/share/doc/gmp-$version --host=x86_64-pc-linux-gnu
	make
	make DESTDIR=$PKG install
}
"""),
)
