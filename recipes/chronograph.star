# The Chronograph: Escapement's boot menu, the measurement of escapements
# through the third axis, time. It finds the pool, lists every generation
# (each one a boot environment, labelled with its summary) and starts the
# one chosen; the default is the pool's bootfs.
#
# It is ZFSBootMenu: its own release image (one EFI file holding its own
# kernel and OpenZFS 2.4.0, so the boot menu doesn't depend on which kernel
# a generation has; OpenZFS 2.4.5, recipes/zfs.star, makes pools it reads),
# renamed. The build takes the image apart, renames it inside its
# initramfs, and puts it back together:
#
#   .initrd  the menu's own small Linux system: unpacked, every
#            "ZFSBootMenu" it shows renamed to "Chronograph", repacked
#   .linux   its kernel, unchanged
#   the rest (the EFI stub, its command line) unchanged
#
# The two sections are added again after the stub's own, each on a 4 KiB
# boundary, as tools that build such images (ukify) do. wind boot install
# copies the result to the EFI system partition.
package(
    name = "chronograph",
    version = "3.1.0",
    description = "The boot menu: lists the generations and starts one",
    homepage = "https://zfsbootmenu.org",
    sources = [
        fetch(
            "https://github.com/zbm-dev/zfsbootmenu/releases/download/v3.1.0/zfsbootmenu-release-x86_64-v3.1.0-linux6.18.EFI",
            sha256 = "0a2a192de90be4935c21a810f9e5281f0cbf625a76b2d6e9125c39c13becfe83",
        ),
        # Escapement's own startup stage: trial boots and falling back
        # (recipes/chronograph/55-escapement-trial says how)
        file("chronograph/55-escapement-trial"),
    ],
    deps = ["base", "binutils", "cpio", "zstd", "gawk"],
    build = pkgbuild(r"""
pkgname=chronograph
pkgver=3.1.0
_efi=zfsbootmenu-release-x86_64-v3.1.0-linux6.18.EFI

build() {
    cd "$srcdir"
    # Take the image apart.
    objcopy -O binary --only-section=.initrd "$_efi" initrd.zst
    objcopy -O binary --only-section=.linux "$_efi" vmlinuz

    # Rename the menu inside its initramfs. Only the name people see:
    # lowercase "zfsbootmenu" (its commands, its pool properties such as
    # org.zfsbootmenu:commandline) is left as it is.
    mkdir rd
    (cd rd && zstd -dc ../initrd.zst | cpio -idm --quiet)
    grep -rlI 'ZFSBootMenu' rd | while IFS= read -r f; do
        sed -i 's/ZFSBootMenu/Chronograph/g' "$f"
    done
    # Add Escapement's trial-boot stage to its startup stages, to run
    # after 50-import-pools (the stages run in name order).
    install -m755 55-escapement-trial rd/libexec/init.d/55-escapement-trial
    # Repack: newc is the format the kernel reads; sorted, so the same
    # input always packs the same.
    (cd rd && find . -print0 | LC_ALL=C sort -z | cpio --null -o -H newc --quiet) | zstd -19 -q > initrd.new

    # Put it back together: the stub without its old .initrd and .linux,
    # then the new ones after its last section, 4 KiB aligned.
    objcopy --remove-section .initrd --remove-section .linux "$_efi" stub.efi
    end=$(objdump -h stub.efi | gawk '$1 ~ /^[0-9]+$/ { e = strtonum("0x" $4) + strtonum("0x" $3); if (e > m) m = e } END { printf "%d", m }')
    align() { echo $(( ($1 + 4095) / 4096 * 4096 )); }
    rd=$(align "$end")
    lin=$(align $(( rd + $(stat -c %s initrd.new) )))
    objcopy \
        --add-section .initrd=initrd.new --change-section-vma .initrd=$(printf 0x%x "$rd") \
        --add-section .linux=vmlinuz --change-section-vma .linux=$(printf 0x%x "$lin") \
        stub.efi chronograph.efi
}

package() {
    install -Dm644 "$srcdir/chronograph.efi" "$pkgdir/usr/share/chronograph/chronograph.efi"
}
"""),
)
