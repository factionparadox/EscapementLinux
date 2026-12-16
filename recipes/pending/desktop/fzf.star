# fzf, translated from Platinum Linux's ports/desktop/fzf/Pkgfile.
# PENDING: couldn't download https://github.com/junegunn/fzf/archive/v0.75.0/fzf-0.75.0.tar.gz (HTTP 403)

package(
    name = "fzf",
    version = "0.75.0",
    description = "Fuzzy finder for the terminal (ani-cli's menu)",
    homepage = "https://github.com/junegunn/fzf",
    sources = [
        fetch(
            "https://github.com/junegunn/fzf/archive/v0.75.0/fzf-0.75.0.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
        ),
    ],
    deps = ["go", "git"],
    build = pkgfile(r"""
build() {
	cd fzf-$version
	# fzf's Go modules are fetched from their authors while it compiles
	export GOPATH=$SRC/gopath GOCACHE=$SRC/cache CGO_ENABLED=0
	go build -trimpath -modcacherw -o fzf \
		-ldflags "-s -w -X main.version=$version -X main.revision=platinum"
	install -Dm755 fzf $PKG/usr/bin/fzf
	install -Dm755 bin/fzf-tmux $PKG/usr/bin/fzf-tmux
	install -Dm644 man/man1/fzf.1 $PKG/usr/share/man/man1/fzf.1
	install -Dm644 man/man1/fzf-tmux.1 $PKG/usr/share/man/man1/fzf-tmux.1
	install -d $PKG/usr/share/fzf
	cp shell/common.sh shell/key-bindings.* shell/completion.* $PKG/usr/share/fzf/
	install -Dm644 LICENSE $PKG/usr/share/licenses/fzf/LICENSE
}
"""),
)
