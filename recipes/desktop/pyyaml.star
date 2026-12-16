# pyyaml, translated from Platinum Linux's ports/desktop/pyyaml/Pkgfile.

package(
    name = "pyyaml",
    version = "6.0.3",
    description = "Python YAML (for Mesa)",
    homepage = "https://pyyaml.org",
    sources = [
        fetch(
            "https://files.pythonhosted.org/packages/source/P/PyYAML/pyyaml-6.0.3.tar.gz",
            sha256 = "d76623373421df22fb4cf8817020cbb7ef15c725b9d5e45f17e189bfc384190f",
        ),
    ],
    deps = ["libyaml"],
    build = pkgfile(r"""
build() {
	cd pyyaml-$version
	pip3 wheel -w dist --no-build-isolation --no-deps --no-cache-dir $PWD
	pip3 install --no-index --find-links dist --root=$PKG --no-deps --ignore-installed PyYAML
}
"""),
)
