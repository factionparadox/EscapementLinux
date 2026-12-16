# psmisc, translated from Platinum Linux's ports/core/psmisc/Pkgfile.

package(
    name = "psmisc",
    version = "23.7",
    description = "fuser, killall, pstree",
    homepage = "https://gitlab.com/psmisc/psmisc",
    sources = [
        fetch(
            "https://sourceforge.net/projects/psmisc/files/psmisc/psmisc-23.7.tar.xz",
            sha256 = "6053b877bc79dc00126591f02cf0917491d8726771e62d908de34e0b8ebf70be",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd psmisc-$version
	./configure --prefix=/usr
	make
	make DESTDIR=$PKG install
}
"""),
)
