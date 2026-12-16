# linux-firmware, translated from Platinum Linux's ports/desktop/linux-firmware/Pkgfile.

package(
    name = "linux-firmware",
    version = "20261124",
    release = 3,
    description = "Firmware for the Framework 13 Pro's graphics, Wi-Fi, Bluetooth, NPU and camera (only those, from linux-firmware)",
    homepage = "https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git",
    sources = [
        fetch(
            "https://cdn.kernel.org/pub/linux/kernel/firmware/linux-firmware-20261124.tar.xz",
            sha256 = "2cabe10253005f55bf4bbc0ebb25c0964d66f7c4121ffa47853ff1e70ea1aa54",
        ),
    ],
    build = pkgfile(r"""
nostrip=1

build() {
	cd linux-firmware-$version
	f=$PKG/lib/firmware
	install -d $f/intel
	cp -a i915 xe $f/ 2>/dev/null || true
	cp -a iwlwifi-* $f/ 2>/dev/null || true
	cp -a intel/iwlwifi $f/intel/ 2>/dev/null || true
	cp -a intel/ibt-* $f/intel/ 2>/dev/null || true
	for d in vpu ipu ish; do [ -d intel/$d ] && cp -a intel/$d $f/intel/; done
	cp -a regulatory.db regulatory.db.p7s $f/ 2>/dev/null || true
	cp -a WHENCE LICENCE.* LICENSE.* $f/ 2>/dev/null || true
	# The names drivers ask for (iwlwifi-sc-a0-wh-b0-c107.ucode, at the top)
	# are links to the real files (intel/iwlwifi/...), and the tarball
	# doesn't have them: WHENCE lists them, for copy-firmware.sh to make.
	# Make those whose file we kept
	sed -n 's/^Link: \([^ ]*\) -> \([^ ]*\)$/\1 \2/p' WHENCE | while read -r l t; do
		d=$(dirname "$l")
		[ -e "$f/$d/$t" ] || continue
		mkdir -p "$f/$d"
		ln -sfn "$t" "$f/$l"
	done
	find $f -xtype l -delete
	# compressed: the kernel reads .zst firmware itself (FW_LOADER_COMPRESS_ZSTD)
	cd $f
	find . -type f ! -name WHENCE ! -name 'LICEN*' ! -name 'regulatory.db*' \
		-exec zstd -q -19 -T0 --rm {} +
	find . -type l | while read -r l; do
		[ -d "$l" ] && continue
		t=$(readlink "$l"); rm "$l"; ln -s "$t.zst" "$l.zst"
	done
	find . -xtype l -delete
}
"""),
)
