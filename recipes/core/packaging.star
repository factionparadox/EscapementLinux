# packaging, translated from Platinum Linux's ports/core/packaging/Pkgfile.

package(
    name = "packaging",
    version = "26.3",
    description = "Python packaging utilities",
    homepage = "https://pypi.org/project/packaging/",
    sources = [
        fetch(
            "https://files.pythonhosted.org/packages/source/p/packaging/packaging-26.3.tar.gz",
            sha256 = "94edc256424af38762eb31306eed28beb9f0efc50a8837492c9d6fd6004aed79",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd packaging-$version
	pip3 wheel -w dist --no-cache-dir --no-build-isolation --no-deps $PWD
	pip3 install --no-index --find-links dist --root=$PKG --no-deps --ignore-installed packaging
}
"""),
)
