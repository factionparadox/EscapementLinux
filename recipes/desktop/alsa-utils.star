# alsa-utils, translated from Platinum Linux's ports/desktop/alsa-utils/Pkgfile.

package(
    name = "alsa-utils",
    version = "1.2.16",
    description = "alsamixer, aplay, alsactl",
    homepage = "https://www.alsa-project.org",
    sources = [
        fetch(
            "https://www.alsa-project.org/files/pub/utils/alsa-utils-1.2.16.tar.bz2",
            sha256 = "092399d5e8749a1d5e188e393157521cec4b75693b60ebb79bbce728cff2232c",
        ),
    ],
    deps = ["alsa-lib"],
    build = pkgfile(r"""
build() {
	cd alsa-utils-$version
	./configure --disable-alsaconf --disable-bat --disable-xmlto --with-curses=ncursesw \
		--with-udev-rules-dir=/usr/lib/udev/rules.d --with-systemdsystemunitdir=no
	make
	make DESTDIR=$PKG install
}
"""),
)
