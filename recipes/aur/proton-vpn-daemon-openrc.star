# proton-vpn-daemon-openrc, from the AUR: https://aur.archlinux.org/packages/proton-vpn-daemon-openrc
#
# Written by tools/aur2star (go run ./tools/aur2star); the PKGBUILD is
# the AUR's, unchanged. Add the line "# edited by hand" to keep your own
# changes when aur2star runs again.
#
# Needs recipes written alongside this one (from the AUR or Arch): python-dbus-fast, python-proton-vpn-api-core
#
# Left out, as Escapement has its own init: openrc

package(
    name = "proton-vpn-daemon-openrc",
    version = "0.13.5-1",
    description = "Proton VPN Daemon (OpenRC init script, no systemd)",
    homepage = "https://github.com/ProtonVPN/proton-vpn-daemon",
    sources = [
        git(
            "https://github.com/ProtonVPN/proton-vpn-daemon.git",
            ref = "v0.13.5",
            commit = "b424d3b433e651eaa8c15ab4f52c7b12201e323c",
            name = "proton-vpn-daemon-0.13.5",
        ),
    ],
    deps = [
        "base",
        "base-devel",
        "dbus",
        "python",
        "python-bcc",
        "python-dbus-fast",
        "python-packaging",
        "python-proton-vpn-api-core",
        "python-psutil",
        "python-setuptools",
        "wireguard-tools",
    ],
    needs = [
        "dbus",
        "python",
        "python-bcc",
        "python-dbus-fast",
        "python-packaging",
        "python-proton-vpn-api-core",
        "python-psutil",
        "wireguard-tools",
    ],
    build = pkgbuild(
        r"""
# Maintainer: gluttony3 <kaminskijbogdan39 at gmail dot com>
pkgname=proton-vpn-daemon-openrc
pkgver=0.13.5
pkgrel=1
pkgdesc="Proton VPN Daemon (OpenRC init script, no systemd)"
arch=('x86_64')
url="https://github.com/ProtonVPN/proton-vpn-daemon"
license=('GPL-3.0-only')
depends=(
  'python'
  'dbus'
  'python-bcc'
  'python-dbus-fast'
  'python-psutil'
  'python-packaging'
  'wireguard-tools'
  'python-proton-vpn-api-core'
  'openrc'
)
makedepends=('python-setuptools')
provides=('proton-vpn-daemon')
conflicts=('proton-vpn-daemon')
install=proton-vpn-daemon-openrc.install
source=("$pkgname-$pkgver.tar.gz::https://github.com/ProtonVPN/proton-vpn-daemon/archive/refs/tags/v${pkgver}.tar.gz")
sha256sums=('SKIP')

build() {
  cd "$srcdir/proton-vpn-daemon-$pkgver"
  python setup.py build
}

package() {
  cd "$srcdir/proton-vpn-daemon-$pkgver"
  python setup.py install --root="$pkgdir" --prefix=/usr --optimize=1 --skip-build

  install -Dm644 rpmbuild/SOURCES/dbus.conf \
    "$pkgdir/etc/dbus-1/system.d/me.proton.vpn.split_tunneling.conf"

  install -Dm644 rpmbuild/SOURCES/dbus.service \
    "$pkgdir/etc/dbus-1/system-services/me.proton.vpn.split_tunneling.service"

  install -Dm755 rpmbuild/SOURCES/proton-vpn-daemon.initd \
    "$pkgdir/etc/init.d/proton-vpn-daemon"
}
""",
    ),
)
