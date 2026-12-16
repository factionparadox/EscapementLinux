# markupsafe, translated from Platinum Linux's ports/core/markupsafe/Pkgfile.

package(
    name = "markupsafe",
    version = "3.0.3",
    description = "Python string escaping (for Jinja2)",
    homepage = "https://pypi.org/project/MarkupSafe/",
    sources = [
        fetch(
            "https://pypi.org/packages/source/M/MarkupSafe/markupsafe-3.0.3.tar.gz",
            sha256 = "722695808f4b6457b320fdc131280796bdceb04ab50fe1795cd540799ebe1698",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd markupsafe-$version
	pip3 wheel -w dist --no-cache-dir --no-build-isolation --no-deps $PWD
	pip3 install --no-index --find-links dist --root=$PKG --no-deps --ignore-installed Markupsafe
}
"""),
)
