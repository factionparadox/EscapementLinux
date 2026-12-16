# btrfs-progs, translated from Platinum Linux's ports/desktop/btrfs-progs/Pkgfile.

package(
    name = "btrfs-progs",
    version = "7.1",
    description = "Btrfs file system tools",
    homepage = "https://btrfs.readthedocs.io",
    sources = [
        fetch(
            "https://www.kernel.org/pub/linux/kernel/people/kdave/btrfs-progs/btrfs-progs-v7.1.tar.xz",
            sha256 = "d1f55cc2971398c9142eaa79d203e63d586a3b4b867f956664a1d68322cd4e34",
        ),
    ],
    deps = ["lzo"],
    build = pkgfile(r"""
build() {
	cd btrfs-progs-v$version
	./configure --prefix=/usr --disable-static --disable-documentation
	make
	make DESTDIR=$PKG install
}
"""),
)
