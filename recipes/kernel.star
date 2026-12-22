# Escapement's own kernel: CachyOS's BORE kernel, assimilated. Linux
# 7.3.9 as CachyOS releases it (kernel.org's source with their base
# patches applied), plus the BORE scheduler patch, built with our
# configuration (recipes/kernel/config). It tracks the stable series as
# CachyOS does, a day or so behind kernel.org.
#
# ── Updating ───────────────────────────────────────────────────────────
#
# Change the KERNEL block below; nothing else moves.
#
#   version, release  CachyOS's tag for it: cachyos-<version>-<release>
#                     on github.com/CachyOS/linux/releases. The checksum
#                     is the tarball's (`wind hash URL` prints it).
#   patches           a commit of github.com/CachyOS/kernel-patches that
#                     has <major>/sched/0001-bore-cachy.patch for this
#                     version. A commit, not "master", so the patch can't
#                     change under the checksum. bore is that file's.
#
# The configuration carries over by itself: `make olddefconfig` gives
# options new in that version their default. Now and then, look over what
# a new version added and save the result back to recipes/kernel/config.
KERNEL = {
    "version": "7.3.9",
    "release": "1",
    "sha256": "f3542d67691f0a713ab677adafaec3398deafcd2d0d6c6c5de5a587e1b0ac4c8",
    "patches": "8f8ba9553e088de0aafcaedc973f8921eda86cdb",
    "bore": "314664150701d748f9dcbbd32bedc73e47a123ce492984d8cbb5a9569dc68367",
}
#
# ── The configuration ──────────────────────────────────────────────────
#
# It is CachyOS's own config for linux-cachyos-bore (itself Arch's, with
# their changes), with the switches their PKGBUILD sets by default
# already applied:
#
#   CACHY, SCHED_BORE           their tweaks, and the BORE scheduler, which
#                               favours tasks that run in short bursts
#                               (input, the desktop, audio) over long
#                               batch work, so the machine stays responsive
#                               under load
#   HZ 1000, NO_HZ_FULL         the scheduler ticks a thousand times a
#                               second, and stops ticking on idle CPUs
#   PREEMPT                     full preemption, for low latency
#   -O3                         CC_OPTIMIZE_FOR_PERFORMANCE_O3
#   transparent hugepages       always
#
# One of their defaults is not taken: CachyOS builds with -march=native,
# tuned to whichever CPU did the compiling. Escapement's kernel is built
# once for every machine, so it is GENERIC_CPU at x86-64 level 1, and runs
# on any 64-bit PC. (Level 3, X86_64_VERSION=3, would suit any CPU from
# about 2015 on, the Framework 13 Pro's included, and is a one-line change
# in the config.)
#
# And ours on top:
#
#   LOCALVERSION "-escapement"  the release reads 7.3.9-escapement, so
#                               uname, the boot menu and fastfetch say
#                               whose kernel it is
#   DEFAULT_HOSTNAME            "escapement"
#   MODULE_SIG off              modules are not signed. Arch and CachyOS
#                               sign them with a key made fresh at each
#                               build, which would make no two builds
#                               alike; Escapement already checks every
#                               package against its hash, and the store is
#                               read-only. It also lets zfs-kmod, built
#                               separately, load untainted.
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

KERNEL_VERSION = KERNEL["version"]
KERNEL_TREE = "cachyos-%s-%s" % (KERNEL["version"], KERNEL["release"])

# The kernel's source: CachyOS's tree for this version. kernel-build
# compiles it; kernel-headers takes one small tool from it too.
KERNEL_SOURCE = fetch(
    "https://github.com/CachyOS/linux/releases/download/%s/%s.tar.gz" % (KERNEL_TREE, KERNEL_TREE),
    sha256 = KERNEL["sha256"],
)

package(
    name = "kernel-build",
    version = KERNEL_VERSION,
    description = "CachyOS's BORE kernel, compiled with Escapement's configuration (build-only)",
    homepage = "https://github.com/CachyOS/linux-cachyos",
    sources = [
        KERNEL_SOURCE,
        fetch(
            "https://raw.githubusercontent.com/CachyOS/kernel-patches/%s/%s/sched/0001-bore-cachy.patch" % (
                KERNEL["patches"], ".".join(KERNEL_VERSION.split(".")[:2])),
            sha256 = KERNEL["bore"],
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
    build = pkgbuild("pkgver=" + KERNEL_VERSION + "\n_tree=" + KERNEL_TREE + "\n" + r"""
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
    cd "$_tree"
    # The BORE scheduler, on top of CachyOS's tree
    patch -Np1 < ../0001-bore-cachy.patch
    # Our configuration; olddefconfig answers anything this version added
    # that the file doesn't mention with that option's default.
    cp ../config .config
    make olddefconfig
    # The release string (7.3.9-escapement), which names the modules folder
    make -s kernelrelease > version
}

build() {
    cd "$_tree"
    make all
}

package() {
    cd "$_tree"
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
    description = "Escapement's kernel (CachyOS's, with BORE) and modules",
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
    # In a build root every file under /usr is a link into its package's
    # store entry. -L copies the files themselves: a plain cp -a copied
    # the links, so this package held nothing but links into
    # kernel-build, which no generation or live image has.
    cp -aL "/usr/lib/modules/$kver" "$pkgdir/usr/lib/modules/"
    # ...minus the headers tree, which is kernel-headers'
    rm -rf "$pkgdir/usr/lib/modules/$kver/build"
    cp -aL "/boot/vmlinuz-$kver" "$pkgdir/boot/"
}
"""),
)

package(
    name = "kernel-headers",
    version = KERNEL_VERSION,
    description = "Headers and scripts for building modules for Escapement's kernel",
    homepage = "https://kernel.org",
    # The kernel's source too, for resolve_btfids (below).
    sources = [file("kernel/config"), KERNEL_SOURCE],
    # base-devel, libelf and zlib build resolve_btfids.
    deps = ["base", "base-devel", "libelf", "zlib", "kernel-build"],
    # What building a module runs: the compiler's linker, pahole and
    # resolve_btfids for the module's BTF, and the libraries the build
    # scripts are linked with
    needs = ["binutils", "glibc", "libelf", "libgcc", "openssl", "pahole", "xxhash", "zlib", "zstd"],
    build = pkgbuild("pkgver=" + KERNEL_VERSION + "\n_tree=" + KERNEL_TREE + "\n" + r"""
options=(!strip)

# resolve_btfids, which the last step of every module build runs, since
# this kernel gives modules BTF (scripts/gen-btf.sh, called from
# Makefile.modfinal whenever the headers have vmlinux, as these do).
# kernel-build's headers tree didn't keep it, so no module could be
# built against it (zfs-kmod's configure took that as "no module
# support"). It's a small program, built here from the same source in a
# few seconds, rather than in kernel-build, which would mean compiling
# the whole kernel again for one file.
build() {
    cd "$srcdir/$_tree"
    make -C tools/bpf/resolve_btfids
}

package() {
    local kver builddir
    kver=$(cat /usr/lib/modules/*/build/version)
    builddir="$pkgdir/usr/lib/modules/$kver/build"
    mkdir -p "$pkgdir/usr/lib/modules/$kver"
    # -L: the files, not links to kernel-build's (see kernel, above)
    cp -aL "/usr/lib/modules/$kver/build" "$pkgdir/usr/lib/modules/$kver/"
    install -Dt "$builddir/tools/bpf/resolve_btfids" "$srcdir/$_tree/tools/bpf/resolve_btfids/resolve_btfids"

    # Where CachyOS's own headers package keeps things: the Rust
    # compiler's plug-ins (libmacros.so…) in rust/, not at the top, and
    # no Documentation folder (it holds only Kconfig files here).
    if compgen -G "$builddir/*.so" >/dev/null; then
        mkdir -p "$builddir/rust"
        mv "$builddir"/*.so "$builddir/rust/"
    fi
    rm -rf "$builddir/Documentation"
}
"""),
)
