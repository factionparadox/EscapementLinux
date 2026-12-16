# pcre2, translated from Platinum Linux's ports/core/pcre2/Pkgfile.

package(
    name = "pcre2",
    version = "10.47",
    description = "Perl-compatible regular expressions",
    homepage = "https://github.com/PCRE2Project/pcre2",
    sources = [
        fetch(
            "https://github.com/PCRE2Project/pcre2/releases/download/pcre2-10.47/pcre2-10.47.tar.bz2",
            sha256 = "47fe8c99461250d42f89e6e8fdaeba9da057855d06eb7fc08d9ca03fd08d7bc7",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd pcre2-$version
	./configure --prefix=/usr --docdir=/usr/share/doc/pcre2-$version \
		--enable-unicode --enable-jit --enable-pcre2-16 --enable-pcre2-32 \
		--enable-pcre2grep-libz --enable-pcre2grep-libbz2 \
		--enable-pcre2test-libreadline --disable-static
	make
	make DESTDIR=$PKG install
}
"""),
)
