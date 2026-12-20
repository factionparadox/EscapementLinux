# Arch Linux's "multilib" repository: the 32-bit packages Artix's lib32 doesn't have.
# 17 packages, as prebuilt binaries.
#
# Written by tools/artix2star (go run ./tools/artix2star; on a running
# system, doas wind update); edits here are lost the next time it runs.
# To change a package, write your own recipe for it in
# /etc/escapement/recipes.
#
# Every recipe here is a fallback: a package of the same name from Artix,
# or any recipe of your own, is used instead. A need on systemd is met by
# Escapement's systemd-compat. systemd itself, kernels, and packages
# needing something that isn't here were left out (REPORT.md says which). Each downloads the repository's own
# .pkg.tar.zst, checks it against the SHA-256 the repository published,
# and unpacks it into the store; pacman itself is never used.
#
# Arch's archive keeps every version ever published, so these download
# for as long as it exists, and an old generation can always be rebuilt.

FOLDERS = ["https://geo.mirror.pkgbuild.com/multilib/os/x86_64"]
ARCHIVE = "https://archive.archlinux.org/packages"

def multilib(name, version, sha256, arch = "x86_64", file = None, needs = [], description = "", extra = ""):
    """One package. file is only given where the repository's file name
    isn't the usual name-version-arch.pkg.tar.zst."""
    if file == None:
        file = "%s-%s-%s.pkg.tar.zst" % (name, version, arch)
    package(
        name = name,
        version = version,
        description = description,
        binary = "%s/%s" % (FOLDERS[0], file),
        mirrors = ["%s/%s" % (f, file) for f in FOLDERS[1:]] + ["%s/%s/%s/%s" % (ARCHIVE, name[0], name, file)],
        sha256 = sha256,
        needs = needs,
        build = pacman(extra = extra),
        fallback = True,
    )

multilib("cmucl", "21e-1", "5486eb332588384b3ed61f55eda3ff7382062d7841fd126bcc68c7abd914fb18",
    needs = ["lib32-glibc", "openmotif"],
    description = "CMU Common Lisp")
multilib("lib32-freeglut", "3.8.0-2", "c6097061a5c2bdabc6a3e86a905e72cecb42fed9b74e9012bd5271ee7ad9b35e",
    needs = ["freeglut", "lib32-glibc", "lib32-glu", "lib32-libglvnd", "lib32-libx11", "lib32-libxi", "lib32-libxrandr", "lib32-libxxf86vm"],
    description = "Free OpenGL Utility Toolkit (32-bit)")
multilib("lib32-glew", "2.3.1-1", "d1bde0b9a35a0b3e60268a82a19041588d29897ff50cbc853e8795c8f08ae298",
    needs = ["lib32-libxmu", "lib32-libxi", "lib32-glu", "glew"],
    description = "A cross-platform C/C++ extension loading library (32 bit)")
multilib("lib32-libva-intel-driver", "2.4.5-1", "95c26aba8f86ca2fc88158c4c5da5c534fc76ecd93e5b9973acd66a35aa618ac",
    needs = ["lib32-glibc", "lib32-libva", "lib32-libdrm"],
    description = "VA-API implementation for Intel G45 and HD Graphics family (32-bit)")
multilib("lib32-mangohud", "0.8.4-1", "0418b5faf05b7e6aa6cb65251c53380b32717b8a29086eb6d1a811b1910361c1",
    needs = ["lib32-dbus", "lib32-gcc-libs", "lib32-glew", "lib32-libx11", "lib32-libxkbcommon", "lib32-vulkan-icd-loader", "lib32-wayland"],
    description = "32-bit libraries for MangoHud and MangoApp")
multilib("lib32-mesa-amber", "21.3.9-8", "50f9a8f84ae5cc8fa7bdd3a2ddf837fbcab1f06ce08fd38d2dbc9c81a6199e5c",
    needs = ["lib32-libdrm", "lib32-libglvnd", "lib32-libxfixes", "lib32-libxshmfence", "lib32-libxxf86vm", "lib32-wayland", "lib32-zstd", "mesa-amber"],
    description = "classic OpenGL (non-Gallium3D) drivers (32-bit)")
multilib("lib32-mesa-demos", "9.0.0-4", "6ff4debc5a14350b4ab4fc06e4a8445c2692e15072a02281006ff024fe6074fa",
    needs = ["lib32-libglvnd", "lib32-glew", "lib32-freeglut", "mesa-demos", "lib32-libdecor", "lib32-libxkbcommon-x11"],
    description = "Mesa demos (32-bit)")
multilib("lib32-mesa-utils", "9.0.0-4", "0b0457ed2fcf5aef39423838d2217bb8e41b8948d5ddbb7f4686329ce931eb43",
    needs = ["lib32-libglvnd"],
    description = "Essential Mesa utilities (32-bit)")
multilib("lib32-nvidia-cg-toolkit", "3.1-10", "474f597b6aedfcc26a1ab68d6801c1e3692e7c30dc0cbde504b3e2e452a018bb",
    needs = ["lib32-glibc", "lib32-libglvnd", "nvidia-cg-toolkit"],
    description = "NVIDIA Cg libraries")
multilib("lib32-primus", "20151110-7", "f68235c5a3d9f0e3da162680124f34bae2aa6cb0347bb98509c9fb65d004dc44",
    needs = ["bumblebee", "lib32-mesa"],
    description = "Faster OpenGL offloading for Bumblebee (32-bit)")
multilib("lib32-primus_vk", "1.6.4-1", "63c60d15b228e66263f1066278d7b50bf87dc628ae4150a1cdfd88899061f20f",
    needs = ["lib32-nvidia-utils", "bumblebee", "lib32-vulkan-icd-loader", "lib32-primus"],
    description = "Nvidia Vulkan offloading for Bumblebee")
multilib("lib32-renderdoc", "1.47-1", "8fb2674620fb270a082cd4bac78125cc9918cca58a23831a725199fd126847f4",
    needs = ["lib32-libx11", "lib32-libxcb", "lib32-mesa", "lib32-libglvnd", "lib32-xcb-util-keysyms"],
    description = "OpenGL and Vulkan debugging tool (capture-only, 32-bit)")
multilib("lib32-systemd", "262.2-1", "f3631dfcc2981f611dc9dc2b96228195fb33f9a5c2e6af6348896617c3ea86c7",
    needs = ["systemd-libs", "lib32-gcc-libs", "lib32-libgcrypt", "lib32-libxcrypt", "lib32-xz", "lib32-zstd"],
    description = "system and service manager (32-bit)",
    extra = "rm -rf usr/lib32/libudev.so* usr/lib32/libnss_* usr/lib32/pkgconfig/libudev.pc usr/share/man")
multilib("lib32-virtualgl", "3.1.5-1", "ecba7421bf81dedfb75bb5bedf5025a24acff828f092dd3b921e0501df999e28",
    needs = ["virtualgl", "lib32-libxv", "lib32-glu", "lib32-libjpeg-turbo", "lib32-opencl-nvidia-390xx", "lib32-ocl-icd"],
    description = "32-bit serverside components for 64-bit VirtualGL servers")
multilib("lib32-zlib-ng", "2.3.3-1", "ff1fbffa0a2fb289f903f6b480506ef3dd35f222bdcc1b655f94d134d39ad3b4",
    needs = ["zlib-ng", "lib32-glibc"],
    description = "zlib replacement with optimizations for next generation systems (32-bit)")
multilib("lib32-zlib-ng-compat", "2.3.3-1", "f41810f07636f4617ce0136f6146b21292428fc463e5cd71a72e08e182da44a3",
    needs = ["zlib-ng", "lib32-glibc"],
    description = "zlib replacement with optimizations for next generation systems (32-bit) (zlib compat)")
multilib("umu-launcher", "1.4.4-1", "c902d504c1225c54f33954255c41256707f277de84193688b4f9c24c4f8a8318",
    needs = ["bash", "desktop-file-utils", "diffutils", "hicolor-icon-theme", "curl", "dbus", "freetype2", "gdk-pixbuf2", "gnu-free-fonts", "zenity", "lsb-release", "nss", "usbutils", "xorg-xrandr", "vulkan-intel", "vulkan-icd-loader", "lsof", "python", "xdg-user-dirs", "glibc", "libxcrypt", "libxcrypt-compat", "libgcc", "python-xlib", "python-xxhash", "python-pyzstd", "python-cbor2", "python-urllib3", "lib32-glibc", "lib32-libxcrypt", "lib32-libxcrypt-compat", "lib32-libglvnd", "lib32-gcc-libs", "lib32-libx11", "lib32-libxss", "lib32-alsa-plugins", "lib32-libgpg-error", "lib32-nss", "lib32-vulkan-intel", "lib32-vulkan-icd-loader"],
    description = "The Unified Launcher for Windows Games on Linux, to run Proton with fixes outside of Steam")
