# procps-ng, translated from Platinum Linux's ports/core/procps-ng/Pkgfile.

package(
    name = "procps-ng",
    version = "4.0.7",
    description = "ps, top, free, uptime",
    homepage = "https://gitlab.com/procps-ng/procps",
    sources = [
        fetch(
            "https://sourceforge.net/projects/procps-ng/files/Production/procps-ng-4.0.7.tar.xz",
            sha256 = "42a3b858159d2a513977685dfb22ec37c1b6786395566e7d91ea5d289112b068",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd procps-ng-$version
	./configure --prefix=/usr --docdir=/usr/share/doc/procps-ng-$version \
		--disable-static --disable-kill --enable-watch8bit --without-systemd
	make
	make DESTDIR=$PKG install
}
"""),
)
