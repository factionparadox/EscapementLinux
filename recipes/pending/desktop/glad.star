# glad, translated from Platinum Linux's ports/desktop/glad/Pkgfile.
# PENDING: couldn't download https://github.com/Dav1dde/glad/archive/v2.0.8/glad-2.0.8.tar.gz (HTTP 403)

package(
    name = "glad",
    version = "2.0.8",
    description = "OpenGL loader generator (for libplacebo)",
    homepage = "https://github.com/Dav1dde/glad",
    sources = [
        fetch(
            "https://github.com/Dav1dde/glad/archive/v2.0.8/glad-2.0.8.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd glad-$version
	pip3 wheel -w dist --no-build-isolation --no-deps --no-cache-dir $PWD
	pip3 install --no-index --find-links dist --root=$PKG --no-deps --ignore-installed glad2
}
"""),
)
