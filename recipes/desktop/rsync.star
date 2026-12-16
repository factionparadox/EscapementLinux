# rsync, translated from Platinum Linux's ports/desktop/rsync/Pkgfile.

package(
    name = "rsync",
    version = "3.5.0",
    description = "Copies files efficiently",
    homepage = "https://rsync.samba.org",
    sources = [
        fetch(
            "https://www.samba.org/ftp/rsync/src/rsync-3.5.0.tar.gz",
            sha256 = "c7ffd1ef653e99540f661e47cb00b7f9cad1ee6b972399b16f93d672656e0d33",
        ),
    ],
    deps = ["popt"],
    build = pkgfile(r"""
build() {
	cd rsync-$version
	./configure --prefix=/usr --disable-xxhash --without-included-zlib
	make
	make DESTDIR=$PKG install
}
"""),
)
