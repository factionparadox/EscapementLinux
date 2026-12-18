# python-proton-vpn-api-core, from Arch Linux's extra repository: https://archlinux.org/packages/extra/x86_64/python-proton-vpn-api-core/
#
# Arch's own package, used as built (as Artix's are): Artix doesn't carry
# it and the AUR doesn't have it. Written by tools/aur2star; add the line
# "# edited by hand" to keep your own changes when it runs again.

package(
    name = "python-proton-vpn-api-core",
    version = "6.3.0-1",
    description = "The proton-vpn-core-api acts as a facade to the other Proton VPN components, exposing a uniform API to the available Proton VPN services.",
    binary = "https://geo.mirror.pkgbuild.com/extra/os/x86_64/python-proton-vpn-api-core-6.3.0-1-x86_64.pkg.tar.zst",
    mirrors = ["https://archive.archlinux.org/packages/p/python-proton-vpn-api-core/python-proton-vpn-api-core-6.3.0-1-x86_64.pkg.tar.zst"],
    sha256 = "cc6cc75d5674a69ddc3d56b7c2cb0076a326580f9446adc5a4d23895e7747ab2",
    needs = [
        "glibc",
        "libgcc",
        "libmnl",
        "libnftnl",
        "libnm",
        "networkmanager-openvpn",
        "python",
        "python-cairo",
        "python-cryptography",
        "python-dbus-fast",
        "python-distro",
        "python-fido2",
        "python-gobject",
        "python-jinja",
        "python-packaging",
        "python-proton-core",
        "python-pynacl",
        "python-sentry_sdk",
    ],
    build = pacman(),
)
