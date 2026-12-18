# python-proton-keyring-linux, from the AUR: https://aur.archlinux.org/packages/python-proton-keyring-linux
#
# edited by hand
# Written by hand rather than by tools/aur2star, which can't take its
# source from git; the PKGBUILD is the AUR's, unchanged, and the source is
# pinned to the commit its tag named when this was written.
# The PKGBUILD's org.freedesktop.secrets is gnome-keyring's secret store here
# (a background service D-Bus starts when asked; no GNOME desktop).

package(
    name = "python-proton-keyring-linux",
    version = "0.2.0-2",
    description = "The proton-keyring-linux component.",
    homepage = "https://github.com/ProtonVPN/python-proton-keyring-linux",
    sources = [git("https://github.com/ProtonVPN/python-proton-keyring-linux.git", ref = "v0.2.0", commit = "5ebabcc758b4b6179c85f55f32f3651fdb1c9249")],
    deps = ["base", "base-devel", "python-setuptools", "python", "python-proton-core", "python-keyring", "gnome-keyring"],
    needs = ["python", "python-proton-core", "python-keyring", "gnome-keyring"],
    build = pkgbuild(r"""
# Maintainer: Ali Molaei <ali dot molaei at protonmail dot com>

pkgname=python-proton-keyring-linux
pkgver=0.2.0
pkgrel=2
pkgdesc="The proton-keyring-linux component."
arch=("any")
url="https://github.com/ProtonVPN/python-proton-keyring-linux"
license=("GPL3")
groups=("ProtonVPN")
depends=("python-keyring" "org.freedesktop.secrets")
makedepends=("git" "python-setuptools")
optdepends=(
	'gnome-keyring: Gnome keyring support'
	'pass: pass support'
	'kwallet5: KDE keyring support'
)
source=("git+https://github.com/ProtonVPN/${pkgname}.git#tag=v${pkgver}")
sha256sums=('SKIP')
conflicts=('python-proton-keyring-linux-secretservice')
replacess=('python-proton-keyring-linux-secretservice')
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
