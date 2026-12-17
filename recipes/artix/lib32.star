# Artix Linux's "lib32" repository: 180 packages, as prebuilt binaries.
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
        binary = "%s/lib32/os/x86_64/%s" % (MIRROR, file),
        mirrors = ["%s/%s/%s/%s" % (ARCHIVE, name[0], name, file)],
        sha256 = sha256,
        needs = needs,
        build = pacman(extra = extra),
    )

artix("lib32-acl", "2.4.0-1", "0b64a3da5fdbc1012cb8ac7e69ef5b463b41ee4ef0d9862a19d78fa6b71e17d6",
    needs = ["acl"],
    description = "Access control list libraries (32-bit)")
artix("lib32-alsa-lib", "1.2.16.1-1", "f8bc1f02ec8459bd6172d8deae508abeb675cee338d0734dff5d01a6343e852d",
    needs = ["lib32-gcc-libs", "lib32-glibc", "alsa-lib"],
    description = "An alternative implementation of Linux sound support (32 bit)")
artix("lib32-alsa-plugins", "1.2.12-1", "3130008774e5f5b55f94c1aa5e98dbb78965f0889b197f1fb4836b6b71135434",
    needs = ["alsa-plugins", "lib32-glibc", "lib32-alsa-lib"],
    description = "Additional ALSA plugins (32-bit)")
artix("lib32-at-spi2-core", "2.62.2-1", "87a0c082649bed3ee72e6e4f8120fc8a58eecfea0054a36aac6e3bf30b4d72ae",
    needs = ["at-spi2-core", "lib32-dbus", "lib32-gcc-libs", "lib32-glib2", "lib32-glibc", "lib32-libx11", "lib32-libxi", "lib32-libxtst"],
    description = "Protocol definitions and daemon for D-Bus at-spi (32-bit)")
artix("lib32-attr", "2.6.0-1", "b6afde2e21afe31bce1dd3136a6d086caf59b3e5a36d82d1c6fadd8b264edbe0",
    needs = ["lib32-glibc", "attr"],
    description = "Extended attribute support library for ACL support (32-bit)")
artix("lib32-audit", "4.2.2-1", "78c50f535764998cbfd1114669458739491d589eb46a98299e74ca42b9c952be",
    needs = ["audit", "lib32-glibc"],
    description = "Userspace components of the audit framework")
artix("lib32-brotli", "1.2.1-1", "4687f877807eae27540043d6bcb7cca5c1dea5ec503d71686a2ef597bb13767a",
    needs = ["brotli", "lib32-gcc-libs"],
    description = "Generic-purpose lossless compression algorithm (32-bit)")
artix("lib32-bzip2", "1.0.8-4", "92dd63d64ceae31cc7a4632e2e52f96a06ba93aa2a19b417ba944086333e08bb",
    needs = ["lib32-glibc", "bzip2"],
    description = "A high-quality data compression program (32-bit)")
artix("lib32-cairo", "1.18.6-1", "d8e806593600998054525b26e89f3a80a9a4df696d193f5a7f69833033964a62",
    needs = ["cairo", "lib32-fontconfig", "lib32-freetype2", "lib32-glib2", "lib32-glibc", "lib32-libpng", "lib32-libx11", "lib32-libxcb", "lib32-libxext", "lib32-libxrender", "lib32-pixman", "lib32-zlib"],
    description = "2D graphics library with support for multiple output devices (32-bit)")
artix("lib32-clang", "23.1.7-1", "74ad3f2156a5841d919769e47976a96e92932ccff6a2556f369b4816408fa9e9",
    needs = ["lib32-llvm-libs", "clang"],
    description = "C language family frontend for LLVM (32-bit)")
artix("lib32-cmocka", "2.0.4-1", "fc09bab39020c5d38c8ba3ac8ae5dc4e8498805fef6f5406de70a5a32652587d",
    needs = ["cmocka", "lib32-glibc"],
    description = "Elegant unit testing framework for C with support for mock objects")
artix("lib32-colord", "1.4.8-1", "cc3fefb2a14ce1e340ee1e0cd396d5aa0594fb52035a7f149b2dd65de799063f",
    needs = ["lib32-gcc-libs", "lib32-glib2", "lib32-glibc", "lib32-lcms2", "lib32-elogind", "libcolord"],
    description = "System daemon for managing color devices (client library, 32-bit)")
artix("lib32-curl", "8.24.0-1", "80b0b0732f7b4fa0dec6fe05c719806a79bab6ba7388ed45dd98bb7f1ea86c32",
    needs = ["curl", "lib32-brotli", "lib32-krb5", "lib32-libidn2", "lib32-libnghttp2", "lib32-libnghttp3", "lib32-libngtcp2", "lib32-libpsl", "lib32-libssh2", "lib32-openssl", "lib32-zlib", "lib32-zstd"],
    description = "command line tool and library for transferring data with URLs (32-bit)")
artix("lib32-dbus", "1.16.6-1", "a001fd2042a9893e50b4c61e01861f4bb4c7b9d21668923f2a00b1b8ad54acc0",
    needs = ["dbus", "lib32-glibc", "lib32-elogind"],
    description = "Freedesktop.org message bus system - 32-bit")
artix("lib32-directx-headers", "1:1.721.2-1", "968877e9988008a332d5461a8d006355ae024acd2adb2806970a043bcc99978b",
    needs = ["directx-headers"],
    description = "DirectX headers for using D3D12 (32-bit)")
artix("lib32-e2fsprogs", "1.47.4-1", "971e481c4ccbd8ef59b239d4b92bbe28bc8f5a34fdb65b6a3903f6ce2e3086ba",
    needs = ["lib32-glibc", "e2fsprogs"],
    description = "Ext2/3/4 filesystem libraries (32-bit)")
artix("lib32-elogind", "257.16-1", "42109fb021967d9a389d1da5c7845c32751acd62abcc8e2619e9b4f30f250f7d",
    needs = ["lib32-gcc-libs", "lib32-acl", "lib32-libcap", "lib32-libgcrypt", "lib32-libxcrypt", "lib32-udev", "elogind", "lib32-util-linux", "lib32-glibc", "lib32-pam"],
    description = "The systemd project's logind, extracted to a standalone package (32-bit)")
artix("lib32-expat", "2.11.0-1", "2fb63eb73558b9e825953a6d7618321977b022c3b0d665a1b669d7be2bb68890",
    needs = ["expat", "lib32-glibc"],
    description = "An XML Parser library")
artix("lib32-fakeroot", "2:1.37.2-1", "189d02ae648bea680e763e50a346707e39e38a8bd5303c8d9189ce5ea25d513f",
    needs = ["lib32-glibc", "fakeroot"],
    description = "Tool for simulating superuser privileges (32-bit)")
artix("lib32-flac", "1.5.0-1", "28b94cb88a06d7c93417069efdd5c6ce1e2526dbe15e92ab7f28cde484ec3129",
    needs = ["flac", "lib32-gcc-libs", "lib32-glibc", "lib32-libogg"],
    description = "Free Lossless Audio Codec (32-bit)")
artix("lib32-flex", "2.6.4-6", "9272b768fcdd1603ada0d018183927abec6da08948d329cf1826704e5738592e",
    needs = ["flex", "lib32-glibc"],
    description = "A tool for generating text-scanning programs")
artix("lib32-fontconfig", "2:2.18.4-1", "8bbcc9ebeee38dbbc6b11f475945b340db47d84dfc53f5d1c8cea0d4eea57ce1",
    needs = ["fontconfig", "lib32-expat", "lib32-freetype2", "lib32-glibc"],
    description = "Library for configuring and customizing font access")
artix("lib32-freetype2", "2.15.0-1", "e6d66d5b536e233b0b46ab00d8c3f104b9637dfb4b042ced36da02860a213765",
    needs = ["freetype2", "lib32-brotli", "lib32-bzip2", "lib32-glibc", "lib32-libpng", "lib32-zlib"],
    description = "Font rasterization library (32-bit)")
artix("lib32-fribidi", "1.0.18-1", "49ecb2064740ea493c4e6a43c6e82573187834dfd8657efe61b932ab5af3eb50",
    needs = ["fribidi", "lib32-glibc"],
    description = "A Free Implementation of the Unicode Bidirectional Algorithm (32-bit)")
artix("lib32-gamemode", "1.8.2-1", "e586d3459da660b9cd415eb9d680acce1e7a4f90dfb8276beec4d7d4e9aa88cb",
    needs = ["lib32-dbus", "lib32-gcc-libs", "lib32-glibc", "lib32-elogind"],
    description = "A daemon/lib combo that allows games to request a set of optimisations be temporarily applied to the host OS")
artix("lib32-gdk-pixbuf2", "2.44.8-2", "a00ef9832cf26c80e686643b0435ea8bb29b79364bace0707df15dc09e34215d",
    needs = ["gdk-pixbuf2", "lib32-glib2", "lib32-glibc", "lib32-libjpeg-turbo", "lib32-libpng", "lib32-libtiff", "shared-mime-info"],
    description = "An image loading library (32-bit)")
artix("lib32-glib2", "2.90.2-1", "c9dd71ba1247d53633313458b2150466214f0646348f9f76f67702287bd21084",
    needs = ["glib2", "lib32-gcc-libs", "lib32-glibc", "lib32-libffi", "lib32-pcre2", "lib32-util-linux", "lib32-zlib"],
    description = "Low level core library - 32-bit")
artix("lib32-glu", "9.0.3-2", "c220b76ed431140e63c6523ac1872c6cec7defde68220d7312714aec8d2957c3",
    needs = ["lib32-libglvnd", "lib32-glibc", "glu"],
    description = "Mesa OpenGL utility library (32 bits)")
artix("lib32-gmp", "6.3.0-2", "18a57b47ffbdc038d52521e484e699a3f90c81710d9f9b2d5ec7b31a31d3b969",
    needs = ["lib32-gcc-libs", "gmp"],
    description = "A free library for arbitrary precision arithmetic (32-bit)")
artix("lib32-gnutls", "3.8.14-1", "eb4b69afe581f1986f294aad37520ed56cc6b97dcd19ab903e53a3bbe925f5cc",
    needs = ["lib32-nettle", "lib32-p11-kit", "lib32-libtasn1", "lib32-libidn2", "gnutls", "lib32-brotli", "lib32-zstd", "lib32-zlib"],
    description = "A library which provides a secure layer over a reliable transport layer (32-bit)")
artix("lib32-gtk3", "1:3.24.52-2", "f2ce3d10b38e1ed22774e848262bdadfcc5c2deeb361ca6b86ea55fcfdb75dfb",
    needs = ["gtk3", "lib32-at-spi2-core", "lib32-cairo", "lib32-colord", "lib32-fontconfig", "lib32-fribidi", "lib32-gdk-pixbuf2", "lib32-glib2", "lib32-glibc", "lib32-harfbuzz", "lib32-libcups", "lib32-libepoxy", "lib32-libglvnd", "lib32-librsvg", "lib32-libx11", "lib32-libxcomposite", "lib32-libxcursor", "lib32-libxdamage", "lib32-libxext", "lib32-libxfixes", "lib32-libxi", "lib32-libxinerama", "lib32-libxkbcommon", "lib32-libxrandr", "lib32-pango", "lib32-wayland", "lib32-zlib"],
    description = "GObject-based multi-platform GUI toolkit (32-bit)")
artix("lib32-harfbuzz", "15.2.0-1", "5caed279d9d4c597bd8a47e07b8589aaea2c50611f47ff451b7e7780002d61f4",
    needs = ["harfbuzz", "lib32-freetype2", "lib32-glib2", "lib32-glibc", "lib32-libpng", "lib32-zlib"],
    description = "OpenType text shaping engine - 32-bit")
artix("lib32-harfbuzz-cairo", "15.2.0-1", "a5404b9b5f28aa82a8efce5d85100fbd80c45172baaa82e6a15972f8c6b0d1f9",
    needs = ["harfbuzz-cairo", "lib32-cairo", "lib32-freetype2", "lib32-glib2", "lib32-glibc", "lib32-harfbuzz"],
    description = "OpenType text shaping engine - 32-bit - Cairo integration")
artix("lib32-harfbuzz-icu", "15.2.0-1", "2a02c83b329568a3edc5851a40a6766ea2babcaeff5e7920ec173df595c8b637",
    needs = ["harfbuzz-icu", "lib32-glibc", "lib32-harfbuzz", "lib32-icu"],
    description = "OpenType text shaping engine - 32-bit - ICU integration")
artix("lib32-icu", "78.3-1", "2efcf0224aa0264ae4073a855a03e6829fc8edcdc9f4cb0c9d4fc2f50f525fcd",
    needs = ["lib32-gcc-libs", "lib32-glibc", "icu"],
    description = "International Components for Unicode library (32 bit)")
artix("lib32-jack2", "1.9.22-2", "b47185eac5005a4590b796cbbb91a825062eb40f19ad82ff96f188deada8f930",
    needs = ["lib32-gcc-libs", "lib32-glibc", "lib32-opus", "jack2", "alsa-lib", "lib32-alsa-lib", "libsamplerate", "lib32-libsamplerate"],
    description = "The JACK low-latency audio server (32 bit)")
artix("lib32-json-c", "0.19-1", "8907cd662e1302078c16aa8ba4adf23983be916a853f9d1e61337e68eb9ccfdf",
    needs = ["lib32-glibc", "json-c"],
    description = "JSON implementation in C (32-bit)")
artix("lib32-json-glib", "1.10.8-1", "ef98622f22afc1884303e4335b57e30548d4c81a4f0202ae8d7849dd32262add",
    needs = ["json-glib", "lib32-glib2", "lib32-glibc"],
    description = "JSON library built on GLib (32-bit)")
artix("lib32-keyutils", "1.6.3-4", "4bd7f4df7ed010804463bb35dae1366f9c69065f0978bd7c40ff0f949b0846d9",
    needs = ["lib32-glibc", "lib32-krb5", "keyutils"],
    description = "Linux Key Management Utilities (32-bit)")
artix("lib32-krb5", "1.22.2-2", "96c8c348095a721919516f55e1c2732cea7cf4a76214767b500ee4db1898906a",
    needs = ["lib32-e2fsprogs", "lib32-gcc-libs", "lib32-glibc", "lib32-keyutils", "lib32-libldap", "lib32-openssl", "krb5"],
    description = "The Kerberos network authentication system (32-bit)")
artix("lib32-lcms2", "2.17-1", "e0bb1bd660b75c032228a5ac9c6a92dcd9624d054c8727b6721f89e556f79039",
    needs = ["lib32-libtiff", "lcms2"],
    description = "Small-footprint color management engine, version 2 (32-bit)")
artix("lib32-libasyncns", "1:0.8+r3+g68cd5af-3", "9cc0821a61b4317964781f626ccf4ba0ed761bd0eda724c84b101c416f4599dd",
    needs = ["lib32-glibc", "libasyncns"],
    description = "A C library for executing name service queries asynchronously (32-bit)")
artix("lib32-libavtp", "0.2.0-4", "56c8c0a3ce7a3096265c0fe8943e2d45e30adeeacb33714bc8fdc1de68c095cf",
    needs = ["libavtp"],
    description = "Open source implementation of Audio Video Transport Protocol")
artix("lib32-libbsd", "0.12.2-2", "87dec377edfd764c49ede7038218ae0b4d650dc43a88aa1d822d54eb50d7e599",
    needs = ["lib32-glibc", "lib32-libmd", "libbsd"],
    description = "Provides useful functions commonly found on BSD systems like strlcpy() (32-bit)")
artix("lib32-libcap", "2.78-2", "6062d2ac5b86a2b95d2b60f226f93bf8eccc1391c369cd9207d8c3e3458f16ba",
    needs = ["lib32-glibc", "lib32-pam", "libcap"],
    description = "POSIX 1003.1e capabilities (32-bit)")
artix("lib32-libcups", "2.4.21-1", "89319b4ae20a32a5e64d123b1d7c6d1f37c857ebb4ca5b98972fb8ca6d05ec0a",
    needs = ["lib32-zlib", "lib32-gnutls", "libcups", "lib32-gcc-libs", "lib32-glibc"],
    description = "The CUPS Printing System - client libraries (32-bit)")
artix("lib32-libcurl-compat", "8.24.0-1", "063e70ef6823b67005cb9d1f5ca1fa4882bf5f8dc9849204fcb7e2dcd8932dbf",
    needs = ["libcurl-compat", "lib32-brotli", "lib32-krb5", "lib32-libidn2", "lib32-libnghttp2", "lib32-libnghttp3", "lib32-libngtcp2", "lib32-libpsl", "lib32-libssh2", "lib32-openssl", "lib32-zlib", "lib32-zstd"],
    description = "command line tool and library for transferring data with URLs (32-bit, no versioned symbols)")
artix("lib32-libcurl-gnutls", "8.24.0-1", "aaa82e5c48434bf3c97d7cf7ff2fc733664911bb7310393a4c64fa915e919469",
    needs = ["libcurl-gnutls", "lib32-brotli", "lib32-gnutls", "lib32-krb5", "lib32-libidn2", "lib32-libnghttp2", "lib32-libnghttp3", "lib32-libngtcp2", "lib32-libpsl", "lib32-libssh2", "lib32-nettle", "lib32-zlib", "lib32-zstd"],
    description = "command line tool and library for transferring data with URLs (32-bit, no versioned symbols, linked against gnutls)")
artix("lib32-libdatrie", "0.2.14-1", "debbeb8ccbfe820263edb824c4aee4e44b9b9b85c8de40537b79020de93549ae",
    needs = ["lib32-glibc", "libdatrie"],
    description = "Implementation of double-array structure for representing trie, as proposed by Junichi Aoe.")
artix("lib32-libdecor", "0.2.5-1", "54c5d8b381fff0fab1d44e067cd29a12dbfe15413c635424241cf92c4894ebb2",
    needs = ["libdecor", "lib32-wayland", "lib32-pango", "lib32-dbus", "lib32-gtk3", "lib32-glibc", "lib32-cairo", "lib32-glib2"],
    description = "Client-side decorations library for Wayland clients")
artix("lib32-libdisplay-info", "0.3.0-1", "b1e11744c27919c472ee8a0ad3031dbb6e64e89fef82a770086f78990307828f",
    needs = ["lib32-glibc", "lib32-gcc-libs", "libdisplay-info"],
    description = "EDID and DisplayID library - 32-bit")
artix("lib32-libdrm", "2.4.134-1", "79b7d27e7965ce43e3ead85883462f65df06c06c3c44654f079ba84d9061781d",
    needs = ["lib32-libpciaccess", "lib32-glibc", "libdrm"],
    description = "Userspace interface to kernel DRM services (32-bit)")
artix("lib32-libelf", "0.197-1", "ce155965d955e6349ac2764f9d73c4a0406d008b71464230d9d95a13d6c165d8",
    needs = ["libelf", "lib32-bzip2", "lib32-curl", "lib32-glibc", "lib32-json-c", "lib32-xz", "lib32-zlib", "lib32-zstd"],
    description = "Handle ELF object files and DWARF debugging information (libraries, 32-bit)")
artix("lib32-libepoxy", "1.5.10-2", "aaa50f7a2bb43613c1d560deb1a6f7741801233106304fc338b97e82a3a8aaed",
    needs = ["lib32-glibc"],
    description = "Library handling OpenGL function pointer management")
artix("lib32-libffi", "3.8.3-1", "3fc0aaabe163bde33a4456ca895035fba90d1e10fce21a9fcda754809bb2704a",
    needs = ["lib32-glibc", "libffi"],
    description = "Portable foreign function interface library (32-bit)")
artix("lib32-libgcrypt", "1.12.5-1", "f84d769068d142e0d734db006d0d6dc27ce54e4410df0176a05d63fd536ead88",
    needs = ["lib32-libgpg-error", "lib32-glibc", "libgcrypt"],
    description = "General purpose cryptographic library based on the code from GnuPG (32-bit)")
artix("lib32-libglvnd", "1.7.0-1", "5b4b4e0f460db32e454ddfcc8e4d20bad2e4025b1e32b90aaa1764d32b1b5623",
    needs = ["lib32-libxext", "libglvnd", "lib32-mesa"],
    description = "The GL Vendor-Neutral Dispatch library")
artix("lib32-libgpg-error", "1.62-1", "343600496ba0d5f8df35a4c24d94cb7866fb19060e15b2e5f423b5e8710e6135",
    needs = ["lib32-glibc", "libgpg-error"],
    description = "Support library for libgcrypt (32-bit)")
artix("lib32-libgudev", "238-3", "7907ba64b8649d76019b0c99e04a383ec778f5635db1302b375dbfde39359a01",
    needs = ["lib32-gcc-libs", "lib32-glib2", "lib32-glibc", "lib32-elogind", "libgudev", "lib32-udev"],
    description = "GObject bindings for libudev")
artix("lib32-libgusb", "0.4.9-1", "af98948e18382e7647265bc966e3f5b0dd02ec5a7071d5eea79a62e6985915b7",
    needs = ["lib32-glib2", "lib32-json-glib", "lib32-libusb", "libgusb"],
    description = "GObject wrapper for libusb1")
artix("lib32-libice", "1.1.2-1", "c4f83b01f9e3ed4ddd33de5ce86d7c590084a1ce820e1cb1dee88a41d8f77a31",
    needs = ["lib32-glibc", "libice"],
    description = "X11 Inter-Client Exchange library (32-bit)")
artix("lib32-libidn2", "2.3.8-1", "1ea5093752538841efdbcc977b66a7bf688490005b3f59a0248fe50faee09cd3",
    needs = ["libidn2", "lib32-glibc", "lib32-libunistring"],
    description = "Free software implementation of IDNA2008, Punycode and TR46")
artix("lib32-libjpeg-turbo", "3.2.1-1", "8363273164a4024cab63a194c451a2dec87e813f3021b53a696d378d673eacfa",
    needs = ["lib32-glibc", "libjpeg-turbo"],
    description = "JPEG image codec with accelerated baseline compression and decompression")
artix("lib32-libldap", "2.7.2-2", "8386ed9ec766f0c6ec5ec298b81d4e092c5b5336217fa3d72f5d6746bb74540d",
    needs = ["lib32-openssl", "lib32-libxcrypt", "libldap"],
    description = "Lightweight Directory Access Protocol (LDAP) client libraries (32-bit)")
artix("lib32-libmd", "1.3.0-1", "3503452146d5affbd13acdd31d47de968c0514384101b6052463956acdf17ea2",
    needs = ["lib32-glibc", "libmd"],
    description = "Message Digest functions from BSD systems (32-bit)")
artix("lib32-libndp", "1.9-1", "615767e9b512f881059db832b11765e36a125ccaf8c94b467d71c1d49c389cae",
    needs = ["lib32-glibc", "libndp"],
    description = "Library for Neighbor Discovery Protocol (32-bit)")
artix("lib32-libnghttp2", "1.71.0-1", "3510d8878e7ae1123329f8b841ac075a905643745a87ee182949aba84a7184db",
    needs = ["lib32-glibc", "libnghttp2"],
    description = "Framing layer of HTTP/2 is implemented as a reusable C library (32-bit)")
artix("lib32-libnghttp3", "1.19.0-1", "bc4f6fb5c2972f3590b6feba3e11a9144d6e230c6f26ff2188525473d279d897",
    needs = ["lib32-glibc", "libnghttp3"],
    description = "HTTP/3 library written in C (32-bit)")
artix("lib32-libngtcp2", "1.26.0-2", "64dd818cdd5553c6cedaeccb155317e29517e80d8ec5aea0ede7162b85ae3ef9",
    needs = ["libngtcp2", "lib32-glibc", "lib32-openssl", "lib32-gnutls"],
    description = "Implementation of IETF QUIC protocol (32-bit)")
artix("lib32-libnm", "1.58.1-2", "1a54dc7a950acee5baffbc418a39ccfface9e944d70c63673d1d469be77dc8db",
    needs = ["lib32-gcc-libs", "lib32-glib2", "lib32-glibc", "lib32-nspr", "lib32-nss", "libnm"],
    description = "NetworkManager client library (32-bit)")
artix("lib32-libnsl", "2.0.1-3", "2552ef4a491b86923afed56b66a42970182d95f53662b47a54526587b0cd41d4",
    needs = ["lib32-glibc", "lib32-libtirpc", "libnsl"],
    description = "Public client interface library for NIS(YP)")
artix("lib32-libogg", "1.3.6-1", "3c7ffb2c67d33b3607bdf28178e9517d1f7d5801dbacecd5230d11629b8d5d26",
    needs = ["lib32-glibc", "libogg"],
    description = "Ogg bitstream and framing library (32-bit)")
artix("lib32-libpciaccess", "0.19-1", "bf48f8566548d59699f3a7ad9885953fbc8ee5873ad44e9bffa3feefcdb12c2e",
    needs = ["lib32-glibc", "libpciaccess", "lib32-zlib"],
    description = "X11 PCI access library (32-bit")
artix("lib32-libpipewire", "1:1.6.12-1", "2f2b1d679c242381a0985ef6b3b22b6abe14079d655d7ae951c29f59eb0c4acf",
    needs = ["lib32-dbus", "lib32-gcc-libs", "lib32-glib2", "lib32-glibc", "libpipewire"],
    description = "Low-latency audio/video router and processor - 32-bit - client library")
artix("lib32-libpng", "1.6.59-1", "318bf39718efeee2a70b7cf55dde4ff476bda5fec7bdf26f0c132db07a867cb3",
    needs = ["lib32-zlib", "libpng"],
    description = "A collection of routines used to create PNG format graphics files (32-bit)")
artix("lib32-libpsl", "0.21.5-1", "cc1fd430f822dfd1f390708e76bffcecca490f09d2f9735027a4ecfbc21bd8cc",
    needs = ["libpsl", "lib32-glibc", "lib32-libidn2", "lib32-libunistring"],
    description = "Public Suffix List library (32-bit)")
artix("lib32-libpulse", "17.0+r98+gb096704c0-1", "7262029e4f55e2fdfeb7fc57f5bac3e0593182005004650be408afa56422e1e0",
    needs = ["lib32-dbus", "lib32-gcc-libs", "lib32-glib2", "lib32-glibc", "lib32-libasyncns", "lib32-libsndfile", "lib32-libxcb", "libpulse"],
    description = "A featureful, general-purpose sound server (32-bit client libraries)")
artix("lib32-librsvg", "2:2.63.5-1", "3e3b341d156e5ddec608f93a3d75f1923ef4187201d5e2733fddd9a3aa9c917d",
    needs = ["lib32-cairo", "lib32-fontconfig", "lib32-freetype2", "lib32-gcc-libs", "lib32-gdk-pixbuf2", "lib32-glib2", "lib32-glibc", "lib32-harfbuzz", "lib32-libxml2", "lib32-pango", "librsvg"],
    description = "SVG rendering library (32-bit)")
artix("lib32-libsamplerate", "0.2.2-3", "b5ec25623ccca1731426051ad1159a9d18d946bdbb703ac404755f34d2da5c9f",
    needs = ["lib32-gcc-libs", "lib32-glibc", "libsamplerate"],
    description = "An audio sample rate conversion library")
artix("lib32-libsm", "1.2.6-1", "3bd65fc0713392c49b089e2c67a6dc2b460e3700176a2e95101027dc5a0259c7",
    needs = ["lib32-libice", "lib32-util-linux", "libsm"],
    description = "X11 Session Management library (32-bit)")
artix("lib32-libsndfile", "1.2.2-3", "bce16426f3b91f5f01253ec4bc59383e83ad48b8c96afb990439a2a814582168",
    needs = ["lib32-glibc", "lib32-opus", "libsndfile", "lib32-flac", "lib32-libogg", "lib32-libvorbis"],
    description = "A C library for reading and writing files containing sampled audio data (32-bit)")
artix("lib32-libssh2", "1.11.1-6", "4f79779d500d6dbd3ed9fbafbd1472c95f01210e58e348eb34edcb52477b323a",
    needs = ["lib32-glibc", "lib32-openssl", "lib32-zlib", "libssh2"],
    description = "A library implementing the SSH2 protocol as defined by Internet Drafts (32-bit)")
artix("lib32-libtasn1", "4.21.0-1", "05a2ee0b8b4828dd32c15604dc19204074e435335e8571b2abbe3712cbf27474",
    needs = ["lib32-glibc", "libtasn1"],
    description = "The ASN.1 library used in GNUTLS (32 bit)")
artix("lib32-libthai", "0.1.30-1", "21135bfa04e8cbe8f9d7a37291ed9b0733d6dafd8189433e95045edae7f89a2c",
    needs = ["lib32-libdatrie"],
    description = "Thai language support routines")
artix("lib32-libtiff", "4.7.2-1", "5333baa6f362428abba2d0d5310b92a40d671c5bbf1fb8a3d48409c8bb543325",
    needs = ["libtiff", "lib32-glibc", "lib32-gcc-libs", "lib32-libjpeg-turbo", "lib32-xz", "lib32-zlib", "lib32-zstd"],
    description = "Library for manipulation of TIFF images (32-bit)")
artix("lib32-libtirpc", "1.3.7-2", "781ff5f04c0ce357a932b5c42edf4bfc8f90d67b46e7f040c83c92ac04aebd36",
    needs = ["lib32-glibc", "lib32-krb5", "libtirpc"],
    description = "Transport Independent RPC library (SunRPC replacement)")
artix("lib32-libunistring", "1.5-1", "533a187b42e9baf6a05a0a97befba51aa4d30fce6d494939e5b471f322070362",
    needs = ["libunistring", "lib32-glibc"],
    description = "Library for manipulating Unicode strings and C strings (32-bit)")
artix("lib32-libunwind", "1.8.3-1", "fc7c5bf9744415514e147021e73b26aaadba1c60f786a028a3a1f2c9898f908e",
    needs = ["lib32-glibc", "lib32-xz", "lib32-zlib", "libunwind"],
    description = "Determine and manipulate the call-chain of a program (32-bit)")
artix("lib32-libusb", "1.0.30-1", "4f5bfefee1a652a8a86847be0fbb7592248d2522e7dbda5f113a6d02df70cc0a",
    needs = ["lib32-glibc", "lib32-elogind", "libusb"],
    description = "A cross-platform user library to access USB devices (32-bit)")
artix("lib32-libva", "2.24.1-1", "f18f760d41020c953f7d33e7984a8da832f288589eb2aa4eed7e80672851a5c9",
    needs = ["lib32-glibc", "lib32-libdrm", "lib32-libglvnd", "lib32-libx11", "lib32-libxcb", "lib32-libxext", "lib32-libxfixes", "lib32-wayland", "libva"],
    description = "Video Acceleration (VA) API for Linux (32-bit)")
artix("lib32-libvorbis", "1.3.7-4", "04af99d72e751502ba6d68df0609bde089c2c74f88bddcd11ad88aea99e16c91",
    needs = ["lib32-gcc-libs", "lib32-glibc", "lib32-libogg", "libvorbis"],
    description = "Reference implementation of the Ogg Vorbis audio format (32-bit)")
artix("lib32-libx11", "1.8.14-1", "1b6deb4347665b4804a3858b65d033e8d48e07ad0d143becf943be922e9a3709",
    needs = ["lib32-libxcb", "libx11", "lib32-glibc", "xorgproto"],
    description = "X11 client-side library (32-bit)")
artix("lib32-libxau", "1.0.12-1", "e657a318d7a1d933a186f687c57f7d84d19ecf635ab308304804f710f3a1894e",
    needs = ["lib32-glibc", "libxau"],
    description = "X11 authorisation library (32-bit)")
artix("lib32-libxcb", "1.17.0-1", "a3e9ebc4529a679681efdefcd44d4048976a003ae3c9315020da2d9e4aa2b562",
    needs = ["lib32-libxdmcp", "lib32-libxau", "lib32-glibc", "libxcb"],
    description = "X11 client-side library (32-bit)")
artix("lib32-libxcomposite", "0.4.7-1", "9a81f8a0edc3bafe1cde644ac2a78b0315a51ea934f5f65bb6341cc31ae5cc99",
    needs = ["lib32-libxfixes", "libxcomposite", "lib32-libx11", "lib32-glibc"],
    description = "X11 Composite extension library (32-bit)")
artix("lib32-libxcrypt", "4.5.2-1", "200bc79beb60dcf60a10a26ee5b786847e3be8856ac1aec4aa3008c8aec517f8",
    needs = ["lib32-glibc", "libxcrypt"],
    description = "Modern library for one-way hashing of passwords (32-bit)")
artix("lib32-libxcrypt-compat", "4.5.2-1", "36f854f96bc4483cf06f726260583d6ca0108c315059860ea94bb2341a7fe657",
    needs = ["lib32-libxcrypt"],
    description = "Modern library for one-way hashing of passwords - legacy API functions (32bit)")
artix("lib32-libxcursor", "1.2.3-1", "2e2eccdb35eade58093343772cc299fd263ef531b004659eab2f5c984548de78",
    needs = ["lib32-libxfixes", "lib32-libxrender", "libxcursor"],
    description = "X cursor management library (32-bit)")
artix("lib32-libxdamage", "1.1.7-1", "fe41131a48118a2dadad66ce1cdddf77913737fe182d4ec7bf04a01da6a23017",
    needs = ["lib32-libxfixes", "libxdamage", "lib32-libx11", "lib32-glibc"],
    description = "X11 damaged region extension library (32-bit)")
artix("lib32-libxdmcp", "1.1.5-1.1", "e356eab1f6671928fe4dc7c6af03ce118d210ba2dee9bca420587a4b0862fbdf",
    needs = ["lib32-glibc", "libxdmcp"],
    description = "X11 Display Manager Control Protocol library (32-bit)")
artix("lib32-libxext", "1.3.7-1", "ebbe6b98dc7930ab87074e891b82ba43e2bf92d5644711499adb93a5382559ac",
    needs = ["lib32-libx11", "libxext", "lib32-glibc"],
    description = "X11 miscellaneous extensions library (32-bit)")
artix("lib32-libxfixes", "6.0.2-1", "a78fcb4e625a927d7c0964ba671e3475c3645532a7db533898518170b29dca3f",
    needs = ["lib32-libx11", "libxfixes"],
    description = "X11 miscellaneous 'fixes' extension library (32-bit)")
artix("lib32-libxft", "2.3.9-1", "e7e6ccfdb01fde188f88d925c4f1280df007d8dffd6dd632715d56ebc260ff97",
    needs = ["lib32-fontconfig", "lib32-libxrender"],
    description = "FreeType-based font drawing library for X (32-bit)")
artix("lib32-libxi", "1.8.3-1", "f3948624d1bf9123ff7e771bb415b594ef0c891fd5da06a37dbd7f906acc4f74",
    needs = ["lib32-libxext", "lib32-libxfixes", "libxi"],
    description = "X11 Input extension library (32-bit)")
artix("lib32-libxinerama", "1.1.6-1", "6355a53c0d6f2df0e21ac98d90db27a6caf9c6973e93ba138772828dddeea33c",
    needs = ["lib32-libxext", "libxinerama", "lib32-libx11", "lib32-glibc"],
    description = "X11 Xinerama extension library (32-bit)")
artix("lib32-libxkbcommon", "1.13.3-1", "6aaf2790364f1bfb5f4e883ea55997086598eaa4d562825a16e4e8eeac865891",
    needs = ["lib32-glibc", "lib32-libxml2", "xkeyboard-config", "libxkbcommon"],
    description = "Keymap handling library for toolkits and window systems (32-bit)")
artix("lib32-libxkbcommon-x11", "1.13.3-1", "f2559954fc5d5a2cb9a071666dc10d8b29d91bed58288ff2773e528910277ad8",
    needs = ["lib32-glibc", "lib32-libxcb", "lib32-libxkbcommon", "libxkbcommon-x11"],
    description = "Keyboard handling library using XKB data for X11 XCB clients (32-bit)")
artix("lib32-libxml2", "2.15.4-1", "0db7aeb4d05723613c93cca5f2fcb19b169fe6a981344ec56419cec5a3d1d5ae",
    needs = ["lib32-glibc", "lib32-icu", "lib32-zlib", "libxml2"],
    description = "XML C parser and toolkit (32-bit)")
artix("lib32-libxmu", "1.3.1-1", "3148e7279c560b3f896765b3275bca893ac62dc58fb68c887c8b9af0d7e4fa68",
    needs = ["lib32-libxext", "lib32-libxt", "libxmu", "lib32-libx11", "lib32-glibc", "xorgproto"],
    description = "X11 miscellaneous micro-utility library (32-bit)")
artix("lib32-libxrandr", "1.5.5-1", "da4fc73cf7ea0c925f197776f527cc5f22d5b0db02f7ef49afeda7ab256ee2b3",
    needs = ["lib32-libxext", "lib32-libxrender", "libxrandr", "lib32-libx11", "lib32-glibc"],
    description = "X11 RandR extension library (32-bit)")
artix("lib32-libxrender", "0.9.13-1", "9de5dd5367aaf089d589cad169d3e789c2f1407da6f8aacacd457b51ad11a1d5",
    needs = ["lib32-libx11", "libxrender"],
    description = "X Rendering Extension client library (32-bit)")
artix("lib32-libxshmfence", "1.3.3-1", "48ed62f91eb1f5bce724438fd4f2b013d68a26c7ec865f5b35e865eb8cd5b1bc",
    needs = ["lib32-glibc", "libxshmfence"],
    description = "a library that exposes a event API on top of Linux futexes (32-bit)")
artix("lib32-libxss", "1.2.5-1", "5dc7769202838442ed2c378849cc6768735f36df2fa57b44f8002ff9b406585e",
    needs = ["lib32-libxext", "libxss"],
    description = "X11 Screen Saver extension library (32-bit)")
artix("lib32-libxt", "1.3.1-1", "67b7cfc2b7444f54fa017547e47f5f8a1d8b21d4678bdf4af1c5e47532d8e4ad",
    needs = ["lib32-libsm", "lib32-libx11", "libxt"],
    description = "X11 toolkit intrinsics library (32-bit)")
artix("lib32-libxtst", "1.2.6-1", "aa52c71fd566bd173d883dad4d08cfa0aa4fe775238ac52b8fedd84f1c224e47",
    needs = ["lib32-libxext", "lib32-libxi", "lib32-libxfixes", "libxtst"],
    description = "X11 Testing -- Resource extension library (32-bit)")
artix("lib32-libxv", "1.0.13-1", "aad0f35e59ed42c2b3c5fcb78620b9a2ecd9d393a7f298dc49b49241d5ac3b73",
    needs = ["lib32-libxext", "libxv"],
    description = "X11 Video extension library (32-bit)")
artix("lib32-libxxf86vm", "1.1.7-1", "9ea9ac59a50d14ea4bf7328e22b3f2dd129a5204b7c3b3cfead5c6cc34a54c79",
    needs = ["lib32-libxext", "libxxf86vm"],
    description = "X11 XFree86 video mode extension library (32-bit)")
artix("lib32-llvm", "1:23.1.7-1", "cfa1daf0bb4caf8bf0886bb0f613f84b613d60988a4f3f28f0395f0699ba9899",
    needs = ["lib32-llvm-libs", "llvm", "lib32-gcc-libs", "lib32-glibc"],
    description = "Compiler infrastructure (32-bit)")
artix("lib32-llvm-libs", "1:23.1.7-1", "f44f62b3695ac7fc440fe083047ef1ac78ba05dcb17c94ecbcdfe5dc9887034b",
    needs = ["lib32-gcc-libs", "lib32-glibc", "lib32-zlib", "lib32-zstd", "lib32-libffi", "lib32-ncurses", "lib32-libxml2"],
    description = "LLVM runtime libraries (32-bit)")
artix("lib32-lm_sensors", "1:3.6.2-2", "82bcd43eb5dafceabde882cfcc292660d2e2264734c03961903f7e92dfd81ae8",
    needs = ["lm_sensors", "lib32-glibc"],
    description = "Collection of user space tools for general SMBus access and hardware monitoring (32-bit)")
artix("lib32-mesa", "1:26.3.2-1", "b64e7ef7a51ffbebbcf4b177967d17ad4efeea54892165c7d8fbe12f0fc99c3b",
    needs = ["lib32-expat", "lib32-gcc-libs", "lib32-glibc", "lib32-libdrm", "lib32-libelf", "lib32-libglvnd", "lib32-libx11", "lib32-libxcb", "lib32-libxext", "lib32-libxshmfence", "lib32-libxxf86vm", "lib32-llvm-libs", "lib32-lm_sensors", "lib32-spirv-tools", "lib32-wayland", "lib32-zlib", "lib32-zstd", "mesa"],
    description = "Open-source OpenGL drivers - 32-bit")
artix("lib32-ncurses", "6.6-2", "61c5cef7707951de5a0390d5cc66d603e4f2cbdbeabb023c4ebd4ccb4abcf025",
    needs = ["lib32-gcc-libs", "lib32-glibc", "ncurses"],
    description = "System V Release 4.0 curses emulation library (32-bit)")
artix("lib32-nettle", "4.0-2", "261416193333c95317995ea44cd3c33144c6f72a9594e6f37079621318602a18",
    needs = ["lib32-glibc", "lib32-gmp", "nettle"],
    description = "A low-level cryptographic library (32-bit)")
artix("lib32-nspr", "4.41-1", "6a9302bec1ae7b4768353dd89b2ebfcce63e46e87926ac976391b034fc6516b0",
    needs = ["lib32-glibc", "nspr"],
    description = "Netscape Portable Runtime (32-bit)")
artix("lib32-nss", "3.135-1", "8e16741adebbcbf7c2ebdabe0dc626c24e817f95433f77598bcd372a4b18d32c",
    needs = ["lib32-glibc", "lib32-nspr", "lib32-p11-kit", "lib32-sqlite", "nss"],
    description = "Network Security Services (32-bit)")
artix("lib32-nvidia-580xx-utils", "580.196.11-1", "b9dcc2f88acc91c9124b3674e20405a19eebb7fb3161276c139de6ba6f919831",
    needs = ["lib32-zlib", "lib32-gcc-libs", "lib32-libglvnd"],
    description = "NVIDIA drivers utilities (32-bit) (580xx)")
artix("lib32-nvidia-utils", "620.85.02-1", "67a79f1c430c6f672d6e0ea1468f31bd22cd10a021427076c72781e0e3058410",
    needs = ["lib32-zlib", "lib32-gcc-libs", "lib32-libglvnd", "nvidia-utils"],
    description = "NVIDIA drivers utilities (32-bit)")
artix("lib32-ocl-icd", "2.3.5-1", "54ff475dfec6cc496491b3f5747f6f534677e751dddda14312bf6b1a8d79c8aa",
    needs = ["lib32-glibc"],
    description = "OpenCL ICD Bindings (32-bit)")
artix("lib32-opencl-clover-mesa", "1:25.0.5-1", "6e07d2b3837d94a339fa49cdc210e38e172fc96c6a184bfbd33c2a8ec76c6fa3",
    needs = ["lib32-clang", "lib32-expat", "lib32-gcc-libs", "lib32-glibc", "lib32-libdrm", "lib32-libelf", "lib32-llvm-libs", "lib32-spirv-tools", "lib32-zlib", "lib32-zstd", "opencl-clover-mesa"],
    description = "Open-source OpenCL drivers - Clover variant - 32-bit")
artix("lib32-opencl-mesa", "1:26.3.2-1", "d63e76c5302f5445bb4d766e1ede31979a6f8b7a3253e40122edecef586e74db",
    needs = ["lib32-clang", "lib32-expat", "lib32-gcc-libs", "lib32-glibc", "lib32-libdrm", "lib32-libelf", "lib32-llvm-libs", "lib32-spirv-llvm-translator", "lib32-spirv-tools", "lib32-zlib", "lib32-zstd", "opencl-mesa"],
    description = "Open-source OpenCL drivers - 32-bit")
artix("lib32-opencl-nvidia", "620.85.02-1", "81a2849d01b7c3c54fa4ff7743e1b267a11732bcd8326f8bc2eecd742f6014ce",
    needs = ["lib32-zlib", "lib32-gcc-libs"],
    description = "OpenCL implemention for NVIDIA (32-bit)")
artix("lib32-opencl-nvidia-580xx", "580.196.11-1", "e0c18661dd3705dfb47e24e7333a548b24af70993e4e21721fb5c4870f59f305",
    needs = ["lib32-zlib", "lib32-gcc-libs"],
    description = "OpenCL implemention for NVIDIA (32-bit) (580xx)")
artix("lib32-opencl-rusticl-mesa", "1:25.0.5-1", "e4ce3cebcf333bb539f51a375cfff63e0521e6132e6c64ab13e02a59dd3d94b2",
    needs = ["lib32-clang", "lib32-expat", "lib32-gcc-libs", "lib32-glibc", "lib32-libdrm", "lib32-libelf", "lib32-llvm-libs", "lib32-spirv-llvm-translator", "lib32-spirv-tools", "lib32-zlib", "lib32-zstd", "opencl-rusticl-mesa"],
    description = "Open-source OpenCL drivers - RustICL variant - 32-bit")
artix("lib32-openssl", "1:4.1.1-1", "ad66b4873f2b5595bf8d4f71c623b7da27cff009c0a57fb0a40c51888450fe4a",
    needs = ["lib32-brotli", "lib32-glibc", "lib32-zlib", "lib32-zstd", "openssl"],
    description = "The Open Source toolkit for Secure Sockets Layer and Transport Layer Security (32-bit)")
artix("lib32-opus", "1.6.1-1", "9cfe2ab55d8d084189cea6e968dbcd62400353efb5d4871ab13c69977daacd0b",
    needs = ["lib32-gcc-libs", "lib32-glibc", "opus"],
    description = "Totally open, royalty-free, highly versatile audio codec (32-bit)")
artix("lib32-p11-kit", "0.26.6-1", "5e286aed726f4ce6c412bdc3fe14ce3318b61487e6121d5e50f2647914bab9d2",
    needs = ["lib32-glibc", "lib32-libffi", "lib32-libtasn1", "libp11-kit"],
    description = "Loads and enumerates PKCS#11 modules (32-bit library)")
artix("lib32-pam", "1.7.2-2", "0ac69e2d442dda64c32dcc81c0ed48777a47fa471defbad4e3ce7587e8c185dd",
    needs = ["lib32-audit", "lib32-libnsl", "lib32-libtirpc", "lib32-libxcrypt", "lib32-elogind", "pam"],
    description = "Pluggable Authentication Modules")
artix("lib32-pango", "1:1.59.0-1", "8ab0a0313e6c767eb2a2e5b03d0a0a551393c2b72e5aacd6014f5dfb2188324b",
    needs = ["lib32-cairo", "lib32-fontconfig", "lib32-freetype2", "lib32-fribidi", "lib32-gcc-libs", "lib32-glib2", "lib32-glibc", "lib32-harfbuzz", "lib32-libthai", "lib32-libx11", "lib32-libxft", "lib32-libxrender", "pango"],
    description = "A library for layout and rendering of text (32-bit)")
artix("lib32-pcre2", "10.50-1", "14446c204b8cdb472f4071d9755964d98efd5f1575e9a606afce99ca10f46119",
    needs = ["lib32-glibc", "pcre2"],
    description = "A library that implements Perl 5-style regular expressions. 2nd version (32-bit)")
artix("lib32-pipewire", "1:1.6.12-1", "a41743f69379d21b426989b95d5fd8472610843109da12d638a5cb537c4567e3",
    needs = ["lib32-libpipewire", "lib32-alsa-lib", "lib32-gcc-libs", "lib32-glibc", "lib32-opus", "pipewire"],
    description = "Low-latency audio/video router and processor - 32-bit")
artix("lib32-pipewire-jack", "1:1.6.12-1", "d9ef21d446effc63f2955275ac7ff58966263043f4d2b55c1c1b405561b194ad",
    needs = ["lib32-libpipewire", "lib32-pipewire", "lib32-glibc", "pipewire-jack"],
    description = "Low-latency audio/video router and processor - 32-bit - JACK support")
artix("lib32-pipewire-netjack2", "1:1.6.12-1", "b7da9feead8502bd05624d4a51d74a4a387ee04eb68412e4640d8f9597317935",
    needs = ["lib32-libpipewire", "lib32-pipewire", "lib32-glibc", "lib32-opus"],
    description = "Low-latency audio/video router and processor - 32-bit - netJACK2 support")
artix("lib32-pipewire-v4l2", "1:1.6.12-1", "d52cff64762a0b38801c9d8bb4617411dda46801ead8f43c223eb5b48594610e",
    needs = ["lib32-libpipewire", "lib32-pipewire", "lib32-glibc", "pipewire-v4l2"],
    description = "Low-latency audio/video router and processor - 32-bit - V4L2 interceptor")
artix("lib32-pixman", "0.46.4-1", "d8ac0b7078c10865b78e3fe38d8477ed098f515884919f7c6b590ac98cba7796",
    needs = ["lib32-gcc-libs", "lib32-glibc", "pixman"],
    description = "Pixman library (32-bit)")
artix("lib32-readline", "8.3.6-1", "0578eb2120502b458da031ccf1759b4b7e1659dc732bbfc9eccecaf099dcf24d",
    needs = ["lib32-glibc", "lib32-ncurses", "readline"],
    description = "GNU readline library (32-bit)")
artix("lib32-sdl3", "3.4.22-1", "91060997a44f83db266557b505023a0270d84ebcad0824e2b51f86644e20b45c",
    needs = ["sdl3", "lib32-glibc", "lib32-libxext", "lib32-libxrender", "lib32-libx11", "lib32-libglvnd", "lib32-libxcursor", "lib32-libusb", "lib32-libxi"],
    description = "A library for portable low-level access to a video framebuffer, audio output, mouse, and keyboard (Version 3) - 32-bit")
artix("lib32-sndio", "1.11.0-1", "ccf626d3df59d69b38bb0c31f556414edac3378200c9308df3543c8f667f3a0e",
    needs = ["lib32-alsa-lib", "lib32-glibc", "lib32-libbsd", "sndio"],
    description = "A small audio and MIDI framework (32-bit)")
artix("lib32-speexdsp", "1.2.1-2", "0cd8ba712186ccb3a4c8347c098387ae537adf7d2048980b9758b7baea054a13",
    needs = ["lib32-gcc-libs", "speexdsp"],
    description = "DSP library derived from Speex (32-bit)")
artix("lib32-spirv-llvm-translator", "23.1.4-1", "86d742e70fb6299eb2c79b144359c893abed075b89dfa73aa683b892b21fe07f",
    needs = ["lib32-gcc-libs", "lib32-glibc", "lib32-llvm-libs", "lib32-spirv-tools", "spirv-llvm-translator"],
    description = "LLVM <-> SPIR-V converter for compilers targeting SPIR-V (32-bit)")
artix("lib32-spirv-tools", "1:1.4.370.0-1", "55fed5e8109711b188226633c9ca5cc636df2733e5fa4c6d48384f53f249fa34",
    needs = ["lib32-gcc-libs", "lib32-glibc", "spirv-tools"],
    description = "API and commands for processing SPIR-V modules (32-bit)")
artix("lib32-sqlite", "3.55.0-1", "38ad1a6f1abe725b3e2ea357e0429ca4bc417331cde1723c95a6120a6654c321",
    needs = ["lib32-glibc", "sqlite"],
    description = "A C library that implements an SQL database engine (32-bit)")
artix("lib32-udev", "262.2-1", "8165db896037550b4bfbca3ec34e63b99837c54a2ce99a7e85248a74bf81f550",
    needs = ["lib32-gcc-libs", "libudev", "lib32-glibc"],
    description = "Userspace device file manager (32-bit)")
artix("lib32-util-linux", "2.42.4-1", "068f33ed54637fa4d8eb29e29ddd7cadd8fa38b51953775d96d73f8c66262123",
    needs = ["util-linux-libs", "lib32-glibc"],
    description = "Miscellaneous system utilities for Linux (32-bit)")
artix("lib32-vkd3d", "2.1-1", "de8ed174cab1d7b76b7e19e09bbc3fa96fd2735fff7a127fcf39f834ba48e335",
    needs = ["lib32-vulkan-icd-loader"],
    description = "Direct3D 12 to Vulkan translation library By WineHQ")
artix("lib32-vulkan-asahi", "1:26.3.2-1", "5cf237e3e369e75f77d96a8cc657a86537dabcec76fd69b137f4587cbc1188ac",
    needs = ["lib32-expat", "lib32-gcc-libs", "lib32-glibc", "lib32-libdisplay-info", "lib32-libdrm", "lib32-libx11", "lib32-libxcb", "lib32-libxshmfence", "lib32-spirv-tools", "lib32-vulkan-icd-loader", "lib32-vulkan-mesa-implicit-layers", "lib32-wayland", "lib32-xcb-util-keysyms", "lib32-zlib", "lib32-zstd", "vulkan-asahi"],
    description = "Open-source Vulkan driver for Apple GPUs - 32-bit")
artix("lib32-vulkan-broadcom", "1:26.3.2-1", "347d560ed0912a9024a59b9e0d546350e9f9a4e3d4c2a389b6abb5108e75fe73",
    needs = ["lib32-expat", "lib32-gcc-libs", "lib32-glibc", "lib32-libdisplay-info", "lib32-libdrm", "lib32-libx11", "lib32-libxcb", "lib32-libxshmfence", "lib32-spirv-tools", "lib32-vulkan-icd-loader", "lib32-vulkan-mesa-implicit-layers", "lib32-wayland", "lib32-xcb-util-keysyms", "lib32-zlib", "lib32-zstd", "vulkan-broadcom"],
    description = "Open-source Vulkan driver for VideoCore GPUs - 32-bit")
artix("lib32-vulkan-dzn", "1:26.3.2-1", "3c93de12922f6a8dcba905540e26b1a8c3b45424b8275f6fc2d5b53cdaa27ddf",
    needs = ["lib32-expat", "lib32-gcc-libs", "lib32-glibc", "lib32-libdisplay-info", "lib32-libdrm", "lib32-libx11", "lib32-libxcb", "lib32-libxshmfence", "lib32-spirv-tools", "lib32-vulkan-icd-loader", "lib32-vulkan-mesa-implicit-layers", "lib32-wayland", "lib32-xcb-util-keysyms", "lib32-zlib", "lib32-zstd", "vulkan-dzn"],
    description = "Open-source Vulkan driver for D3D12 - 32-bit")
artix("lib32-vulkan-freedreno", "1:26.3.2-1", "9c0985a5ed6e91dde025a06fdc4fbf4e9ed111b4fa1b1593e3be88d3273e036c",
    needs = ["lib32-expat", "lib32-gcc-libs", "lib32-glibc", "lib32-libdisplay-info", "lib32-libdrm", "lib32-libx11", "lib32-libxcb", "lib32-libxshmfence", "lib32-spirv-tools", "lib32-vulkan-icd-loader", "lib32-vulkan-mesa-implicit-layers", "lib32-wayland", "lib32-xcb-util-keysyms", "lib32-zlib", "lib32-zstd", "vulkan-freedreno"],
    description = "Open-source Vulkan driver for Adreno GPUs - 32-bit")
artix("lib32-vulkan-gfxstream", "1:26.3.2-1", "6c0d1fb9797447c80653813621383c0ebdd9fe55cb6cc652e946e3f5c4edcbbd",
    needs = ["lib32-expat", "lib32-gcc-libs", "lib32-glibc", "lib32-libdisplay-info", "lib32-libdrm", "lib32-libx11", "lib32-libxcb", "lib32-libxshmfence", "lib32-vulkan-icd-loader", "lib32-vulkan-mesa-implicit-layers", "lib32-wayland", "lib32-xcb-util-keysyms", "vulkan-gfxstream"],
    description = "Open-source Vulkan driver for Graphics Streaming Kit - 32-bit")
artix("lib32-vulkan-icd-loader", "1.4.370.0-1", "3fd4f7f7d26c00ea85ff063ae44b2932a18f64a39f8accda9ca2802d7c61dd3d",
    needs = ["lib32-glibc"],
    description = "Vulkan Installable Client Driver (ICD) Loader (32-bit)")
artix("lib32-vulkan-intel", "1:26.3.2-1", "3f8055ac2f0b6a0eb0753e63922047954a5b313a473baf31e4dc6637724a7c2c",
    needs = ["lib32-expat", "lib32-gcc-libs", "lib32-glibc", "lib32-libdisplay-info", "lib32-libdrm", "lib32-libx11", "lib32-libxcb", "lib32-libxshmfence", "lib32-spirv-tools", "lib32-vulkan-icd-loader", "lib32-vulkan-mesa-implicit-layers", "lib32-wayland", "lib32-xcb-util-keysyms", "lib32-zlib", "lib32-zstd", "vulkan-intel"],
    description = "Open-source Vulkan driver for Intel GPUs - 32-bit")
artix("lib32-vulkan-kosmickrisp", "1:26.0.5-1", "1f15701cbdbd558c6059968288b2c141d0c483c6c88d561803c1ff76b43d0314",
    needs = ["lib32-expat", "lib32-gcc-libs", "lib32-glibc", "lib32-libdisplay-info", "lib32-libdrm", "lib32-libx11", "lib32-libxcb", "lib32-libxshmfence", "lib32-spirv-tools", "lib32-vulkan-icd-loader", "lib32-vulkan-mesa-implicit-layers", "lib32-wayland", "lib32-xcb-util-keysyms", "lib32-zlib", "lib32-zstd", "vulkan-kosmickrisp"],
    description = "Open-source Vulkan driver for Metal - 32-bit")
artix("lib32-vulkan-mesa-implicit-layers", "1:26.3.2-1", "9814ab702333a4147d4bc9f2332aeb101e340103cef702374eac0e1f674ab025",
    needs = ["lib32-glibc", "lib32-libdrm", "lib32-libxcb", "lib32-wayland", "vulkan-mesa-implicit-layers"],
    description = "Mesa's implicit Vulkan layers - 32-bit")
artix("lib32-vulkan-mesa-layers", "1:26.3.2-1", "298894a7a95793a6a82978b83b6de472ed7921594bbe036ff6521b5662e998a4",
    needs = ["lib32-gcc-libs", "lib32-glibc", "lib32-libpng", "vulkan-mesa-layers"],
    description = "Mesa's explicit Vulkan layers - 32-bit")
artix("lib32-vulkan-nouveau", "1:26.3.2-1", "18bbbddcb34dd1f4863860aea1b123ac0a3abc6bb3a6bbe15cf3e8415b6d3dd1",
    needs = ["lib32-expat", "lib32-gcc-libs", "lib32-glibc", "lib32-libdisplay-info", "lib32-libdrm", "lib32-libelf", "lib32-libx11", "lib32-libxcb", "lib32-libxshmfence", "lib32-spirv-tools", "lib32-vulkan-icd-loader", "lib32-vulkan-mesa-implicit-layers", "lib32-wayland", "lib32-xcb-util-keysyms", "lib32-zlib", "lib32-zstd", "vulkan-nouveau"],
    description = "Open-source Vulkan driver for Nvidia GPUs - 32-bit")
artix("lib32-vulkan-panfrost", "1:26.3.2-1", "a19d454f3e0f041253fc14188613de2345456f9f1afa5e24396c1f98caef6557",
    needs = ["lib32-expat", "lib32-gcc-libs", "lib32-glibc", "lib32-libdisplay-info", "lib32-libdrm", "lib32-libx11", "lib32-libxcb", "lib32-libxshmfence", "lib32-spirv-tools", "lib32-vulkan-icd-loader", "lib32-vulkan-mesa-implicit-layers", "lib32-wayland", "lib32-xcb-util-keysyms", "lib32-zlib", "lib32-zstd", "vulkan-panfrost"],
    description = "Open-source Vulkan driver for Mali GPUs - 32-bit")
artix("lib32-vulkan-powervr", "1:26.3.2-1", "7e9809c6fb9c8c7469dbc921aa4e79a4e8ecb76d0c6ffacb2697f832642d0826",
    needs = ["lib32-expat", "lib32-gcc-libs", "lib32-glibc", "lib32-libdisplay-info", "lib32-libdrm", "lib32-libx11", "lib32-libxcb", "lib32-libxshmfence", "lib32-spirv-tools", "lib32-vulkan-icd-loader", "lib32-vulkan-mesa-implicit-layers", "lib32-wayland", "lib32-xcb-util-keysyms", "lib32-zlib", "lib32-zstd", "vulkan-powervr"],
    description = "Open-source Vulkan driver for PowerVR GPUs - 32-bit")
artix("lib32-vulkan-radeon", "1:26.3.2-1", "df9d1530c2a5832559078d301137a243ce372ee742778bbe5caf83ec32075e68",
    needs = ["lib32-expat", "lib32-gcc-libs", "lib32-glibc", "lib32-libdisplay-info", "lib32-libdrm", "lib32-libelf", "lib32-libx11", "lib32-libxcb", "lib32-libxshmfence", "lib32-llvm-libs", "lib32-spirv-tools", "lib32-vulkan-icd-loader", "lib32-vulkan-mesa-implicit-layers", "lib32-wayland", "lib32-xcb-util-keysyms", "lib32-zlib", "lib32-zstd", "vulkan-radeon"],
    description = "Open-source Vulkan driver for AMD GPUs - 32-bit")
artix("lib32-vulkan-swrast", "1:26.3.2-1", "c53ef8fc3d2e817266bf93c4a225e0c8239e1da8c61a96c6ec404ef27ec3bbf7",
    needs = ["lib32-expat", "lib32-gcc-libs", "lib32-glibc", "lib32-libdisplay-info", "lib32-libdrm", "lib32-libx11", "lib32-libxcb", "lib32-libxshmfence", "lib32-llvm-libs", "lib32-spirv-tools", "lib32-vulkan-icd-loader", "lib32-vulkan-mesa-implicit-layers", "lib32-wayland", "lib32-xcb-util-keysyms", "lib32-zlib", "lib32-zstd", "vulkan-swrast"],
    description = "Open-source Vulkan driver for CPUs (Software Rasterizer) - 32-bit")
artix("lib32-vulkan-utility-libraries", "1.4.370.0-2", "b8f6a83fb89eb10db779382a305833ee4b0a45d5874752beda9bb9e8a21de7d8",
    needs = ["lib32-glibc", "lib32-vulkan-icd-loader", "vulkan-utility-libraries"],
    description = "Vulkan Utility Libraries (32-bit)")
artix("lib32-vulkan-validation-layers", "1.4.370.0-1", "2ca20dab921c573ccbea0432dd801ab8c3952ce4b550ea32c2ed1a45c9ef7594",
    needs = ["lib32-gcc-libs", "lib32-glibc", "lib32-spirv-tools"],
    description = "Vulkan Validation Layers (32-bit)")
artix("lib32-vulkan-virtio", "1:26.3.2-1", "a460103ec1f7603a8cb348c9d03ffa90ebb37ab0acab6725934acf8d14fce393",
    needs = ["lib32-expat", "lib32-gcc-libs", "lib32-glibc", "lib32-libdisplay-info", "lib32-libdrm", "lib32-libx11", "lib32-libxcb", "lib32-libxshmfence", "lib32-vulkan-icd-loader", "lib32-vulkan-mesa-implicit-layers", "lib32-wayland", "lib32-xcb-util-keysyms", "lib32-zlib", "lib32-zstd", "vulkan-virtio"],
    description = "Open-source Vulkan driver for Virtio-GPU (Venus) - 32-bit")
artix("lib32-wayland", "1.26.0-1", "b0de6ce69e8dcc3583fda2e1283a77167840dab1dcc3c54b39567cff3cf31d48",
    needs = ["lib32-glibc", "lib32-libffi", "lib32-expat", "lib32-libxml2", "wayland"],
    description = "A computer display server protocol")
artix("lib32-xcb-util-keysyms", "0.4.1-2", "5f735070460cc80a1378f2eb9d8e7ef35e958d4df13e603a519b750421e5b526",
    needs = ["lib32-libxcb", "xcb-util-keysyms"],
    description = "Utility libraries for XC Binding - Standard X key constants and conversion to/from keycodes")
artix("lib32-xz", "5.8.5-1", "7505ea932867ca20085a0afd3a29207b13509af75eb53ce4347612700292d818",
    needs = ["lib32-glibc", "xz"],
    description = "Library and command line tools for XZ and LZMA compressed files (32-bit)")
artix("lib32-zlib", "1.4-1", "7e4c6b918364ab5b722e54c034f060038ee89df146bba7372db29f40814f9981",
    needs = ["lib32-glibc", "zlib"],
    description = "Compression library implementing the deflate compression method found in gzip and PKZIP (32-bit)")
artix("lib32-zstd", "1.6.0-1", "c2594f9e7e48b83581b6e3c7560eae9b75ac1135c4caca0ce6618e31fb3c027e",
    needs = ["zstd", "lib32-glibc", "lib32-xz", "lib32-zlib"],
    description = "Zstandard - Fast real-time compression algorithm (32-bit)")
artix("multilib-devel", "1-1", "fcc95aa0cc1670e55b1939908ec883f8006a826075d6eaf656051f47fc142af1",
    needs = ["base-devel", "lib32-fakeroot", "lib32-gcc-libs", "lib32-libltdl"],
    description = "Basic tools to build Artix Linux multilib packages")
artix("steam", "1.0.0.87-3", "08ea85e40ec3909df399de131320d0ffcffaf64521b204fa0ee427eec69a8292",
    needs = ["bash", "coreutils", "curl", "dbus", "desktop-file-utils", "diffutils", "freetype2", "gdk-pixbuf2", "glibc", "hicolor-icon-theme", "libgcc", "libxcrypt", "libxcrypt-compat", "libxkbcommon-x11", "lsb-release", "lsof", "nss", "python", "gnu-free-fonts", "usbutils", "vulkan-intel", "vulkan-icd-loader", "xdg-user-dirs", "xorg-xrandr", "xz", "zenity", "steam-devices", "lib32-alsa-plugins", "lib32-fontconfig", "lib32-gcc-libs", "lib32-glibc", "lib32-libglvnd", "lib32-libgpg-error", "lib32-libnm", "lib32-libva", "lib32-libx11", "lib32-libxcrypt", "lib32-libxcrypt-compat", "lib32-libxinerama", "lib32-libxss", "lib32-nss", "lib32-pipewire", "lib32-vulkan-intel", "lib32-vulkan-icd-loader"],
    description = "Valve's digital software delivery system")
artix("steam-devices", "1.0.0.87-3", "5a58a393efa6cd5639c15fd21a5216edb9bf640656abb8aefe4876be99cc2c48",
    needs = ["udev"],
    description = "List of devices Steam and SteamVR will want read/write permissions on")
