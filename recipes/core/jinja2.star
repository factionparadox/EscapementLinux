# jinja2, translated from Platinum Linux's ports/core/jinja2/Pkgfile.

package(
    name = "jinja2",
    version = "3.1.6",
    description = "Python templates (for udev's build)",
    homepage = "https://pypi.org/project/Jinja2/",
    sources = [
        fetch(
            "https://pypi.org/packages/source/J/Jinja2/jinja2-3.1.6.tar.gz",
            sha256 = "0137fb05990d35f1275a587e9aee6d56da821fc83491a0fb838183be43f66d6d",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd jinja2-$version
	pip3 wheel -w dist --no-cache-dir --no-build-isolation --no-deps $PWD
	pip3 install --no-index --find-links dist --root=$PKG --no-deps --ignore-installed Jinja2
}
"""),
)
