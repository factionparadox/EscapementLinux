# python-proton-core, from the AUR: https://aur.archlinux.org/packages/python-proton-core
#
# edited by hand
# Written by hand rather than by tools/aur2star, which can't take its
# source from git; the PKGBUILD is the AUR's, unchanged, and the source is
# pinned to the commit its tag named when this was written.

package(
    name = "python-proton-core",
    version = "0.4.0-2",
    description = "The proton-core component contains core logic used by the other Proton components.",
    homepage = "https://github.com/ProtonVPN/python-proton-core",
    sources = [git("https://github.com/ProtonVPN/python-proton-core.git", ref = "v0.4.0", commit = "e87d1e3b5fc70883adc02ef2e2d9b0eb360b83ba")],
    deps = ["base", "base-devel", "python-setuptools", "python", "python-requests", "python-bcrypt", "python-gnupg", "python-pyopenssl", "python-aiohttp"],
    needs = ["python", "python-requests", "python-bcrypt", "python-gnupg", "python-pyopenssl", "python-aiohttp"],
    build = pkgbuild(r"""
# Maintainer: Ali Molaei <ali dot molaei at protonmail dot com>

pkgname=python-proton-core
pkgver=0.4.0
pkgrel=2
pkgdesc="The proton-core component contains core logic used by the other Proton components."
arch=("any")
url="https://github.com/ProtonVPN/python-proton-core"
license=("GPL3")
groups=("ProtonVPN")
makedepends=("git" "python-setuptools")
source=("git+https://github.com/ProtonVPN/${pkgname}.git#tag=v${pkgver}")
sha256sums=('SKIP')

build() {
	cd "$pkgname"
    python setup.py build
}

package() {
	cd "$pkgname"
	python setup.py install --root="$pkgdir" --optimize=1
}
"""),
)
