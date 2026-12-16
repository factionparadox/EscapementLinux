# linux-pam, translated from Platinum Linux's ports/core/linux-pam/Pkgfile.

package(
    name = "linux-pam",
    version = "1.7.2",
    description = "Pluggable authentication modules (logins, doas, the lock screen)",
    homepage = "https://github.com/linux-pam/linux-pam",
    sources = [
        fetch(
            "https://github.com/linux-pam/linux-pam/releases/download/v1.7.2/Linux-PAM-1.7.2.tar.xz",
            sha256 = "3d86b6383fb5fd9eb9578d2cd47d92801191f4bf3f9bc61419bfefc8aa1e531a",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd Linux-PAM-$version
	mkdir build && cd build
	meson setup .. --prefix=/usr --buildtype=release -D docs=disabled \
		-D docdir=/usr/share/doc/Linux-PAM-$version
	ninja
	DESTDIR=$PKG ninja install
	chmod 4755 $PKG/usr/sbin/unix_chkpwd
	install -d $PKG/etc/pam.d
	printf '# /etc/pam.d/system-account\naccount   required    pam_unix.so\n' > $PKG/etc/pam.d/system-account
	printf '# /etc/pam.d/system-auth\nauth      required    pam_unix.so\n' > $PKG/etc/pam.d/system-auth
	printf '# /etc/pam.d/system-session\nsession   required    pam_unix.so\n' > $PKG/etc/pam.d/system-session
	printf '# /etc/pam.d/system-password\npassword  required    pam_unix.so       yescrypt shadow try_first_pass\n' > $PKG/etc/pam.d/system-password
	cat > $PKG/etc/pam.d/other <<-"EOF"
		# /etc/pam.d/other
		auth        required        pam_warn.so
		auth        required        pam_deny.so
		account     required        pam_warn.so
		account     required        pam_deny.so
		password    required        pam_warn.so
		password    required        pam_deny.so
		session     required        pam_warn.so
		session     required        pam_deny.so
	EOF
}
"""),
)
