# fonts-platinum, translated from Platinum Linux's ports/platinum/fonts-platinum/Pkgfile.
# PENDING: couldn't download https://github.com/mozilla/Fira/archive/4.202/Fira-4.202.tar.gz (HTTP 403)

package(
    name = "fonts-platinum",
    version = "1.0",
    description = "Platinum's fonts: ChicagoFLF (the Mac OS 9 system font look, public domain) and Fira Mono (the terminal)",
    homepage = "https://fontlibrary.org/en/font/chicagoflf",
    sources = [
        fetch(
            "https://fontlibrary.org/assets/downloads/chicagoflf/a2e4a3d14e40fa7076a0a1bc06f3de43/chicagoflf.zip",
            sha256 = "a5c1ff8aeb06505c77e6286fb63b6350494a9b030b688c212322d331d9d2278f",
        ),
        fetch(
            "https://github.com/mozilla/Fira/archive/4.202/Fira-4.202.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
        ),
    ],
    deps = ["fontconfig"],
    build = pkgfile(r"""
build() {
	install -d $PKG/usr/share/fonts/TTF
	find . -iname 'chicago*.ttf' -exec install -m644 {} $PKG/usr/share/fonts/TTF/ \;
	install -m644 Fira-4.202/ttf/FiraMono-*.ttf $PKG/usr/share/fonts/TTF/
}
"""),
)
