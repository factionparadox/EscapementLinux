# OpenZFS, which Escapement's generations are made of. Neither Artix nor
# its mirrors carry it, so it is built here from OpenZFS's own release, in
# two packages:
#
#   zfs       the programs (zfs, zpool, zed, mount.zfs) and libraries,
#             plus the dracut module that lets an initramfs import the pool;
#   zfs-kmod  the kernel module, built against Escapement's own kernel
#             (recipes/kernel.star).
#
# zfs-kmod depends on kernel-headers, so a new kernel gives it a new hash and
# it is built again to match: the module always fits the kernel it boots
# with. Both are written in PKGBUILD style and build inside an Escapement
# build root; once built, they go into the binary cache like everything
# else and nobody builds them twice.
#
# Unlike the AUR's zfs-utils, these are built without systemd support:
# Escapement's own init mounts the pool and starts zed.

ZFS_VERSION = "2.4.5"
ZFS_SOURCE = fetch(
    "https://github.com/openzfs/zfs/releases/download/zfs-%s/zfs-%s.tar.gz" % (ZFS_VERSION, ZFS_VERSION),
    sha256 = "d67b9492c4457e0825fe9265e5a5fd4d7563b0d0a75ca91e5bcf9674f1d3dfec",
)

package(
    name = "zfs",
    version = ZFS_VERSION,
    description = "OpenZFS's programs and libraries",
    homepage = "https://openzfs.org",
    sources = [ZFS_SOURCE],
    deps = ["base", "base-devel", "libtirpc", "openssl", "util-linux-libs", "zlib", "libudev"],
    needs = ["libtirpc", "openssl", "util-linux-libs", "zlib", "libudev"],
    build = pkgbuild(r"""
pkgname=zfs
pkgver=2.4.5

build() {
    # OpenZFS asks for this: tree vectorisation miscompiles parts of it
    # (openzfs/zfs#13605, #13620)
    export CFLAGS="$CFLAGS -fno-tree-vectorize"
    cd "$srcdir/zfs-$pkgver"
    ./configure --prefix=/usr --sysconfdir=/etc --sbindir=/usr/bin \
        --with-mounthelperdir=/usr/bin --with-udevdir=/usr/lib/udev \
        --libexecdir=/usr/lib --localstatedir=/var \
        --with-config=user --disable-systemd --disable-sysvinit \
        --enable-pyzfs=no --without-libunwind
    make
}

package() {
    cd "$srcdir/zfs-$pkgver"
    make DESTDIR="$pkgdir" install
    # OpenZFS's test suite and scripts for other distributions' initramfs
    # tools aren't wanted; dracut's module (usr/lib/dracut) is kept.
    rm -rf "$pkgdir"/usr/share/zfs/{runfiles,test-runner,zfs-tests} \
        "$pkgdir"/usr/share/zfs/*.sh "$pkgdir"/usr/share/initramfs-tools \
        "$pkgdir"/etc/init.d "$pkgdir"/usr/lib/modules-load.d
}
"""),
)

package(
    name = "zfs-kmod",
    version = ZFS_VERSION,
    description = "OpenZFS's kernel module, for Escapement's kernel",
    homepage = "https://openzfs.org",
    sources = [ZFS_SOURCE],
    deps = ["base", "base-devel", "kernel-headers"],
    build = pkgbuild(r"""
pkgname=zfs-kmod
pkgver=2.4.5

# The kernel the headers are for: the one folder in /usr/lib/modules that
# has a build/ folder (kernel-headers').
kver() {
    for d in /usr/lib/modules/*/build; do basename "$(dirname "$d")"; return; done
}

build() {
    cd "$srcdir/zfs-$pkgver"
    # configure says "enable loadable module support" whenever its test
    # module doesn't build, whatever the reason; config.log says why.
    ./configure --prefix=/usr --with-config=kernel \
        --with-linux=/usr/lib/modules/$(kver)/build \
        --with-linux-obj=/usr/lib/modules/$(kver)/build || {
        echo "── what configure tried, from config.log ──"
        grep -B2 -A25 'error\|Error' config.log | tail -n 80
        return 1
    }
    make -C module
}

package() {
    cd "$srcdir/zfs-$pkgver"
    make -C module modules_install INSTALL_MOD_PATH="$pkgdir/usr" INSTALL_MOD_STRIP=1 KERNELRELEASE="$(kver)"
    # The module lists are made per generation, from every module in it.
    rm -f "$pkgdir"/usr/lib/modules/*/modules.*
}
"""),
)
