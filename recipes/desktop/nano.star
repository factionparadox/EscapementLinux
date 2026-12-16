# nano, translated from Platinum Linux's ports/desktop/nano/Pkgfile.

package(
    name = "nano",
    version = "9.2",
    description = "Simple text editor",
    homepage = "https://www.nano-editor.org",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/nano/nano-9.2.tar.xz",
            sha256 = "05ecb99247b782e8a5b3a25ed4101dd034b0236902f7449bc9795b717642f7e9",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd nano-$version
	./configure --prefix=/usr --sysconfdir=/etc --enable-utf8 --docdir=/usr/share/doc/nano-$version
	make
	make DESTDIR=$PKG install
}
"""),
)
