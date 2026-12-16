# busybox, translated from Platinum Linux's ports/desktop/busybox/Pkgfile.

package(
    name = "busybox",
    version = "1.38.0",
    description = "One static program with a small shell and tools, for the live USB's start-up image only",
    homepage = "https://busybox.net",
    sources = [
        fetch(
            "https://busybox.net/downloads/busybox-1.38.0.tar.bz2",
            sha256 = "34f9ea6ff8636f2c9241153b9114eefa9e65674a45318ae1ef95bb5f31c53bb2",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd busybox-$version
	make defconfig
	sed -i -e 's/^# CONFIG_STATIC is not set/CONFIG_STATIC=y/' \
		-e 's/^CONFIG_TC=y/# CONFIG_TC is not set/' \
		-e 's/^CONFIG_FEATURE_TC_INGRESS=y/# CONFIG_FEATURE_TC_INGRESS is not set/' .config
	make oldconfig </dev/null >/dev/null
	make
	# kept out of the way: the system's own tools are the real ones
	install -Dm755 busybox $PKG/usr/lib/platinum/busybox
}
"""),
)
