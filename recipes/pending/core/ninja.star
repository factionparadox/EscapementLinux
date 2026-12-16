# ninja, translated from Platinum Linux's ports/core/ninja/Pkgfile.
# PENDING: couldn't download https://github.com/ninja-build/ninja/archive/v1.13.2/ninja-1.13.2.tar.gz (HTTP 403)

package(
    name = "ninja",
    version = "1.13.2",
    description = "Small, fast build system",
    homepage = "https://ninja-build.org",
    sources = [
        fetch(
            "https://github.com/ninja-build/ninja/archive/v1.13.2/ninja-1.13.2.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd ninja-$version
	sed -i '/int Guess/a \
	  int   j = 0;\
	  char* jobs = getenv( "NINJAJOBS" );\
	  if ( jobs != NULL ) j = atoi( jobs );\
	  if ( j > 0 ) return j;\
	' src/ninja.cc
	python3 configure.py --bootstrap --verbose
	install -Dm755 ninja $PKG/usr/bin/ninja
	install -Dm644 misc/bash-completion $PKG/usr/share/bash-completion/completions/ninja
}
"""),
)
