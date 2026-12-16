# mako, translated from Platinum Linux's ports/desktop/mako/Pkgfile.

package(
    name = "mako",
    version = "1.4.1",
    description = "Python templates (for Mesa)",
    homepage = "https://www.makotemplates.org",
    sources = [
        fetch(
            "https://files.pythonhosted.org/packages/source/M/Mako/mako-1.4.1.tar.gz",
            sha256 = "d7904710b662996425a21627710c4777c45053146942cf8a7aebf757c92b8c27",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd mako-$version
	pip3 wheel -w dist --no-build-isolation --no-deps --no-cache-dir $PWD
	pip3 install --no-index --find-links dist --root=$PKG --no-deps --ignore-installed Mako
}
"""),
)
