# proton-vpn-gtk-app, from the AUR: https://aur.archlinux.org/packages/proton-vpn-gtk-app
#
# edited by hand
# Written by hand rather than by tools/aur2star, which can't take its
# source from git; the PKGBUILD is the AUR's, unchanged, and the source is
# pinned to the commit its tag named when this was written.
# The PKGBUILD's webkit2gtk is left out (this version doesn't use WebKit),
# dbus-python is Artix's python-dbus, and the tray icon's
# libappindicator-gtk3 (optional there) is in.

package(
    name = "proton-vpn-gtk-app",
    version = "4.8.1-2",
    description = "ProtonVPN GTK app, Maintained by Community",
    homepage = "https://github.com/ProtonVPN/proton-vpn-gtk-app",
    sources = [git("https://github.com/ProtonVPN/proton-vpn-gtk-app.git", ref = "v4.8.1", commit = "757819a7626e8d88f783accebbd0273ee7ca359a")],
    deps = ["base", "base-devel", "python-setuptools", "python", "python-proton-core", "python-proton-vpn-api-core", "python-proton-keyring-linux", "python-proton-vpn-network-manager", "python-aiohttp", "python-bcrypt", "python-cairo", "python-distro", "python-gnupg", "python-gobject", "python-jinja", "python-requests", "python-packaging", "python-pynacl", "python-pyopenssl", "python-sentry_sdk", "python-dbus", "gtk3", "libappindicator-gtk3"],
    needs = ["python", "python-proton-core", "python-proton-vpn-api-core", "python-proton-keyring-linux", "python-proton-vpn-network-manager", "python-aiohttp", "python-bcrypt", "python-cairo", "python-distro", "python-gnupg", "python-gobject", "python-jinja", "python-requests", "python-packaging", "python-pynacl", "python-pyopenssl", "python-sentry_sdk", "python-dbus", "gtk3", "libappindicator-gtk3"],
    build = pkgbuild(r"""
# Maintainer: Ali Molaei <ali dot molaei at protonmail dot com>

pkgname=proton-vpn-gtk-app
pkgver=4.8.1
pkgrel=2
pkgdesc="ProtonVPN GTK app, Maintained by Community"
arch=("any")
url="https://github.com/ProtonVPN/proton-vpn-gtk-app"
license=("GPL3")
groups=("ProtonVPN")
depends=("python-proton-core"
		"python-proton-vpn-api-core"
		"python-proton-keyring-linux"
		"python-proton-vpn-network-manager"
		"python-aiohttp"
		"python-bcrypt"
		"python-cairo"
		"python-distro"
		"python-gnupg"
		"python-gobject"
		"python-jinja"
		"python-requests"
		"python-packaging"
		"python-pynacl"
		"python-pyopenssl"
		"python-sentry_sdk"
		"webkit2gtk"
		"dbus-python"
		"gtk3")
optdepends=("libappindicator-gtk3" "python-proton-vpn-local-agent")
makedepends=("git" "python-setuptools")
source=("git+https://github.com/ProtonVPN/proton-vpn-gtk-app.git#tag=v${pkgver}")

sha256sums=('SKIP')

conflicts=('protonvpn-gui' 'python-proton-client')

build() {
	cd "$pkgname"
	python setup.py build
}

package() {
	cd "$pkgname"
	install -d -m755 "${pkgdir}/usr/share/applications"
	install -d -m755 "${pkgdir}/usr/share/icons/hicolor/scalable/apps/"

	cp ./rpmbuild/SOURCES/protonvpn-app.desktop "${pkgdir}/usr/share/applications/protonvpn.desktop"
	cp ./rpmbuild/SOURCES/proton-vpn-logo.svg "${pkgdir}/usr/share/icons/hicolor/scalable/apps/"
	
	python setup.py install --root="$pkgdir" --optimize=1
}
"""),
)
