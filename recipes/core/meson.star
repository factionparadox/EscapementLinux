# meson, translated from Platinum Linux's ports/core/meson/Pkgfile.

package(
    name = "meson",
    version = "1.12.0",
    description = "The Meson build system",
    homepage = "https://mesonbuild.com",
    sources = [
        fetch(
            "https://github.com/mesonbuild/meson/releases/download/1.12.0/meson-1.12.0.tar.gz",
            sha256 = "88afe0c20e52030218924ac37d0c81c59b4b5f3ae3752c8c6d7470c7d365886c",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd meson-$version
	pip3 wheel -w dist --no-cache-dir --no-build-isolation --no-deps $PWD
	pip3 install --no-index --find-links dist --root=$PKG --no-deps --ignore-installed meson
	install -Dm644 data/shell-completions/bash/meson $PKG/usr/share/bash-completion/completions/meson
}
"""),
)
