# texinfo, translated from Platinum Linux's ports/core/texinfo/Pkgfile.

package(
    name = "texinfo",
    version = "7.3",
    description = "GNU documentation tools (makeinfo, info)",
    homepage = "https://www.gnu.org/software/texinfo/",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/texinfo/texinfo-7.3.tar.xz",
            sha256 = "51f74eb0f51cfa9873b85264dfdd5d46e8957ec95b88f0fb762f63d9e164c72e",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd texinfo-$version
	./configure --prefix=/usr
	make
	make DESTDIR=$PKG install
}
"""),
)
