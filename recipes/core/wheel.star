# wheel, translated from Platinum Linux's ports/core/wheel/Pkgfile.

package(
    name = "wheel",
    version = "0.48.0",
    description = "Python wheel format",
    homepage = "https://pypi.org/project/wheel/",
    sources = [
        fetch(
            "https://pypi.org/packages/source/w/wheel/wheel-0.48.0.tar.gz",
            sha256 = "94800765601e9171bf5d58d066e640662842bcedcbab982b2c90787a2c987322",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd wheel-$version
	pip3 wheel -w dist --no-cache-dir --no-build-isolation --no-deps $PWD
	pip3 install --no-index --find-links dist --root=$PKG --no-deps --ignore-installed wheel
}
"""),
)
