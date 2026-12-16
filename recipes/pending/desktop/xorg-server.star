# xorg-server, translated from Platinum Linux's ports/desktop/xorg-server/Pkgfile.
# PENDING: depends on mesa, which isn't translated

package(
    name = "xorg-server",
    version = "21.1.24",
    description = "The X server",
    homepage = "https://www.x.org",
    sources = [
        fetch(
            "https://www.x.org/pub/individual/xserver/xorg-server-21.1.24.tar.xz",
            sha256 = "1a4eb36ca65cc3b1b936566d677a9786e13c11cd5806e951ac55f3f5ce3984af",
        ),
    ],
    deps = [
        "pixman",
        "libxfont2",
        "libxkbfile",
        "libxshmfence",
        "libxcvt",
        "libepoxy",
        "libdrm",
        "mesa",
        "font-util",
        "xkbcomp",
        "xkeyboard-config",
        "libxau",
        "libxdmcp",
    ],
    build = pkgfile(r"""
build() {
	cd xorg-server-$version
	mkdir build && cd build
	meson setup .. --prefix=/usr --localstatedir=/var --buildtype=release \
		-D glamor=true -D xkb_output_dir=/var/lib/xkb -D suid_wrapper=true \
		-D systemd_logind=false -D udev=true -D xvfb=false -D xnest=false \
		-D xephyr=false -D secure-rpc=false
	ninja
	DESTDIR=$PKG ninja install
	install -d $PKG/etc/X11/xorg.conf.d
	# Xorg.wrap: who may start X (the person at the console)
	printf 'allowed_users=console\nneeds_root_rights=auto\n' > $PKG/etc/X11/Xwrapper.config
}
"""),
)
