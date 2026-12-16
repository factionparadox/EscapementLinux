# sysklogd, translated from Platinum Linux's ports/core/sysklogd/Pkgfile.

package(
    name = "sysklogd",
    version = "2.7.2",
    description = "System logger",
    homepage = "https://github.com/troglobit/sysklogd",
    sources = [
        fetch(
            "https://github.com/troglobit/sysklogd/releases/download/v2.7.2/sysklogd-2.7.2.tar.gz",
            sha256 = "bc410ca64551a11fac6518b418fb6b8afbd888a70af2c5eb353334a706727bca",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd sysklogd-$version
	./configure --prefix=/usr --sysconfdir=/etc --runstatedir=/run \
		--without-logger --disable-static --docdir=/usr/share/doc/sysklogd-$version
	make
	make DESTDIR=$PKG install
	install -d $PKG/etc
	cat > $PKG/etc/syslog.conf <<-"EOF"
		# /etc/syslog.conf
		auth,authpriv.* -/var/log/auth.log
		*.*;auth,authpriv.none -/var/log/sys.log
		daemon.* -/var/log/daemon.log
		kern.* -/var/log/kern.log
		user.* -/var/log/user.log
		*.emerg *
		secure_mode 2
	EOF
}
"""),
)
