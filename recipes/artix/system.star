# Artix Linux's "system" repository: 396 packages, as prebuilt binaries.
#
# Written by tools/artix2star (go run ./tools/artix2star); edits here are
# lost the next time it runs. To change a package, write your own recipe
# for it in /etc/escapement/recipes, which takes precedence over these.
#
# Each package downloads Artix's own .pkg.tar.zst (from a mirror, or from
# Artix's archive once the mirrors have moved on to a newer version),
# checks it against the SHA-256 Artix published, and unpacks it into the
# store. needs = […] are the packages it needs to run, which go into the
# same generation with it. pacman itself is never used.

MIRROR = "https://mirrors.dotsrc.org/artix-linux/repos"
ARCHIVE = "https://archive.artixlinux.org/packages"

def artix(name, version, sha256, arch = "x86_64", file = None, needs = [], description = "", extra = ""):
    """One Artix package. file is only given where Artix's file name isn't
    the usual name-version-arch.pkg.tar.zst."""
    if file == None:
        file = "%s-%s-%s.pkg.tar.zst" % (name, version, arch)
    package(
        name = name,
        version = version,
        description = description,
        binary = "%s/system/os/x86_64/%s" % (MIRROR, file),
        mirrors = ["%s/%s/%s/%s" % (ARCHIVE, name[0], name, file)],
        sha256 = sha256,
        needs = needs,
        build = pacman(extra = extra),
    )

artix("acl", "2.4.0-1", "ea783ba345664e6f9b3111bbd9891a7e94c91247a4aeb2d7918097accf0966c8",
    needs = ["glibc"],
    description = "Access control list utilities, libraries and headers")
artix("amd-ucode", "20261124-1", "91a6c0a05a2ffd185ad2c6e2c16856c49a62036560f0d1ef9a6bf0ef1d5cb01c", arch = "any",
    description = "Microcode update image for AMD CPUs")
artix("argon2", "20190702-7", "1d107edfdf2ed7e0dd4b419c5aa42eb7f4583cc0910314e49716a10a4ed19529",
    needs = ["glibc"],
    description = "A password-hashing function (reference C implementation)")
artix("artix-cgroups", "0.7.2-1", "fbf6be98080669afff1eab249d33c6cae041fe9c08a75e4c7e573de6adf2bb62", arch = "any",
    needs = ["bash"],
    description = "The Artix generic cgroups2")
artix("artix-keyring", "20250105-1", "c6d467c7cecafd64465859feacc23118529663aa6a1c60e843e1a9c42660d0e8", arch = "any",
    needs = ["pacman"],
    description = "Artix PGP keyring")
artix("artix-mirrorlist", "20261119-1", "becc597b01643d219a34fe70217d4d79318ada123b09e51e13cde7359330e574", arch = "any",
    description = "Artix mirror list for use by pacman")
artix("attr", "2.6.0-1", "54ae8022d2ca3d4e550f709cc395d74cd6a731f475002859d4d5e03135c84e58",
    needs = ["glibc"],
    description = "Extended attribute support library for ACL support")
artix("audispd-plugins", "4.2.2-1", "40013af40d49fd425039b0592abea49addd0602687e2bd532f6999de8557e75d",
    needs = ["audit", "glibc", "krb5", "libcap-ng"],
    description = "Plugins for the audit event dispatcher")
artix("audispd-plugins-zos", "4.2.2-1", "d4a3c59017d78a42aa35b363d55a152dd43fb100672abf57b8183dbd3d690e9b",
    needs = ["audit", "glibc", "libcap-ng", "libldap"],
    description = "z/OS plugin for the audit event dispatcher")
artix("audit", "4.2.2-1", "3c3b8a40e57885ed62030699119b4674b19faed38464ace3635504f694099d6f",
    needs = ["bash", "glibc", "krb5", "libcap-ng"],
    description = "Userspace components of the audit framework")
artix("audit-dinit", "20211031-5", "64ce631be005ad7f4c84783af375f1bb04e34e5010501b540dedee92b029f48b", arch = "any",
    needs = ["audit"],
    description = "dinit service script for audit")
artix("audit-openrc", "20261208-1", "debd9c87790ee3b34cb3eea87b07a4b1ad8ecf6eeb0c7cbba217c9f46d4e9b54", arch = "any",
    needs = ["audit"],
    description = "OpenRC audit init script")
artix("audit-runit", "20181212-4", "e414f8f958de280e6083796cf974462ae4386d3d32f07d365bd88c7ac2f13600", arch = "any",
    needs = ["audit"],
    description = "Runit service script for audit")
artix("audit-s6", "20261202-1", "5b916f75a058f272d5b58890f2d6d610bbed97368bce7118ae4a6a7a5fcf92a0", arch = "any",
    needs = ["audit", "s6-base"],
    description = "s6-rc service scripts for audit")
artix("autoconf", "2.73-1", "019bf612eaa4b2f7d608261b8f835b4aa690844ddf525a1b51ec943382402cfd", arch = "any",
    needs = ["gawk", "m4", "diffutils", "perl", "bash"],
    description = "A GNU tool for automatically configuring source code")
artix("automake", "1.20-1", "e7428c9da661c304635b1b9f97ddaad1036a4636d57de5234a27b6f86f4c526e", arch = "any",
    needs = ["perl", "bash"],
    description = "A GNU tool for automatically creating Makefiles")
artix("b43-fwcutter", "021-1", "d3e97693e7b4598d9a90c55c82a55c5d5b459ac4e923e49e99234343c975c899",
    needs = ["glibc"],
    description = "firmware extractor for the b43 kernel module")
artix("base", "3-6.5", "82dd35e76e0cee28d0e33e04c47d3fc87a47524d5d29d95bba54fbade94408f3", arch = "any",
    needs = ["filesystem", "gcc-libs", "glibc", "bash", "coreutils", "file", "findutils", "gawk", "grep", "procps-ng", "sed", "tar", "gettext", "pciutils", "psmisc", "shadow", "util-linux", "bzip2", "gzip", "xz", "licenses", "pacman", "artix-keyring", "esysusers", "etmpfiles", "iputils", "iproute2"],
    description = "Minimal package set to define a basic Artix Linux installation")
artix("base-devel", "1-2", "a2e3ec4eb3642735c3895d7687d6ea4b34401d9679624fdbc13ec0ee87253e87", arch = "any",
    needs = ["artix-keyring", "autoconf", "automake", "binutils", "bison", "debugedit", "esysusers", "etmpfiles", "fakeroot", "file", "findutils", "flex", "gawk", "gcc", "gettext", "grep", "groff", "gzip", "libtool", "m4", "make", "pacman", "patch", "pkgconf", "sed", "sudo", "texinfo", "which"],
    description = "Basic tools to build Artix Linux packages")
artix("bash", "5.3.20-1", "a646e7a5e6da191e8da4df10d540828ada05fe533f46a2422510a462c4e5dcc6",
    needs = ["readline", "glibc", "ncurses"],
    description = "The GNU Bourne Again shell")
artix("binutils", "2.47-4", "355cf6162a6fb3ef92aea7962971be3c506347ba25f9743ee3931c60d045a21e",
    needs = ["glibc", "jansson", "libelf", "libgcc", "libstdc++", "zlib", "zstd"],
    description = "A set of programs to assemble and manipulate binary and object files")
artix("bison", "3.8.2-8.1", "ec7b72dcc4164eb6597d9c18fdd34d2fd8abaf669fb4e080197ef2558b71ff6e",
    needs = ["gettext", "glibc", "m4", "bash"],
    description = "The GNU general-purpose parser generator")
artix("brotli", "1.2.1-1", "42ee8af53850bef884423466b00f489db59281e52f0fac53f339c3862a4fadf4",
    needs = ["glibc"],
    description = "Generic-purpose lossless compression algorithm")
artix("brotli-testdata", "1.2.1-1", "2a16a9bd4b244861b12885fb96dab6e941b0919d3bf462b39b6da5065c8aee53",
    description = "Generic-purpose lossless compression algorithm - test data")
artix("btrfs-progs", "7.3-1", "96b02be4a1876f5b51a4330015e43fea8a66ef3caac8218fafc257fd06263d6a",
    needs = ["glibc", "libgcrypt", "lzo", "libudev", "util-linux-libs", "zlib", "zstd"],
    description = "Btrfs filesystem utilities")
artix("bzip2", "1.0.8-6", "6b0b53d92e8b07bd00816f6f1f0a310e926fbfcec1b740167f433bf00b42167b",
    needs = ["glibc", "bash"],
    description = "A high-quality data compression program")
artix("ca-certificates", "20240618-1", "0d1e9a5716c6e252af1857480c9c714c12cbecdb786d74b2b1332ff2730cee1a", arch = "any",
    needs = ["ca-certificates-mozilla"],
    description = "Common CA certificates - default providers")
artix("ca-certificates-mozilla", "3.135-1", "9660616196685b22e25afcc65c5d4cba99361eb86e46c90629e09a7a9c88dc50",
    needs = ["ca-certificates-utils"],
    description = "Mozilla's set of trusted CA certificates")
artix("ca-certificates-utils", "20240618-1", "f34f5defdc76ea2a94743cc662eaee0b45a00c4fd60d403975616037120cd213", arch = "any",
    needs = ["bash", "coreutils", "findutils", "p11-kit"],
    description = "Common CA certificates (utilities)")
artix("coreutils", "9.12-3", "124d5d2063eef76e779fac38b01fa6c37b567587795bdc84f538551c1ad0b19c",
    needs = ["acl", "attr", "glibc", "gmp", "libcap", "openssl"],
    description = "The basic file, shell and text manipulation utilities of the GNU operating system")
artix("cracklib", "2.10.3-1", "aef11093a5842f91ac7279b732237b70eff6e0c6cb1005959151973389ddf153",
    needs = ["glibc", "zlib"],
    description = "Password Checking Library")
artix("cronie", "1.7.2-2", "4d2c3b1cb35169e3fbbb2d5a04bdc13e352e5c9d4126a6936589ce7b0dda9232",
    needs = ["pam", "bash", "run-parts"],
    description = "Daemon that runs specified programs at scheduled times and related tools")
artix("cronie-dinit", "20211104-5", "693e6d007072acbc8df922d8ae58648547ba5a2c1cb205b122c7d40d6cff7151", arch = "any",
    needs = ["cronie"],
    description = "dinit service scripts for cronie")
artix("cronie-openrc", "20261208-1", "bbb6e604e172e8c55664667dc00d96de73bb4a7e91087530ff2a5a16ef6fa2d0", arch = "any",
    needs = ["cronie"],
    description = "OpenRC cronie init script")
artix("cronie-runit", "20260727-1", "92ca1b07bf36ff797688792f9c9efe77ffb3cb258fb6e5ccf7cec933f6b6d9ac", arch = "any",
    needs = ["cronie"],
    description = "runit service scripts for cronie")
artix("cronie-s6", "20261202-1", "63e6f780255078ae5e50a011db3f1183966c1837fced38f814bbb9885dc9f8c7", arch = "any",
    needs = ["cronie", "s6-base"],
    description = "s6-rc service scripts for cronie")
artix("cryptsetup", "2.8.9-1", "87b3f8ee62c936ffcb9eb9508dd25479afb226affc90887539a493c1efb935d7",
    needs = ["device-mapper", "glibc", "openssl", "popt", "util-linux-libs", "json-c"],
    description = "Userspace setup tool for transparent encryption of block devices using dm-crypt")
artix("cryptsetup-dinit", "20240522-1", "ee717191d778ce6145f806ffc6cc6444707206f0f2a91aecf652a421c1062217", arch = "any",
    needs = ["cryptsetup-scripts", "dinit-rc"],
    description = "dinit stage1 script for cryptsetup")
artix("cryptsetup-openrc", "20261208-1", "1234a7f61765812fb1b2cb54a103106f1c4bb87775f1cd74338a13e352106c5f", arch = "any",
    needs = ["cryptsetup"],
    description = "OpenRC cryptsetup init script")
artix("cryptsetup-runit", "20220813-1", "60eb38c5e2a000a22a8fcf8f20ea2ccf2c63257c223f07e6a6d40a3cc7b5bf36", arch = "any",
    needs = ["cryptsetup", "runit-rc"],
    description = "runit stage1 script for cryptsetup")
artix("cryptsetup-s6", "20261202-1", "c5eb2febf56f94e3e68d2d1d7a3d96fceebd6ad86d2fec69f2ea8bc7e71f8024", arch = "any",
    needs = ["cryptsetup", "s6-base"],
    description = "s6-rc service scripts for cryptsetup")
artix("cryptsetup-scripts", "2.7.2-1", "9b2d24a32e559e6f2a4ce2ea53924fa1f51df07044c20f7585732b704334b279",
    needs = ["cryptsetup"],
    description = "cryptsetup supporting scripts by Debian")
artix("curl", "8.24.0-1", "bdd04348507d92251335dae7876880236cb5cab13e0dc2224f11da609f772e09",
    needs = ["ca-certificates", "brotli", "krb5", "libidn2", "libnghttp2", "libnghttp3", "libngtcp2", "libpsl", "libssh2", "openssl", "zlib", "zstd"],
    description = "command line tool and library for transferring data with URLs")
artix("dash", "0.5.13.5-1", "a629da42a7e49974abfffa5f52a9060cefeca1202d61aba3cd342abbf5764a53",
    needs = ["glibc", "libedit"],
    description = "POSIX compliant shell that aims to be as small as possible")
artix("db", "6.2.32-4", "1c5df86eb3349be995fbfd8bc00efc6175571e4450110ee90862ad2ab37ee717",
    needs = ["libgcc", "libstdc++", "bash"],
    description = "The Berkeley DB embedded database system")
artix("db5.3", "5.3.28-7", "6e4663fb01a13f3a513c42dfe4f42e14f4318481aaf9a872a871b7b0f344dac4",
    needs = ["libgcc", "libstdc++", "bash"],
    description = "The Berkeley DB embedded database system v5.3")
artix("dbus", "1.16.6-1", "f7686c28841a03511c957fd6e0fd196a9d8698d5683529ccbc06a4a9e78f488f",
    needs = ["audit", "expat", "glibc", "libcap-ng", "libelogind", "libx11"],
    description = "Freedesktop.org message bus system")
artix("dbus-dinit", "20250819-3", "d587bbf832df5e1a2fa482fb2b647eb6c5794af46bb3241ee9597fddb148d243", arch = "any",
    needs = ["dbus", "bash"],
    description = "dinit service scripts for dbus")
artix("dbus-dinit-user", "20250819-3", "86e879709a5cd99da8ebf3b4f37eae12d547d71938cd7ebdca98282387eea257", arch = "any",
    needs = ["dbus", "bash", "dinit-base"],
    description = "dinit service scripts for dbus")
artix("dbus-docs", "1.16.6-1", "a015848babadb1b447016718bf679adb2a1a6813f77f03b8de607574656108fb",
    description = "Freedesktop.org message bus system - Documentation")
artix("dbus-openrc", "20261208-1", "33034e1ac372a46e5b6f3f03b5df4aa3597adb98a4546d5e9c7a290fffe7ee73", arch = "any",
    needs = ["dbus"],
    description = "OpenRC dbus init script")
artix("dbus-s6", "20261202-1", "e4651bf4ea0cc7c9325046dcc435cc523dff245fab59df29cbbfedb36ec2960f", arch = "any",
    needs = ["dbus", "s6-base"],
    description = "s6-rc service scripts for dbus")
artix("debugedit", "5.4-1", "b286d506604d854d3ab6232d81d21fe0a5527401d4f0bc98b6a048a8829ddeb2",
    needs = ["glibc", "libelf", "xxhash", "cpio", "elfutils", "gdb"],
    description = "Tool to mangle source locations in .debug files")
artix("debuginfod", "0.197-1", "6692ba50d0bcd4ead29c36506233bfe7ba02a8233727357ada226b014d66c438",
    needs = ["glibc", "json-c", "libarchive", "libelf", "libgcc", "libmicrohttpd", "libstdc++", "sqlite", "xz"],
    description = "Handle ELF object files and DWARF debugging information (debuginfod)")
artix("device-mapper", "2.03.44-1", "53b8bf61a61a32bd12145a47a9a2cbacc0a56bcc4a4127de18f5ba1b43f0e26e",
    needs = ["bash", "glibc", "libgcc", "libudev"],
    description = "Device mapper userspace library and tools")
artix("device-mapper-dinit", "20211029-4", "921202e674a951d6d60515b89fff40331c2aec1c3ea3932d3f92c286aca76d75", arch = "any",
    needs = ["device-mapper"],
    description = "dinit service scripts for device-mapper")
artix("device-mapper-openrc", "20261208-1", "61ed6a71a4d629c2f55f5c8a88fef08100b3e1d6f0c3800eabbb4d0301fa6679", arch = "any",
    needs = ["device-mapper"],
    description = "OpenRC device-mapper init script")
artix("device-mapper-runit", "20180429-3", "9d6e624b26d2f58ddb6b185b720fd89db2d22103541d41853973bcae76459e54", arch = "any",
    needs = ["device-mapper"],
    description = "runit service scripts for device-mapper")
artix("device-mapper-s6", "20261202-1", "cb0f7300334696184630c02674e20aa9c58062af7e397cac9fa5b758f0e3d229", arch = "any",
    needs = ["device-mapper", "s6-base"],
    description = "s6-rc service scripts for device-mapper")
artix("dhcpcd-dinit", "20230205-3", "39d4ede59004375036375199c738d3ffafae0d9747e1a7e0b2754080c4b3a30c", arch = "any",
    needs = ["dhcpcd"],
    description = "dinit service scripts for dhcpcd")
artix("dhcpcd-runit", "20200620-2", "58bd13c20f1839fc2c2ddc158edee05a38e8cee3ef78e5bbf2c019b5bd4b4a8e", arch = "any",
    needs = ["dhcpcd"],
    description = "runit service scripts for dhcpcd")
artix("dhcpcd-s6", "20261202-1", "aa2f68095b0625f99bfc169e2f91bd8336cb5e80a2bb6fa42bcb7cb43362d0a4", arch = "any",
    needs = ["dhcpcd", "s6-base"],
    description = "s6-rc service scripts for dhcpcd")
artix("diffutils", "3.12-2", "1fa22cae164203aefc6439604fad1deee662ccd6d8d00143ae1367e1a22421bc",
    needs = ["glibc", "bash"],
    description = "Utility programs used for creating patch files")
artix("ding-libs", "0.7.0-1", "0656208e03732d9f13556a8d980357bbf48c12123b3e5046af2e044743f0e135",
    needs = ["glibc"],
    description = "\"DING is not GNU\" helper libraries for SSSD and FreeIPA")
artix("dinit", "0.23.0-1", "98a527b7cd57ef5c2c86ba0f2e052f98fbbc0167f77422e1e8802d629428e688",
    needs = ["dinit-base", "dinit-rc", "libgcc", "libstdc++", "glibc", "bash"],
    description = "Service monitoring/init system -- init package")
artix("dinit-base", "0.23.0-1", "cfc047dca7f4929c565c47ef1f1661076f7348dc12cfa37ae0ad1d3274aefe6e",
    needs = ["glibc", "libcap", "libgcc", "libstdc++"],
    description = "Service monitoring/init system -- base package")
artix("dinit-rc", "0.6.7-1", "53fa3a7d70de9e3a0fcefc6fe753655f88ab5394b954e57476e615c493f995e0",
    needs = ["artix-cgroups", "bash", "dbus", "glibc", "udev"],
    description = "rc files for dinit")
artix("dmraid", "1.0.0.rc16.3-15", "32ec2b3cae9397b7b05a71de2fd22ceb40ba2347d62e0eba452a07ddaa9c0051",
    needs = ["device-mapper"],
    description = "Device mapper RAID interface")
artix("dnssec-anchors", "20250524-1", "c7257195998648ddf84f722755224ce8f8b2b817285dc2992659a8071c3a6519", arch = "any",
    description = "DNSSEC trust anchors for the root zone")
artix("dosfstools", "4.2-5", "c31bf82a14093ba25285962710d3c72d9ab19456d73a309e7f99af0fbc762d35",
    needs = ["glibc"],
    description = "DOS filesystem utilities")
artix("e2fsprogs", "1.47.4-1", "f1019b6fbf054fb2537105ccd3f94f1d333cace69f80b073bc85165234a61428",
    needs = ["bash", "util-linux-libs"],
    description = "Ext2/3/4 filesystem utilities")
artix("efibootmgr", "18-4", "31a874999573e222b27c2d481d25922248b5f6216ceba3f33bfc6f8486a006ba",
    needs = ["glibc", "popt", "efivar"],
    description = "Linux user-space application to modify the EFI Boot Manager")
artix("efivar", "39-2", "acc06a290c6cfc437d67e0e5db6bba6dea23e7441f067325c592ef1bad59407e",
    needs = ["glibc"],
    description = "Tools and libraries to work with EFI variables")
artix("egummiboot", "262.2-4", "11b65a43d5e954a5a52b8e3bfbfd0237c8ebc11947c548940ee9682eb3490354",
    needs = ["glibc", "libgcc", "bash"],
    description = "the gummiboot bootloader")
artix("elfutils", "0.197-1", "38936d8fcdb3baed8c73e7580a32b6b22ad8de7d72824dff5a13a2b433a5a428",
    needs = ["glibc", "json-c", "libarchive", "libelf", "libgcc", "libstdc++", "bash"],
    description = "Handle ELF object files and DWARF debugging information (utilities)")
artix("elogind", "257.16-1", "6c4d3255fa50e91148d31af88771496ae038183870e01a854cb0609787bc783c",
    needs = ["libgcc", "glibc", "acl", "audit", "dbus", "kexec-tools", "libcap", "libelogind", "pam", "udev", "util-linux", "util-linux-libs"],
    description = "The systemd project's logind, extracted to a standalone package")
artix("elogind-dinit", "20240527-1", "c5153333cbf646b6725f622d8642610cbf6b5be52c0799a5e9fb4c47910c23ac", arch = "any",
    needs = ["elogind"],
    description = "dinit service scripts for elogind")
artix("elogind-openrc", "20261208-1", "7bc5106f148c836822c508c5edd72ffaf89c01bfa15c50ebb20e88de07b0ff08", arch = "any",
    needs = ["elogind"],
    description = "OpenRC elogind init script")
artix("elogind-s6", "20261202-1", "610b909e06b7b4f96520a3e017fc9b3950ba41f334c8dca49f3de068777b70c7", arch = "any",
    needs = ["elogind", "s6-base"],
    description = "s6-rc service scripts for elogind")
artix("eshutdown", "262.2-4", "30aac76751e39854fa3dead630bc448bfa081cb0722df57709c0ecdd008e0a8d",
    needs = ["glibc", "libgcc"],
    description = "the extracted shutdown binary")
artix("esysusers", "262.2-4", "4586788ca19309c1b2154b4baa7f5962eec20d6f1cafaa1dc8a20edff1380c81",
    needs = ["glibc", "libgcc"],
    description = "the sysusers.d binary")
artix("etmpfiles", "262.2-4", "95f922c03b98215981fdb70077e74516c3f024ed5a81e1ef09fd1642ddd0c97a",
    needs = ["glibc", "libgcc"],
    description = "the tmpfiles.d binary")
artix("eukify", "262.2-4", "13c300a153d6d3e59e3649b0aba7ed1d7cff9f834780d3db176e8b0d5db1fcfb",
    needs = ["egummiboot", "binutils", "python", "python-cryptography", "python-pefile"],
    description = "Combine kernel and initrd into a signed Unified Kernel Image")
artix("execline", "2.10.0.0-1", "7ae9c5eb8fd2e1436867282969273818ac10a430300f1d9383152451be95074b",
    needs = ["glibc", "skalibs"],
    description = "A small scripting language, to be used in place of a shell in non-interactive scripts.")
artix("expat", "2.11.0-1", "59e1960032d4aaf56667ef5f380f9c690da1fb499ec850b71b2b085908c8f008",
    needs = ["glibc"],
    description = "An XML parser library")
artix("fakeroot", "2:1.37.2-1", "13efb2e0397d5fbde4dd3bb27d0a3ad62afc60c502d4a54268dd1c640404323b",
    needs = ["glibc", "filesystem", "sed", "util-linux", "bash"],
    description = "Tool for simulating superuser privileges")
artix("file", "5.48-1", "34f2fec06d187bdf1350c4188f59dec8d2be73e6302d9091edfe4d0239dbb8f8",
    needs = ["glibc", "bzip2", "libseccomp", "xz", "zlib", "zstd"],
    description = "File type identification utility")
artix("filesystem", "2026.09.10-1", "29bb5e76eaf9cf029cf54dda520982ecb6c173dc6b44b00ba9758d3740de2b5b", arch = "any",
    needs = ["iana-etc"],
    description = "Base Artix Linux files")
artix("findutils", "4.11.0-1", "851ded0a5d9c9565469ba81894122057075e3834bfdad46d9bf7621133dca0c5",
    needs = ["glibc"],
    description = "GNU utilities to locate files")
artix("flex", "2.7.15-1", "5924351ae5609edb3ae518660fb9d95e1335f83f31da4ba18e8441475e74afe6",
    needs = ["glibc", "m4", "bash"],
    description = "A tool for generating text-scanning programs")
artix("fuse2fs", "1.47.4-1", "22af715c624c469c9a1818ec39adbe24835b06baebd35f5475ae2d8e7b92049b",
    needs = ["fuse3", "e2fsprogs"],
    description = "Ext2/3/4 filesystem driver for FUSE")
artix("gawk", "5.4.1-1", "38312e5a5428fffe1b9e3277749be137e87235ca883e3a05a525d4aa060a7309",
    needs = ["bash", "glibc", "mpfr"],
    description = "GNU version of awk")
artix("gc", "8.2.12-1", "dccbe4116d5b1e6e834fc552488cc4fb670a0acb3f1cd9b2d26ebe8708d6ae4b",
    needs = ["gcc-libs"],
    description = "A garbage collector for C and C++")
artix("gcc", "16.2.1+r23+gd564253eb6c8-1", "9ebbbcfb72bbca77b1c6abd7be76c51f8d32f2ac99a42e3e3ef93a756dbd4db0",
    needs = ["libasan", "libgcc", "libhwasan", "liblsan", "libstdc++", "libtsan", "libubsan", "binutils", "glibc", "gmp", "libisl", "libmpc", "mpfr", "zlib", "zstd"],
    description = "The GNU Compiler Collection - C and C++ frontends")
artix("gcc-ada", "16.2.1+r23+gd564253eb6c8-1", "ccbd7355db6a36e6c6da0858f6d07e65a2ba56befac987e2ece0c04e3d857d2b",
    needs = ["gcc", "glibc", "gmp", "libgcc", "libisl", "libmpc", "mpfr", "zlib", "zstd"],
    description = "Ada front-end for GCC (GNAT)")
artix("gcc-d", "16.2.1+r23+gd564253eb6c8-1", "02a5cc817e88dfd0f12dde008ee6f61f4506150c151282151ff3483d1b7fe84d",
    needs = ["gcc", "glibc", "gmp", "libgphobos", "libisl", "libmpc", "mpfr", "zlib", "zstd"],
    description = "D frontend for GCC")
artix("gcc-fortran", "16.2.1+r23+gd564253eb6c8-1", "e9cc00c6b1960325faa159d8c59f681125ae3086e285f3f1f4aab9cd7911c591",
    needs = ["gcc", "glibc", "gmp", "libgfortran", "libisl", "libmpc", "mpfr", "zlib", "zstd"],
    description = "Fortran front-end for GCC")
artix("gcc-gcobol", "16.2.1+r23+gd564253eb6c8-1", "f26ba2b6f7b85e8fb4867d6683f0f2edfb8c497c82a8e35b98d201ca4525ae5d",
    needs = ["gcc", "glibc", "gmp", "libgcobol", "libisl", "libmpc", "mpfr", "zlib", "zstd"],
    description = "Cobol frontend for GCC")
artix("gcc-go", "16.2.1+r23+gd564253eb6c8-1", "4477e192bbba7e2b45516d8e27a5bcd9f4e5c62c8f2e716bee234cdca114d7fe",
    needs = ["gcc", "glibc", "gmp", "libgo", "libisl", "libmpc", "mpfr", "zlib", "zstd"],
    description = "Go front-end for GCC")
artix("gcc-libs", "16.2.1+r23+gd564253eb6c8-1", "1370be05c782c88d68b109e725485d923afbeb8acf5fd22e797022c5471d1eb1",
    needs = ["glibc", "libasan", "libatomic", "libgcc", "libgfortran", "libgomp", "libhwasan", "liblsan", "libobjc", "libquadmath", "libstdc++", "libtsan", "libubsan"],
    description = "Runtime libraries shipped by GCC")
artix("gcc-m2", "16.2.1+r23+gd564253eb6c8-1", "a81ed1dccad5b9ee9506816b02374f15a3b8a3f09bcb1a20f08b36202e331407",
    needs = ["gcc", "glibc", "gmp", "libgm2", "libisl", "libmpc", "mpfr", "zlib", "zstd"],
    description = "Modula-2 frontend for GCC")
artix("gcc-objc", "16.2.1+r23+gd564253eb6c8-1", "afe0eef6d11eb1b9772b4713829bb29a7ad90a762641b76f43a9ef73d8406ee4",
    needs = ["gcc", "glibc", "gmp", "libisl", "libmpc", "libobjc", "mpfr", "zlib", "zstd"],
    description = "Objective-C front-end for GCC")
artix("gcc-rust", "16.2.1+r23+gd564253eb6c8-1", "f3d6947b3f4a3e6b97cc28ebb69bfb523e5e8ebc965237fd44a0dba509efbaef",
    needs = ["gcc", "glibc", "gmp", "libisl", "libmpc", "mpfr", "zlib", "zstd"],
    description = "Rust frontend for GCC")
artix("gdbm", "1.26-2", "26a636558f2532793f1e73f8979fff76788cf55f5de98b3a1a29f65606ed6709",
    needs = ["glibc", "bash", "readline"],
    description = "GNU database library")
artix("gettext", "1.0-2", "86734c33de194c32986287f56313497563ab73560f0d4dc031051935a66aa70f",
    needs = ["acl", "attr", "curl", "glibc", "json-c", "libgcc", "libgomp", "libstdc++", "gnulib-l10n", "libunistring", "libxml2", "ncurses", "bash"],
    description = "GNU internationalization library")
artix("glib2", "2.90.2-1", "28b0245f0a82c338d416409ebdbcdc9a1c1afa5a97ffa45c820d1267df972d55",
    needs = ["bash", "glibc", "libffi", "libsysprof-capture", "pcre2", "util-linux-libs", "zlib"],
    description = "Low level core library")
artix("glib2-devel", "2.90.2-1", "ec0cb6809dd29882b2f3939d3acadd7719501ac53abfb18e2ca18e4cbe2d1926",
    needs = ["glib2", "glibc", "libelf", "python", "python-packaging"],
    description = "Low level core library - development tools")
artix("glib2-docs", "2.90.2-1", "a9d32dbbd81be05fc9d28f929763e295c70df24737b2d38acb2e16e58e9cc261",
    description = "Low level core library - documentation")
artix("glibc", "2.44+r95+ga19add984c22-1", "2fe66ffae5f5f6a50b76bcbf40c1d7a743ab2492e8b879a48c78ceedd8c31e74",
    needs = ["linux-api-headers", "tzdata", "filesystem"],
    description = "GNU C Library")
artix("glibc-locales", "2.44+r95+ga19add984c22-1", "8282686f1fa6bf9901994fc0a7aefcad76da9f2825e51c5ffc0ba6cb6ace70b0",
    needs = ["glibc"],
    description = "Pregenerated locales for GNU C Library")
artix("gmp", "6.3.0-3", "62793fa903eaa17f6a1c15a292eb4a5f7409944be6cd1d529852540eedb1e147",
    needs = ["libgcc", "libstdc++", "glibc"],
    description = "A free library for arbitrary precision arithmetic")
artix("gnulib-l10n", "20241231-1", "828eec247c99b5575d5ea85e0e6515bd359d81d30af5aaf6409ae3feb7c37233", arch = "any",
    description = "The Gnulib localizations")
artix("gnupg", "2.4.9-4", "6ea67d3f0bf8c38bd3a80eb0e976a9422011fd082a16cb3ecbc009db87934e5b",
    needs = ["glibc", "gnutls", "libgcrypt", "libgpg-error", "libksba", "libldap", "libusb", "pinentry", "bash", "sqlite", "tpm2-tss", "zlib", "bzip2", "libassuan", "npth", "readline"],
    description = "Complete and free implementation of the OpenPGP standard")
artix("gnutls", "3.8.14-1", "82170445efc6f8d777f6a7192ecb51d51a6d00049cbc9dbf37b48eeb8997de4a",
    needs = ["glibc", "gmp", "libtasn1", "zlib", "nettle", "leancrypto", "libstdc++", "libgcc", "libp11-kit", "libidn2", "zstd", "libunistring", "brotli"],
    description = "A library which provides a secure layer over a reliable transport layer")
artix("gpgme", "2.3.1-1", "143fb24f30651ecd40c89854d8ca780f612a001576c22ee5c63c8839265f77f6",
    needs = ["glibc", "libassuan", "libgpg-error", "gnupg"],
    description = "C wrapper library for GnuPG")
artix("gpm", "1.20.7.r38.ge82d1a6-7", "5ffa160ef064bb281cd475ed78efbdfb6125c37c1e50ec2935a6dc861cb39aa4",
    needs = ["bash", "procps-ng"],
    description = "A mouse server for the console and xterm")
artix("gpm-dinit", "20211029-3", "daa3a110a64aee4b7d9ec4dabed8e34e62ed045ed30831305494c72726033878", arch = "any",
    needs = ["gpm"],
    description = "dinit service scripts for gpm")
artix("gpm-openrc", "20261208-1", "79aaff6537f726b00104c23df173693f8a0308deae2d99b8f2e152744cb86c29", arch = "any",
    needs = ["gpm"],
    description = "OpenRC gpm init script")
artix("gpm-runit", "20180226-3", "a241a56d9bac0394f57f008d1ce1d84eae8cbb1d5075efe05b219dbe605fb7f9", arch = "any",
    needs = ["gpm"],
    description = "runit service scripts for gpm")
artix("gpm-s6", "20261202-1", "0e9c94dad86aaa6d0852fc8d26a99e566774865709f2c08d78c9f95372f5afd7", arch = "any",
    needs = ["gpm", "s6-base"],
    description = "s6-rc service scripts for gpm")
artix("grep", "3.12-2", "20bfb3ea86e923aea19c8a37f52558d5756c065a5faec6d6b1327aa7ccbb014b",
    needs = ["glibc", "pcre2"],
    description = "A string search utility")
artix("groff", "1.24.2-1", "54347707194f382ac3ba5454becc6d06e29011adb3cfa3e3be0b5130c8ae9f46",
    needs = ["glibc", "libgcc", "libstdc++", "perl"],
    description = "GNU troff text-formatting system")
artix("grub", "2:2.16-1", "e4cc8feef79b690f4f14f6cd9e1579ff8727a8a20416c41b1d65bc6d54a434ab",
    needs = ["device-mapper", "gettext", "bash", "xz"],
    description = "GNU GRand Unified Bootloader (2)")
artix("gssproxy", "0.9.3-2", "adcc0ce1af5c61959681f98fe6bb6794bc59abe793fc3184e1b6953c300dc84d",
    needs = ["libverto", "popt", "ding-libs", "krb5", "glibc"],
    description = "GSSAPI Proxy")
artix("guile", "3.0.12-1", "5ce5a678db0a7d10d230a130b06b63b0e869c84f1e18817e985999388c5e756c",
    needs = ["gmp", "ncurses", "libunistring", "gc", "libffi", "libxcrypt"],
    description = "Portable, embeddable Scheme implementation written in C")
artix("gzip", "1.15-1", "c00d9713f92c946fa619f3341f1978371cae0d0f5aa803d0ccd6814c2fecd523",
    needs = ["glibc", "bash", "coreutils", "sed"],
    description = "GNU compression utility")
artix("hdparm", "9.65-3", "9a7d44ff9b46f767b673dc89c6fed68bbc88172068e780f6a7d8aff1559edef6",
    needs = ["glibc"],
    description = "A shell utility for manipulating Linux IDE drive/driver parameters")
artix("hdparm-dinit", "20250815-1", "3c43d21dd71f926a73dc2bbbda3ceba2a22f6f4094147e4685295b0988a6d237", arch = "any",
    needs = ["hdparm"],
    description = "dinit stage1 script for hdparm")
artix("hdparm-openrc", "20261208-1", "0e30a713450d342378f28096c2af2708281ef34d387fef2b2cf11c4e6b4df4b1", arch = "any",
    needs = ["hdparm"],
    description = "OpenRC hdparm init script")
artix("hdparm-runit", "20210407-2", "e72ad85da611173f98cc59a50532c59f3e5a1e64a3a61397e903849f2175233f", arch = "any",
    needs = ["hdparm", "runit-rc"],
    description = "runit stage1 script for hdparm")
artix("hdparm-s6", "20261202-1", "113766a2712b716a12532b2882bd85001771865e5799bd8326cffab335a2dccc", arch = "any",
    needs = ["hdparm", "s6-base"],
    description = "s6-rc service scripts for hdparm")
artix("hwdata", "0.412-1", "b9d387967cb85bdfeca7b0c4106a1efd898ca95c3bc8011a3988f98be4b13d9e", arch = "any",
    description = "hardware identification databases")
artix("iana-etc", "20260617-1", "4b83721a8d48d08ad330058cca8174508624b8a4dfec9084cbc93093327961ea", arch = "any",
    description = "/etc/protocols and /etc/services provided by IANA")
artix("icu", "78.3-1", "2e7410f2ae9d38c7ae38cd645e05ff7a745a297dc31031e7f04c0ba0e2281843",
    needs = ["glibc", "libstdc++", "libgcc", "bash"],
    description = "International Components for Unicode library")
artix("inetutils", "2.8-1", "5a45a4d58446f38cecd6f0d04fca365a32a69a2da3df07257788f3c8490aff14",
    needs = ["glibc", "libcap", "libxcrypt", "ncurses", "pam", "readline"],
    description = "A collection of common network programs")
artix("iproute2", "7.3.0-1", "9e0dc4e8dac2a2979061a454a5d26b1a9aa1f42b612895a0920f03b11b3a12bb",
    needs = ["glibc", "iptables", "libcap", "libelf", "libbpf"],
    description = "IP Routing Utilities")
artix("iptables", "1:1.8.13-1", "b3f9032d6a6f7a888b7a6ecd667a37b8067ca240ae909bb2b013ba1307521e7f",
    needs = ["bash", "glibc", "libmnl", "libnetfilter_conntrack", "libnfnetlink", "libnftnl", "libpcap", "nftables"],
    description = "Linux kernel packet control tool (using nft interface)")
artix("iptables-dinit", "20211029-6", "ebd331a1733ab6ac84e5ca20c9d19ebe66a59875cf8fa39791afd744185414b0", arch = "any",
    needs = ["iptables"],
    description = "dinit service scripts for iptables")
artix("iptables-legacy", "1:1.8.13-1", "ba00236ddd5c77244d8f5bdd5ae6b8f0503c4d8d86ab2171e98a56b6c7fdf43a",
    needs = ["bash", "glibc", "libmnl", "libnetfilter_conntrack", "libnfnetlink", "libnftnl", "libpcap"],
    description = "Linux kernel packet control tool (using legacy interface)")
artix("iptables-nft", "1:1.8.11-2", "12cf3874bcc98c51d8bb38fb6d041851a1862e517a0d05c4fbb28c9320fc51e7",
    needs = ["libnftnl", "libpcap", "libnfnetlink", "libnetfilter_conntrack", "bash", "nftables"],
    description = "Linux kernel packet control tool (using nft interface)")
artix("iptables-openrc", "20261208-1", "65771b2ccd19448ea7fa4bece1897635513742c7913486154ac94d9e3c420119", arch = "any",
    needs = ["iptables"],
    description = "OpenRC iptables init script")
artix("iptables-runit", "20200613-3", "1a0aac9e47bbf189ec00595cab8a2fb7a576c48e32b44cf9239a1abd847d5c3a", arch = "any",
    needs = ["iptables"],
    description = "runit service scripts for iptables")
artix("iptables-s6", "20261202-1", "870d3e716efae8e90d7ac6c2c5607e46ac301528fdf06a0190295c8bb34d6a27", arch = "any",
    needs = ["iptables", "s6-base"],
    description = "s6-rc service scripts for iptables")
artix("iputils", "20250605-1", "dc2eead9edc1ba0efdb7afe05d9085a999247c044454493d4f22896343ebbe33",
    needs = ["libcap", "libidn2"],
    description = "Network monitoring tools, including ping")
artix("iw", "6.17-1", "666b545e6cabff6ca7ee5bf2f262385cd20dbacbc821eb246533cb589b442800",
    needs = ["libnl"],
    description = "nl80211 based CLI configuration utility for wireless devices")
artix("jansson", "2.15.1-1", "d4c1d26f42b4b52815069527be3203393befda98d600d57da18bb144ade2a345",
    needs = ["glibc"],
    description = "C library for encoding, decoding and manipulating JSON data")
artix("jfsutils", "1.1.15-9", "07d652c96948cc43b60640807cd29fa4cf5eec1ff9194b84cc9072246b2c2c5a",
    needs = ["util-linux"],
    description = "JFS filesystem utilities")
artix("json-c", "0.19-1", "fac6235abfc6653be31966df7a52c73fa17bc3ce03730230ccef8a9082ef5b81",
    needs = ["glibc"],
    description = "JSON implementation in C")
artix("kbd", "2.10.0-1", "15fcb2785126888de1c6f14d6234447b8a760594f59170e61144eb6227092110",
    needs = ["glibc", "gzip", "pam"],
    description = "Keytable files and keyboard utilities")
artix("keyutils", "1.6.3-4", "0c995fb064293a3fa67b350df807eee68edc19cdebaff1d4ee27c1e4e691d8ed",
    needs = ["glibc", "bash"],
    description = "Linux Key Management Utilities")
artix("kmod", "34.4-1", "0ab2d755566f6f878ef7d526abd9a7fd4e9795265ec8ccff031e8cc4d16c0e98",
    needs = ["glibc", "zlib", "openssl", "xz", "zstd"],
    description = "Linux kernel module management tools and library")
artix("krb5", "1.22.2-2", "c8e578b56ee60816d9fb61f989c6d5e3acf228bf7735f6be09eadddffe9978a4",
    needs = ["bash", "e2fsprogs", "glibc", "keyutils", "libldap", "libverto", "openssl", "lmdb"],
    description = "The Kerberos network authentication system")
artix("krb5-dinit", "20230907-2", "6c02762310ca527ed6c810a57904467f66e1f2f6cf2e0201e0144d67042e77f5", arch = "any",
    needs = ["krb5"],
    description = "dinit service scripts for krb5")
artix("krb5-openrc", "20261208-1", "683ccb4f3655701bd0dd2d1f97ce3cbff4b8378493964ca4fa5dd91a39a0cf10", arch = "any",
    needs = ["krb5"],
    description = "OpenRC krb5 init script")
artix("krb5-runit", "20180605-5", "e4bb0fe26a5b7275221b2851344d80abf319c21abac34513f7f12623f4266beb", arch = "any",
    needs = ["krb5"],
    description = "runit service scripts for krb5")
artix("krb5-s6", "20261202-1", "3d4bd4e62adf3c71a0b047e586ded1499b668f07491fa600300f0454608a215e", arch = "any",
    needs = ["krb5", "s6-base"],
    description = "s6-rc service scripts for krb5")
artix("ldns", "1.9.2-2", "2656ed19ab5c6ecb5fd385b8effd89e33a35fad9d68266f9897d7a39a1a1a3d9",
    needs = ["openssl", "dnssec-anchors"],
    description = "Fast DNS library supporting recent RFCs")
artix("leancrypto", "1.9.1-1", "78e7a4f9a8dff95eceb6b7776cf0444ab45001121a63971e9db34eebf1072812",
    needs = ["glibc"],
    description = "Lean cryptographic library usable for bare-metal environments")
artix("lemon", "3.55.0-1", "39d8514a6b6bda99e55111116737f76179be0457f7f255cd370995abd9dc1aaa",
    needs = ["glibc"],
    description = "A parser generator")
artix("less", "1:710-1", "8fcda6d73219fc4080665509e8511c053ee6a7949876b212aaf8bdc7f6370875",
    needs = ["glibc", "ncurses", "pcre2"],
    description = "A terminal based program for viewing text files")
artix("lib32-gcc-libs", "16.2.1+r23+gd564253eb6c8-1", "864fb7e61a6a95695b76239ad8392bfd4c584ac4279f3802cb1bd767889a19e1",
    needs = ["lib32-glibc"],
    description = "32-bit runtime libraries shipped by GCC")
artix("lib32-glibc", "2.44+r95+ga19add984c22-1", "7c8265c3d3021ab89bd45c66af1d8ab83026c4957bea4e599360328c3ba02e4a",
    needs = ["glibc"],
    description = "GNU C Library (32-bit)")
artix("lib32-libltdl", "2.6.2-5", "5b4e4ca73608ecc23a9d91a23ce6b5fce87394eaead679a05d1e444baadc5b01",
    needs = ["bash", "tar", "lib32-glibc", "libtool"],
    description = "A generic library support script")
artix("libaio", "0.3.113-5", "ef690b8514c82927450ca5098b35ea463b8ccbad5afa553e47169ade9bda8b65",
    needs = ["glibc"],
    description = "The Linux-native asynchronous I/O facility (aio) library")
artix("libarchive", "3.8.11-2", "c376289b714fdea8f463c218a649bb67215d78641d6e2115a9cb9cbc8baa3d28",
    needs = ["acl", "bzip2", "glibc", "libxml2", "lz4", "openssl", "xz", "zlib", "zstd"],
    description = "Multi-format archive and compression library")
artix("libasan", "16.2.1+r23+gd564253eb6c8-1", "bdec847d8aa957edd178e50f216d1685fab9010dbaadcaa918c9a0fb75355726",
    needs = ["glibc", "libgcc", "libstdc++"],
    description = "Address Sanitizer runtime library shipped by GCC")
artix("libassuan", "3.0.1-1", "591a6bfa50e661cfc25b72bc5e51029925383d159f41b02a6e7782ab635584fe",
    needs = ["glibc", "libgpg-error", "bash"],
    description = "IPC library used by some GnuPG related software")
artix("libatomic", "16.2.1+r23+gd564253eb6c8-1", "3c781c017fea7c0b18eb58387e1c97a6a02070ef3b08fa0608b2dd01d005dd69",
    needs = ["glibc"],
    description = "GNU Atomic library shipped by GCC")
artix("libbpf", "1.8.0-1", "d46b29b4a146aeeee226b5410596e548d47a35e1f3cfb96ac86fd7a24d2948fc",
    needs = ["glibc", "libelf", "linux-api-headers", "zlib"],
    description = "Library for loading eBPF programs and reading and manipulating eBPF objects from user-space")
artix("libcap", "2.78-1", "043f4a1650613ab759d584ada6496142c41b70ec74b9a38e1436972b864488e0",
    needs = ["glibc", "pam"],
    description = "POSIX 1003.1e capabilities")
artix("libcap-ng", "1.0-1", "b4aac7c6d7e021c3cc056a6a4399d81170cb88d7998d62cb0f9c7eacce6ee941",
    needs = ["glibc"],
    description = "A library for Linux that makes using posix capabilities easy")
artix("libcurl-compat", "8.24.0-1", "db61fe0d19b39f6f301ae4a100b0f67f98a4b26d44a2ac5c2124b6183edb5a5a",
    needs = ["ca-certificates", "brotli", "krb5", "libidn2", "libnghttp2", "libnghttp3", "libngtcp2", "libpsl", "libssh2", "openssl", "zlib", "zstd"],
    description = "command line tool and library for transferring data with URLs (no versioned symbols)")
artix("libcurl-gnutls", "8.24.0-1", "3561f89c4b971fe846aac93861b21238de0a9833d209119fde0f7991d1c3f180",
    needs = ["ca-certificates", "brotli", "gnutls", "krb5", "libidn2", "libnghttp2", "libnghttp3", "libngtcp2", "libpsl", "libssh2", "nettle", "zlib", "zstd"],
    description = "command line tool and library for transferring data with URLs (no versioned symbols, linked against gnutls)")
artix("libedit", "20260512_3.1-1", "35863cf2baa2c966b3eeaab651d1087c2763957f1c53f79cfa64ce9924b44fd5",
    needs = ["glibc", "ncurses"],
    description = "Command line editor library providing generic line editing, history, and tokenization functions")
artix("libeinfo", "0.64.4-1", "97f805b2e5355ddcf0489d659c24637561b1d85162bfaf223d5778cdb236985b",
    needs = ["glibc"],
    description = "Pretty console informational display")
artix("libelf", "0.197-1", "5147396f617a66be3aab38fa6df130df68bb16093976e18876b4ab1461243119",
    needs = ["bzip2", "curl", "glibc", "json-c", "xz", "zlib", "zstd"],
    description = "Handle ELF object files and DWARF debugging information (libraries)")
artix("libelogind", "257.16-1", "cb55d18fa0869e111715917a5958f9764b5a5cbecdb1711af317815c02ec0912",
    needs = ["libgcc", "glibc", "libcap", "libudev"],
    description = "elogind client libraries")
artix("libevent", "2.1.13-3", "e8ec44eb9f865e3c4f5b9841a7fdc6d1b954400a5aab5da5fe1d4a434c4caff2",
    needs = ["glibc", "openssl"],
    description = "Event notification library")
artix("libevent-docs", "2.1.13-3", "c91b7593659fc49e7afda99237eaad70cf8cb8d8395e634a631dac5b8049746f",
    description = "Event notification library (documentation)")
artix("libffi", "3.8.3-1", "c1789cc57b4997a00dc3de85c8efc0fe6b28286f661a81e0e4aa863744d15196",
    needs = ["glibc"],
    description = "Portable foreign function interface library")
artix("libgcc", "16.2.1+r23+gd564253eb6c8-1", "c3cc991a325fc6f522a6e0554a19309e70da5651e354b607e4e0ccb9b69436b3",
    needs = ["glibc"],
    description = "Low-level runtime library shipped by GCC")
artix("libgccjit", "16.2.1+r23+gd564253eb6c8-1", "dc81362f352fb543200bf3c7b925b688f416f140b65091fb62a403f30f0ba7f5",
    needs = ["gcc", "glibc", "gmp", "libisl", "libmpc", "mpfr", "zlib", "zstd"],
    description = "Just-In-Time Compilation with GCC backend")
artix("libgcobol", "16.2.1+r23+gd564253eb6c8-1", "e27f4b6daab2e46a9597ff3231cbc611abc7ccc8d67756d39a1390bb0720063a",
    needs = ["glibc", "libgcc", "libstdc++", "libxml2"],
    description = "Cobol runtime libraries shipped by GCC")
artix("libgcrypt", "1.12.5-1", "fa24e8f7c2f91876b1f2bdb25af6c6c42d479323b4990fc4732cc39113a614bc",
    needs = ["libgpg-error", "glibc"],
    description = "General purpose cryptographic library based on the code from GnuPG")
artix("libgfortran", "16.2.1+r23+gd564253eb6c8-1", "26e1b002fcf4568d131e632dfc2e74ba510ccfcfb96a9ac9cd11614626d0a784",
    needs = ["glibc", "libgcc"],
    description = "Runtime libraries shipped by GCC")
artix("libgm2", "16.2.1+r23+gd564253eb6c8-1", "05ea86e2487833bdc93b33acbbdccfaa69a53bd535c8789d54123a9de4215915",
    needs = ["glibc"],
    description = "Modula-2 runtime libraries shipped by GCC")
artix("libgo", "16.2.1+r23+gd564253eb6c8-1", "4a3cb6245513e3334f903d7278ff1704f580523f5c9b7c6ea81ac9422f34464c",
    needs = ["glibc", "libgcc"],
    description = "Go runtime libraries shipped by GCC")
artix("libgomp", "16.2.1+r23+gd564253eb6c8-1", "0603d07598afcfa348689d413c2cc8ba871212e9bb20a74858822b8d6c3762dc",
    needs = ["glibc"],
    description = "OpenMP library shipped by GCC")
artix("libgpg-error", "1.62-1", "7edfc5d2a67eac658ebaf7dc3ea60b077169e9347e82d608a8108317847861dd",
    needs = ["glibc", "bash"],
    description = "Support library for libgcrypt")
artix("libgphobos", "16.2.1+r23+gd564253eb6c8-1", "392b1d27d9111cd549a541bf3904c04ddd12d767538c62f7724eab67ecd79d1c",
    needs = ["glibc", "libgcc"],
    description = "D runtime libraries shipped by GCC")
artix("libhwasan", "16.2.1+r23+gd564253eb6c8-1", "ace229b9b036ce82d5173f8da530da4ff042f8d27016ef711da61ec5316360bc",
    needs = ["glibc", "libgcc", "libstdc++"],
    description = "Hardware-assisted Address Sanitizer runtime library shipped by GCC")
artix("libidn2", "2.3.8-1", "02b3eb539d96a2e58a09ad6493e640bef480d0228c1b4fa6a32ce48773563436",
    needs = ["libunistring"],
    description = "Free software implementation of IDNA2008, Punycode and TR46")
artix("libinih", "62-2", "6531b411bdf3a996aeabf95b06d0b1458502a969f3a3b34424280ade898db514",
    needs = ["libgcc", "libstdc++", "glibc"],
    description = "A simple .INI file parser written in C")
artix("libisl", "0.28-1", "cab75fb26f44925a719deb5d09567722a1909f06730f9ee490d2bea3b836d3af",
    needs = ["gmp"],
    description = "Library for manipulating sets and relations of integer points bounded by linear constraints")
artix("libitm", "16.2.1+r23+gd564253eb6c8-1", "8640e01bf5cf4b7d7078f321af6c0f395c47b5fe166bdde4010d038008c89c19",
    needs = ["glibc", "libgcc"],
    description = "GNU Transactional Memory library shipped by GCC")
artix("libksba", "1.8.1-1", "eb152f0d5d5046d42ab4272786c57d7bea1f7ec874999768902b59023c728b9c",
    needs = ["bash", "libgpg-error", "glibc"],
    description = "Library for working with X.509 certificates, CMS data and related objects")
artix("libldap", "2.7.2-3", "a653eea4a2664aecc0e97b233f0dc032744786bddf316a974fc7b95fc6b595c3",
    needs = ["glibc", "libsasl", "openssl"],
    description = "Lightweight Directory Access Protocol (LDAP) client libraries")
artix("liblsan", "16.2.1+r23+gd564253eb6c8-1", "9e10618bdd824bca06c73eb7329570e341863c2919708046a4aaa5d89d5b5f79",
    needs = ["glibc", "libgcc", "libstdc++"],
    description = "Leak Sanitizer runtime library shipped by GCC")
artix("libmakepkg-dropins", "20-2", "f6d4ff1054d9c959f5c9769ce74e778e8ef34c2491a9d6357d51c0a339e81cef", arch = "any",
    needs = ["gawk", "bash", "coreutils", "findutils", "grep", "sed", "binutils"],
    description = "Features that can be dropped into libmakepkg to extend the functionality of makepkg")
artix("libmicrohttpd", "1.0.11-1", "ae5fda0d82907e1b9d13fde9436e6f4b4c3e06b4e8c0d3a7860da71b922c53e3",
    needs = ["glibc", "gnutls"],
    description = "a small C library that is supposed to make it easy to run an HTTP server as part of another application.")
artix("libmnl", "1.0.5-2", "699ed33c00e13faaf2756402710713206045202bf9932da30acde0249f48dd5b",
    needs = ["glibc"],
    description = "Minimalistic user-space library oriented to Netlink developers.")
artix("libmpc", "1.4.1-1", "241dfea8bbc5a11c650f714ac2dca762eb5b57a9c9182910bd4671abcd363598",
    needs = ["glibc", "gmp", "mpfr"],
    description = "Library for the arithmetic of complex numbers with arbitrarily high precision")
artix("libnetfilter_conntrack", "1.1.1-1", "e5fec24139e01649e3f1ad062fca86eb965e0f4fd1cf759a1b666526d3c78265",
    needs = ["glibc", "libnfnetlink", "libmnl"],
    description = "Library providing an API to the in-kernel connection tracking state table")
artix("libnfnetlink", "1.0.2-2", "22a5a85357116596c8952c367b1fa364bd35f01f67eb7c443c7a458c991ed504",
    needs = ["glibc"],
    description = "Low-level library for netfilter related kernel/userspace communication")
artix("libnftnl", "1.3.2-1", "0a8580b1a9f923322da1bd19a7a5236401c7f94cd25201efd05470b674fdc1e8",
    needs = ["glibc", "libmnl"],
    description = "Netfilter library providing interface to the nf_tables subsystem")
artix("libnghttp2", "1.71.0-1", "a2abfe7fad801971ab3fd243dd6eb984750f04c23c549d47e9c2721ba8ca65af",
    needs = ["glibc"],
    description = "Framing layer of HTTP/2 is implemented as a reusable C library")
artix("libnghttp3", "1.19.0-1", "0257b4af237f8d4d6c8bdf34799c3e2f88ce7a02ac5b56c09a455e28e5ea2f0b",
    needs = ["glibc"],
    description = "HTTP/3 library written in C")
artix("libngtcp2", "1.26.0-2", "025d1a5daeca5a71801164cc7bbe0491deb78a3f6c357f3767facb00523e97d9",
    needs = ["glibc", "openssl", "gnutls"],
    description = "Implementation of IETF QUIC protocol")
artix("libnl", "3.12.0-1", "4b238347b0ae2149e9e26c00786f868d73799d6399ec0299bb7145570438d805",
    needs = ["glibc", "gcc-libs"],
    description = "Library for applications dealing with netlink sockets")
artix("libnsl", "2.0.1-2", "90a4fb0d4bdcba4f043a1296cd0fc5c19a8ce4ffc94bf87494ce944e220495bd",
    needs = ["glibc", "libtirpc"],
    description = "Public client interface library for NIS(YP)")
artix("libobjc", "16.2.1+r23+gd564253eb6c8-1", "f67f79e9e1b2adc3ced1c8bd1c5d0d8cdeda077dfa477f1a4b0994a578aa64ef",
    needs = ["glibc", "libgcc"],
    description = "Ojective-C runtime libraries shipped by GCC")
artix("libp11-kit", "0.26.6-1", "83c0f6634bee0d7c3493a1902fd129abe46fca3e3d5e8000f4b73d3506ce1a5d",
    needs = ["glibc", "libffi", "libtasn1"],
    description = "Loads and enumerates PKCS#11 modules (library)")
artix("libpcap", "1.11.1-1", "cb6633891f446e2fc2215a8fd855818f22e2e56c51ee0be47b20c97662c0dda5",
    needs = ["glibc", "libnl", "bash", "dbus"],
    description = "A system-independent interface for user-level packet capture")
artix("libpipeline", "1.5.8-1", "fb0bc60204340062c982d291fa0a720943b3a4d5fcaf1923ea2e418819bc8340",
    needs = ["glibc"],
    description = "a C library for manipulating pipelines of subprocesses in a flexible and convenient way")
artix("libpsl", "0.21.5-2", "e3d55b26efbecd5ce44d28207a3a6c3ea25f6b99d53bbc1b5ca99038b024456f",
    needs = ["libidn2", "libunistring"],
    description = "Public Suffix List library")
artix("libquadmath", "16.2.1+r23+gd564253eb6c8-1", "49de1fe0dcaf39e4261a3761dc9503e582e746791e08eca1b08f0e6750ae0886",
    needs = ["glibc", "libgcc"],
    description = "GCC __float128 library")
artix("libsasl", "2.1.28-6", "12447d7679b456e7accd31ce8448a597f728cb461fbda2cc44cc1095bd46b213",
    needs = ["glibc", "gdbm", "openssl"],
    description = "Cyrus Simple Authentication Service Layer (SASL) library")
artix("libseccomp", "2.6.2-1", "830db2cc81d712241f94ab33449156dc6877568cf800c2ae87f25c570cc43af2",
    needs = ["glibc"],
    description = "Enhanced seccomp library")
artix("libsecret", "0.21.8.2-1", "8cfbe5d72a02dc14641a10ce9db8c10d99857b0bb2de5e5f47020bfa1aa04af4",
    needs = ["glib2", "glibc", "libgcrypt", "tpm2-tss"],
    description = "Library for storing and retrieving passwords and other secrets")
artix("libsecret-docs", "0.21.8.2-1", "d8e6c7d2f55486bf33bbf43556257fcd13ccbab998cb7dd9e780e1c7e4cb2cc7",
    description = "Library for storing and retrieving passwords and other secrets (documentation)")
artix("libssh2", "1.11.1-8", "173564741ade3fa97a858530db4021d71e389fdbe9f219d5fbfd6d865632463a",
    needs = ["glibc", "openssl", "zlib"],
    description = "A library implementing the SSH2 protocol as defined by Internet Drafts")
artix("libstdc++", "16.2.1+r23+gd564253eb6c8-1", "a496831125d396355ae5e6b16838392669c6aaf526d5af2afb509363c9e74c36",
    needs = ["glibc", "libgcc"],
    description = "C++ runtime libraries shipped by GCC")
artix("libtasn1", "4.21.0-1", "26c4d005db45aa5eb1c05932f3790b4951e8a24e262701c19927409db062e048",
    needs = ["glibc"],
    description = "The ASN.1 library used in GNUTLS")
artix("libtirpc", "1.3.8-1", "c7a7e317f6f693432497ad967f55416e7e30672ab40741b961909983c41c0bb6",
    needs = ["krb5", "glibc"],
    description = "Transport Independent RPC library (SunRPC replacement)")
artix("libtool", "2.6.2-5", "6a9ed460bb2fcb69a9fe22ed11f4dec9eb919827176e30272586471d69a6776e",
    needs = ["bash", "tar", "glibc"],
    description = "A generic library support script")
artix("libtsan", "16.2.1+r23+gd564253eb6c8-1", "b94b22a8cb6f4a703b05c6baf5bd000ea7093992e96f6efada31e096f3dfd82f",
    needs = ["glibc", "libgcc", "libstdc++"],
    description = "Thread Sanitizer runtime library shipped by GCC")
artix("libubsan", "16.2.1+r23+gd564253eb6c8-1", "63e8385e7910650cd612c854d54d76fb178b4f95a083412eaecac6bd80a931b0",
    needs = ["glibc", "libgcc", "libstdc++"],
    description = "Undefined Behavior Sanitizer runtime library shipped by GCC")
artix("libudev", "262.2-1", "afea7c184e9f8baf39593de1247c6cfa5f1908d67a14de15a0bd06f0ff07bcb2",
    needs = ["glibc", "libgcc"],
    description = "udev library for enumerating and introspecting local devices")
artix("libunistring", "1.5-1", "1c22adcb055e916efcf8e53259ce6da3566b95d247feed44e90aefecf186363b",
    needs = ["glibc"],
    description = "Library for manipulating Unicode strings and C strings")
artix("libusb", "1.0.30-1", "77b3f6c385edde91e3ba21f75c3998ba88d389355cc2f598db711eece70dc9ed",
    needs = ["glibc", "libudev"],
    description = "Library that provides generic access to USB devices")
artix("libverto", "0.3.2-6", "177c7a5007e348e9af229d88b7af75ecbf08e002f27b4c5aacdd3ccfd25a6031",
    needs = ["glibc", "libevent"],
    description = "Main event loop abstraction library")
artix("libxcrypt", "4.5.2-1", "413d6f47e051bb5ea3ce38a1710900bd6588128bb1fa158d020e0139dfeec49c",
    needs = ["glibc"],
    description = "Modern library for one-way hashing of passwords")
artix("libxcrypt-compat", "4.5.2-1", "f4485608f972ab5ab218fb1767a98c34e2014a7774167de354e9963550d749ff",
    needs = ["libxcrypt"],
    description = "Modern library for one-way hashing of passwords - legacy API functions")
artix("libxml2", "2.15.4-1", "e88d4007560a8b822bbaca31bdd78d0e3b1a5705aaf655dde4bbbde7a14e0f9a",
    needs = ["bash", "glibc", "icu", "readline", "zlib"],
    description = "XML C parser and toolkit")
artix("libxml2-docs", "2.15.4-1", "51a4f18101c8e93621e408c5b5e918173284f5e2e5ef1998f41a5966bede39fa",
    description = "XML C parser and toolkit (documentation)")
artix("licenses", "20240728-1", "66794f5c0ff9a9f7606dfbd2bd459afa2f1e0e7cc9fbcd28e0d1c94dff330ac7", arch = "any",
    description = "A set of common license files")
artix("links", "2.30-3", "f791dfece23397df96943c629f50a21f1e50d3cb9e48382e3ecbc632c50130e1",
    needs = ["brotli", "bzip2", "glibc", "gpm", "libevent", "openssl", "xz", "zstd", "zlib"],
    description = "A text WWW browser, similar to Lynx")
artix("linux", "7.3.8.artix1-1", "cb68705c9767c4655d7bd0f67b904c12925b16cb6bcb54113ce28cec17db9767",
    needs = ["coreutils", "dracut", "kmod"],
    description = "The Linux kernel and modules",
    extra = "for k in usr/lib/modules/*/vmlinuz; do\n    [ -e \"$k\" ] || continue\n    v=${k#usr/lib/modules/}\n    install -Dm644 \"$k\" \"boot/vmlinuz-${v%/vmlinuz}\"\ndone")
artix("linux-api-headers", "7.3-1", "414d10df9406bb814e2a7e35c595375d827c4e5feca08679d111d3a0dc82951a",
    description = "Kernel headers sanitized for use in userspace")
artix("linux-docs", "7.3.8.artix1-1", "a853e0aa44d6f83fdda8c118f7962b4ad88b4750352befbb3c21ec8bddcd5136",
    description = "Documentation for the Linux kernel")
artix("linux-firmware", "20261124-1", "58ef85a92694d8d1cfb0c3ca555d334d38277353f1c9b83be1dc99eb770afc70", arch = "any",
    needs = ["linux-firmware-amd", "linux-firmware-amdgpu", "linux-firmware-atheros", "linux-firmware-broadcom", "linux-firmware-cirrus", "linux-firmware-intel", "linux-firmware-mediatek", "linux-firmware-nvidia", "linux-firmware-other", "linux-firmware-radeon", "linux-firmware-realtek", "linux-firmware-ti"],
    description = "Firmware files for Linux - Default set")
artix("linux-firmware-amd", "20261124-1", "8879991ce66a625bf2ec4243b01476faa477416983cd6e18b4109f923b27ceac", arch = "any",
    needs = ["linux-firmware-whence"],
    description = "Firmware files for Linux - Firmware for non-GPU AMD devices")
artix("linux-firmware-amdgpu", "20261124-1", "8f9396aab464c62f14037a02b4803d97d3259e7cee4dd9f34429e6fea5722d11", arch = "any",
    needs = ["linux-firmware-whence"],
    description = "Firmware files for Linux - Firmware for AMD Radeon GPUs")
artix("linux-firmware-atheros", "20261124-1", "c055d589f91fb602a571583b603ba6297d24cbfaa53d4caaad05e87cfd431707", arch = "any",
    needs = ["linux-firmware-whence"],
    description = "Firmware files for Linux - Firmware for Qualcomm Atheros WiFi and Bluetooth adapters")
artix("linux-firmware-bnx2x", "20250508.788aadc8-2", "81f6cb267853a1d107ffed34879164a6ffcc7b17d2706c70615f948ccec4cea3", arch = "any",
    needs = ["linux-firmware-whence"],
    description = "Firmware files for Linux - bnx2x / Firmware for Broadcom NetXtreme II 10Gb ethernet adapters")
artix("linux-firmware-broadcom", "20261124-1", "0a539d7413b68e669c7c4574c67e801980b452acb6a9dab3d1b71f1b1411232f", arch = "any",
    needs = ["linux-firmware-whence"],
    description = "Firmware files for Linux - Firmware for Broadcom and Cypress network adapters")
artix("linux-firmware-cirrus", "20261124-1", "5512de7079e8999c20e9f1eb8f2a8e0e7f336d625f5acaf67dd538e8bb06a890", arch = "any",
    needs = ["linux-firmware-whence"],
    description = "Firmware files for Linux - Firmware for Cirrus Logic audio devices")
artix("linux-firmware-intel", "20261124-1", "ca40e160c5a73d938be711424dd6d3e5ed4f0faa37a7b0f2c52c9421496497ef", arch = "any",
    needs = ["linux-firmware-whence"],
    description = "Firmware files for Linux - Firmware for Intel devices")
artix("linux-firmware-liquidio", "20261124-1", "3bd989994a6e8faa81fe075c2ebaf3973179f08f2f24b8505fa500dcfc9b0325", arch = "any",
    needs = ["linux-firmware-whence"],
    description = "Firmware files for Linux - Firmware for Cavium LiquidIO server adapters")
artix("linux-firmware-marvell", "20261124-1", "1e0c8e686980f8448d105da35bfc02153d0fd619be3efb7e4a1665ee214a22e3", arch = "any",
    needs = ["linux-firmware-whence"],
    description = "Firmware files for Linux - Firmware for Marvell devices")
artix("linux-firmware-mediatek", "20261124-1", "7a0b14ff99a21b1fe34577025b474dd130a76af24abac5d6d42af84ab964d520", arch = "any",
    needs = ["linux-firmware-whence"],
    description = "Firmware files for Linux - Firmware for MediaTek and Ralink devices")
artix("linux-firmware-mellanox", "20261124-1", "ccfc2d264e4c681caf5e6a76f4910a974128c80952467a7ca1a910b0fd500086", arch = "any",
    needs = ["linux-firmware-whence"],
    description = "Firmware files for Linux - Firmware for Mellanox Spectrum switches")
artix("linux-firmware-nfp", "20261124-1", "88a2be0254662317bb36ee926c26b135205507d4433bebf950cb190f4555198c", arch = "any",
    needs = ["linux-firmware-whence"],
    description = "Firmware files for Linux - Firmware for Netronome Flow Processors")
artix("linux-firmware-nvidia", "20261124-1", "8b80ad7565659a6721ee86633e23d239c8e92c436501ec61605ea34f09bb523f", arch = "any",
    needs = ["linux-firmware-whence"],
    description = "Firmware files for Linux - Firmware for NVIDIA GPUs and SoCs")
artix("linux-firmware-other", "20261124-1", "962e48eb6466b3c6ce98938d9859c76a9cf061402a60bfb626d43bc31b0dfb27", arch = "any",
    description = "Firmware files for Linux - Unsorted firmware for various devices")
artix("linux-firmware-qcom", "20261124-1", "ee1fd2a43804b154d41b5a87bf73f36add9db3161c4e85436beb792b2ffb439a", arch = "any",
    needs = ["linux-firmware-atheros", "linux-firmware-whence"],
    description = "Firmware files for Linux - Firmware for Qualcomm SoCs")
artix("linux-firmware-qlogic", "20261124-1", "9e6054d66261eabb532a669e817dce138ffe7259f2f9c53d55dc72923661eec8", arch = "any",
    needs = ["linux-firmware-whence"],
    description = "Firmware files for Linux - Firmware for QLogic devices")
artix("linux-firmware-radeon", "20261124-1", "32b68c7aae425df566694ed802321f994a075d65adcb96e952a99f47be2b7dec", arch = "any",
    needs = ["linux-firmware-whence"],
    description = "Firmware files for Linux - Firmware for ATI Radeon GPUs")
artix("linux-firmware-realtek", "20261124-1", "50c59edae3cbc819166128d31476295b26b46e490ddd2884c2eef46a49e160b2", arch = "any",
    needs = ["linux-firmware-whence"],
    description = "Firmware files for Linux - Firmware for Realtek devices")
artix("linux-firmware-ti", "20261124-1", "aacb0c56378cec923cf87b008801c6bac0b0425dad5cd637e33bdb5fea3c7a6a", arch = "any",
    needs = ["linux-firmware-whence"],
    description = "Firmware files for Linux - Firmware for Texas Instruments devices")
artix("linux-firmware-whence", "20261124-1", "20f3d047793b9bf45b3926477be9fa6d42d4a3575c9c005ec7e206035b6eeaa3", arch = "any",
    description = "Firmware files for Linux - WHENCE file (vendor licenses)")
artix("linux-headers", "7.3.8.artix1-1", "39733f70a486d0fc24aac136925e3b9e4f8536509e4c683dd8630ec20a24db95",
    needs = ["binutils", "glibc", "libelf", "libgcc", "openssl", "pahole", "xxhash", "zlib", "zstd"],
    description = "Headers and scripts for building modules for the Linux kernel")
artix("linux-lts", "6.18.66-1", "a592cf485ed4916baaf2e502762a88a95a2d29a285a7e5b7e056cdcc1ba624a1",
    needs = ["coreutils", "dracut", "kmod"],
    description = "The LTS Linux kernel and modules",
    extra = "for k in usr/lib/modules/*/vmlinuz; do\n    [ -e \"$k\" ] || continue\n    v=${k#usr/lib/modules/}\n    install -Dm644 \"$k\" \"boot/vmlinuz-${v%/vmlinuz}\"\ndone")
artix("linux-lts-docs", "6.18.66-1", "4d31c277677b7c5a39301f80677bb8001d07477cc04f7187dd55b35adc7e04ca",
    description = "Documentation for the LTS Linux kernel")
artix("linux-lts-headers", "6.18.66-1", "7a8d2264de6a51be3109255925e83eff388a9a75ad5eb40b445f87da1aa37cb4",
    needs = ["binutils", "glibc", "libelf", "libgcc", "openssl", "pahole", "xxhash", "zlib", "zstd"],
    description = "Headers and scripts for building modules for the LTS Linux kernel")
artix("logrotate", "3.22.0-1", "3d2b8bfa27bd800611eb5663f76febb13e74899eda0b000d64ce223d9c230a92",
    needs = ["popt", "gzip", "acl"],
    description = "Rotates system logs automatically")
artix("lto-dump", "16.2.1+r23+gd564253eb6c8-1", "990b7cd8167a6c83a4136ef1091d684ca4702e8ec4cace14f2d7eaf1207ba6d2",
    needs = ["gcc", "glibc", "gmp", "libisl", "libmpc", "mpfr", "zlib", "zstd"],
    description = "Dump link time optimization object files")
artix("lvm2", "2.03.44-1", "74c6212660503b1006292fed80a5939cb70655150856b8ea7711e54e01c37b71",
    needs = ["bash", "device-mapper", "glibc", "libaio", "readline", "libudev", "thin-provisioning-tools", "util-linux-libs"],
    description = "Logical Volume Manager 2 utilities")
artix("lvm2-dinit", "20230907-5", "49223e218b84bfffa4f87d0b6feb9939a783f7ebea6372b795cb964d3a65b215", arch = "any",
    needs = ["lvm2"],
    description = "dinit stage1 scripts for lvm2")
artix("lvm2-openrc", "20261208-1", "7d42d9adb78c6e567e1ea59b33775611620ea6d8c241c88ac84c244b24a9d7b8", arch = "any",
    needs = ["lvm2"],
    description = "OpenRC lvm2 init script")
artix("lvm2-runit", "20210205-3", "0984412478befcc23318895c9baa62efd00171abd2b016c225cb394a40c22f03", arch = "any",
    needs = ["lvm2", "runit-rc"],
    description = "runit stage1 scripts for lvm2")
artix("lvm2-s6", "20261202-1", "d34368aacb6584ac4ee6e8e963614d7f2353bcb2c84cac700a91694cce88f579", arch = "any",
    needs = ["lvm2", "s6-base"],
    description = "s6-rc service scripts for lvm2")
artix("lz4", "1:1.11.1-1", "7ffc5c0479990951746b494504f2a889644d7b6a46f14de02ebeffc7ac8b1a2d",
    needs = ["glibc"],
    description = "Extremely fast compression algorithm")
artix("lzo", "2.10-5", "9e9bab7547422511bdbfba0341956971891f674eef67ef49df2b6f905a568bc5",
    needs = ["glibc"],
    description = "Portable lossless data compression library")
artix("m4", "1.4.21-2", "40a210520f19af53f1e32eff7e85d9a14c192108edaa423ebcc0b81594899fed",
    needs = ["glibc"],
    description = "The GNU macro processor")
artix("make", "4.4.1-3", "e3e2b0e4056d984968fffbac80213ed6e7d05e6820645171d487462853eb940f",
    needs = ["glibc", "guile"],
    description = "GNU make utility to maintain groups of programs")
artix("man-db", "2.13.3-1", "d20394235cbe8961588a8137deb15100798848546713555726aee280353a20bf",
    needs = ["bash", "gdbm", "zlib", "groff", "libpipeline", "less", "libseccomp", "glibc"],
    description = "A utility for reading man pages")
artix("man-pages", "6.20-1", "8d4fd35baaf8eea171257341d6142f0c6e13305fd7174b89896d5d53dc87041a", arch = "any",
    description = "Linux man pages")
artix("man-pages-utils", "6.20-1", "1ffc8fd7827f5995e7873042c39e6d25dfbff5ae67f8c68eb7395f5cff72051a", arch = "any",
    needs = ["bash"],
    description = "Linux man pages - command line tools")
artix("mdadm", "4.6-2", "c478a58b52869551cfcdf4eb0c3abae17b4ea213d6fc6d6894dcb34d9f4c7b44",
    needs = ["glibc", "udev"],
    description = "A tool for managing/monitoring Linux md device arrays, also known as Software RAID")
artix("mdadm-dinit", "20240522-2", "62a760ba5d40fac2ba3c2bca17772eebd5640f74757b42878799bb4b18964a98", arch = "any",
    needs = ["mdadm", "dinit-rc"],
    description = "dinit startup scripts for mdadm")
artix("mdadm-openrc", "20261208-1", "d22b2e6b7cd963822ea9cd5e788b02cb3eaf49cd023199f0731a53fd5d48c182", arch = "any",
    needs = ["mdadm"],
    description = "OpenRC mdadm init script")
artix("mdadm-runit", "20180429-3", "706fc44040659bda35c26a26d3fb8f78d3ab3637e45e5b53d9a5334314ffec26", arch = "any",
    needs = ["mdadm"],
    description = "runit service scripts for mdadm")
artix("mdadm-s6", "20261202-1", "9a57d12d9402f9620cd1685cb8f2e6f080732b01949fc843f6936252cb547339", arch = "any",
    needs = ["mdadm", "s6-base"],
    description = "s6-rc service scripts for mdadm")
artix("mdevd", "0.1.8.2-2", "911b65ae9cddd0bb693deb420699e1bccb6242b346d4054fa1aa049e13886b95",
    needs = ["skalibs", "execline"],
    description = "A Linux kernel event manager daemon (like udevd) that understands the mdev configuration file format and does not fork.")
artix("minizip", "1:1.4-1", "5634b3b57e8e921c3c7da6357c70bf30a4107c46e02cd625681552c501c7d665",
    needs = ["glibc", "zlib"],
    description = "Mini zip and unzip based on zlib")
artix("mkinitcpio", "42.2-1", "da0f86e57f0ea52561fc0ff1082c66e60c52e7404e69ef6bc9b6aed67680119b", arch = "any",
    needs = ["gawk", "mkinitcpio-busybox", "kmod", "util-linux", "libarchive", "coreutils", "bash", "binutils", "diffutils", "findutils", "grep", "gzip", "filesystem", "zstd", "udev"],
    description = "Modular initramfs image creation utility")
artix("mkinitcpio-busybox", "1.36.1-1", "60eb5e58fdec48d997756004fafc2c09c20fd659f6db62186bbc9072aa2bdf5d",
    needs = ["glibc", "libxcrypt"],
    description = "Base initramfs tools")
artix("mkinitcpio-nfs-utils", "0.3-8", "346552399a9ea3e95bd6b685961cc16cfc7b56058ddbb014aba140a4a752ea84",
    needs = ["glibc"],
    description = "ipconfig and nfsmount tools for NFS root support in mkinitcpio")
artix("mpdecimal", "4.0.1-3", "380dff32537cc2661333b014f8170adc79e883407fb251e45ff9376e6b6f406e",
    needs = ["glibc", "libgcc", "libstdc++"],
    description = "Package for correctly-rounded arbitrary precision decimal floating point arithmetic")
artix("mpfr", "4.2.2-1", "071a5594f900f0889f4610c5ed6add6cd7f71f3a474dc80721a17551054fb77a",
    needs = ["glibc", "gmp"],
    description = "Multiple-precision floating-point library")
artix("nano", "9.3-1", "c49875895c55e356b5aae315edfc3d5248829877a9e6eff225df60972f12648a",
    needs = ["ncurses", "file", "glibc"],
    description = "Pico editor clone with enhancements")
artix("ncurses", "6.6-2", "574baa46e92bfae583a674aacb63c70b660dcfb4efc47c9549c54dd46e5a48ee",
    needs = ["glibc", "libgcc", "libstdc++"],
    description = "System V Release 4.0 curses emulation library")
artix("net-tools", "2.10-3", "dca64afc914ed64a8bd2e2e65b22d3759e61a5e4fc833ddd2871a4a5f908d591",
    needs = ["glibc"],
    description = "Configuration tools for Linux networking")
artix("netifrc", "0.7.14-1", "c3835714f700a859f8116bdda95a3724bc8825577d79e69f8ba90018510e4e18",
    needs = ["glibc", "udev", "bash"],
    description = "Gentoo Network Interface Management Scripts")
artix("nettle", "4.0-1", "760dd377ee8b833861a08a37d70cbeab85b28d0f27e1e8d85992d4f97bda3612",
    needs = ["glibc", "gmp"],
    description = "A low-level cryptographic library")
artix("nfs-utils", "3.2.1-1", "28e2889fcbbd3d5b97a6cda7903fbdee3763d3e09781e9bf6ca69f8e4d6136d8",
    needs = ["rpcbind", "nfsidmap", "gssproxy", "libevent", "device-mapper", "libxml2", "libtirpc", "e2fsprogs", "keyutils", "util-linux-libs", "libnl", "krb5", "libcap", "glibc", "libgcc", "bash", "readline"],
    description = "Support programs for Network File Systems")
artix("nfs-utils-dinit", "20211030-3", "dc3cddc037061d5b3884ea26fedc46902cdd38cfa4c93e821aabf85d3dbc73b0", arch = "any",
    needs = ["nfs-utils"],
    description = "dinit service scripts for nfs-utils")
artix("nfs-utils-openrc", "20261208-1", "e9d240a4b71d5853414d9c856f3484bf84e086e6c1e38a3fd4f048553662a699", arch = "any",
    needs = ["nfs-utils"],
    description = "OpenRC nfs-utils init script")
artix("nfs-utils-runit", "20200613-2", "0a3542b086648f3d2fda9f2776681aba6fb2103342c07da6f38c36469a4f1831", arch = "any",
    needs = ["nfs-utils"],
    description = "runit service scripts for nfs-utils")
artix("nfs-utils-s6", "20261202-1", "59a69d61b0a01987eb95266d52255313bcf60c761e8cc367ed218d1f3da132c1", arch = "any",
    needs = ["nfs-utils", "s6-base"],
    description = "s6-rc service scripts for nfs-utils")
artix("nfsidmap", "3.2.1-1", "cbc90aa7d8592441e81287d459a888b1100dee1a91a4d9d34f3b5de144b71abc",
    needs = ["libldap", "krb5", "glibc"],
    description = "Library to help mapping IDs, mainly for NFSv4")
artix("nilfs-utils", "2.3.1-1", "6fa1aa82bc8171ace5e4c83978fd55b7795b803a8b1077bebde2d8f8f6e95fe5",
    needs = ["util-linux"],
    description = "A log-structured file system supporting continuous snapshotting (userspace utils)")
artix("npth", "1.8-1", "bc13f0fc166f1745bc2d4ae4f7fbc77a519cd1ae53a21c922f089d0a465b8688",
    needs = ["glibc", "bash"],
    description = "The new GNU portable threads library")
artix("nspr", "4.41-1", "0eec6f37e112a1cc97b0e6c29eb507b8823df6a87d8d614d3e740a4f25932b1a",
    needs = ["glibc", "bash"],
    description = "Netscape Portable Runtime")
artix("nss", "3.135-1", "4dbba8b3521269bf6a0f42ededbc5472f45e63eeacd75554b615931f294979ab",
    needs = ["glibc", "libgcc", "libstdc++", "nspr", "p11-kit", "bash", "sqlite"],
    description = "Network Security Services")
artix("openldap", "2.7.2-3", "b2ae54b10dfeaab1a493df6d5e5baac684bd8075f511cd69398b6c22d061ffa7",
    needs = ["glibc", "libldap", "libxcrypt", "libsasl", "libsodium", "libtool", "openssl", "perl", "unixodbc", "util-linux-libs"],
    description = "Lightweight Directory Access Protocol (LDAP) client and server")
artix("openldap-dinit", "20231112-2", "fe7d56524a72f797f1b4b8bd8359066aa9b11bedfa63957c806a30c7402d81fb", arch = "any",
    needs = ["openldap"],
    description = "dinit service scripts for openldap")
artix("openldap-openrc", "20261208-1", "50f9b2244e4180138f9bf8d8e9afeeec7ef624492d81a1a84685f5ba635ff781", arch = "any",
    needs = ["openldap"],
    description = "OpenRC openldap init script")
artix("openldap-runit", "20180429-3", "cf96bca2a16c9cacab551a082711d9ac41f09da672082f07acc0248c28f6ac23", arch = "any",
    needs = ["openldap"],
    description = "runit service scripts for openldap")
artix("openldap-s6", "20261202-1", "608dbbfe03d7e20e10c1452e4d24be2f20df56ea2b4912a72653e30071057b55", arch = "any",
    needs = ["openldap", "s6-base"],
    description = "s6-rc service scripts for openldap")
artix("openrc", "0.64.4-1", "bbaccca00c02df374938ae443e453f6a78a782e4d0362aafacf8237a8f4c74bc",
    needs = ["artix-cgroups", "audit", "bash", "glibc", "inetutils", "libcap", "netifrc", "pam", "psmisc", "perl", "libeinfo"],
    description = "Universal init system")
artix("openssh", "10.6p2-1", "8c914dfa83306e941094b6702cee5175b690e32d5efba7a5502a0889b1fd43c1",
    needs = ["glibc", "krb5", "libedit", "libxcrypt", "openssl", "pam", "zlib"],
    description = "SSH protocol implementation for remote login, command execution and file transfer")
artix("openssh-dinit", "20230906-3", "f4b24d15749beff98ce3ea97f357b4504461c067420cce0e82121d619ed06169", arch = "any",
    needs = ["openssh"],
    description = "dinit service scripts for openssh")
artix("openssh-openrc", "20261208-1", "a9efb47005964dfee987adfd862a4f0688b92a4c45d82c65ae9d4da5c0ef226a", arch = "any",
    needs = ["openssh"],
    description = "OpenRC openssh init script")
artix("openssh-runit", "20180429-4", "0ebdd2ad2a41bbd26c965e6f08e71d2afa46dac3c30a736b857e98c0cd638677", arch = "any",
    needs = ["openssh"],
    description = "runit service scripts for openssh")
artix("openssh-s6", "20261202-1", "b45e11549b06c7266387bf469fd9f25c7c880a46ec079fd8abe9c903fe484c42", arch = "any",
    needs = ["openssh", "s6-base"],
    description = "s6-rc service scripts for openssh")
artix("openssl", "4.1.1-1", "1ce6ddf1b1184ce295a475d3c54cf16e4cbed5d27c9df27cff35c40d110dac44",
    needs = ["brotli", "glibc", "zlib", "zstd"],
    description = "The Open Source toolkit for cryptography and Transport Layer Security")
artix("openssl-3", "3.5.10-1", "9f98d791afb5954b025b7108338b1d03c299d650be80141ea87796fa4f504c3b",
    needs = ["brotli", "glibc", "zlib", "zstd"],
    description = "The Open Source toolkit for cryptography and Transport Layer Security; Version 3.5 LTS")
artix("p11-kit", "0.26.6-1", "1d51143a6f576f171663f10799ff4e8e74639ced6f65a979f0818b63e2039c18",
    needs = ["coreutils", "glibc", "libtasn1", "libp11-kit"],
    description = "Loads and enumerates PKCS#11 modules")
artix("p11-kit-docs", "0.26.6-1", "7cb8ddb8f929667de713ce7ded56e090d05e5890c4c026b76b8d8af9e37a3dda",
    description = "Loads and enumerates PKCS#11 modules (documentation)")
artix("pacman", "7.1.0.r9.g54d9411-4", "74aa8b4c2ae385f675fc2ff641d3662d6448744279e2b3edd5d71317e50e7723",
    needs = ["bash", "coreutils", "curl", "gawk", "gettext", "glibc", "gnupg", "gpgme", "grep", "libarchive", "openssl", "artix-mirrorlist", "libmakepkg-dropins"],
    description = "A library-based package manager with dependency support")
artix("pam", "1.7.3-1", "8a4cb5bd95dd6c20a4cb3fe5bdb3b89a161f46d1db7021f98a891dc590adab5c",
    needs = ["audit", "glibc", "libxcrypt", "libnsl", "libtirpc", "pambase", "libelogind"],
    description = "PAM (Pluggable Authentication Modules) library")
artix("pambase", "20260616-1", "e8ca5416b0588c43ee05bc8121965d62841f9757c4cd912c33f6083ce876a62d", arch = "any",
    description = "Base PAM configuration for services")
artix("patch", "2.8.1-1", "90e1cad1e7a8102919093ff83be46efc675df472feb6af94e88a1bd31dc0dfe4",
    needs = ["glibc", "attr"],
    description = "A utility to apply patch files to original sources")
artix("pciutils", "3.15.0-1", "998dafba7983da7b40c2cfbb7e7e04fd65e670d7b72b927df6183ca480ea0f4d",
    needs = ["glibc", "hwdata", "kmod"],
    description = "PCI bus configuration space access library and tools")
artix("pcre", "8.45-5", "fd39a62233afbb7268d9895f0b122beff1fc09fc2959db237b8d3ee60e33d94a",
    needs = ["glibc", "libgcc", "libstdc++", "readline", "zlib", "bzip2", "bash"],
    description = "A deprecated library that implements Perl 5-style regular expressions")
artix("pcre2", "10.50-1", "5e992204914ceb81d6fc5bb53adb2f0ca0fddd62780b2a4bb650d90806416104",
    needs = ["bzip2", "glibc", "readline", "zlib"],
    description = "A library that implements Perl 5-style regular expressions. 2nd version")
artix("perl", "5.44.0-1", "89692b19f7ed4921941af479050bae4a88422c791db0fa729305d6038a01b37a",
    needs = ["gdbm", "db5.3", "glibc", "libxcrypt"],
    description = "A highly capable, feature-rich programming language")
artix("pinentry", "1.3.3-1", "ee9c326c26bd454bea52f0de9b39128ea17733bf5f243b2ab3a1ee6919cbd56f",
    needs = ["glibc", "ncurses", "libassuan", "libsecret", "glib2"],
    description = "Collection of simple PIN or passphrase entry dialogs which utilize the Assuan protocol")
artix("pkgconf", "3.0.11-1", "a4b518498a033adcf8752935dc3bfbe3ddeacd14027850094a45c3d32896f2af",
    needs = ["glibc"],
    description = "Package compiler and linker metadata toolkit")
artix("popt", "1.19-2", "48fce2e4cb6f7a76cbae366e8ba46c780c9f1e46ca71ad0594dd984256d010ed",
    needs = ["glibc"],
    description = "A commandline option parser")
artix("ppp", "2.5.5-2", "29b901337e8d16e2138e2849a4a8f5ba3b8dc9088ff372233cea3563a2937d55",
    needs = ["glibc", "libpcap", "libxcrypt", "openssl"],
    description = "A daemon which implements the Point-to-Point Protocol for dial-up networking")
artix("pptpclient", "1.10.0-4", "c4c13f000eaed20196081d7e52e1b4ea820f631b5ba2e64b04523508d4123af8",
    needs = ["ppp", "iproute2", "perl", "glibc"],
    description = "Client for the proprietary Microsoft Point-to-Point Tunneling Protocol, PPTP.")
artix("procps-ng", "4.0.8-1", "7193c64c0ec792b6e84aead371626e63533252a2889175177ef76bca37e7fd3b",
    needs = ["glibc", "ncurses", "libelogind"],
    description = "Utilities for monitoring your system and its processes")
artix("psmisc", "23.7-2", "aca279ad61d985b49c4581e1a16452607b17c3d4e950add0bd075c6fc7ec3198",
    needs = ["ncurses"],
    description = "Miscellaneous procfs tools")
artix("python", "3.14.10-1", "a6378746fbfdc5c8570a4b7be547f9244bbc2d23f82d562250a4cc96504b4769",
    needs = ["bzip2", "expat", "gdbm", "libffi", "libnsl", "libxcrypt", "openssl-3", "zlib", "tzdata", "mpdecimal", "zstd"],
    description = "The Python programming language")
artix("python-audit", "4.2.2-1", "9a65ee201b2b64d6ba1e6c9a3af7becf67ec1b279b680262b29d81958f0658a3",
    needs = ["audit", "glibc", "python"],
    description = "Userspace components of the audit framework - Python bindings")
artix("python-brotli", "1.2.1-1", "a88ef96655f9ac38cdb91283fe5fe3f5ece0b80264daab322337eca3ac08c3bb",
    needs = ["python"],
    description = "Generic-purpose lossless compression algorithm - python library")
artix("python-capng", "1.0-1", "412924412bad1b843c4557bca0b911d8afcdb5503ac2f839696c5286b596072f",
    needs = ["glibc", "libcap-ng", "python"],
    description = "A library for Linux that makes using posix capabilities easy (Python bindings)")
artix("python-libseccomp", "2.6.2-1", "29a32522177384871554bc9c2782ba12ff2a5c4e8519d0036c1b1b83d90de329",
    needs = ["python", "glibc"],
    description = "Enhanced seccomp library")
artix("python-tests", "3.14.10-1", "60f8ebf7c0280e17385f8c10e31e2a835d0180795131bb9788515aee1e81967f",
    needs = ["python"],
    description = "Regression tests packages for Python")
artix("readline", "8.3.6-1", "017e7ec7b99d06d9cb2a4fac42bb1fa943a5bb4c7a7cef0a49bcb3df982a9233",
    needs = ["glibc", "ncurses"],
    description = "GNU readline library")
artix("rpcbind", "1.3.1-3", "82ee50973e1155e4496e1f6d923941439fbbb1cec6270a52482399b92a35f2fb",
    needs = ["glibc", "libtirpc", "libudev"],
    description = "portmap replacement which supports RPC over various protocols")
artix("rpcbind-dinit", "20211029-5", "1650980cd4ad3021c376d992c65cbcb590d4e7a1cae2393a82e7b19008387459", arch = "any",
    needs = ["rpcbind"],
    description = "dinit service scripts for rpcbind")
artix("rpcbind-openrc", "20261208-1", "680dedd86ec9238e3d40938f038ccd3104d27db74063c150be05a09f03f1cc85", arch = "any",
    needs = ["rpcbind"],
    description = "OpenRC rpcbind init script")
artix("rpcbind-runit", "20180429-4", "354dd0df2acb1af70adf9a5aea151487605d9e2df0ff00b6674ae97b998bcdfe", arch = "any",
    needs = ["rpcbind"],
    description = "runit service scripts for rpcbind")
artix("rpcbind-s6", "20261202-1", "13af38e70a4c1c8b3e911356b35f03176dd8550056a8835e529cd5e7eba25874", arch = "any",
    needs = ["rpcbind", "s6-base"],
    description = "s6 service scripts for rpcbind")
artix("runit", "2.3.1-2", "164dc6cb260ed88084b32ad354b4bd10211761cebc25cbdaaef2011dd09cb019",
    needs = ["runit-rc"],
    description = "a cross-platform Unix init scheme with service supervision")
artix("runit-rc", "20240415-2", "253df9359f042729155815356635edf576de737cf9ebdf9d0a10945779dd521d",
    needs = ["procps-ng", "bash", "artix-cgroups"],
    description = "Artix Linux system initialization and shutdown for runit")
artix("s-nail", "14.9.25-2", "61e3e5b86f1a00632f11217b9c5369d9e86dc35e2b4a788667555889d3bf6169",
    needs = ["openssl", "krb5", "libidn2"],
    description = "Environment for sending and receiving mail")
artix("s6", "2.15.1.1-1", "ebfe90a8b8ffa9630eb1668cecd125b99aaa734fad25566789acd948a8e627aa",
    needs = ["glibc", "skalibs", "execline"],
    description = "skarnet.org's small & secure supervision software suite. Comes with an ultra-fast init replacement, process management tools, an asynchronous locking library, and more.")
artix("s6-base", "3.3.3-1", "75d8cff41ae458ab257bfeb6258df69ffb6083a664f1b26c18deabd29bf203dc", arch = "any",
    needs = ["s6-contrib", "s6-frontend"],
    description = "Packages, hooks, and scripts to define a basic s6 init system implementation for Artix Linux.")
artix("s6-contrib", "1.1-1", "73a50d31548c23a925ba5f6a4aa5d84a52c7b455910d1b3ecf8ade06695777b6", arch = "any",
    needs = ["bash", "s6-scripts"],
    description = "A collection of s6 convenience scripts.")
artix("s6-frontend", "0.2.0.0-2", "e823082a987f8e956a0215317405d274bf259bf274813316538999a6018e15bd",
    needs = ["s6-linux-init"],
    description = "A higher-level interface to the s6 ecosystem.")
artix("s6-linux-init", "1.2.0.2-2", "81e120887ebfb3a6e89365a092a38ab23ecc906d859d9c8e973b642f52b3667c",
    description = "A tool to automate the creation of suitable stage 1 init binaries for s6-based Linux systems.")
artix("s6-rc", "0.8.0.2-2", "e2c70d7430e6102a995840ab38cd77a884c67aa7e43c72d7748c9c2516bd0d71",
    needs = ["glibc"],
    description = "A complete service manager for s6 systems.")
artix("s6-scripts", "20260509-1", "b21a70163324580e0ec85830420699fd34cd0221a13cf96030cf7c7ddd314fe9", arch = "any",
    needs = ["artix-cgroups", "execline", "pam", "udev"],
    description = "A collection of essential s6-rc oneshots and longruns for startup/shutdown.")
artix("sdparm", "1.12-1", "9021c0d1cd40d80e75934a791b5d359b989a32583f2e70bec768b56079fceefa",
    needs = ["glibc", "bash"],
    description = "An utility similar to hdparm but for SCSI devices")
artix("sed", "4.10-2", "723e074a60c255e62eb7f8c07cbb9046e6cffceabe7361734ab52d43aad129b2",
    needs = ["glibc", "acl"],
    description = "GNU stream editor")
artix("shadow", "4.20.0.artix1-1", "8f1f0137dd267bffd5d83ab05eab2f62b0f5287efb3cd7d1957e0394504fe20d",
    needs = ["glibc", "acl", "audit", "libxcrypt", "pam"],
    description = "Password and account management tool suite with support for shadow files and PAM")
artix("skalibs", "2.16.0.0-1", "2746e201b227a9dd42ed3509de8277b9ba7ff428930f663003e4e999d99a1772",
    needs = ["glibc"],
    description = "A general-purpose utility library for secure, small C development")
artix("sqlite", "3.55.0-1", "78abccf23ac9efe71a84b70fd0f01d800940631c088614d9a897ceb17d8e5f57",
    needs = ["readline", "zlib", "glibc"],
    description = "A C library that implements an SQL database engine")
artix("sqlite-analyzer", "3.55.0-1", "d467d349e02d272fcfd1b4aa766c13c354dd557a4368f53e0195bfe341570c4f",
    needs = ["sqlite", "tcl", "glibc"],
    description = "An analysis program for sqlite3 database files")
artix("sqlite-doc", "3.55.0-1", "c9fd2c08c33c883e7d788a18633aebce8a621db5cb5235c975c9a075ef785269",
    description = "most of the static HTML files that comprise this website, including all of the SQL Syntax and the C/C++ interface specs and other miscellaneous documentation")
artix("sqlite-tcl", "3.55.0-1", "44fd7109067d64f30d1f8a318ccf0ac197acde1e07bcedf111f948eda2848ed5",
    needs = ["sqlite", "tcl", "zlib", "glibc"],
    description = "sqlite Tcl Extension Architecture (TEA)")
artix("sudo", "1.9.17.p2-7", "874367600f10fde25baf963e2f3cda2db679806121be2d128f4a70f759cdf09a",
    needs = ["glibc", "openssl", "pam", "libldap", "zlib"],
    description = "Give certain users the ability to run some commands as root")
artix("syslinux", "6.04.pre3.r3.g05ac953c-5", "1e9168d69cd935cf68e969ba0a885c6bec840a0828f32ca39c8aa6b1978c3fb4",
    description = "Collection of boot loaders that boot from FAT, ext2/3/4 and btrfs filesystems, from CDs and via PXE")
artix("tar", "1.35-5", "91ca219db84bb0343e0fd276414db3aaceaff6733a072134873b39ee6e320089",
    needs = ["glibc", "acl"],
    description = "Utility used to store, backup, and transport files")
artix("tar-scripts", "1.35-5", "d789ce2aff1327491ea4b00840605682cdafeb9f07400d1842e931fd80cfe77e",
    needs = ["bash", "tar"],
    description = "Utility used to store, backup, and transport files (scripts)")
artix("texinfo", "7.3-3.1", "1fb4deb905a5703ab835012d7aa1bf86ba1f486dc2f3c3bbc9ab9dce01c1125f",
    needs = ["ncurses", "gzip", "perl", "bash"],
    description = "GNU documentation system for on-line information and printed output")
artix("thin-provisioning-tools", "1.3.4-1", "41bb084f7fa0e26364bcf6a07d62242938a01983f64ab5898506c17700fa3be9",
    needs = ["glibc", "libgcc", "libudev"],
    description = "Suite of tools for manipulating the metadata of the dm-thin device-mapper target")
artix("tpm2-tss", "4.2.2s-2", "e10f43405f7f5480a635e14103dd8d0e277bccbcc63561bfbbb62560e1f44ced",
    needs = ["curl", "glibc", "json-c", "openssl", "util-linux-libs"],
    description = "Implementation of the TCG Trusted Platform Module 2.0 Software Stack (TSS2)")
artix("traceroute", "2.1.6-1", "c8912d20e941d469d94208d7a9edd0c8ec4245a2e98857668c054e9eb6d0a64c",
    needs = ["glibc"],
    description = "Tracks the route taken by packets over an IP network")
artix("tzdata", "2026f-1", "079ec691c1d42251cd5729feb4d71fd2f41cf6c8fcea8c0b2a9be1755cf72150",
    description = "Sources for time zone and daylight saving time data")
artix("udev", "262.2-1", "2358d83fff139d1ee03f4f4035e0c890c537a268d4ceb2a289cb0d692024d442",
    needs = ["glibc", "libgcc", "acl", "bash", "hwdata", "kbd", "kmod", "libudev", "util-linux"],
    description = "Userspace device file manager")
artix("unixodbc", "2.3.14-1", "fa9951d302134ecb470b1a65e5a7e77f5a9cc65d0aaa34014ed1bad3edcc7c6c",
    needs = ["readline", "libtool", "glibc"],
    description = "ODBC is an open specification for providing application developers with a predictable API with which to access Data Sources")
artix("usbutils", "020-1", "9afc075e512ed11c37a451fd17a7ba17a3bf9c0ec824ffa703dbf0a8fd40691a",
    needs = ["glibc", "hwdata", "libusb", "libudev"],
    description = "A collection of USB tools to query connected USB devices")
artix("userspawn", "1.1.0-2", "5b17cf34f5b9cbda9603c01046f12732cb0b8bcfcfdb52af0cd5ee312fd2cb95",
    needs = ["dbus", "libstdc++", "libgcc", "glibc"],
    description = "Launch anything, upon any user login")
artix("userspawn-dinit", "20260810-1", "c9d04a641793103bd7239b5a1c5ac9e1fa4558bfd327cd785ab6538072398ce1", arch = "any",
    needs = ["userspawn", "dinit-base", "bash"],
    description = "dinit service script for userspawn")
artix("userspawn-runit", "20260803-1", "6ecf608af3e77f35c4208a4f24fd3ba0bae9f0045cf0394a943ec906043e7304", arch = "any",
    needs = ["bash", "userspawn"],
    description = "Launch anything, upon any user login")
artix("util-linux", "2.42.4-1", "aba7074498dcdda369e6045086c1465e6d7c7e5439401cd073db4bb0c49c0f4d",
    needs = ["util-linux-libs", "coreutils", "file", "glibc", "libcap-ng", "libgcc", "libxcrypt", "ncurses", "pam", "readline", "shadow", "libelogind", "libudev", "zlib"],
    description = "Miscellaneous system utilities for Linux")
artix("util-linux-libs", "2.42.4-1", "c7322b389e875c393d9ed230acebce63f5a9a5eba7775d91360cb42047e47700",
    needs = ["glibc", "sqlite"],
    description = "util-linux runtime libraries")
artix("which", "2.25-1", "13de55675ef2ff9d351253683fef68bb0d20d359d6fec019523b96e1a4459a5f",
    needs = ["bash", "glibc"],
    description = "A utility to show the full path of commands")
artix("wireless-regdb", "2026.09.03-1", "df8c912c8e08d9ac0e32bb85ae1a5eef96f8b0d8da28130bd7a4c1d14d1d6df0", arch = "any",
    needs = ["bash", "iw"],
    description = "Central Regulatory Domain Database")
artix("wpa_supplicant", "2:2.12-2", "676b4ec933d065271e1f1d49a0c9f395f78afe9d647f5a3e32fea101b68b054e",
    needs = ["glibc", "dbus", "libnl", "openssl", "pcsclite", "readline"],
    description = "A utility providing key negotiation for WPA wireless networks")
artix("wpa_supplicant-dinit", "20230906-2", "5c4ef0fe8d286506961ccfd445a49906ec3e3d630298150d2127edafd04dd11e", arch = "any",
    needs = ["wpa_supplicant"],
    description = "dinit service scripts for wpa_supplicant")
artix("wpa_supplicant-openrc", "20261208-1", "f0f20bd48c4b0c48c1f7b1859607d2feb2453aaee7d16ec87682ec7053f28dc3", arch = "any",
    needs = ["wpa_supplicant"],
    description = "OpenRC wpa_supplicant init script")
artix("wpa_supplicant-runit", "20180429-3", "28ca756c27eb5e84df2cd63525d15637b02eb3e39cf5ca3eff684e59020ed254", arch = "any",
    needs = ["wpa_supplicant"],
    description = "runit service scripts for wpa_supplicant")
artix("wpa_supplicant-s6", "20261202-1", "c3f3b7a0109c7ee50fe4ee2f86968dd3dcb70de790e9c44f64ca4325df9d2183", arch = "any",
    needs = ["wpa_supplicant", "s6-base"],
    description = "s6-rc service scripts for wpa_supplicant")
artix("xfsprogs", "7.2.1-1", "2323461bbd7cb86b53d42585f0c3751137870ae66977d1892a3f7fc97e9d4be1",
    needs = ["device-mapper", "libedit", "libinih", "liburcu", "bash", "util-linux-libs"],
    description = "XFS filesystem utilities")
artix("xlinks", "2.30-3", "f239b568e15645ee521129bfd2682f5f5e70fd8c4229b6f499d0f8807c147026",
    needs = ["brotli", "bzip2", "glibc", "gpm", "libevent", "openssl", "xz", "zstd", "zlib", "links", "libgomp", "libjpeg-turbo", "libpng", "libtiff", "libwebp", "libx11"],
    description = "A text WWW browser, similar to Lynx (with support for X11)")
artix("xz", "5.8.5-1", "9cd05c11ad7d2ac1cce3d4c71d79d16254e4c7284498230fb1f518199507a387",
    needs = ["glibc", "bash"],
    description = "Library and command line tools for XZ and LZMA compressed files")
artix("zlib", "1:1.4-1", "30df9203da95253c634948184fc692ac95b24a90da5587316ad7e352cb426307",
    needs = ["glibc"],
    description = "Compression library implementing the deflate compression method found in gzip and PKZIP")
artix("zlib-static", "1:1.4-1", "eb665ab4a387bac109a23f28f24ca8c4ae455f3b70c53c05e08cc803755335a1",
    needs = ["glibc", "zlib"],
    description = "Compression library implementing the deflate compression method found in gzip and PKZIP - static library")
artix("zstd", "1.6.0-1", "5edff92183ca75537e5314e124200678fffb0d360309f904511f08443001a51d",
    needs = ["glibc", "libgcc", "libstdc++", "zlib", "xz", "lz4"],
    description = "Zstandard - Fast real-time compression algorithm")
