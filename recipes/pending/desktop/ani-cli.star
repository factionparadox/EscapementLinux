# ani-cli, translated from Platinum Linux's ports/desktop/ani-cli/Pkgfile.
# PENDING: couldn't download https://github.com/pystardust/ani-cli/archive/v5.2/ani-cli-5.2.tar.gz (HTTP 403)

package(
    name = "ani-cli",
    version = "5.2",
    description = "Search for anime and watch it in mpv, from the terminal",
    homepage = "https://github.com/pystardust/ani-cli",
    sources = [
        fetch(
            "https://github.com/pystardust/ani-cli/archive/v5.2/ani-cli-5.2.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
        ),
    ],
    deps = ["fzf", "mpv", "curl", "ffmpeg"],
    build = pkgfile(r"""
build() {
	cd ani-cli-$version
	install -Dm755 ani-cli $PKG/usr/bin/ani-cli
	install -Dm644 ani-cli.1 $PKG/usr/share/man/man1/ani-cli.1
	install -Dm644 LICENSE $PKG/usr/share/licenses/ani-cli/LICENSE
}
"""),
)
