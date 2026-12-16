# opendoas, translated from Platinum Linux's ports/desktop/opendoas/Pkgfile.

package(
    name = "opendoas",
    version = "6.8.2",
    description = "doas: run a command as root (OpenBSD's, ported); Platinum's sudo",
    homepage = "https://github.com/Duncaen/OpenDoas",
    sources = [
        fetch(
            "https://github.com/Duncaen/OpenDoas/releases/download/v6.8.2/opendoas-6.8.2.tar.xz",
            sha256 = "4e98828056d6266bd8f2c93e6ecf12a63a71dbfd70a5ea99ccd4ab6d0745adf0",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd opendoas-$version
	./configure --prefix=/usr --with-pam --with-timestamp
	make
	make DESTDIR=$PKG install
	# PAM: the same password rules as logging in
	install -Dm644 /dev/stdin $PKG/etc/pam.d/doas <<-EOF
	auth      include   system-auth
	account   include   system-account
	session   include   system-session
	EOF
}
"""),
)
