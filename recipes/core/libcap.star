# libcap, translated from Platinum Linux's ports/core/libcap/Pkgfile.

package(
    name = "libcap",
    version = "2.78",
    description = "POSIX capabilities",
    homepage = "https://sites.google.com/site/fullycapable/",
    sources = [
        fetch(
            "https://www.kernel.org/pub/linux/libs/security/linux-privs/libcap2/libcap-2.78.tar.xz",
            sha256 = "0d621e562fd932ccf67b9660fb018e468a683d7b827541df27813228c996bb11",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd libcap-$version
	sed -i '/install -m.*STA/d' libcap/Makefile
	make prefix=/usr lib=lib PAM_CAP=no
	make prefix=/usr lib=lib PAM_CAP=no DESTDIR=$PKG install
}
"""),
)
