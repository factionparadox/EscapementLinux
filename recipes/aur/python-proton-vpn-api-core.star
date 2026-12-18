# python-proton-vpn-api-core, from the AUR: https://aur.archlinux.org/packages/python-proton-vpn-api-core
#
# edited by hand
# Written by hand rather than by tools/aur2star, which can't take its
# source from git; the PKGBUILD is the AUR's, unchanged, and the source is
# pinned to the commit its tag named when this was written.

package(
    name = "python-proton-vpn-api-core",
    version = "0.38.2-2",
    description = "The proton-vpn-core-api acts as a facade to the other Proton VPN components, exposing a uniform API to the available Proton VPN services.",
    homepage = "https://github.com/ProtonVPN/python-proton-vpn-api-core",
    sources = [git("https://github.com/ProtonVPN/python-proton-vpn-api-core.git", ref = "v0.38.2", commit = "4a0078c2a6ac6272dffa6f15911b77658792574f")],
    deps = ["base", "base-devel", "python-setuptools", "python", "python-proton-core", "python-distro", "python-sentry_sdk", "python-cryptography", "python-pynacl", "python-jinja"],
    needs = ["python", "python-proton-core", "python-distro", "python-sentry_sdk", "python-cryptography", "python-pynacl", "python-jinja"],
    build = pkgbuild(r"""
# Maintainer: Ali Molaei <ali dot molaei at protonmail dot com>

pkgname=python-proton-vpn-api-core
pkgver=0.38.2
pkgrel=2
pkgdesc="The proton-vpn-core-api acts as a facade to the other Proton VPN components, exposing a uniform API to the available Proton VPN services."
arch=("any")
url="https://github.com/ProtonVPN/python-proton-vpn-api-core"
license=("GPL3")
groups=("ProtonVPN")
makedepends=("git" "python-setuptools")
source=("git+https://github.com/ProtonVPN/${pkgname}.git#tag=v${pkgver}")
sha256sums=('SKIP')
replaces=(
	"python-proton-vpn-connection"
	"python-proton-vpn-killswitch"
	"python-proton-vpn-logger"
	"python-proton-vpn-session"
)
conflicts=(
	"python-proton-vpn-connection"
	"python-proton-vpn-killswitch"
	"python-proton-vpn-logger"
	"python-proton-vpn-session"
)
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
