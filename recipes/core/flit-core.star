# flit-core, translated from Platinum Linux's ports/core/flit-core/Pkgfile.

package(
    name = "flit-core",
    version = "4.0.2",
    description = "Python packaging back end",
    homepage = "https://pypi.org/project/flit-core/",
    sources = [
        fetch(
            "https://pypi.org/packages/source/f/flit-core/flit_core-4.0.2.tar.gz",
            sha256 = "b6929defd93884b584d7c87829e0e7b5c26ed6be17b0b873979019314aa841c8",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd flit_core-$version
	pip3 wheel -w dist --no-cache-dir --no-build-isolation --no-deps $PWD
	pip3 install --no-index --find-links dist --root=$PKG --no-deps --ignore-installed flit_core
}
"""),
)
