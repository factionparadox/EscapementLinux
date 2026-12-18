# python-proton-vpn-network-manager, from the AUR: https://aur.archlinux.org/packages/python-proton-vpn-network-manager
#
# edited by hand
# Written by hand rather than by tools/aur2star, which can't take its
# source from git; the PKGBUILD is the AUR's, unchanged, and the source is
# pinned to the commit its tag named when this was written.

package(
    name = "python-proton-vpn-network-manager",
    version = "0.10.1-2",
    description = "The proton-vpn-network-manager component provides the necessary functionality for other components to interact with NetworkManager.",
    homepage = "https://github.com/ProtonVPN/python-proton-vpn-network-manager",
    sources = [git("https://github.com/ProtonVPN/python-proton-vpn-network-manager.git", ref = "v0.10.1", commit = "c4a8f809f1ebbf07a5109b3c554b1cd9465835e5")],
    deps = ["base", "base-devel", "python-setuptools", "python", "python-proton-core", "python-proton-vpn-api-core", "python-gobject", "python-cairo", "python-packaging", "networkmanager", "networkmanager-openvpn"],
    needs = ["python", "python-proton-core", "python-proton-vpn-api-core", "python-gobject", "python-cairo", "python-packaging", "networkmanager", "networkmanager-openvpn"],
    build = pkgbuild(r"""
# Maintainer: Ali Molaei <ali dot molaei at protonmail dot com>

pkgname=python-proton-vpn-network-manager
pkgver=0.10.1
pkgrel=2
pkgdesc="The proton-vpn-network-manager component provides the necessary functionality for other components to interact with NetworkManager."
arch=("any")
url="https://github.com/ProtonVPN/python-proton-vpn-network-manager"
license=("GPL3")
groups=("ProtonVPN")
optdepends=("network-manager-applet: password prompt on Gnome and other GTK DEs"
			"plasma-nm: password prompt on KDE Plasma")
makedepends=("git" "python-setuptools")
source=("git+https://github.com/ProtonVPN/${pkgname}.git#tag=v${pkgver}")
sha256sums=('SKIP')
depends=('networkmanager-openvpn')
conflicts=("python-protonvpn-nm-lib"
	   "python-proton-vpn-killswitch-network-manager"
	   "python-proton-vpn-killswitch-network-manager-wireguard" 
	   "python-proton-vpn-network-manager-wireguard"
	   "python-proton-vpn-network-manager-openvpn")

replaces=("python-proton-vpn-killswitch-network-manager"
	  "python-proton-vpn-killswitch-network-manager-wireguard"
	  "python-proton-vpn-network-manager-wireguard"
	  "python-proton-vpn-network-manager-openvpn")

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
