# squashfs-tools, translated from Platinum Linux's ports/desktop/squashfs-tools/Pkgfile.
# PENDING: couldn't download https://github.com/plougher/squashfs-tools/archive/refs/tags/4.7.5.tar.gz (HTTP 403)

package(
    name = "squashfs-tools",
    version = "4.7.5",
    description = "Makes and unpacks squashfs images (the live system)",
    homepage = "https://github.com/plougher/squashfs-tools",
    sources = [
        fetch(
            "https://github.com/plougher/squashfs-tools/archive/refs/tags/4.7.5.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
            name = "squashfs-tools-4.7.5.tar.gz",
        ),
    ],
    deps = ["lzo"],
    build = pkgfile(r"""
build() {
	cd squashfs-tools-$version/squashfs-tools
	make XZ_SUPPORT=1 LZ4_SUPPORT=1 ZSTD_SUPPORT=1 LZO_SUPPORT=1
	make INSTALL_PREFIX=$PKG/usr INSTALL_MANPAGES_DIR=$PKG/usr/share/man/man1 install
}
"""),
)
