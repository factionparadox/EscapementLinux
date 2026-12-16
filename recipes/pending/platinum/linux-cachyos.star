# linux-cachyos, translated from Platinum Linux's ports/platinum/linux-cachyos/Pkgfile.
# PENDING: couldn't download https://github.com/factionparadox/PlatinumLinux/archive/c62ded673f5ecfd1cc2cad102a1e4da2acb38873.tar.gz (HTTP 403)

package(
    name = "linux-cachyos",
    version = "7.3.7",
    release = 2,
    description = "The CachyOS kernel (BORE scheduler), cut down to the Framework 13 Pro and what plugs into it",
    homepage = "https://github.com/CachyOS/linux",
    sources = [
        fetch(
            "https://github.com/CachyOS/linux/releases/download/cachyos-7.3.7-2/cachyos-7.3.7-2.tar.gz",
            sha256 = "48ac022acf159c0c0d6ef9a79868e6fefde20eaa78b02efd372d64607c6f8d86",
        ),
        fetch(
            "https://github.com/factionparadox/PlatinumLinux/archive/c62ded673f5ecfd1cc2cad102a1e4da2acb38873.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
            name = "PlatinumLinux-c62ded673f5ecfd1cc2cad102a1e4da2acb38873.tar.gz",
        ),
        file("linux-cachyos/0001-bore-cachy.patch"),
        file("linux-cachyos/config.cachyos"),
    ],
    build = pkgfile(r"""
# Platinum's own repository, unpacked from the download above
PLATINUM="$SRC/PlatinumLinux-c62ded673f5ecfd1cc2cad102a1e4da2acb38873"

_tag=cachyos-$version-$release
# one package: the kernel and its modules belong together

build() {
	F=${PLATINUM:-/platinum}
	cd $_tag
	patch -Np1 -i ../0001-bore-cachy.patch

	# CachyOS's own settings ...
	cp ../config.cachyos .config
	make olddefconfig
	# ... keeping only the drivers on Platinum's list (kernel/modules.list:
	# the laptop, what plugs into it, every filesystem, virtual machines)
	# and any this computer has loaded that the list doesn't have
	{ cat $F/kernel/modules.list; if [ -r /proc/modules ]; then awk '{print $1, $2, 0}' /proc/modules; fi; } \
		| awk '!seen[$1]++' > ../modules.list
	# (yes is killed by SIGPIPE when make finishes: not a failure)
	{ yes "" || true; } | make LSMOD=../modules.list localmodconfig >/dev/null
	# ... then what Platinum must have built in to boot without help
	scripts/kconfig/merge_config.sh -m .config $F/kernel/platinum.config
	scripts/config -e CACHY -e SCHED_BORE \
		--set-str LOCALVERSION -platinum -d LOCALVERSION_AUTO \
		-d X86_NATIVE_CPU -e GENERIC_CPU --set-val X86_64_VERSION 3
	make olddefconfig
	# stop now, not an hour later, if anything the boot needs fell out
	for o in EFI_STUB BLK_DEV_NVME EXT4_FS BTRFS_FS VFAT_FS SQUASHFS OVERLAY_FS \
	         USB_STORAGE BLK_DEV_INITRD DRM_SIMPLEDRM SCHED_BORE; do
		grep -q "^CONFIG_$o=y" .config || { echo "linux-cachyos: CONFIG_$o is not built in"; exit 1; }
	done
	for m in xe i915 iwlwifi snd_sof_pci_intel_ptl btusb thunderbolt hid_multitouch; do
		grep -qx "$m 16384 0" ../modules.list || { echo "linux-cachyos: $m isn't on the driver list"; exit 1; }
	done

	make bzImage modules
	make INSTALL_MOD_PATH=$PKG/usr INSTALL_MOD_STRIP=1 modules_install
	rm -f $PKG/usr/lib/modules/*/build $PKG/usr/lib/modules/*/source
	install -Dm644 arch/x86/boot/bzImage $PKG/boot/vmlinuz-platinum
	install -m644 .config $PKG/boot/config-platinum
	install -m644 System.map $PKG/boot/System.map-platinum
}
"""),
)
