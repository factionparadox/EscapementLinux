# Escapement's own kernel: Linux, built from kernel.org's source with our
# configuration (recipes/kernel/config), tracking the mainline stable
# series.
#
# ── Updating ───────────────────────────────────────────────────────────
#
# Change the one line below. The version is what kernel.org lists as
# "stable"; the checksum is the tarball's line in kernel.org's signed
# sha256sums.asc (or `wind hash URL`). The configuration carries over by
# itself: `make olddefconfig` gives options new in that version their
# default. Now and then, look over what a new version added and save the
# result back to recipes/kernel/config.
KERNEL = ("7.3.9", "0b4e36affa68dcfe85fee4575e1760060fbf5d47b1794d63f9509c1a5dcc34ae")
#
# ── The configuration ──────────────────────────────────────────────────
#
# It started as Artix's (itself Arch's), which supports a wide range of
# hardware, so the kernel stays general rather than tuned for one machine.
# What we changed:
#
#   LOCALVERSION "-escapement"  the release reads 7.3.9-escapement, so
#                               uname, the boot menu and fastfetch say
#                               whose kernel it is
#   DEFAULT_HOSTNAME            "escapement"
#   MODULE_SIG off              modules are not signed. Arch signs them with
#                               a key made fresh at each build, which would
#                               make no two builds alike; Escapement already
#                               checks every package against its hash, and
#                               the store is read-only. It also lets
#                               zfs-kmod, built separately, load untainted.
#   lockdown LSM off            lockdown requires module signing (it
#                               turns MODULE_SIG back on), and it protects
#                               anything mainly alongside Secure Boot,
#                               which the Chronograph doesn't use
#   DRM panic QR code URL       empty, rather than Arch's bug-report site
#
# ── Three packages ─────────────────────────────────────────────────────
#
#   kernel-build    compiles everything: image, modules and the headers
#                   tree. Only ever a build dependency, so it is never in
#                   a generation; it exists so the two below come from one
#                   compile and match each other exactly.
#   kernel          the image and modules, which every generation boots
#                   (escapement.star needs it)
#   kernel-headers  what out-of-tree modules build against; zfs-kmod
#                   (recipes/zfs.star) depends on it, so a new kernel
#                   rebuilds ZFS's module to match

KERNEL_VERSION = KERNEL[0]

package(
    name = "kernel-build",
    version = KERNEL_VERSION,
    description = "Linux, compiled with Escapement's configuration (build-only)",
    homepage = "https://kernel.org",
    sources = [
        fetch(
            "https://cdn.kernel.org/pub/linux/kernel/v%s.x/linux-%s.tar.xz" % (KERNEL_VERSION.split(".")[0], KERNEL_VERSION),
            sha256 = KERNEL[1],
        ),
        file("kernel/config"),
    ],
    # What Arch's linux PKGBUILD builds with, documentation tools aside.
    # Rust is in the configuration (some drivers and the panic screen's QR
    # code are written in it), hence rust, its source and bindgen.
    deps = [
        "base", "base-devel", "bc", "cpio", "gettext", "libelf", "pahole",
        "perl", "python", "rust", "rust-bindgen", "rust-src", "tar", "xz",
        "zstd", "openssl", "kmod",
    ],
    build = pkgbuild("pkgver=" + KERNEL_VERSION + "\n" + r"""
# The vmlinux kept in the headers tree carries the BTF type information
# that modules' own BTF is made from, so nothing here is stripped by
# makepkg's tidying; modules are stripped as they are installed instead.
options=(!strip)

# Where Rust's standard library source is. rustc looks for it beside its
# own binary, following links to where that really lives: in a build root
# that is rust's store entry, while rust-src's files are only in the
# merged /usr. Without this, the kernel's check decides Rust is missing
# and quietly builds without it.
export RUST_LIB_SRC=/usr/lib/rustlib/src/rust/library

prepare() {
    cd "linux-$pkgver"
    # Our configuration; olddefconfig answers anything this version added
    # that the file doesn't mention with that option's default.
    cp ../config .config
    make olddefconfig
    # The release string (7.3.9-escapement), which names the modules folder
    make -s kernelrelease > version
}

build() {
    cd "linux-$pkgver"
    make all
}

package() {
    cd "linux-$pkgver"
    local kver modulesdir builddir
    kver=$(<version)
    modulesdir="$pkgdir/usr/lib/modules/$kver"
    builddir="$modulesdir/build"

    # The image, in both places it is looked for: beside its modules
    # (where the profile's dracut step finds it) and in /boot (where the
    # boot menu and `wind iso` find it).
    install -Dm644 "$(make -s image_name)" "$modulesdir/vmlinuz"
    install -Dm644 "$(make -s image_name)" "$pkgdir/boot/vmlinuz-$kver"

    # The modules, stripped. depmod is left to each generation, which runs
    # it once over every module it has (ZFS's included).
    make INSTALL_MOD_PATH="$pkgdir/usr" INSTALL_MOD_STRIP=1 \
        DEPMOD=/doesnt/exist modules_install
    rm -f "$modulesdir"/{build,source}

    # The headers tree, for building modules outside the kernel. This is
    # the set Arch's linux-headers keeps: the configuration and symbol
    # lists, the build scripts and objtool, every include directory, the
    # few private headers out-of-tree drivers are known to reach for, and
    # every Kconfig file.
    install -Dt "$builddir" -m644 .config Makefile Module.symvers System.map version vmlinux
    install -Dt "$builddir/kernel" -m644 kernel/Makefile
    install -Dt "$builddir/arch/x86" -m644 arch/x86/Makefile
    cp -t "$builddir" -a scripts
    install -Dt "$builddir/tools/objtool" tools/objtool/objtool
    cp -t "$builddir" -a include
    cp -t "$builddir/arch/x86" -a arch/x86/include
    install -Dt "$builddir/arch/x86/kernel" -m644 arch/x86/kernel/asm-offsets.s
    install -Dt "$builddir/drivers/md" -m644 drivers/md/*.h
    install -Dt "$builddir/net/mac80211" -m644 net/mac80211/*.h
    install -Dt "$builddir/drivers/media/i2c" -m644 drivers/media/i2c/msp3400-driver.h
    install -Dt "$builddir/drivers/media/usb/dvb-usb" -m644 drivers/media/usb/dvb-usb/*.h
    install -Dt "$builddir/drivers/media/dvb-frontends" -m644 drivers/media/dvb-frontends/*.h
    install -Dt "$builddir/drivers/media/tuners" -m644 drivers/media/tuners/*.h
    install -Dt "$builddir/drivers/iio/common/hid-sensors" -m644 drivers/iio/common/hid-sensors/*.h
    find . -name 'Kconfig*' -exec install -Dm644 {} "$builddir/{}" \;
    # Rust modules need the compiled kernel crates' metadata
    if [[ -d rust ]]; then
        install -Dt "$builddir/rust" -m644 rust/*.rmeta
        install -Dt "$builddir" rust/*.so
    fi

    # Tidy the tree as Arch does: other architectures' headers, object
    # files, and links left pointing at nothing all go.
    find "$builddir/arch" -mindepth 1 -maxdepth 1 -type d ! -name x86 -exec rm -rf {} +
    find "$builddir" -type f -name '*.o' -delete
    find -L "$builddir" -type l -delete
}
"""),
)

package(
    name = "kernel",
    version = KERNEL_VERSION,
    description = "Escapement's Linux kernel and modules",
    homepage = "https://kernel.org",
    # The configuration is this package's source only so that it has one;
    # what it ships is copied from kernel-build, which the build root holds
    # at / (it is in deps). Its hash follows kernel-build's either way.
    sources = [file("kernel/config")],
    deps = ["base", "kernel-build"],
    # As Artix's linux: depmod and modprobe, and dracut for the initramfs
    # each generation makes.
    needs = ["coreutils", "dracut", "kmod"],
    build = pkgbuild("pkgver=" + KERNEL_VERSION + "\n" + r"""
options=(!strip)

package() {
    # kernel-build installed exactly one kernel into this build root
    local kver
    kver=$(cat /usr/lib/modules/*/build/version)
    mkdir -p "$pkgdir/usr/lib/modules" "$pkgdir/boot"
    cp -a "/usr/lib/modules/$kver" "$pkgdir/usr/lib/modules/"
    # ...minus the headers tree, which is kernel-headers'
    rm -rf "$pkgdir/usr/lib/modules/$kver/build"
    cp -a "/boot/vmlinuz-$kver" "$pkgdir/boot/"
}
"""),
)

package(
    name = "kernel-headers",
    version = KERNEL_VERSION,
    description = "Headers and scripts for building modules for Escapement's kernel",
    homepage = "https://kernel.org",
    sources = [file("kernel/config")],   # as for kernel, above
    deps = ["base", "kernel-build"],
    # What building a module runs: the compiler's linker, pahole for the
    # module's BTF, and the libraries the build scripts are linked with
    needs = ["binutils", "glibc", "libelf", "libgcc", "openssl", "pahole", "xxhash", "zlib", "zstd"],
    build = pkgbuild("pkgver=" + KERNEL_VERSION + "\n" + r"""
options=(!strip)

package() {
    local kver
    kver=$(cat /usr/lib/modules/*/build/version)
    mkdir -p "$pkgdir/usr/lib/modules/$kver"
    cp -a "/usr/lib/modules/$kver/build" "$pkgdir/usr/lib/modules/$kver/"
}
"""),
)
