# acpid, translated from Platinum Linux's ports/desktop/acpid/Pkgfile.

package(
    name = "acpid",
    version = "2.0.34",
    description = "Acts on power button, lid and AC events",
    homepage = "https://sourceforge.net/projects/acpid2/",
    sources = [
        fetch(
            "https://downloads.sourceforge.net/acpid2/acpid-2.0.34.tar.xz",
            sha256 = "2d095c8cfcbc847caec746d62cdc8d0bff1ec1bc72ef7c674c721e04da6ab333",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd acpid-$version
	./configure --prefix=/usr --docdir=/usr/share/doc/acpid-$version
	make
	make DESTDIR=$PKG install
	install -d $PKG/etc/acpi/events
}
"""),
)
