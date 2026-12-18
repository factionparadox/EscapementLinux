# ani-cli, from the AUR: https://aur.archlinux.org/packages/ani-cli
#
# Written by tools/aur2star (go run ./tools/aur2star); the PKGBUILD is
# the AUR's, unchanged. Add the line "# edited by hand" to keep your own
# changes when aur2star runs again.

package(
    name = "ani-cli",
    version = "5.2-1",
    description = "A cli to browse and watch anime.",
    homepage = "https://github.com/pystardust/ani-cli",
    sources = [
        fetch(
            "https://github.com/pystardust/ani-cli/archive/refs/tags/v5.2.tar.gz",
            sha256 = "af2e3102d661d2eab0606f98f3b30c9e1a63d8e38adcaf5de6d3c0b191c9bd91",
            name = "ani-cli-5.2.tar.gz",
        ),
    ],
    deps = ["base", "base-devel", "curl", "ffmpeg", "fzf", "grep", "mpv", "sed"],
    needs = ["curl", "ffmpeg", "fzf", "grep", "mpv", "sed"],
    build = pkgbuild(r"""
# Maintainer: Mark <mark at sgtxd dot de >
pkgname='ani-cli'
pkgver=5.2
pkgrel=1
pkgdesc="A cli to browse and watch anime."
arch=('any')
url="https://github.com/pystardust/ani-cli"
license=('GPL3')
depends=('grep' 'sed' 'curl' 'mpv' 'ffmpeg' 'fzf')
optdepends=('vlc: An alternative video player' 'ani-skip: For skipping anime intros' 'curl-impersonate: To bypass Cloudflare protection')
source=("${pkgname}-${pkgver}.tar.gz::https://github.com/pystardust/ani-cli/archive/refs/tags/v${pkgver}.tar.gz")
sha256sums=('af2e3102d661d2eab0606f98f3b30c9e1a63d8e38adcaf5de6d3c0b191c9bd91')
install="$pkgname.install"

package() {
	cd "$srcdir/$pkgname-$pkgver"
	install -Dm755 "./ani-cli" "$pkgdir/usr/bin/ani-cli"
	install -Dm644 "./ani-cli.1" "$pkgdir/usr/share/man/man1/ani-cli.1"
}
"""),
)
