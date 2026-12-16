# cryptsetup, translated from Platinum Linux's ports/desktop/cryptsetup/Pkgfile.

package(
    name = "cryptsetup",
    version = "2.8.7",
    description = "Disk encryption (LUKS)",
    homepage = "https://gitlab.com/cryptsetup/cryptsetup",
    sources = [
        fetch(
            "https://www.kernel.org/pub/linux/utils/cryptsetup/v2.8/cryptsetup-2.8.7.tar.xz",
            sha256 = "e776f0d381e86ca61042c457069491fe8e0ac286780c7c3b1e4f9921abc961da",
        ),
    ],
    deps = ["json-c", "lvm2", "popt"],
    build = pkgfile(r"""
build() {
	cd cryptsetup-$version
	./configure --prefix=/usr --disable-ssh-token --disable-asciidoc
	make
	make DESTDIR=$PKG install
}
"""),
)
