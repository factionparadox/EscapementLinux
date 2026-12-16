# setuptools, translated from Platinum Linux's ports/core/setuptools/Pkgfile.

package(
    name = "setuptools",
    version = "84.0.0",
    description = "Python setuptools",
    homepage = "https://pypi.org/project/setuptools/",
    sources = [
        fetch(
            "https://pypi.org/packages/source/s/setuptools/setuptools-84.0.0.tar.gz",
            sha256 = "f4695c21257f0d9b537ec2692c941d02ee143b7cc1276941349a546573b2ef73",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd setuptools-$version
	pip3 wheel -w dist --no-cache-dir --no-build-isolation --no-deps $PWD
	pip3 install --no-index --find-links dist --root=$PKG --no-deps --ignore-installed setuptools
}
"""),
)
