# Chaotic-AUR: AUR packages, already built.
# 3051 packages, as prebuilt binaries.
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
# Chaotic-AUR keeps only the newest build of each package, so a recipe
# here stops downloading once it's replaced: doas wind update fetches the
# current list. Generations already made aren't affected (the store keeps
# what they use); only rebuilding one from nothing would be.

FOLDERS = ["https://cdn-mirror.chaotic.cx/chaotic-aur/x86_64", "https://geo-mirror.chaotic.cx/chaotic-aur/x86_64"]

def chaotic(name, version, sha256, arch = "x86_64", file = None, needs = [], description = "", extra = ""):
    """One package. file is only given where the repository's file name
    isn't the usual name-version-arch.pkg.tar.zst."""
    if file == None:
        file = "%s-%s-%s.pkg.tar.zst" % (name, version, arch)
    package(
        name = name,
        version = version,
        description = description,
        binary = "%s/%s" % (FOLDERS[0], file),
        mirrors = ["%s/%s" % (f, file) for f in FOLDERS[1:]] + [],
        sha256 = sha256,
        needs = needs,
        build = pacman(extra = extra),
        fallback = True,
    )

chaotic("2bwm-git", "0.4.r2.g979019b-1", "1a5de979c59960200cb0e05339a90535feff3b826bf8dc4ed1a79fed673c8663",
    needs = ["xcb-util-wm", "xcb-util-keysyms", "xcb-util-xrm"],
    description = "A fast floating window manager")
chaotic("8188eu-aircrack-dkms-git", "5.3.9.r199.af3bf00-1", "29a0425020762a753084a22f0b70b543672a06aa91ae5635d540027dae5e4ee5",
    needs = ["dkms"],
    description = "Realtek RTL8188EUS and RTL8188ETV Wi-Fi driver with monitor mode & frame injection support")
chaotic("86box", "6.0-1.5", "80f41c2adf46c7a33605c67afbebf42c2388a0f19ef1d1a869f083a228849e2e",
    needs = ["fluidsynth", "hicolor-icon-theme", "libserialport", "libslirp", "openal", "qt6-base", "rtmidi", "sdl2-compat", "freetype2", "gcc-libs", "glib2", "glibc", "libevdev", "libglvnd", "libpng", "libsndfile", "libx11", "libxcb", "libxext", "libxi", "libxkbcommon-x11", "libxkbcommon", "wayland", "zlib"],
    description = "An emulator for classic IBM PC clones")
chaotic("86box-git", "6.0.r9373.g9ec4cc339b-1", "a2ffc1d578b308d0041b6ab2d14d8c059d663272f336a90b5bf0ac80d87b29be",
    needs = ["fluidsynth", "hicolor-icon-theme", "libserialport", "libslirp", "openal", "qt6-base", "rtmidi", "freetype2", "glib2", "glibc", "libatomic", "libevdev", "libgcc", "libglvnd", "libpng", "libsndfile", "libstdc++", "libx11", "libxcb", "libxext", "libxi", "libxkbcommon-x11", "libxkbcommon", "sdl3", "wayland", "zlib", "zstd"],
    description = "An emulator for classic IBM PC clones")
chaotic("86box-roms-git", "7.0.pre2.r115.g777d8d8-1", "5b63953ff65ec6d1d6537487cf28c70852458099fc43155588cc6743fd7731a2", arch = "any",
    description = "ROMs for the 86Box emulator")
chaotic("a2ln", "1.1.17-1", "f201629d42fe19f5e9f71ffdb6fba2699e93cb42f932e1a9fd3aea24dce8dde8", arch = "any",
    needs = ["python", "python-pyzmq", "python-gobject", "python-pillow", "python-qrcode"],
    description = "Android 2 Linux Notifications Server")
chaotic("abaddon-git", "0.2.4.r1.g7b3a4ff-1", "303b37b690955641a1853d093468c9031cf31c0289d42010c2c68d9f7486c6f8",
    needs = ["gtkmm3", "libhandy", "spdlog", "opus", "libsodium", "rnnoise"],
    description = "An alternative Discord client made with C++/gtkmm")
chaotic("abook", "0.6.2+r8+gb5e4a4daec1c-1", "b9b2286fa697013e0ac868eff21e78175406137b04d6371344db42141179395a",
    needs = ["glibc", "ncurses", "readline"],
    description = "Text-based addressbook designed for use with Mutt")
chaotic("abseil-cpp11", "20220623.1-2.1", "436d8d6ede2cf8100606b3a2c2cadf1fcb375e8b2d268dea9d2bd5be5e49c5af",
    needs = ["gcc-libs"],
    description = "Common C++ libraries (legacy for C++11)")
chaotic("absolutely-proprietary", "20220518-5.1", "2a7a4943c548ce11eb90c1014b7fa9562ed321fec11dbe3b14904fc5019da40f", arch = "any",
    description = "Proprietary package detector for arch-based distros that uses Parabola's package blacklist")
chaotic("acestream-launcher", "2.1.0-4.3", "a2e9da57e23ae3e56a89689d7d83d56bb1d1a5b39a3db6af4a3f8ec03d85a885", arch = "any",
    needs = ["python", "python-acestream"],
    description = "Open AceStream links with a Media Player of your choice")
chaotic("aconfmgr-git", "r902.85d645b-1", "06636454b7e61fd86f786e7218726724ec807ee7afda1fbe3dd7c718bd09db29", arch = "any",
    needs = ["bash", "pacman", "grep", "gawk", "diffutils", "pacutils", "expect"],
    description = "A configuration manager for Arch Linux")
chaotic("across", "0.1.3-5.39", "161fb705461484538b53a27b5eaf293b32e2d8c9871139281e33ea9de623932b",
    needs = ["curl", "fmt", "grpc", "hicolor-icon-theme", "protobuf", "qt6-5compat", "qt6-base", "qt6-declarative", "spdlog", "zxing-cpp"],
    description = "The next GUI client for v2ray core")
chaotic("activitywatch-bin", "0.14.4-1", "d16daae0c735163661920465eb311465112b484b2ff070084f63067d86e18306",
    description = "Track how you spend time on your computer. Simple, extensible, no third parties.")
chaotic("adaptivecpp", "25.10.0-2", "5afad02f4c7b8b9d670a6b0eafad1eaa4fccd84bf8bd0252b4e3ebb9b35a1333",
    needs = ["clang20", "cuda", "glibc", "hip-runtime-amd", "level-zero-loader", "libgcc", "libgomp", "libstdc++", "llvm20-libs", "numactl", "nvidia-utils", "ocl-icd", "python"],
    description = "A modern, community-driven platform for C++-based heterogeneous programming models targeting CPUs and GPUs from all major vendors.")
chaotic("adbmanager-qt6", "4.0-1", "cd19643d28570e7947a3e66a2daccd05cca671b13db7d64144d8febe2591793c",
    needs = ["qt6pas", "7zip", "android-tools", "graphicsmagick", "iproute2", "iputils", "nmap", "sakura"],
    description = "ADB manager for Android devices (Qt6)")
chaotic("adcli-git", "0.9.3.1.r12.g998d448-1", "71ca528b50ffb586779967168428abbe1999f67b174846810e2de1aad2ca9adb",
    needs = ["cyrus-sasl-gssapi", "krb5", "libldap"],
    description = "Active Directory account management tool")
chaotic("adms-git", "2.3.7.r25.gcadf421-3", "26e573ab99e36a211a55bc33ea68dd11994f61f0e18c973b106be9c965525100",
    needs = ["glibc"],
    description = "ADMS is a codegenerator for the VERILOG-A(MS) language")
chaotic("advancecomp", "2.6-2.1", "346bdffe9ba4ff8616a6f644a9a3c0364f7237fc4281ccfa7227ae0453167ffd",
    needs = ["gcc-libs", "glibc", "zlib"],
    description = "Recompression utilities for .zip .png .mng and .gz files using the 7-zip algorithm")
chaotic("adwaita-qt5-git", "1.4.1.r29.g0a77436-1.1", "2ef6d6e13302321f3ae6a927473cfb93c485a50e7e0b80a6b8bc9486b7fb6158",
    needs = ["qt5-base"],
    description = "A style to bend Qt5 applications to look like they belong into GNOME Shell, git version")
chaotic("adwaita-qt6-git", "1.4.1.r29.g0a77436-1.1", "1a865cf3efd002edb50a329ae2d2cb113e1891b2741d6d8a6aed403256aeb6c3",
    needs = ["qt6-base"],
    description = "A style to bend Qt6 applications to look like they belong into GNOME Shell, git version")
chaotic("adwsteamgtk", "0.9.2-1", "9cb3f31402c44ed69b000a92279a8eb942ad34e84ea8cb8e541a416a738696c4", arch = "any",
    needs = ["gtk4", "libadwaita", "libportal", "libportal-gtk4", "python-gobject", "python-packaging"],
    description = "A simple Gtk wrapper for Adwaita-for-Steam")
chaotic("aegisub-arch1t3cht-git", "3.5.1.r86.g927fcea-1", "d1506bde67973d37ac744dbd6a91e2da5ef0a40442132f2d01e953af97fe5084",
    needs = ["alsa-lib", "boost-libs", "ffms2", "fftw", "fontconfig", "glib2", "gtk3", "hicolor-icon-theme", "hunspell", "icu", "libass", "libglvnd", "libportal-gtk3", "libpulse", "openal", "portaudio", "uchardet", "wxwidgets-gtk3", "zlib"],
    description = "A general-purpose subtitle editor with ASS/SSA support (arch1t3cht fork)")
chaotic("aelkey-git", "0.0.5.r0.g3489148-1", "b76e028aa3a27da752851effaffa81974ac4db4a86669d2a3c577d25287e3190",
    needs = ["libevdev", "jack2", "libudev", "libusb", "lua", "sdbus-cpp"],
    description = "Lua-based input remapping framework")
chaotic("afdko", "5.0.1-1.2", "b0f9dab1a76b020547f1e95c19bd24f0e728f64ffbef5ca5b298a92699a2533b",
    needs = ["gcc-libs", "glibc", "libxml2", "python", "python-booleanoperations", "python-brotli", "python-defcon", "python-fontmath", "python-fontpens", "python-fonttools", "python-fs", "python-lxml", "python-tqdm", "python-ufonormalizer", "python-ufoprocessor", "python-unicodedata2", "python-zopfli"],
    description = "Adobe Font Development Kit for OpenType")
chaotic("agenda", "1.2.1-1", "cfc041078f9bff4df256a3a062cbef4f6efd6e773fc93d6b612d336fb9f3bbe0",
    needs = ["granite"],
    description = "A simple, fast, no-nonsense to-do (task) list")
chaotic("agenda-git", "1.2.1.r4.ge7a71a5-1", "8cecebed14fb0c40872647b79ad4f2b59ee09efbf4b658b2e6c5063a23bce9f1",
    needs = ["gtk3", "vala", "granite"],
    description = "A simple, fast, no-nonsense to-do (task) list designed for Pantheon Shell")
chaotic("ags-hyprpanel-git", "r630.1961ba8-1", "9990db9f68a65b61fada857ad50727ff425a5668b0ec81a5484859d4e00c0210",
    needs = ["wireplumber", "libgtop", "bluez", "bluez-utils", "networkmanager", "dart-sass", "wl-clipboard", "upower", "gvfs", "ttf-jetbrains-mono-nerd", "gtksourceview3", "libsoup3", "aylurs-gtk-shell-git", "libastal-gjs-git", "libastal-meta"],
    description = "A Bar/Panel for Hyprland with extensive customizability")
chaotic("aic94xx-firmware", "30-10.1", "eb1ade02f8cb0b7839c7794ed7adb8e2693968aee0c8f8758d933e2af31e60a7", arch = "any",
    description = "Adaptec SAS 44300, 48300, 58300 Sequencer Firmware for AIC94xx driver")
chaotic("airgeddon", "12.10-1", "bde4bea0d58adb072d371ed5ae61fa0900282541fa7ee3db5320a3e94dfd09b1", arch = "any",
    needs = ["aircrack-ng", "bash", "coreutils", "gawk", "iproute2", "iw", "sed", "xterm", "tmux", "pciutils", "procps-ng"],
    description = "Multi-use bash script for Linux systems to audit wireless networks")
chaotic("airshipper", "0.18.0-1", "8431b17a48c6c2340d579b2186d920754d25a0a319066ed1a50ca5534998a012",
    needs = ["libxcb", "gcc-libs"],
    description = "The official launcher for Veloren - an open-world, open-source multiplayer voxel RPG")
chaotic("airspy-git", "1.0.12.r18.gfc61ab6-1", "6ba133cf74257644d667d858212d2e30715f79e34cb3f2d0cc100b953b0505fa",
    needs = ["libusb"],
    description = "Host code for Airspy SDR")
chaotic("airspyhf-git", "r165.eebf116-1", "c3762c707f48b6bfcb2eb833795da12d0e5981941188f13df9f1d66b45c98755",
    needs = ["libusb"],
    description = "Host code for AirspyHF+ SDR.")
chaotic("ajantv2-dkms", "1:18.0.0-1", "48e57a050a79741b9e76a705df6a88a211eb5a7ca5dead253ced8e290f5a0cb3", arch = "any",
    needs = ["dkms"],
    description = "Open-source device driver for discovering, interrogating and controlling NTV2 professional video I/O devices from AJA Video Systems, Inc")
chaotic("ajantv2-tools", "1:18.0.0-1", "6bfeecd0e4ff75ced3d18bacec703d30d61d8013355d0c73ce9fdae2b7ab19ae",
    needs = ["glibc", "libgcc", "libstdc++", "libajantv2"],
    description = "Open-source SDK for discovering, interrogating and controlling NTV2 professional video I/O devices from AJA Video Systems, Inc")
chaotic("akira", "0.0.16-1.1", "a9296f4f7ce5eae7514b6797af8e5203818bd7158bcf70936e4d736b77658211",
    needs = ["elementary-icon-theme", "goocanvas", "gtk-theme-elementary", "gtksourceview3", "libarchive", "granite"],
    description = "Native Linux App for UI and UX Design built in Vala and Gtk")
chaotic("akvcam-dkms", "2.0.0-1", "69a2b1581677ddcf3c03f7b9a14ff2372fb97a056eb37f09035443e549154c12", arch = "any",
    needs = ["dkms"],
    description = "Virtual camera for Linux")
chaotic("alacritty-git", "1:0.18.0.2503.g3eb15387-1", "d3916048056241f8ec98c296aa100973cdd6a372e585ee3b7d25d466531afde6",
    needs = ["freetype2", "fontconfig", "libxi", "libxcursor", "libxrandr"],
    description = "A cross-platform, GPU-accelerated terminal emulator")
chaotic("alacritty-sixel-git", "1:0.18.0.2581.g2c42291c-1", "0fe68f04f2af1fd08e1158ff7f17abfb37f3fe3e7156224d60e3a9aa0f5957fc",
    needs = ["freetype2", "fontconfig", "libxi", "libxcursor", "libxkbcommon", "libxkbcommon-x11", "libxrandr"],
    description = "A cross-platform, GPU-accelerated terminal emulator")
chaotic("albert", "35.2.0-1", "03e7310b09257c1105c8185330183455a6497325d039d7cb1608a7377c7f5a65",
    needs = ["hicolor-icon-theme", "qcoro", "qt6-5compat", "qt6-declarative", "qt6-scxml", "qt6-shadertools", "qt6-svg", "qtkeychain-qt6"],
    description = "A sophisticated standalone keyboard launcher")
chaotic("alhp-keyring", "20250509-1", "b52f063833817e79d90c78f3204ba9248fbdf09b611c3fd7c11d61c4b9fa95f4", arch = "any",
    description = "ALHP PGP keyring")
chaotic("alhp-mirrorlist", "20260324-1", "2cd0a01301f52d84e01d215162e6dae6ace5752e006f66ddefe9994faf0df97b", arch = "any",
    description = "ALHP mirror list for use by pacman")
chaotic("all-repository-fonts", "20260410-1", "6f876906345ca0dd356b2bb7a9ee170cd6f97a2e8e8aecce934faddda3354177", arch = "any",
    needs = ["adobe-source-code-pro-fonts", "adobe-source-han-sans-cn-fonts", "adobe-source-han-sans-hk-fonts", "adobe-source-han-sans-jp-fonts", "adobe-source-han-sans-kr-fonts", "adobe-source-han-sans-otc-fonts", "adobe-source-han-sans-tw-fonts", "adobe-source-han-serif-cn-fonts", "adobe-source-han-serif-jp-fonts", "adobe-source-han-serif-kr-fonts", "adobe-source-han-serif-otc-fonts", "adobe-source-han-serif-tw-fonts", "adobe-source-sans-fonts", "adobe-source-serif-fonts", "awesome-terminal-fonts", "cantarell-fonts", "gnu-free-fonts", "gsfonts", "inter-font", "otf-libertinus", "noto-fonts", "noto-fonts-cjk", "noto-fonts-emoji", "noto-fonts-extra", "opendesktop-fonts", "otf-aurulent-nerd", "otf-cascadia-code", "otf-codenewroman-nerd", "otf-comicshanns-nerd", "otf-commit-mono-nerd", "otf-cormorant", "otf-droid-nerd", "otf-fantasque-sans-mono", "otf-fira-mono", "otf-fira-sans", "otf-firamono-nerd", "otf-font-awesome", "otf-geist-mono-nerd", "otf-hasklig-nerd", "otf-hermit-nerd", "otf-ipaexfont", "otf-ipafont", "otf-ipamjfont", "otf-latin-modern", "otf-latinmodern-math", "otf-monaspace-nerd", "otf-opendyslexic-nerd", "otf-overpass", "otf-overpass-nerd", "perl-font-ttf", "powerline-fonts", "terminus-font", "tex-gyre-fonts", "ttc-iosevka", "ttc-iosevka-aile", "ttc-iosevka-curly", "ttc-iosevka-curly-slab", "ttc-iosevka-etoile", "ttc-iosevka-slab", "ttc-iosevka-ss01", "ttc-iosevka-ss02", "ttc-iosevka-ss03", "ttc-iosevka-ss04", "ttc-iosevka-ss05", "ttc-iosevka-ss06", "ttc-iosevka-ss07", "ttc-iosevka-ss08", "ttc-iosevka-ss09", "ttc-iosevka-ss10", "ttc-iosevka-ss11", "ttc-iosevka-ss12", "ttc-iosevka-ss13", "ttc-iosevka-ss14", "ttc-iosevka-ss15", "ttc-iosevka-ss16", "ttc-iosevka-ss17", "ttc-iosevka-ss18", "ttf-0xproto-nerd", "ttf-3270-nerd", "ttf-agave-nerd", "ttf-anonymous-pro", "ttf-anonymouspro-nerd", "ttf-arimo-nerd", "ttf-arphic-ukai", "ttf-arphic-uming", "ttf-atkinson-hyperlegible", "ttf-baekmuk", "ttf-bigblueterminal-nerd", "ttf-bitstream-vera", "ttf-bitstream-vera-mono-nerd", "ttf-caladea", "ttf-carlito", "ttf-cascadia-code", "ttf-cascadia-code-nerd", "ttf-cascadia-mono-nerd", "ttf-cormorant", "ttf-cousine-nerd", "ttf-crimson", "ttf-crimson-pro", "ttf-crimson-pro-variable", "ttf-croscore", "ttf-d2coding-nerd", "ttf-daddytime-mono-nerd", "ttf-dejavu", "ttf-dejavu-nerd", "ttf-droid", "ttf-envycoder-nerd", "ttf-eurof", "ttf-fantasque-nerd", "ttf-fantasque-sans-mono", "ttf-fira-code", "ttf-fira-mono", "ttf-fira-sans", "ttf-firacode-nerd", "ttf-font-awesome", "ttf-go-nerd", "ttf-hack", "ttf-hack-nerd", "ttf-hannom", "ttf-heavydata-nerd", "ttf-iawriter-nerd", "ttf-ibm-plex", "ttf-ibmplex-mono-nerd", "ttf-inconsolata", "ttf-inconsolata-go-nerd", "ttf-inconsolata-lgc-nerd", "ttf-inconsolata-nerd", "ttf-indic-otf", "ttf-input", "ttf-intone-nerd", "ttf-iosevka-nerd", "ttf-iosevkaterm-nerd", "ttf-jetbrains-mono", "ttf-jetbrains-mono-nerd", "ttf-junicode", "ttf-junicode-variable", "ttf-khmer", "ttf-lato", "ttf-lekton-nerd", "ttf-liberation", "ttf-liberation-mono-nerd", "ttf-lilex-nerd", "ttf-linux-libertine", "ttf-linux-libertine-g", "ttf-martian-mono-nerd", "ttf-meslo-nerd", "ttf-monaspace-variable", "ttf-monofur", "ttf-monofur-nerd", "ttf-monoid", "ttf-monoid-nerd", "ttf-mononoki-nerd", "ttf-mplus-nerd", "ttf-nerd-fonts-symbols", "ttf-nerd-fonts-symbols-common", "ttf-nerd-fonts-symbols-mono", "ttf-noto-nerd", "ttf-opensans", "ttf-overpass", "ttf-profont-nerd", "ttf-proggyclean-nerd", "ttf-roboto", "ttf-roboto-mono", "ttf-roboto-mono-nerd", "ttf-sarasa-gothic", "ttf-sazanami", "ttf-scheherazade-new", "ttf-sharetech-mono-nerd", "ttf-sourcecodepro-nerd", "ttf-space-mono-nerd", "ttf-terminus-nerd", "ttf-tibetan-machine", "ttf-tinos-nerd", "ttf-ubuntu-font-family", "ttf-ubuntu-mono-nerd", "ttf-ubuntu-nerd", "ttf-victor-mono-nerd", "xorg-fonts-type1", "wqy-bitmapfont", "wqy-microhei", "wqy-microhei-lite", "wqy-zenhei", "xorg-fonts-100dpi", "xorg-fonts-75dpi", "xorg-fonts-cyrillic", "xorg-fonts-misc"],
    description = "Meta package for all fonts in the official repositories.")
chaotic("alsi", "0.4.9-1.1", "18f8986efc9f35a9f06f6935f6c2f5fb08a77f9e920d51034d6f093f5c336603", arch = "any",
    needs = ["perl", "perl-data-dump"],
    description = "ALSI: a configurable system information tool for Arch Linux.")
chaotic("amber-theme-git", "r222.708503d-1", "b18039d8a4ffab2794a4a49a538cd2b65aede6befa286f2982b4a8de309db016", arch = "any",
    description = "GTK+ and GNOME Shell theme based on the Ubuntu Ambiance theme")
chaotic("amd-ucode-git", "20261210.d01aa345-1", "cedc42581a6237490bd65ae174a9c78f775cab17b148b66a1d13b8a29e8a0bb8", arch = "any",
    description = "Microcode update image for AMD CPUs")
chaotic("amdctl", "0.11-1.1", "96b0e17a7ce56c58e7bdd1c11727e3dabaf10d536a0a92da14b5a6125f93f9ed",
    description = "Tool for changing voltages and clock speeds for AMD processors")
chaotic("amdfand", "1.0.14-1", "19ffb758df25da5e0cc116ad0d6dd3bbf204c361fd833f18a603799421aa6655",
    needs = ["gcc-libs"],
    description = "AMDGPU fan speed management tool")
chaotic("amdfand-bin", "1.0.14-2.1", "63a55c62ef4452a41b1ac9337814eabeac1b895049270fc7df04f2d09384c7c9",
    description = "AMDGPU fan speed management tool")
chaotic("amdgpu-fan", "1:0.0.24.r2.4dda773eb8-2", "c15c74508a3418dfbac18672058f08cdebccfe82729483768f2ff1db02c0effe", arch = "any",
    needs = ["python", "python-numpy", "python-yaml"],
    description = "Fan controller for AMD graphics cards running the amdgpu driver")
chaotic("amethyst-mod-manager", "2.6.5-1", "33cfa5c393f3ee83afc716a4199fb5bc6e7e29eb75a704885227de1bc73103b5", arch = "any",
    needs = ["python", "pyside6", "python-gobject", "python-pillow", "shiboken6", "python-certifi", "python-requests", "python-keyring", "python-secretstorage", "python-cryptography", "python-jeepney", "python-msgpack", "python-lz4", "python-py7zr", "python-zstandard", "python-rarfile", "python-libloot", "python-bsdiff4", "glibc", "libgcc", "sqlite"],
    description = "A Linux native mod manager for a variety of games")
chaotic("amiberry", "8.6.0-1", "c7dd339eba4cc32647bf775feb30ccbae1657b12b801c7988b7eac30a5722806",
    needs = ["curl", "flac", "sdl3", "sdl3_image", "sdl3_ttf", "mpg123", "libmpeg2", "libserialport", "portmidi", "hicolor-icon-theme", "enet", "libpcap", "tinyxml2", "nlohmann-json", "zlib", "libpng", "libglvnd"],
    description = "Optimized Amiga emulator")
chaotic("amitools", "0.10.2-1", "e9a1e0051862e0fbab6c049f9db71d6aab68d11e02df3c5c69ea41d3907e7f23", arch = "any",
    needs = ["python", "python-lhafile"],
    description = "Various tools for using AmigaOS programs on other platforms")
chaotic("amule-git", "3.2.0.r759.9b4989764-1", "25b9431db6070ad78cdec9fcf6a2f2717e9ec7aea37375f44bf59ce4704862ea",
    needs = ["binutils", "crypto++", "curl", "gd", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "libayatana-appindicator", "libgcc", "libmaxminddb", "libstdc++", "libupnp", "readline", "wxwidgets-common", "wxwidgets-gtk3", "zlib", "zstd", "libmediainfo"],
    description = "Client for the eD2k and Kad networks")
chaotic("an-anime-game-launcher-bin", "3.19.8-1", "e8e545ec2609ad75244eac6c128e0d09b6637fc8fee6faa02f48d13aea2cfec3",
    needs = ["libadwaita", "webp-pixbuf-loader", "xdg-desktop-portal", "libwebp", "7zip", "git", "openssl", "gtk4", "glibc"],
    description = "A Launcher for a specific anime game with auto-patching, discord rpc and time tracking")
chaotic("anaconda", "2026.07.1-1", "b52567a2b86b235dbcebaf45b41767334daa02a3326c4bb606c4fccca1e69d03",
    description = "Simplifies package management and deployment of Anaconda")
chaotic("ananicy-cpp-git", "1.2.0.r3.g3554447-1", "28ebb63b00f5223b5ab0edce3c84d5d6f9af3b2acde2218d67a5eb91eaa95e2d",
    needs = ["gcc-libs", "glibc", "libbpf", "libelf", "fmt", "spdlog", "systemd-compat", "systemd-libs", "zlib", "pcre2"],
    description = "Ananicy Cpp is a full rewrite of Ananicy in C++, featuring lower CPU and RAM usage.")
chaotic("ananicy-rules-git", "2.2.1.r331.g1568890-1.1", "91f37e8e202e44000584abd1c7149028d63ef1840813e5795f1bbb43a8fad7b7", arch = "any",
    description = "Rules for ananicy-cpp")
chaotic("android-apktool", "3.0.3-2", "882cc8977ffda181b8b7f7f61ab3de3d07d1ca6b64adc307f14ef39227cf9ee5", arch = "any",
    needs = ["jdk-openjdk"],
    description = "A tool for reengineering Android apk files")
chaotic("android-emulator", "37.3.10-1", "52062e6cd60b670bcc1e269b6f9735a915b87eaf2c6e58362207f2504bb3c1ea",
    needs = ["dbus", "expat", "gcc-libs", "glibc", "libbsd", "libice", "libpng", "libpulse", "libsm", "libtiff", "libx11", "libxcb", "libxext", "libxi", "libxkbfile", "nspr", "nss", "util-linux-libs", "zlib"],
    description = "Google Android Emulator")
chaotic("android-ndk", "r30-1", "23f91441a205383832e10d0ad8e9e4e7886dd0b844c77d523952b4eb3621df6a",
    needs = ["bash", "glibc", "gcc-libs", "zlib"],
    description = "Android C/C++ developer kit")
chaotic("android-platform", "37.2_r02-1", "f69ba4cd224f151ac3cf47abc328e9d61c064ff546e4cab840a3f854d9ed568b", arch = "any",
    needs = ["android-sdk", "android-sdk-platform-tools"],
    description = "Android SDK Platform, latest API")
chaotic("android-sdk", "26.1.1-2.3", "64063ac5799ff0dec5d4132d60e948d68247276b7155a9605de441b833e01707",
    needs = ["jdk-openjdk", "libxtst", "fontconfig", "freetype2", "lib32-gcc-libs", "lib32-glibc", "libx11", "libxext", "libxrender", "zlib"],
    description = "Google Android SDK")
chaotic("android-sdk-build-tools", "r37.0.0-2", "e74628d73c11a99492197459efb406563ac7ced79307b43ac635c1893e39ed69",
    needs = ["gcc-libs", "zlib", "bash"],
    description = "Build-Tools for Google Android SDK (aapt, aidl, dexdump, dx, llvm-rs-cc)")
chaotic("android-sdk-cmdline-tools-latest", "24.0-1", "39fcd5c6d0863cf6d8a08376e2d7945eea5096e5c1e7e8846a602338faa4cb34",
    needs = ["glibc", "jdk-openjdk"],
    description = "Android SDK Command-line Tools (latest)")
chaotic("android-sdk-platform-tools", "37.0.3-1", "5adccc903c7b5226e1485405ace9d2dc3ecefc6695b0371b1aab24a7aab94187",
    needs = ["zlib", "ncurses"],
    description = "Platform-Tools for Google Android SDK (adb and fastboot)")
chaotic("android-studio", "2026.2.3.6-1", "b1d3d4a058125147ad85b9ff193b95780004bd5eefbe68df0a2c1c2e10d13a5d",
    needs = ["alsa-lib", "fontconfig", "freetype2", "libxrender", "libxtst", "which"],
    description = "The official Android IDE (Stable branch)")
chaotic("android_translation_layer-git", "r1396.2db81583-1", "d28116999777065a508ef0417988e6e22b9f9c8a825e8e225cd2eb946be8a59e",
    needs = ["alsa-lib", "art_standalone-git", "bionic_translation-git", "cairo", "ffmpeg", "fontconfig", "gdk-pixbuf2", "glib2", "glibc", "graphene", "gtk4", "gtk4-layer-shell", "libgcc", "libglvnd", "libgudev", "libopensles-standalone-git", "libportal", "libsecret", "libx11", "libxext", "pango", "speech-dispatcher", "sqlite", "vulkan-icd-loader", "wayland", "webkitgtk-6.0"],
    description = "A translation layer for running Android apps on a Linux system")
chaotic("angle", "7258-6.1", "c7cbe8fd19b6de453d8466c46904cec8db77d12a5c09f755ee32c5b121aeea0a",
    needs = ["zlib", "libglvnd", "freetype2", "expat", "libpng", "libjpeg-turbo", "fontconfig", "harfbuzz", "gcc-libs", "libwebp", "glibc"],
    description = "A conformant OpenGL ES implementation for Windows, Mac, Linux, iOS and Android.")
chaotic("angryoxide", "0.9.2-1", "5480f160ef604291ca1ce63fb05705bbb6a2f09475775c8d24650f286adc8dbf",
    description = "802.11 Attack Tool")
chaotic("ani-cli", "5.2-1", "2c89be688bfd7f6b2336f22958d67a7e55ce050d417e84d77c8e7b2a22428bea", arch = "any",
    needs = ["grep", "sed", "curl", "mpv", "ffmpeg", "fzf"],
    description = "A cli to browse and watch anime.")
chaotic("anime-games-launcher-bin", "2.3.1-1", "02fba5b7a611ea99894fce49985c79108dacf9e946317bfe7fa9975ca3aa8fcf",
    needs = ["libadwaita", "xdg-desktop-portal", "7zip", "tar", "unzip", "git", "libnotify", "dbus", "gtk4", "glibc"],
    description = "A launcher for various anime games")
chaotic("anime4k-git", "4.0.1.r43.g7684e95-1.1", "391ba64d371f19d9c9bde3240919f1d97fd315e12837cce880463e2ac8b5cdfc", arch = "any",
    description = "A High-Quality Real Time Upscaler for Anime Video")
chaotic("ankama-launcher", "1:0.16.2-1", "7a0b189920f97abd5f539c89984902f97afded5b750aeabb3527e767613f76d5",
    needs = ["alsa-lib", "at-spi2-core", "gtk3", "libnotify", "libsecret", "gnome-keyring", "libxss", "libxtst", "nss", "util-linux-libs", "xdg-utils"],
    description = "Official launcher for Ankama games (Dofus, Dofus Retro, Wakfu)")
chaotic("annotator-git", "2.0.3.r117.g98005eb-1", "bf175981d5dd8f419162a4aa864e89259ecda72531d534110d6b7eb149a84a47",
    needs = ["cairo", "dconf", "gdk-pixbuf2", "glib2", "granite7", "graphene", "gtk4", "hicolor-icon-theme", "libgee", "libportal-gtk4", "libxml2", "pango"],
    description = "Image annotation for Elementary OS")
chaotic("anope", "2.0.21-1", "4eb1e0cd6d896b525439254d81787d83a1f478459142d76a932a5c0b734daa76",
    description = "A set of IRC Services designed for flexibility and ease of use")
chaotic("antigravity-cli", "1.6.1_5833254750781440-1", "b75f7017da4f36f784b04e228c4cd4cfd7b0cc0df005e1d12871d30a1d71cf18",
    needs = ["glibc"],
    description = "Google's agentic development platform (CLI companion)")
chaotic("anydesk-bin", "8.1.1-2", "16e60802ff9f30ac62c7ddf14f54bd6fffcce9a96f2797cda2a2ff80d11bd9ee",
    needs = ["at-spi2-core", "cairo", "dbus", "fontconfig", "gcc-libs", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "libepoxy", "libevdev", "libglvnd", "libx11", "libxcb", "libxdamage", "libxext", "libxfixes", "libxi", "libxkbfile", "libxrandr", "libxrender", "libxtst", "lsb-release", "pango", "polkit", "systemd-libs", "wayland", "zlib"],
    description = "The Fast Remote Desktop Application")
chaotic("anyrun", "26.10.0-1", "b7eb2bc049e3012c6da900bc823dc1422cb5bb7f13c7af7952be6e56851cb0c7",
    needs = ["gtk4-layer-shell"],
    description = "A wayland native, highly customizable runner")
chaotic("apollo", "0.4.8-4", "acd865a47dd8b7a97ca0c23b2335e6aac226a5bf7b68e7c23350db3cc28d39ce",
    needs = ["boost-libs", "gtk3", "icu", "libayatana-appindicator", "libcap", "libdrm", "libevdev", "libnotify", "libpulse", "libva", "miniupnpc", "numactl", "openssl", "opus", "wayland", "avahi", "libx11", "libxcb", "libxfixes", "libxrandr", "mesa", "openssl-3", "curl", "glib2"],
    description = "GameStream server for Moonlight. Alternative to Sunshine.")
chaotic("apollo-git", "0.4.8.r24.gadc5c5a-2", "525250f1c306f6b4b55399ef2ccb437a9fe8819156ed620247410b00fd029b08",
    needs = ["boost-libs", "gtk3", "icu", "libayatana-appindicator", "libcap", "libdrm", "libevdev", "libnotify", "libpulse", "libva", "miniupnpc", "numactl", "openssl", "opus", "wayland", "avahi", "libx11", "libxcb", "libxfixes", "libxrandr", "mesa", "openssl-3", "curl", "glib2"],
    description = "GameStream server for Moonlight. Alternative to Sunshine.")
chaotic("app2unit-git", "1.5.3.r0.g78519f3-1", "89b1aca8e5625a78fbf23b13d138ef2f9be10aebb1426ca21e543aee0b131b6e", arch = "any",
    needs = ["libnotify", "bash", "systemd-compat"],
    description = "Utility to launch commands as systemd user units")
chaotic("apparmor.d-base-git", "v0.4918.0.r27.g5c86da2-1", "41048cb43383aee74f96038ad59b37209255b52f454225260d263d0b17a7a282", arch = "any",
    needs = ["apparmor"],
    description = "Full set of apparmor profiles (base abstractions, tunables, and booleans)")
chaotic("apparmor.d-git", "v0.4918.0.r27.g5c86da2-1", "b21614de7efdeae2cee1698a6e9819d02fd60b41913962d84fa2eac450ac5d21", arch = "any",
    needs = ["apparmor", "apparmor.d-base-git", "apparmor.d-tools-git"],
    description = "Full set of apparmor profiles")
chaotic("apparmor.d-tools-git", "v0.4918.0.r27.g5c86da2-1", "fbae52335d4a22d1e671d2df2ccb744107fd62f455e15210632ddf7d3ce90e83",
    needs = ["apparmor"],
    description = "Full set of apparmor profiles (userland toolings)")
chaotic("appcsxcad-git", "0.7.0.r3.gbcbc0ad-1", "2c0dd90c03229e34cf8266c60609daafa38e18c69ba0755f36dce90040583539",
    needs = ["qt6-base", "vtk", "csxcad-git", "openems-git", "qcsxcad-git"],
    description = "Minimal GUI Application using the QCSXCAD library")
chaotic("appflowy-bin", "0.15.3-1", "84ddcc97753d4ae62e48b91713d9f859a08419dd6b8d3228a548e7a1ccae1d38",
    needs = ["glib2", "gst-plugins-base-libs", "gtk3", "hicolor-icon-theme", "libkeybinder3", "libnotify"],
    description = "AppFlowy is the open-source alternative to Notion. You are in charge of your data and customizations.")
chaotic("appimagepool-appimage", "5.1.0-1.1", "754e568f6c7d9bc0ce55ee337e3fc9862300117bf5c8e7f8c812b04f1aeb9e5f",
    description = "A simple, modern AppImageHub Client, powered by flutter.")
chaotic("apple-fonts", "7.0.6-1", "758ab700851e6e750e84312d260ca3f65d879d79ab3ed576bff44c5a7763a988", arch = "any",
    description = "Fonts for Apple platforms, including San Francisco and New York typefaces")
chaotic("appmanager", "3.8.0-2", "c9b1b78973b31cd5a74e964e189e77ca2ed9120d4ad34a85f041f09684b80fff",
    needs = ["ca-certificates-utils", "dwarfs", "gnutls", "gtk4", "json-glib", "libadwaita", "libgee", "libsecret", "libsoup3", "squashfs-tools", "zsync2"],
    description = "MacOS style AppImage installer and management application")
chaotic("appmenu-glib-translator", "25.04-1.1", "282f6835492416d0412c5126ccdbb150ba284863dc14a3d4945d4fac9193b752",
    needs = ["dconf", "gdk-pixbuf2"],
    description = "GLib library to translate DBusMenu menus into GMenuModels")
chaotic("appmenu-glib-translator-git", "26.11.1.r165.g6f06de7-1", "a1fe0ae4ce015e5c5dfbd7e76dfd029116170cf3c2e014a09ca775446319bec3",
    needs = ["glib2"],
    description = "GLib-based library for translating DBusMenu-exported menus into GMenuModels. Used for vala-panel's system tray and all variants of vala-panel-appmenu. Can be used with GTK3 or GTK4.")
chaotic("aqemu-qt6-git", "r402.76920e5-1.1", "1b4e344f0fda6f60673886653dc3bf41dac809a856b0c00886c2a78584ac7e1c",
    needs = ["qt6-base", "libvncserver", "qemu-base"],
    description = "QEMU GUI written in Qt")
chaotic("aquamarine-git", "0.16.0.r62.g2148de7-1", "8a2f43d6093e1c1d91d1a901a8967e4ef38c6084b15ae273150fcd8f9e7aa217",
    needs = ["gcc-libs", "glibc", "hyprutils-git", "libdisplay-info", "libdrm", "libglvnd", "libinput", "mesa", "pixman", "pugixml", "seatd", "systemd-libs", "wayland", "wayland-protocols"],
    description = "Aquamarine is a very light linux rendering backend library")
chaotic("aravis", "0.9.3-1", "1730a25fb0611d4fd09ffa70178c993099a707d7b8d99196ed3696867ce811f8",
    needs = ["gtk3", "gst-plugins-base-libs", "audit", "libusb", "python-gobject"],
    description = "A vision library for genicam-based cameras")
chaotic("arch-update", "4.7.0-1", "5aa538a1e1881a925b196df72861065de2e7604438b68f536559f1640ac43b17",
    needs = ["bash", "systemd-compat", "pacman", "pacman-contrib", "archlinux-contrib", "curl", "fakeroot", "util-linux", "htmlq", "diffutils", "hicolor-icon-theme", "glibc", "libgcc", "glib2", "xdg-utils"],
    description = "An interactive update notifier & applier that assists you with important pre / post update tasks")
chaotic("archlinux-java-run", "12-1", "6c276b4868749889ef4a74452d1b19350bf8ca32d520a6df0a82750ec8ef80e2", arch = "any",
    needs = ["bash", "java-runtime-common"],
    description = "Java Application Launcher for Arch Linux")
chaotic("ares-emu-git", "148.r212.g99a40a4-1", "8aef36c1bd97bc869fab0b8b8bbbe17fbef5778e019c2be1959e5b43b21f9f77",
    needs = ["gtk3", "librashader", "libretro-shaders-slang", "sdl3"],
    description = "Multi-system emulator focused on accuracy and preservation")
chaotic("args", "6.6.1-1", "8bacc52046f78863e01b1b48c19d889a7745f3ecba832500850f1b0f8a014ab9", arch = "any",
    description = "Simple header-only C++ argument parser library")
chaotic("aria2-next", "3.1.5-1", "376846b792db97a2e43ed1d0a8a1b4ba9a272b3eb78179625288299257cb8785",
    needs = ["c-ares", "expat", "libgcc", "libstdc++", "libssh2", "zlib", "openssl", "sqlite"],
    description = "Maintained aria2 fork with extensive bug fixes and modernized architecture")
chaotic("aria2p", "0.12.3-1", "97ef7dc65024e1e13439b1af2a739fc9d40a83e624d1d87c62a7276aed5ec1c3", arch = "any",
    needs = ["python", "python-loguru", "python-platformdirs", "python-requests", "python-websocket-client"],
    description = "Command-line tool and library to interact with an aria2c daemon process with JSON-RPC")
chaotic("arkenfox-user.js-git", "144.0.r5.g06914fb-1", "2f9ddd225e1e9669e3c63d351e0c434090035de722d980b7ae7bf52a9bef0241", arch = "any",
    needs = ["bash"],
    description = "Firefox privacy, security and anti-tracking: a comprehensive user.js template for configuration and hardening")
chaotic("arp-scan-git", "r469.a0466d5-1", "72e8f441f15f052f8fbb87ce50430d1057094bc179227cd39ba96e741620a644",
    needs = ["libpcap"],
    description = "The ARP Scanner")
chaotic("arqiver", "1.0.2-1.2", "23dfdd73b228d6dbc90ccca9aeec8036197c7c76420c01dc03a25be8d22b30d4",
    needs = ["libarchive", "gzip", "7zip", "hicolor-icon-theme", "qt6-base", "qt6-svg"],
    description = "Simple Qt archive manager based on libarchive")
chaotic("arrpc", "3.7.0-1", "627132bee0fadb28ece05e6c57f3290738afdf1dc96c17c89862db411f977c6e", arch = "any",
    needs = ["nodejs"],
    description = "Open Discord RPC server for atypical setups")
chaotic("art-rawconverter-bin", "1.26.12-1", "f2d0d9533197039659003ba5f56720dd8ebba51cfdf316c22726a6b737b626e5",
    needs = ["glibc"],
    description = "Raw image converter forked from RawTherapee with ease of use in mind")
chaotic("art_standalone-git", "r233.381138f5-1.1", "a5014ea42c6747d213636fe238648c2582cb47a5be6120f15561524d17635793",
    needs = ["bash", "bionic_translation-git", "expat", "gcc-libs", "glibc", "icu", "libbsd", "libpng", "libunwind", "lz4", "openssl", "wolfssl-jni", "xz", "zlib", "jdk-openjdk"],
    description = "A standalone version of Dalvik with Art built in")
chaotic("artemis-manual", "4.2.0-2", "c17511d1f01716ca0a934da05bda9af31e651288481e23ad5646ea38a4409ed4", arch = "any",
    needs = ["hicolor-icon-theme", "pyside6", "python", "python-packaging", "python-peewee", "python-requests", "qt6-multimedia"],
    description = "Radio Signals Recognition Manual")
chaotic("asbru-cm-git", "snapshot.r0.gaeb4f55-1", "9f906d855669f565aeaeebdf73d6da5b5df7f1242db75095e49aa1fb216c933c", arch = "any",
    needs = ["perl", "vte3", "cairo-perl", "glib-perl", "pango-perl", "perl-socket6", "perl-expect", "perl-yaml", "perl-crypt-cbc", "perl-crypt-blowfish", "perl-gtk3", "perl-net-arp", "uuid", "openssh", "inetutils", "perl-crypt-rijndael", "perl-xml-parser", "libcanberra", "perl-gtk3-simplelist", "libwnck3", "perl-io-stty", "perl-io-tty", "perl-crypt-urandom"],
    description = "A free and open-source connection manager. master branch")
chaotic("asciinema-agg", "1.9.0-1", "d8bfdd2f15845a6fcc95f657618d3520a19e4bcf3421ee3fb8fd21b8260a1836",
    needs = ["gcc-libs", "glibc"],
    description = "asciinema gif generator")
chaotic("asdf-vm", "0.20.2-1", "f864d2c6eb8b77872fc8305658434616d1c3d3119bab7e8b45528da22808cf24",
    description = "Extendable version manager with support for Ruby, Node.js, Elixir, Erlang & more")
chaotic("asf", "7.0.0.12-1", "f4f94098e3162b9e2b813f279d7fadd0877dfa9229d11a55736cac049d45fa8a",
    needs = ["aspnet-runtime"],
    description = "Steam cards farmer.")
chaotic("asf-plugin-itemsmatcher", "7.0.0.12-1", "497d91f68b32362d384f84e8db91765ea382f156d1950c883a2697dfea5a5aec",
    needs = ["asf"],
    description = "ItemsMatcher plugin for ArchiSteamFarm.")
chaotic("asf-plugin-mobileauthenticator", "7.0.0.12-1", "d05b953e1ea03aebd7a364e2df9e1d671c454aef8049269f8ebeae91a461e209",
    needs = ["asf"],
    description = "MobileAuthenticator plugin for ArchiSteamFarm.")
chaotic("asf-plugin-monitoring", "7.0.0.12-1", "ce481e76a0c7fa86417227b0991ac961c920bd128515424444e606decf1c3f1c",
    needs = ["asf"],
    description = "Monitoring plugin for ArchiSteamFarm.")
chaotic("asf-plugin-periodicgc", "7.0.0.12-1", "2e50dab3e2736c10e6ebd2fd55bc9beeef1e9316601bc19f3d480aa9976a2a89",
    needs = ["asf"],
    description = "PeriodicGC plugin for ArchiSteamFarm.")
chaotic("asf-plugin-signinwithsteam", "7.0.0.12-1", "35764c1c77f31e8470c305e2d66c2786f67c5a57f943b2a6c46c6f7375854cb9",
    needs = ["asf"],
    description = "SignInWithSteam plugin for ArchiSteamFarm.")
chaotic("asf-plugin-steamtokendumper", "7.0.0.12-1", "2e9e6951859df83998042912deddb7b7dec5baf83d863a862f82189f3e020e84",
    needs = ["asf"],
    description = "SteamTokenDumper plugin for ArchiSteamFarm.")
chaotic("asm-lsp", "0.10.1-2", "0ba253c2a1219e884fb76b3eb9bc36bb9ac6bc998a8acf0142bcba47ee106725",
    needs = ["openssl"],
    description = "A language server for NASM/GAS/GO Assembly")
chaotic("aspnet-runtime-bin", "11.0.1.sdk101-1", "ac3d7e3adb0fb05fe38ead8e31829e07cff3d6a8881c3da0588fa047e84f906a",
    needs = ["dotnet-runtime-bin"],
    description = "The ASP.NET Core runtime (binary)")
chaotic("aspnet-targeting-pack-bin", "11.0.1.sdk101-1", "4f957499fe6e6f4236ecf16fd168bdcfe0fe59608154026e404dc995f170209e",
    needs = ["dotnet-targeting-pack-bin"],
    description = "The ASP.NET Core targeting pack (binary)")
chaotic("ast-firmware", "501-1.1", "94295aed945f52a44a7f13a48eb882f8b3c00320306571e78885a7f7638b3852", arch = "any",
    description = "Aspeed VGA module from the IPMI")
chaotic("asus-n551-hda-fix", "0.1.1-1.1", "99ad815607adb3cf104336649c82d3984dc4bf1bf049c5fcef3d681f7072ee7c",
    needs = ["linux"],
    description = "Intel HDA driver fix for the ASUS N551JM/N551JK laptop")
chaotic("atlauncher-bin", "3.4.43.1-1", "31e16bc3df30653592b65ec74343a9065f7f21cc8d687ca84c0f1140e8ab121d", arch = "any",
    needs = ["jdk-openjdk", "openal"],
    description = "A launcher for Minecraft which integrates multiple different modpacks to allow you to download and install modpacks easily and quickly.")
chaotic("audio-recorder", "3.3.4-3", "b9d057f4976acde4924e582221ab1d85c89861c0fdde3baa782a6f8adc6acdc6",
    needs = ["cairo", "dconf", "gdk-pixbuf2", "glibc", "glib2", "gst-plugins-base", "gst-plugins-good", "gstreamer", "gtk3", "hicolor-icon-theme", "libappindicator-gtk3"],
    description = "Audio Recorder Application")
chaotic("audiorelay", "0.27.5-6.2", "ff0bb7d387e580cf4e768089d87a0bead1077afa06a52e8908057a3ce076439f",
    needs = ["alsa-lib", "flac", "harfbuzz", "libogg", "libpulse", "jdk-openjdk", "archlinux-java-run", "libvorbis", "libxau", "libxcb", "systemd-libs", "xdg-utils"],
    description = "Stream your PC audio to your phone")
chaotic("audiowide-font", "1.0-2.1", "cf923210c2c2a7c106bdc84cfb506f00f0123ffa1f23c47e13f3a5323212e8cc", arch = "any",
    description = "Audiowide is a sans serif, technology styled, typeface composed of soft corner tubular forms. With vague nods to letter styles like that of Handel Gothic and the Converse logo.")
chaotic("aura", "4.2.0-1", "c5342edeb022fb42ee7862ae85f38ebc49b0e79df6206970767ae9298595f548",
    needs = ["git", "curl", "openssl", "gcc-libs", "glibc"],
    description = "A package manager for Arch Linux and its AUR")
chaotic("aura-git", "4.2.0.r0.g125bf9b-1", "d0d8b5b9eceb4e4e4bbc77a139c04de7b56d271bc28addcae0e1afb9e921f8bb",
    needs = ["git", "curl", "openssl", "gcc-libs", "glibc"],
    description = "A package manager for Arch Linux and its AUR")
chaotic("auracle-git", "r464.885e962-1.1", "3c0faa0f2653aa0fae3bfd1169a945360e0e60237667858462db8863ef974d02",
    needs = ["pacman", "abseil-cpp", "fmt", "curl", "systemd-libs"],
    description = "A flexible client for the AUR")
chaotic("aurum", "0.2-1.2", "ad63e909c74013bd32f270a0688be1b9bdc3523613727f45b35b109d098b1d4f", arch = "any",
    needs = ["aurutils", "bat", "git-delta", "ninja"],
    description = "high-level wrapper for aurutils with extra features")
chaotic("authpass-bin", "1.9.13_2196-1", "e7e1242fffac5cbe26df85388ff143da49d477456a6b7ca5eb27faa51ded2918",
    needs = ["gtk3", "libsecret", "libkeybinder3"],
    description = "Password Manager based on Flutter for all platforms. Keepass 2.x (kdbx 3.x) compatible.")
chaotic("auto-cpufreq", "3.2.0-1", "5d16c3b0ec4f7f88243ced1614164251c7345d834e23ea1a105ed92ea808b92b", arch = "any",
    needs = ["python", "python-psutil", "python-click", "python-distro", "python-requests", "python-gobject", "python-pyinotify", "python-urwid", "python-pyasyncore", "dmidecode", "gtk3", "pango", "glib2", "gdk-pixbuf2", "bash"],
    description = "Automatic CPU speed & power optimizer")
chaotic("autoconf-git", "2.73.r29.g826c28af-1", "69150ace782bad37327a20092c14bfa29aae671c25e70bddf7a3ba852c7a7598", arch = "any",
    needs = ["bash", "perl", "gawk", "m4", "texinfo"],
    description = "An extensible package of M4 macros that produce shell scripts to automatically configure software source code packages")
chaotic("autofirma", "1.9.2-2", "d109a3e2263804451edaf5445dd6b59b3c8e38028029aaddd0a227e733c7fc15", arch = "any",
    needs = ["jdk17-openjdk"],
    description = "Cliente de firma electrónica ofrecido por la Administración Pública")
chaotic("autojump", "22.5.3-11.1", "192d410d67819057993a313054afe06b115d9ef0a0ee9ab6ea993f9e0dcab27e", arch = "any",
    needs = ["python"],
    description = "A faster way to navigate your filesystem from the command line")
chaotic("autokey-common", "0.96.0-10", "da24d536bf9dcff70e51153a9921d5e28b8e7385f5ba30202895665c87fd98a8", arch = "any",
    needs = ["imagemagick", "python-dbus", "python-magic", "python-packaging", "python-pyinotify", "python-xlib", "wmctrl", "xautomation", "xorg-xwd"],
    description = "A desktop automation utility for Linux and X11 - common data")
chaotic("autokey-gtk", "0.96.0-10", "ff514dd4d18972b14ef0bed99ef20c15d397ecaf8a55d0ddceddee4bf56ce401", arch = "any",
    needs = ["autokey-common", "gtksourceview3", "libayatana-appindicator", "libnotify", "python-gobject", "zenity"],
    description = "A desktop automation utility for Linux and X11 - GTK frontend")
chaotic("avaloniailspy-git", "7.2rc.r11.g21d4939-1", "f12de6a1b686e11469441cd27571e9d388ab9ca6dbcfea88edd01d810d9d0af9", arch = "any",
    needs = ["dotnet-runtime"],
    description = "Avalonia-based .NET Decompiler (port of ILSpy)")
chaotic("awesome-git", "4.3.r1760.ge63e0de-1", "f8157649617a4ee73d62a05809d860bd736a9aa336347bed4b2a2b536d201f2d",
    needs = ["cairo", "dbus", "gdk-pixbuf2", "libxdg-basedir", "libxkbcommon-x11", "pango", "startup-notification", "xcb-util-cursor", "xcb-util-keysyms", "xcb-util-wm", "xcb-util-xrm", "libxfixes", "lua54", "lua54-lgi"],
    description = "Highly configurable framework window manager")
chaotic("aws2-wrap", "1.4.0-1.3", "6c16b01c174b721ba1591451fcab83266b4c66e3dd201801c69ca5295f4cb8ff", arch = "any",
    needs = ["aws-cli", "python-psutil"],
    description = "Simple script to export current AWS SSO credentials or run a sub-process with them")
chaotic("aylurs-gtk-shell", "3.1.2-1", "257ea98e548568367910f7ea362c90339dff7e17cf90a33ef32b7591ff67f48d",
    needs = ["gjs", "gtk4-layer-shell", "gobject-introspection", "libastal-git", "libastal-4-git", "npm"],
    description = "Aylurs's Gtk Shell (AGS), An eww inspired gtk widget system.")
chaotic("aylurs-gtk-shell-git", "3.1.2.r0.gbbee2f1-2", "2d8f72725ad7630d29a8dd4fe9de05bc69be19569eb1715111d01da2a83818da",
    needs = ["gjs", "gtk4-layer-shell", "gobject-introspection", "libastal-git", "libastal-4-git", "npm"],
    description = "Aylurs's Gtk Shell (AGS), An eww inspired gtk widget system.")
chaotic("ayugram-desktop-git", "7.2.9.r2.g0f2a31b-1.3", "c27c6b3a64fc9bc64c5d8ea3cc6a8cec36353b42e1adc07440c04c26129893e5",
    needs = ["abseil-cpp", "ada", "ffmpeg", "hunspell", "kcoreaddons", "libavif", "libfido2", "libheif", "libjxl", "libsrtp", "libvpx", "libxdamage", "minizip", "openal", "openh264", "opus", "qt6-base", "qt6-imageformats", "qt6-svg", "qt6-wayland", "rnnoise", "tlottie", "xxhash", "libpipewire", "libxcomposite", "libxrandr", "libxtst", "cairo", "openssl", "fontconfig", "glib2", "libjpeg-turbo", "lz4", "pango", "libxkbcommon", "zlib"],
    description = "Desktop Telegram client with good customization and Ghost mode")
chaotic("azahar-git", "2127.1.1.r51.g9103e90-1", "58b761adcd3498f4eb40b2e75346821a81aa853e94564bf6d46bf5355845b327",
    needs = ["enet", "boost-libs", "openssl", "fmt", "openal", "libusb", "qt6-base", "qt6-multimedia", "sdl2-compat", "soundtouch"],
    description = "A 3DS emulator")
chaotic("azpainter", "3.0.13-1", "a24cff2d355814b578c49b252b5f6abf1a71123ca482c0ac850bf49da0c99869",
    needs = ["hicolor-icon-theme", "fontconfig", "libjpeg-turbo", "libxi", "libxcursor", "libwebp", "libtiff", "libiconv"],
    description = "Painting software")
chaotic("azure-functions-core-tools-bin", "4.17.0-1", "41dc199f4f37ac19627b8d4814518b49c158b161926722053669cf11c03caa9b",
    description = "Command line tools for Azure Functions")
chaotic("babashka-bin", "1.13.232-1", "8a75112dada708f57864d860b5ba23749cd6e302fffb57629b8d987e2f2df057",
    needs = ["gcc-libs", "zlib"],
    description = "A Clojure babashka for the grey areas of Bash.")
chaotic("baca-ereader-git", "0.1.17.r0.g13ee794-4.1", "b33572abf188510af132e3addb1d5dda79d15286fa652a9eee3ceb85a6aae2e4", arch = "any",
    needs = ["python-appdirs", "python-beautifulsoup4", "python-peewee", "python-rich", "python-climage", "python-markdownify", "python-standard-imghdr", "python-textual", "python-thefuzz"],
    description = "TUI Ebook Reader")
chaotic("backintime", "1.7.0-1", "5e8e982dfa04c3579656cdcc85c43b0a03b27a3e1933b0ab500d50460af1c2b8", arch = "any",
    needs = ["backintime-cli", "polkit", "python-pyqt6", "python-secretstorage", "qt6-svg", "xorg-xdpyinfo"],
    description = "Simple backup system inspired from the Flyback Project and TimeVault. Qt6 GUI version.")
chaotic("backintime-cli", "1.7.0-1", "961203af869f9607cb4844c40bfae959af33b31b557dda0033f1b52e0fdb7795", arch = "any",
    needs = ["openssh", "python-dbus", "python-keyring", "python-packaging", "rsync", "sshfs"],
    description = "Simple backup system inspired from the Flyback Project and TimeVault. CLI version.")
chaotic("backintime-cli-git", "2.0.0.rc2.r17.g022ec6ae-1", "0b4ca3f0a6a2fe009e76310ce15c550bd426810049ad7d64dc4734f546198f55", arch = "any",
    needs = ["cronie", "fuse2", "gocryptfs", "openssh", "python-dbus", "python-keyring", "python-packaging", "rsync"],
    description = "Simple backup/snapshot system inspired by Flyback and TimeVault. CLI version")
chaotic("backintime-git", "2.0.0.rc2.r17.g022ec6ae-1", "faf0c0f0947725185d377ced4e38469f804fc4ac8f87ae4daf76087ee480aba9", arch = "any",
    needs = ["backintime-cli-git", "libnotify", "polkit", "python-dbus", "python-pyqt6", "qt6-svg", "xorg-xdpyinfo"],
    description = "Simple backup/snapshot system inspired by Flyback and TimeVault. Qt6 GUI version")
chaotic("badwolf", "1.4.0-1.8", "d90e09ea032198212f167a6cc40c2b1d6999d09866f1771f350a69842be3cbf1",
    needs = ["webkit2gtk-4.1", "libxml2"],
    description = "A minimalist and privacy-oriented WebKitGTK+ browser.")
chaotic("balena-etcher", "2.1.9-1", "151fe2950659e3a5ca98866cea08a947ee5de624fe50ab13a39962c4dcf143cb",
    needs = ["electron44"],
    description = "Flash OS images to SD cards & USB drives, safely and easily")
chaotic("basedpyright", "1.40.2-1", "715549467dd9f892995881082ecca4dcbca8f4cc5fccc053414b7356e318d4aa", arch = "any",
    needs = ["nodejs"],
    description = "pyright fork with various improvements and pylance features")
chaotic("bash-complete-alias", "1.18.0-1", "c87ea087526de7b8e6dbac00dbd012d234fdfb7d3900490cfa9d5bf59d7e22e6", arch = "any",
    needs = ["bash-completion", "findutils"],
    description = "automagical bash shell alias completion")
chaotic("bass-fish", "1.0-1.2", "0e75c5cc2a678cf68bf7938099655e0c4a3553c07e31005fe3f7148e892d4d63", arch = "any",
    needs = ["fish"],
    description = "Make Bash utilities usable in Fish shell")
chaotic("battop", "0.2.4-3", "69a3c395d29e85a62b9194febd01f516d05d7dd43c1a177e4ef9330ff649c9c0",
    needs = ["gcc-libs"],
    description = "Interactive batteries viewer")
chaotic("bazaar-git", "0.10.1.r36.g063e947-1", "b8ed4c8b857f01f451ba367d312a44f7b40fba4e3daa255c21aa745b9c5d0c56",
    needs = ["appstream", "cairo", "dconf", "flatpak", "glib2", "glycin", "glycin-gtk4", "graphene", "gtk4", "gtksourceview5", "json-glib", "libadwaita", "libdex", "libheif", "libmalcontent", "libproxy", "libsecret", "libsoup3", "systemd-libs", "libxmlb", "libyaml", "md4c", "pango", "webkitgtk-6.0"],
    description = "A new app store for GNOME with focus on flatpaks, particularly Flathub. (git version)")
chaotic("bazarr", "1.6.3-1", "0270939c8ee387f048dc21e4ee4a2ffb8cf68d9c8f77a59c71b5808b44f90432", arch = "any",
    needs = ["bash", "ffmpeg", "gdk-pixbuf2", "python", "python-gevent", "python-gevent-websocket", "python-greenlet", "python-lxml", "python-magic", "python-numpy", "python-pillow", "python-platformdirs", "python-gobject", "python-setuptools", "python-sqlalchemy", "python-tomli", "python-typing_extensions", "python-ujson", "python-webrtcvad", "sqlite", "unrar"],
    description = "Subtitle management and download automation for Sonarr and Radarr.")
chaotic("bcache-tools", "1.1-1.2", "7306b04ae4400a7686a08f1f7033d71b16bcddf4d8c6c4d57af6926c785833d9",
    needs = ["util-linux"],
    description = "Userspace tools for bcache until bcache merges with either dm or md.")
chaotic("bcompare", "5.2.8.33052-1", "7407f5105b26252d3084e0d5926a7c1e7ea303fd0abaf4e991ebbef534014900",
    needs = ["qt6-base"],
    description = "Beyond Compare 5: Compare, sync, and merge files and folders.")
chaotic("bcompare-cinnamon", "5.2.8.33052-1", "b35c43e551eebccc73c05c5b463de91ef1dab0a51662999dfc0ef15bb9cec0f7",
    needs = ["bcompare"],
    description = "Cinnamon service menus for Beyond Compare 5.")
chaotic("bcompare-kde4", "5.2.8.33052-1", "fd3a10ea6a72319483699e5a560dcd185149d12cadc860c251f4fe90a39928ec",
    needs = ["bcompare"],
    description = "KDE 4 service menus for Beyond Compare 5.")
chaotic("bcompare-kde6", "5.2.8.33052-1", "50edde2b252e623c971832dbcebe7f44734ec94f54e8410229ea761a1bf3e7d4",
    needs = ["bcompare"],
    description = "KDE Plasma 6 service menus for Beyond Compare 5.")
chaotic("bcompare-mate", "5.2.8.33052-1", "bed84d03f8d275b0373a52a573ab0b24c45d01d19cd58c16fc1a6448e860a7c8",
    needs = ["bcompare"],
    description = "MATE service menus for Beyond Compare 5.")
chaotic("bcompare-nautilus", "5.2.8.33052-1", "e67027ed574e753da460e3fe868bcf59a24a3842af6452aef212657131623202",
    needs = ["bcompare"],
    description = "Gnome/Nautilus service menus for Beyond Compare 5.")
chaotic("bcompare-thunar", "5.2.8.33052-1", "eb2911f918a37ac1155c8e2cb5e0232b106e93d5a0a28c70b3ee1e611e4e3881",
    needs = ["bcompare"],
    description = "Xfce/Thunar service menus for Beyond Compare 5.")
chaotic("bdf-unifont", "17.0.03-1", "d699092db66a7a00787d5a96a1a8da16c13b9e65631af8572b2c64232c65394a", arch = "any",
    description = "GNU Unifont Glyphs")
chaotic("beacn-utility", "0.3.1-1", "544ecd3fa0ac4939732c2d9b508186ce80db6c49b58b148fe2f98b82cb46a713",
    description = "A utility for controlling Beacn devices.")
chaotic("beammp-launcher-git", "r612.92f41b6-1", "d97107ae348ed9b1077c793c24220f12daa630cf22f4213dae9efdd5679b9045",
    description = "Multiplayer Launcher/Client for BeamMP, providing multiplayer for BeamNG.drive")
chaotic("beautyline", "2:3.0.5-1", "d06049c71c8f4443ccd2ec591c5c57be3fb475c5b51fb9e90238499079a5a1a2", arch = "any",
    description = "Outlined icons designed to have unified look and comprehensive coverage with the Candy icon pack (best suited to use with Sweet theme)")
chaotic("beaver-notes", "5.0.1-1", "ce03dd2e68a2c0486cf84d585ce2b47d7b95afbce00f9b816a42b0b9e3d8e273",
    needs = ["alsa-lib", "cairo", "dbus", "fontconfig", "gdk-pixbuf2", "glib2", "gtk3", "hicolor-icon-theme", "libgcc", "libsoup3", "openssl", "systemd-libs", "webkit2gtk-4.1"],
    description = "Your Personal Note-Taking Haven for Privacy and Efficiency")
chaotic("beeper-bin", "1:4.3.446-1", "7e881407fbe522cf3fa7d26bdb83838d94e84dab28a7e7082fda9138e02c75a3",
    needs = ["libappindicator", "libnotify", "libsecret", "hicolor-icon-theme"],
    description = "The ultimate messaging app")
chaotic("benben", "0.7.1-1.1", "f70aec93157954538621b97df494ff0b33a5ee511b6b6f84d2cea3811419c0b1",
    needs = ["alsa-lib", "libao", "libsidplayfp", "libxmp", "libyaml", "mpg123", "opus", "slang", "wavpack", "zstd"],
    description = "Multi-format, fast and efficient command line audio player and audio converter")
chaotic("better-adb-sync-git", "1.4.1.r107.ge096191-1", "34c12c62dbdc9d782332294871096826fec434ca7d39b2bcdeb61f2f00bfdea2", arch = "any",
    needs = ["android-tools", "android-udev", "python-build"],
    description = "Synchronize files between a PC and an Android device using ADB (Android Debug Bridge)")
chaotic("betterbird-bin", "153.9.0esr-1", "b1b38356bb1d84a974f1cd642474e4ed1d82b437534cf7176cb467589b75a827",
    needs = ["dbus-glib", "hunspell"],
    description = "EN-US // Betterbird is a fine-tuned version of Mozilla Thunderbird, Thunderbird on steroids, if you will.")
chaotic("betterdiscordctl-git", "2.1.0.r0.gc51309a-1", "5d6496f4f1e35658d81dc6dda6ae46706f462a2211bc47054bb824394835d3bc", arch = "any",
    needs = ["curl"],
    description = "A utility for managing BetterDiscord on Linux")
chaotic("betterlockscreen", "4.4.0-1.3", "82bb648c446a7bbe3920fea71da8acd503ed23514b7447aa649337de9e213f5f", arch = "any",
    needs = ["bash", "bc", "imagemagick", "xorg-xrdb", "xorg-xset", "xorg-xrandr", "xorg-xdpyinfo", "i3lock-color"],
    description = "A simple, minimal lockscreen")
chaotic("bibata-cursor-theme", "2.0.7-1.1", "5824f5cf54bb93972927d28e78935bbbd53de81dddbf6637e108a82cb9feaa5b", arch = "any",
    description = "Material Based Cursor Theme")
chaotic("bibata-cursor-translucent", "1.1.2-1.1", "16599a4b9b6d34019848c45268aa1eefeea239b549048382ab8e92070a87703d", arch = "any",
    description = "Translucent Material Based Cursor Theme.")
chaotic("bibata-extra-cursor-theme", "1.0.1-2.1", "bb37e27cac5b1228b5b5fdd62275cbaba470682c9fb8c6ce65e43a0fd7b787ee", arch = "any",
    needs = ["libxcursor", "libpng"],
    description = "Material Based Cursor Theme: More Bibata!")
chaotic("bibata-rainbow-cursor-theme", "1.1.2-2", "86fd0e49494bf993eae53d01516fc78ac40e5d00df15306c16aa34fe27253357", arch = "any",
    needs = ["libxcursor", "libpng"],
    description = "Material Based Cursor Theme: Rainbow")
chaotic("biglybt", "4.2.0.0-1", "a66fdbe904d48d2df2072a7bcf8d9247ec90e36e8104b7479b004ade1fac24e4",
    needs = ["desktop-file-utils", "xdg-user-dirs", "jdk-openjdk", "unzip"],
    description = "Feature-filled Bittorrent client based on the Azureus project")
chaotic("binder_linux-dkms", "7.2-1", "4a45266182551ffce1fbe54ef2d21301fec27ecb2fd6b4aa727bf381f13be359", arch = "any",
    needs = ["dkms"],
    description = "Android kernel driver fork by @choff in DKMS format, binder only.")
chaotic("bindfs", "1.18.4-1", "2d1231fca5bb8f45bee8157b89fd060659428f5afc106641c902e6e680d7d979",
    needs = ["glibc", "fuse3"],
    description = "A FUSE filesystem for mirroring a directory to another directory, similar to 'mount --bind', with permission settings.")
chaotic("binsec", "0.11.3-1.1", "cb504fed916faf93be8bc296c7d1796ffef4fe74bcab1838528b50992d5ef50d",
    needs = ["bitwuzla", "glibc", "gmp", "ocaml-curses", "ocaml-grain_dypgen", "ocaml-ocamlgraph", "ocaml-toml", "ocaml-unionfind", "ocaml-zarith", "ocaml", "ocaml-mula"],
    description = "Open-source toolset to help improve software security at the binary level")
chaotic("bionic_translation-git", "r131.764bd6c-1", "2d582e8abb675992c830fc88f2b5be8aea548a8f2fb1636441ed96dc38005f45",
    needs = ["bubblewrap", "glibc", "libbsd", "libglvnd", "libunwind"],
    description = "A set of libraries for loading bionic-linked .so files on musl/glibc")
chaotic("birdtray-git", "1.11.4.r70.gbcceec6-1.3", "b4eeb9a882dfdb209a77b8b4a712cc4d6661655bd98cda90643358a67d39cd22",
    needs = ["hicolor-icon-theme", "qt6-base", "qt6-svg"],
    description = "Run Thunderbird with a system tray icon")
chaotic("bitwig-studio", "6.1.10-1", "a1a23d9eaeee50c832a8120cd84a4bf2db73107c81634c958007da3d0d614e6b",
    needs = ["xdg-utils", "xcb-util-wm", "libbsd"],
    description = "Digital audio workstation for music production, remixing and live performance")
chaotic("bitwuzla", "0.11.1-1.1", "04ff716f95f0203619ac847702a7b4a832b5d6b989cc97f15e7d9a17d44b6b04",
    needs = ["cryptominisat", "glibc", "gmp", "libgcc", "libstdc++", "mpfr"],
    description = "SMT solver for bit‑vectors, floats, arrays, and uninterpreted functions")
chaotic("bizhawk-bin", "2.11.1-2", "82b7e284750d96a0c21dcff3f499b3566b8c1080ea537184e3ec684c7764f45e",
    needs = ["glibc", "mono", "openal", "lua", "lsb-release"],
    description = "A multi-platform emulator with full re-recording support and Lua scripting")
chaotic("blackbox-terminal", "0.15.2-2", "1ca8ec765a26986e24c336bf2b68f5b6084b4c380a9ef933d514a34c1fa2defa",
    needs = ["graphene", "gtk4", "json-glib", "libadwaita", "libgee", "librsvg", "libxml2", "pcre2", "vte4"],
    description = "A beautiful terminal for GNOME")
chaotic("blesh", "0.3.4-5.1", "4702b7c6b99bfe6d2d261185ef757dabcfc2c992e3294c0fb92ae9224d86f25b", arch = "any",
    needs = ["bash"],
    description = "Bash Line Editor (ble.sh) -- a replacement for Bash's line editor with enhanced features")
chaotic("blesh-git", "0.4.0_devel4.r2358.15294275-1", "13d0cd6a2fa917cd66f17a6c25ccd99fd62cf56b1ed5f7c847cb22abf1897569", arch = "any",
    needs = ["git"],
    description = "Bash Line Editor (ble.sh) -- a replacement for Bash's line editor with enhanced features")
chaotic("blobdrop-git", "2.1.r102.gad6fb91-1", "8ecc16dfcf8c9854eb44d4e2c1efd44f1dd595b3af73f1946e2b145dee506187",
    needs = ["qt6-base", "qt6-declarative", "qt6-svg", "xcb-util-wm"],
    description = "Drag and drop files directly out of the terminal")
chaotic("blockbench-bin", "5.2.4-1", "0cbf762ecde646a5a75e6e65d1ef40d7dbd877378884b0b66647a0755d5a3569",
    needs = ["alsa-lib", "at-spi2-core", "cairo", "dbus", "expat", "gcc-libs", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "imlib2", "libcups", "libdrm", "libx11", "libxcb", "libxcomposite", "libxdamage", "libxext", "libxfixes", "libxkbcommon", "libxrandr", "mesa", "nspr", "nss", "pango"],
    description = "A low-poly 3D model editor")
chaotic("blockbench-git", "5.2.3.r10.ga9603c8f-1", "f5e4961226cc096e668588fff07e524eb534f8b35df0a912edddfacd7c7344ca", arch = "any",
    needs = ["electron"],
    description = "A low-poly 3D model editor")
chaotic("blockout2", "2.5-2.1", "24f24d87f1b8b6e85fd6544cd86dc1461f99ba96b5a687f3ca344be275c59ac0", arch = "any",
    needs = ["libglvnd", "glu", "libxext", "sdl12-compat", "sdl_mixer", "alsa-lib"],
    description = "3D tetris, free adaptation of the original BlockOut DOS game edited by California Dreams in 1989. Pre-compiled.")
chaotic("blueberry", "1.4.8-2", "328bfa5c9abdde8bc373c693b021e2f875353aea59c5a69f7704e81fa0d0f0bf", arch = "any",
    needs = ["bluez-tools", "gnome-bluetooth", "python-dbus", "python-gobject", "python-setproctitle", "util-linux", "xapp"],
    description = "Bluetooth configuration tool")
chaotic("bluespec-bdw-git", "r23.a2d1f5a-1", "f5b156a165fe751eb203b9f775e49b3170dc28b94f864e7bc84374333f28efaa",
    needs = ["bluespec-git", "tk-itk3"],
    description = "Bluespec Workstation (BDW)")
chaotic("bluespec-contrib-git", "r55.23b018a-1.11", "e09da6caeb6febf17f709e8e6c69d5c72983bb17e9186ff56f778272b3ac62ef", arch = "any",
    needs = ["bluespec-git"],
    description = "Bluespec Compiler (BSC) - Contributed libraries and utilities")
chaotic("bluespec-git", "r1137.d0ecddfd-1.14", "715db3f7df4cdff44f6336de20a0111eea3f59b299ae1c3b6b913b8a7d753157",
    needs = ["haskell-old-time", "haskell-syb", "haskell-regex-compat", "haskell-split", "haskell-strict-concurrency"],
    description = "Bluespec Compiler (BSC)")
chaotic("bluetooth-autoconnect", "1.3-1.7", "b9c9756a33766334d6ad944b9095080024c7ff71fe50abf95a2ea1faf17dd699", arch = "any",
    needs = ["bluez", "python", "python-prctl", "python-dbus", "python-gobject"],
    description = "A service to automatically connect to all paired and trusted bluetooth devices")
chaotic("boca", "1:1.0.7-2", "709090eb3a55b0a8ce58840112d1dc58dc50572ea3abc2d5702c0368e03e3b09",
    needs = ["alsa-lib", "expat", "libcdio-paranoia", "libpulse", "smooth", "uriparser"],
    description = "A component library used by the fre:ac audio converter")
chaotic("bolt-launcher", "0.25.1-1", "a711eab82b2aeb1fc9ea255d09c1730de5a59bb86f2985a48d0c44204a68bdeb",
    needs = ["alsa-lib", "at-spi2-core", "cairo", "dbus", "expat", "fmt", "gcc-libs", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "libarchive", "libdrm", "libx11", "libxcb", "libxcomposite", "libxdamage", "libxext", "libxfixes", "libxkbcommon", "libxrandr", "luajit", "mesa", "nspr", "nss", "pango", "libffi"],
    description = "Free open-source third-party implementation of the Jagex Launcher")
chaotic("bookletimposer", "1:0.3.1-2.3", "2647944e93e80133eb98a85ff7a9bc5a91a7055972f672a387fccfeda178739c", arch = "any",
    needs = ["python", "python-pypdf2", "python-gobject", "desktop-file-utils"],
    description = "Achieve some basic imposition on PDF documents")
chaotic("boolector", "3.2.4-1", "d1a39c50a8ca8f1eed492e67e121cd75cad5dc210d366eae79a381c8dadf5d2e",
    needs = ["glibc", "libgcc", "libstdc++"],
    description = "Boolector is an efficient SMT solver for the quantifier-free theory of bit-vectors in combination with the quantifier-free extensional theory of arrays.")
chaotic("bootc", "1.16.10-1", "a8b56189b50eb54988dfc1a85ae2920710f87417804f53bdadc6bc031b0bc0bc",
    needs = ["bash", "gcc-libs", "glib2", "glibc", "openssl", "ostree", "zlib", "zstd"],
    description = "Boot and upgrade via container images")
chaotic("bootiso", "4.2.0-1.4", "bd8dec7cc7b8c0b362c97d5e04929c5f766697fafe4dca4d999cf525f1cdacc4", arch = "any",
    needs = ["wimlib", "syslinux", "glibc", "ncurses", "util-linux", "bash", "coreutils", "binutils", "findutils", "jq", "sed", "grep", "file", "gawk", "rsync", "curl", "tar", "bc", "e2fsprogs", "dosfstools", "ntfs-3g"],
    description = "A bash script to securely create a bootable USB device from one ISO file.")
chaotic("bootstrap", "5.3.9-1", "c4264cfc3dde530ba1984a1bc081fa494c5e6b26dab288283077eebee172199f", arch = "any",
    description = "Front-end framework for web development")
chaotic("boringtun", "0.5.2-6", "158311af7789ebf60028239cb8023bb90b22b627e6eddf4de4899096bbb356e6",
    needs = ["glibc", "libgcc"],
    description = "Userspace WireGuard implementation in Rust")
chaotic("borked3ds-git", "2025.03.11.r44.gcb35de6-2.14", "c20d0ff353b8e667b00f416fe741401ec69ff9a94ab6235386803045c3c5b590",
    needs = ["openal", "enet", "libglvnd", "libinih", "libusb", "qt6-multimedia", "sdl2-compat", "soundtouch", "spirv-tools", "zstd", "zydis", "openssl-3"],
    description = "A 3DS emulator")
chaotic("boston-icon-theme", "2.0-1.1", "b16885048d3ff08d9356107b26c7400b7bc6399e2a600e787e6f18c7361eaac9", arch = "any",
    description = "A highly minimalist icon theme, with a sober color palette inspired on basic hues and forms.")
chaotic("bottles", "2:67.12-1", "7c5cba4da2a01f5fd448626ceeed7bf796cc6e62bb7eea7d4e11a7ec9ba65b78", arch = "any",
    needs = ["cabextract", "fvs2", "gamemode", "gtk4", "gtksourceview5", "hicolor-icon-theme", "icoextract", "libadwaita", "libportal-gtk4", "patool", "python", "python-cairo", "python-certifi", "python-chardet", "python-charset-normalizer", "python-gobject", "python-idna", "python-markdown", "python-pathvalidate", "python-pefile", "python-pycurl", "python-requests", "python-urllib3", "python-yaml", "python-yara", "vkbasalt-cli"],
    description = "Easily manage wine and proton prefix")
chaotic("boxtron", "0.5.4-1.9", "628bf7c4c38185502029ab1c58f48fed85fe729f1815557ce036513cd8f39999",
    needs = ["python", "dosbox", "inotify-tools", "timidity++"],
    description = "Compatibility tool to run DOS games on Steam through native Linux DOSBox")
chaotic("bpftune-git", "r772.d5d9f60-1", "e3311957833ebc4725802f6076ae74cced153e486fe914b37021f48524ec95db",
    needs = ["libbpf", "libnl", "libcap"],
    description = "BPF/tracing tools for auto-tuning Linux")
chaotic("brave-bin", "1:1.101.67-1", "d8b8a5a3f192d1666877f6a2cbb155d108b174648a947db2b7ca8d7cb45de7f9",
    needs = ["alsa-lib", "gtk3", "libxss", "nss", "gnu-free-fonts"],
    description = "Web browser that blocks ads and trackers by default (binary release)")
chaotic("brave-origin-bin", "1:1.101.67-1", "102a3b73009962f154bc24fd93777951a3f559cc7158d8c882a0c812b172b7b2",
    needs = ["alsa-lib", "gtk3", "libxss", "nss", "gnu-free-fonts"],
    description = "The minimalist browser from the makers of Brave (binary release).")
chaotic("briar-desktop", "0.6.5.beta-1", "9fdc17e8cdc8407b70cbce1c6f25fd92b0fdfb362582663d9d9440293081f702",
    needs = ["jdk17-openjdk", "bash"],
    description = "Prototyping the next generation for Briar on desktop devices")
chaotic("brickadia-launcher", "1.5-1.11", "297c74643617c45de69e21b0b6439797062b542af16fe6780b2dfeea021b3564",
    needs = ["glibc", "gcc-libs", "bash", "hicolor-icon-theme", "fontconfig", "freetype2", "libglvnd", "dbus", "libxkbcommon-x11", "xcb-util-keysyms", "xcb-util-renderutil", "xcb-util-image", "xcb-util-wm"],
    description = "A multiplayer 3D brick building game.")
chaotic("bridge-utils", "1.7.1-5", "a143c07e65a3ef13dea1c369760c9ebdf4a1aa7f9a0a0f90b5eeb7a1303be758",
    needs = ["glibc"],
    description = "Utilities for configuring the Linux ethernet bridge")
chaotic("brillo", "1.4.13-1", "a6120ed82df0bb3a565b1ccaeded0f0844517f9a4f6f91e3bf22ff079733e506",
    needs = ["gcc-libs"],
    description = "Control the brightness of backlight and keyboard LED devices")
chaotic("brisk-menu", "0.6.2-1.1", "dae4b78fe80303a898f924d67a1285f53a0c01f813f23da1777eb4bb7a7bb5af",
    needs = ["libnotify", "mate-panel"],
    description = "Modern, efficient menu for the MATE Desktop Environment")
chaotic("brlaser", "6.2.8-1", "9433deb819b5cdf810157ff0dce69a51b87b65a0bfd51964db15a918a0020072",
    needs = ["cups", "ghostscript"],
    description = "Brother laser printer driver")
chaotic("broadcom-bt-firmware-git", "12.0.1.1105_p5.r0.gf326999-1", "ccaccc65f04eb94b83830f7c596553b455a5067bb5754bc2f60dba8c76a65939", arch = "any",
    description = "Broadcom bluetooth firmware")
chaotic("brother-dcpl2640dw", "4.1.0_1-1", "03ec108a95f9cdf7feb438528aa56fd72039a368475e3c55e04af71b4472fe3b",
    needs = ["cups"],
    description = "Brother DCP-L2640DW lpr driver and CUPS wrapper")
chaotic("brother-dcpt830dw", "3.6.3-0", "323104685d9121843ed39a4ba7daf663d275ffe768cb6695112eb1f83439f9d1",
    needs = ["cups", "gcc-libs", "ghostscript", "glibc", "perl"],
    description = "LPR and CUPS driver for Brother DCP-T830DW")
chaotic("brother-hl2280dw", "2.1.0_1-2.4", "a5408e826abe07cd98cd610382d0361a426f4149433527026ebd4fdc3af3787d",
    needs = ["a2ps", "cups", "lib32-glibc"],
    description = "Brother HL-2280DW CUPS Driver")
chaotic("brother-hll2350dw", "4.0.0-2", "645272d5359c130b4388de3156af9ae5d970fdc8dc038b8db2078b23a74aa49f",
    needs = ["cups", "ghostscript", "lib32-glibc"],
    description = "Brother HL-L2350DW CUPS driver")
chaotic("brother-mfc-l2710dw", "4.0.0-3", "c3d71db34f1b5f3b3e876c44506b4c31cab3d94e5d2cb608ec76281512cc9e3a",
    needs = ["cups", "cups-filters", "ghostscript", "perl"],
    description = "LPR and CUPS driver for the Brother MFC-L2710DW")
chaotic("browser-on-ram-git", "v2.3.r5.a738bc0-1", "eaf213ad0ccfb18f01c2805ad955e000b231c3143dfc9caea84c7f30ef61e613", arch = "any",
    needs = ["libcap", "rsync"],
    description = "Synchronizes browser related directories to RAM")
chaotic("browsh", "1.8.3-1.1", "f602cec07175d95795eead1850bbbc204eefbf94017405010548345ec9b752d9",
    needs = ["firefox"],
    description = "A fully-modern text-based browser, rendering to TTY and browsers")
chaotic("brscan5", "1.8.1_0-1", "73fdf5a87d7f4b15912f3380f82fcccde9323c2ece3bbb28c40763ab45b06f2d",
    needs = ["sane", "libusb-compat"],
    description = "SANE drivers from Brother for compatible models")
chaotic("bruno", "4.4.0-1", "d91c67ccf0c4393b1928120bbcb84bb76ddb368d1101813e5793d785444695b9",
    needs = ["electron43", "alsa-lib"],
    description = "Opensource API Client for Exploring and Testing APIs")
chaotic("bsd-compat-headers", "0.7.2-2", "bfb6ff485664ede280832bc4910d32603d35868e99650067a7439c896a528e5d", arch = "any",
    description = "BSD compatibility headers (tree)")
chaotic("btrfs-assistant-git", "3.1.0.r7.g726414a-1", "0e44ad57733a5ad50e1746c9993cbc98f76ac46bf7ca2ac529d1bba3a3708c4d",
    needs = ["qt6-base", "qt6-svg", "gnu-free-fonts", "polkit", "util-linux", "hicolor-icon-theme", "btrfs-progs", "diffutils"],
    description = "An application for managing BTRFS subvolumes and Snapper snapshots")
chaotic("btrfs-desktop-notification", "1.6.3-2", "fe84ac3a656d863e094bf96f07da3a715d0a8ea95119d3f6598d1bbb80fb00c2", arch = "any",
    needs = ["libnotify", "systemd-compat"],
    description = "Notifies you on the desktop when booting into a read-only system or when BTRFS warning/error messages appear in the dmesg log.")
chaotic("btrfs-snapshots-git", "0.16.0.r0.77379cb-1", "e1488bfa77a9eca2d73057f5907a9171f34179a6565bd571f39b4a455eee7831", arch = "any",
    needs = ["btrfs-progs"],
    description = "Manage timestamped collections of btrfs snapshots")
chaotic("bubblejail", "0.10.4-1", "1fc673b6acdfb0771ad37c484717d8ebfd8038da08385c3bc49b9c3639a28d0a",
    needs = ["bubblewrap", "desktop-file-utils", "hicolor-icon-theme", "libnotify", "python", "python-cattrs", "python-pyqt6", "python-pyxdg", "python-tomli-w", "xdg-dbus-proxy"],
    description = "Bubblewrap based sandboxing utility")
chaotic("bubblejail-git", "0.10.4.r11.g68e19ce-1", "4c6e637ecbc5fef5fdb970faf40ee52494286a61e495ab2f04e482be4beeb43d",
    needs = ["bubblewrap", "desktop-file-utils", "hicolor-icon-theme", "libnotify", "python", "python-cattrs", "python-pyqt6", "python-pyxdg", "python-tomli-w", "xdg-dbus-proxy"],
    description = "Bubblewrap based sandboxing utility")
chaotic("buttermanager", "2.5.2-0.2", "c7bc028ae81a745e6ec86b7d92e5f5d01ba1a3e1af5f02d5a732988881493636",
    needs = ["btrfs-progs", "python", "grub-btrfs", "python-setuptools", "python-pyaml", "python-pyqt5", "tk"],
    description = "Graphical tool to create BTRFS snapshots, balance filesystems and upgrade the system safetly")
chaotic("byobu", "7.25-1", "bb084a18f6eb9288242e88919a94539b3eca25c832dc164632b828800a511c19", arch = "any",
    needs = ["libnewt", "python", "tmux"],
    description = "Enhanced tmux")
chaotic("bytecode-viewer", "2.13.2-1", "dfc65ba892ebde201644dd461249ff1fb44c25e521c4619dbf33cb29c3c8253c", arch = "any",
    needs = ["jdk-openjdk", "bash"],
    description = "A Java decompiler, editor, debugger, and more")
chaotic("c-lolcat", "1.5-1", "c46ea204f243853b3dd1684c26633f5c495ce3ffc01de0dd7aab598246725a26",
    description = "High-performance implementation of lolcat")
chaotic("ca-certificates-icp_br", "20261209-1", "9e6a658049c113f293b1d83f81105c962efd2ebc7924b0d30e4643e58aa4571c", arch = "any",
    needs = ["ca-certificates-utils"],
    description = "Brazilian government Certification Authorities")
chaotic("cachyos-ananicy-rules-git", "20261122.r2765.ga781d2c5-1", "c538bf6b4a9fb043818be9267cd8a2aa71154a3bf0074525bbf57dae42b34887", arch = "any",
    needs = ["ananicy-cpp"],
    description = "CachyOS - ananicy-rules")
chaotic("cadcraft", "0.22.1-1", "e5b64330b8b06475358c27b85968c9d14d84a3edd0a54c6b7c8b79486eeb6db3",
    needs = ["glibc", "hicolor-icon-theme", "libgcc"],
    description = "vibe coded clean-room reimplementation of Autodesk AutoCAD")
chaotic("caelestia-cli", "1.1.4-1", "b45165033be0c46f5d920f9d52daea52c1e074d1c7d165fc66f67d0cb3bbc5e3", arch = "any",
    needs = ["python", "python-pillow", "python-materialyoucolor", "libnotify", "swappy", "grim", "dart-sass", "wl-clipboard", "slurp", "gpu-screen-recorder", "dconf", "cliphist", "fuzzel", "git", "ffmpeg"],
    description = "The main cli for the Caelestia dotfiles")
chaotic("caelestia-shell", "2.6.0-1", "e2dfc152aa6767ff63ebb39f7733b8dc7e559b519459c6fe2dc3d41825cde87c",
    needs = ["caelestia-cli", "quickshell", "glibc", "gcc-libs", "ddcutil", "brightnessctl", "libcava", "networkmanager", "lm_sensors", "aubio", "libpipewire", "libqalculate", "power-profiles-daemon", "ttf-material-symbols-variable", "ttf-rubik-vf", "ttf-cascadia-code-nerd", "qt6-base", "qt6-declarative", "qt6-imageformats", "qt6-multimedia", "qt6-m3shapes-git", "swappy", "fish", "bash"],
    description = "The desktop shell for the Caelestia dotfiles")
chaotic("caffeine", "2.10.1-2", "b461d00a24adfd00696735f77b1860e9b6d5bd54da66b013c79bd18dcdb00866", arch = "any",
    needs = ["gtk3", "libayatana-appindicator", "python", "python-ewmh", "python-gobject", "python-xlib"],
    description = "Keep your computer awake")
chaotic("caffeine-ng", "4.3.2-2", "6eab360708821c1e16e63c00d29a23beaf401ad09ff0e6aca245c6ec3f96b5c6", arch = "any",
    needs = ["python-gobject", "python-pyxdg", "python-dbus", "python-click", "python-ewmh", "gtk3", "libnotify", "python-setproctitle", "python-wheel", "python-pulsectl", "libindicator-gtk3", "libayatana-appindicator"],
    description = "Status bar application able to temporarily inhibit the screensaver and sleep mode.")
chaotic("caja-open-any-terminal", "0.8.2-1", "b7ace61660efcffdb1517807e51de491abf2219adb2648971598937488ebec9f", arch = "any",
    needs = ["python-caja"],
    description = "context-menu entry for opening other terminal in nautilus")
chaotic("cambalache", "1.2.0-1", "d4fbdb0317295cb806b6b5baabacf913c976df0197062f3335ac2a500965aeef",
    needs = ["at-spi2-core", "cairo", "dconf", "gdk-pixbuf2", "glib2", "graphene", "gtk3", "gtk4", "gtksourceview5", "harfbuzz", "hicolor-icon-theme", "libadwaita", "libepoxy", "libhandy", "libxkbcommon", "pango", "pixman", "python", "python-gobject", "python-lxml", "wayland", "webkit2gtk-4.1", "webkitgtk-6.0", "wlroots0.20"],
    description = "A new RAD tool for Gtk 4 and 3")
chaotic("candy-icons-git", "r1387.750fe2c-1", "a062986d551280d85f24e7da0088af605f1f301443b339b47984d2797f57e79b", arch = "any",
    description = "Sweet gradient icons")
chaotic("cantata", "3.5.0-1.4", "8ea7e018774d7de68d772e3863b3e3f8ba8fd978786cceee5bc2d752f4727122",
    needs = ["qt6-base", "qt6-multimedia", "qt6-svg", "libcdio-paranoia", "libmtp", "libmusicbrainz5", "libcddb", "taglib", "libebur128", "media-player-info", "mpg123", "udisks2", "ffmpeg", "kitemviews", "karchive", "avahi", "gcc-libs", "zlib", "glibc"],
    description = "Qt6 graphical client for Music Player Daemon (MPD), nullobsi fork")
chaotic("capnproto-java", "0.1.16-1.2", "a01e2897e0b1f7e7b090f399d4be78d254955351919bea65d3dae9e2a7472c12",
    needs = ["capnproto"],
    description = "Cap'n Proto for Java")
chaotic("caprice32-git", "4.5.0.r892.g5fb4644-1", "744337cdd672504d975d3da7020ea32c7f836ee584fd93a8ec44db71899581ad",
    needs = ["sdl2-compat", "freetype2"],
    description = "An emulator of the Amstrad CPC 8bit home computer range (CPC 464, 664, 6128)")
chaotic("captive-browser-git", "r20.9c707dc-1", "6523215302b02795bcc5b3231def7996e864afc63f55951fa703345cdd69721e",
    description = "A dedicated Chrome instance to log into captive portals without messing with DNS settings")
chaotic("carburetor", "5.1.1-1.1", "cf048ea4b48fd882d648bb2ef9c0e92865e1da2d3382f580071f1f59c175616b", arch = "any",
    needs = ["python", "python-gobject", "python-pycountry", "gtk4", "glib2", "libadwaita", "tractor"],
    description = "Graphical settings app for tractor in GTK")
chaotic("carla-git", "2.5.10.r544.g97a9e07-1.6", "36f1218318774ed99c0b87a8991136cbaa68eac079b36f870baf3214027cef29",
    needs = ["alsa-lib", "glibc", "hicolor-icon-theme", "libglvnd", "libx11", "libxcursor", "libxrandr", "python-pyqt6", "sdl2-compat", "qt6-base", "qt6-svg", "fluidsynth", "liblo", "file", "libsndfile"],
    description = "Audio Plugin Host")
chaotic("cassandra", "5.0.9-1.1", "b561f37077336b5c66ee5fac42d0620efaca84bac78d465620698b0c560f5c17", arch = "any",
    needs = ["jdk17-openjdk"],
    description = "Apache Cassandra NoSQL database")
chaotic("cassette", "0.2.5-1", "d164ce0130882a307f4eba4983a49b0932cae7164ce490525bef9ac2df46d1bc",
    needs = ["cairo", "dconf", "gdk-pixbuf2", "glibc", "glib2", "gst-plugins-good", "gstreamer", "gtk4", "json-glib", "hicolor-icon-theme", "libadwaita", "libsoup3", "libgee", "libxml2", "sqlite", "webkitgtk-6.0", "xdg-desktop-portal-wlr"],
    description = "GTK4/Adwaita application that allows you to use Yandex Music service on Linux operating systems")
chaotic("castor", "0.9.0-4", "23b4b64de6aff4d59ec2d2c8949c56573f5a068cd72b1d05587037ab3a7b01de",
    needs = ["glibc", "libgcc", "at-spi2-core", "cairo", "gdk-pixbuf2", "gtk3", "openssl", "pango"],
    description = "A Gemini, Gopher and Finger protocol client")
chaotic("catia-git", "r1062.78b0307-1.5", "a2473263735e9273a4a4280838b98f01439a5dfb1a8c6063cc3c0f83b9310edd",
    needs = ["python-pyqt5"],
    description = "Catia is a nice and simple JACK Patchbay, with integrated JACK Transport.")
chaotic("catppuccin-cursors-mocha", "2.0.0-1", "1ff51e0ecd2a3718a2612a0a7d6337ac54db39d18cede710050e81ed10330aa2", arch = "any",
    description = "Soothing pastel mouse cursors - Mocha")
chaotic("catppuccin-frappe-grub-theme-git", "r54.0a37ab1-1", "84cc52f01a2b8b479baaf5c71f061a16e75be16f3868bfe0c2328b0dbf061497", arch = "any",
    description = "Soothing pastel theme for GRUB2 -- Frappe colorscheme")
chaotic("catppuccin-latte-grub-theme-git", "r54.0a37ab1-1", "b40842af753a21ae4da45904c3d5aaefdb82cf2389558a171eb8da5186867b68", arch = "any",
    description = "Soothing pastel theme for GRUB2 -- Latte colorscheme")
chaotic("catppuccin-macchiato-grub-theme-git", "r54.0a37ab1-1", "326e9b4f4703e353e033c0c896d4ca77705303c40ebbbd0330782214ced0ef14", arch = "any",
    description = "Soothing pastel theme for GRUB2 -- Macchiato colorscheme")
chaotic("catppuccin-mocha-grub-theme-git", "r54.0a37ab1-1", "4428ac3080c5da206dcf4ee6b513f181ce8b541c84ca1712b76384b42b563e4e", arch = "any",
    description = "Soothing pastel theme for GRUB2 -- Mocha colorscheme")
chaotic("catt", "0.13.3-1", "fba54c0da8d02072f718fd0179a001e6c3385bc7094e03533a52088a0849b290", arch = "any",
    needs = ["python-click", "python-ifaddr", "python-pychromecast", "python-requests", "yt-dlp"],
    description = "Cast All The Things allows you to send videos from many, many online sources to your Chromecast.")
chaotic("ccd2cue", "0.5-1.2", "fb5e0759f9af6f53a678d8347695931814e2ab6152b4048663c2d7eb7c137747",
    needs = ["glibc"],
    description = "Convert CloneCD cuesheets (.ccd) to less-compatible CDRWIN cuesheets (.cue).")
chaotic("celt", "0.11.3-7.1", "2aa6e92c6b21a975e2627755cfed230baf98e35c34d072acc34b28773bb02305",
    needs = ["libogg"],
    description = "Low-latency audio communication codec")
chaotic("cemu-git", "2.6.r437.gfa7a265-1", "a3b6caabfc97689e21a2aadafc6889ad53a3762534842f867bedb750702a93b5",
    needs = ["glslang", "bluez-libs", "boost-libs", "openssl", "curl", "gtk3", "glib2", "libsm", "speexdsp", "libusb", "wayland", "libx11", "zlib", "zarchive", "libzip", "zstd", "pugixml", "sdl3"],
    description = "A Wii U emulator")
chaotic("cfs-zen-tweaks", "1.3.0-1.2", "fed8e09155fe539e66fce621280496f4376255e39ed965ca97695005018bd47f", arch = "any",
    needs = ["gawk", "bash", "systemd-compat"],
    description = "Script tweak CFS for desktop interactivity")
chaotic("chaotic-keyring", "20251028-1", "1496d7505f192bd98691135f364ffe3b4d4541b27c1391ac41e8694f83dda20d", arch = "any",
    needs = ["archlinux-keyring"],
    description = "Chaotic-AUR PGP keyring")
chaotic("chaotic-mirrorlist", "20260428-1", "d7594bdb7d9be96d2536e84b1e441c28cef8610d9ef8576168f9aca33f132287", arch = "any",
    description = "Chaotic-AUR mirrorlist to use with Pacman")
chaotic("chaotic-neofetch-git", "7.1.0.r166.gccd5d9f5-1.1", "6f857a9e9b62f29d953ea89b6a1beb52addff5778c76cb29ea52feed9c633331", arch = "any",
    needs = ["bash", "gawk", "viu"],
    description = "A CLI system information tool written in BASH that supports displaying images.")
chaotic("chatterino2-7tv-git", "2.5.6.r117.ge4c3787-1", "159549e84370d1e21a4d9633b43c7bac1600e034b30ed71a181f6076d6675cff",
    needs = ["hunspell", "libnotify", "qt6-base", "qt6-svg"],
    description = "A fork of Chatterino2 with built-in support for 7tv emotes")
chaotic("chatterino2-git", "2.5.5.r380.g136f441-1", "c610c4d629fb18d79604570171f7c81262ebeda24d5dad3e9eac4dbcf85c223b",
    needs = ["qt6-base", "qt6-tools", "boost-libs", "openssl", "qt6-imageformats", "qt6-svg", "libnotify", "hunspell"],
    description = "Second installment of the Twitch chat client series \"Chatterino\", dev/git version")
chaotic("cheat", "5.1.0-1", "65cebcafec794cfe517bd62442f187f64525a6d7a1ffe3e1eb73bd2e19e470c7",
    needs = ["glibc"],
    description = "Allows you to create and view interactive cheatsheets on the command-line")
chaotic("check-broken-packages-pacman-hook-git", "r113.13c09ce-1", "83f8d40bfb468e254164965c0af0e5ad8d734c7188ac310c261d69a04a80ffff",
    needs = ["gcc-libs"],
    description = "Pacman hook to check for broken packages")
chaotic("chiaki-ng", "1.10.1-1.2", "e0bba318a9b8d1d9ea7d760e76f3beae1be3dd192f355cb87d3cd1dfc0d5455a",
    needs = ["curl", "ffmpeg", "fftw", "glibc", "hicolor-icon-theme", "hidapi", "json-c", "libevent", "libgcc", "libplacebo", "libstdc++", "miniupnpc", "openssl", "opus", "qt6-base", "qt6-declarative", "qt6-svg", "qt6-webengine", "sdl2-compat", "speexdsp"],
    description = "Free and Open Source PlayStation Remote Play Client")
chaotic("chirp-next", "1:20261218-1", "09a08672cdb3d4f1c577b493f28e0355202e82d8086956c76c1edd0f9b5e5c44", arch = "any",
    needs = ["python", "python-pyserial", "python-requests", "python-suds", "python-yattag", "python-wxpython", "python-lark-parser"],
    description = "GUI tool for programming ham radios")
chaotic("chkrootkit", "0.59-1", "c38a798e4bd8e490e0d58f02fd030b63fc7c5304d816300909b4d22018068d7d",
    description = "Locally checks for signs of a rootkit")
chaotic("chocolate-doom", "3.1.1-1", "ab0c2af4268989a573fdf8181e964868d6a63bbd4293de7fe4996266c5f25e3b",
    needs = ["libpng", "libsamplerate", "sdl2_mixer", "sdl2_net"],
    description = "Historically-accurate Doom, Heretic, Hexen, and Strife ports.")
chaotic("choosenim", "0.8.16-1", "0b13a8cab9436b142879f05240eab1279e0047147c9e09eb39663b562a5c368a",
    needs = ["curl", "glibc"],
    description = "Installs different versions of Nim compiler and tools and switches between them")
chaotic("chromaprint-fftw", "1.6.2-1", "43b382489f14b8b0f2ce9d48b7fc26baa4c8af2690bf697f2b2e682f2cc02610",
    needs = ["fftw", "glibc", "libgcc", "libstdc++"],
    description = "Library for extracting fingerprints from any audio source (uses fftw for FFT calculations instead of ffmpeg)")
chaotic("chrome-remote-desktop", "159.0.8154.7-1", "ca4d5fec5a917366a81d50cebecab0b6ab2748624e7308b89db9da3a07113715",
    needs = ["dbus", "gtk3", "libutempter", "libxss", "libxtst", "mesa", "nss", "python-dbus", "python-packaging", "python-psutil", "python-pyxdg", "xf86-video-dummy", "xorg-server-xvfb", "xorg-setxkbmap", "xorg-xauth", "xorg-xdpyinfo", "xorg-xrandr"],
    description = "Access other computers or allow another user to access your computer securely over the Internet")
chaotic("chromedriver", "159.0.8154.112-1", "2acd34a0efeb8b8f7c5924b4390d5afdeac1df20c03303214de3d193c62abeae",
    needs = ["alsa-lib", "gtk3", "libcups", "libxss", "libxtst", "nss", "xdg-utils"],
    description = "Standalone server that implements the W3C WebDriver standard (for google-chrome)")
chaotic("chromium-extension-web-store", "1.5.5.4-1", "eb89cc28fa6d047c01a871a5614dba25b226627d80c0e776c1041233acb1d85e", arch = "any",
    description = "chromium web store extension (for ungoogled-chromium)")
chaotic("chromium-widevine", "1:4.10.3112.0-1", "a695b0f197696d7ec9403a5fa38357b5dd5662e21b41f9a5427e916218af83ac",
    needs = ["gcc-libs", "glib2", "glibc", "nspr", "nss"],
    description = "A browser plugin designed for the viewing of premium video content")
chaotic("cie-middleware-bin", "1.4.3.12-1", "44658265216bb7f968999a12185cbcbb0208853581d3189781bbe52fd3782cd8",
    needs = ["gcc-libs", "glibc", "openssl", "jdk-openjdk", "pcsclite"],
    description = "Middleware della CIE (Carta di Identità Elettronica) per Linux - Upstream Release")
chaotic("cine", "1.9.3-1", "dd72e64b83d0a60ee84a917f9b9755b3758694dbdfbb132687379e7384fb13fc", arch = "any",
    needs = ["gtk4", "libadwaita", "mpv", "python-gobject", "python-mpv", "python-pillow"],
    description = "Video Player for Linux")
chaotic("circle-flags", "2.7.0-2", "06d7cb6482ab88cbb22d3e6c361c17e6730c35ee3ea83539e532f27c3705d6dd", arch = "any",
    description = "A collection of circular flags in SVG format")
chaotic("ckb-next-git", "1:0.6.2.r164.ge22eaf2f-1", "750e77dd139a3732c40dafd280bcb481bbe2044635485db94d367b762324fb80",
    needs = ["qt6-base", "hicolor-icon-theme", "quazip-qt6", "qt6-tools", "qt6-wayland", "libxcb", "xcb-util-wm", "python", "python-pyqt6", "wayland-protocols"],
    description = "Corsair Keyboard and Mouse Input Driver, git master branch")
chaotic("clamav-gui", "1.5.1-1", "97cae782b4aa98cced68f2b77ed67aa74abf39630c20a3ac9d98bbce34a662f9",
    needs = ["clamav", "hicolor-icon-theme", "qt6-base"],
    description = "Graphical user interface for clamav and freshclam with an integrated service menu for Konqueror/Dolphin to scan files directly from your file manager.")
chaotic("clamav-unofficial-sigs", "8.0.0-1", "1ffd9f02666853a92d812fba84b80add5191720eb63a0585f96f3e68743813d1", arch = "any",
    needs = ["clamav", "rsync", "bind", "curl"],
    description = "ClamAV Unofficial Signatures Updater")
chaotic("clash-geoip", "202612170015-1", "df11810575a73ee26734a920e96c8e02e7aa3bd57874dc30708e014791c49767", arch = "any",
    description = "GeoIP files for Clash")
chaotic("clash-verge-rev", "2.5.10-3", "dba1759d4db7f8ab7b3b201b8a6f3f50af61192dcdb7ac1b27706a24f1c8cc92",
    needs = ["webkit2gtk-4.1", "gtk3", "libayatana-appindicator", "mihomo", "zstd"],
    description = "Continuation of Clash Verge | A Clash Meta GUI based on Tauri")
chaotic("clasp-cl-git", "3.0.1.r493.g21a490defc-1", "840b0eff5d6f512102670cff36a48dc62ba25ba0d7ca5f0110518e75cc8d662d",
    needs = ["boost", "expat", "fmt", "gmp", "libbsd", "libedit", "clang", "libelf", "libffi", "llvm", "ncurses", "zlib"],
    description = "Bringing Common Lisp and C++ Together")
chaotic("claude-code", "2.1.353-1", "d1a4a305a6552ae17257ce9af8dc2c0d9f883f649cdcff942bf2aa539a04152b",
    needs = ["bash"],
    description = "An agentic coding tool that lives in your terminal")
chaotic("claude-desktop", "19.39161.4-1", "84743f617deb7c4ebffac3fc8067849e2dc7121079a8f3521de9f87faba616a3",
    needs = ["alsa-lib", "at-spi2-core", "bubblewrap", "cairo", "dbus", "expat", "gcc-libs", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "libcap-ng", "libcups", "libdrm", "libnotify", "libpipewire", "libseccomp", "libsecret", "libx11", "libxcb", "libxcomposite", "libxdamage", "libxext", "libxfixes", "libxkbcommon", "libxrandr", "libxtst", "mesa", "nspr", "nss", "pango", "socat", "systemd-libs", "util-linux-libs", "virtiofsd", "xdg-desktop-portal", "xdg-utils", "qemu-system-x86", "edk2-ovmf"],
    description = "Official Claude AI desktop app from Anthropic — Chat, Cowork, and Claude Code")
chaotic("clifm-git", "1.29.r23.g8d079f3e-1", "f75e1d263a6f763c830f7a7425a53e074959cd12a88862cae1033251e9b7c5ee",
    needs = ["libcap", "readline", "acl", "file"],
    description = "The command line file manager (development version)")
chaotic("clight", "4.11-1.5", "961ff202e4908956d936aa05d5d7982ede1059f1db976fc2e49b72a4bbf1d874",
    needs = ["clightd", "gsl", "hicolor-icon-theme", "libconfig", "popt"],
    description = "A C daemon that turns your webcam into a light sensor. It can also change display gamma temperature, dim your screen and set your dpms.")
chaotic("clightd", "5.9-1.2", "6567f2fc0d8eb60f6eddb5089656fe601a827b8bbf2998cc4875c24172858285",
    needs = ["ddcutil", "libdrm", "libiio", "libjpeg-turbo", "libmodule", "libusb", "libx11", "libxext", "linux-api-headers", "libxrandr", "polkit", "systemd-libs", "wayland"],
    description = "Bus interface to change screen brightness and capture frames from webcam.")
chaotic("clipboard-manager-git", "0.1.0.r96.g0713b86-1", "8402f28b1d4d8a756021a3ece8d3aeda0116b0733f311866460ee2d39e1a6536",
    needs = ["cosmic-applets", "sqlite"],
    description = "Clipboard manager for COSMIC™")
chaotic("clipboard-sync", "0.2.0-1.1", "965f40252f9732e77849f058e63deda552b039ef4c1acda5e4c8546b1598fd53",
    needs = ["libxcb"],
    description = "Synchronizes the clipboard across multiple X11 and wayland instances running on the same machine.")
chaotic("clipman", "1.6.5-1", "64355aa67e6c4cb42996deda9478fbef157b3a6f03a370ff64eb4c53e3c5fd5b",
    needs = ["wl-clipboard"],
    description = "A simple clipboard manager for Wayland")
chaotic("clipse", "1.2.1-1", "486cd33c198ef713833123e1159599ea70ea61701875d6c7bb8ac1dcc2da079b",
    needs = ["glibc"],
    description = "A configurable TUI clipboard manager for Unix, built for wayland")
chaotic("cloudflare-warp-bin", "2026.9.3927.0-1", "4e94a690535b286fe06f3a5947b7d46d82b5f95640c545891d4a2bb1dd891703",
    needs = ["at-spi2-core", "ayatana-ido", "cairo", "curl", "dbus", "fontconfig", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "harfbuzz", "hicolor-icon-theme", "libayatana-appindicator", "libayatana-indicator", "libdbusmenu-glib", "libepoxy", "libgcc", "libsoup3", "libstdc++", "nftables", "nspr", "nss", "pango", "tpm2-tss", "webkit2gtk-4.1", "zlib"],
    description = "Cloudflare Warp Client")
chaotic("cmake-extras-git", "1.10.r2.g31a7914-1", "7f7ff43ff5dab03d6a849ed6a1ed23b73f9ce420ce4522ee3e7dd08ee2483a7d", arch = "any",
    needs = ["cmake", "python", "bash"],
    description = "A collection of add-ons for the CMake build tool")
chaotic("cnijfilter2", "6.81-1", "edcff983a89c871c936d0bd0687a691e85104a83f8c8205e7fb3235d49d83e27",
    needs = ["cups", "libxml2", "ghostscript"],
    description = "Canon IJ Printer Driver for Linux")
chaotic("cnrdrvcups-lb", "1:6.40.1.05-2", "eb3089ff4cad11a2176e0ade2b24122b7c984a28bceb0e16a8f64a8f5f2d3f73",
    needs = ["libcups", "glibc", "libstdc++", "glib2", "hicolor-icon-theme", "libjpeg6-turbo", "gtk3"],
    description = "CUPS Canon UFR II LIPSLX CARPS2 printer driver for LBP iR MF ImageCLASS ImageRUNNER Laser Shot i-SENSYS ImagePRESS ADVANCE printers and copiers")
chaotic("cobang", "2.13.0-1", "cf76272bf7c600b4a2862ee902818669a8b0ee0524a0831e28236cb61f065d3f", arch = "any",
    needs = ["gst-plugin-gtk4", "gst-plugins-good", "gst-python", "gstreamer", "gtk4", "libadwaita", "libndp", "libnm", "libportal", "libportal-gtk4", "libpwquality", "polkit", "python-gobject", "python-logbook", "python-pillow", "python-qrcode", "zbar"],
    description = "A QR code scanner desktop app for Linux")
chaotic("cockroachdb-bin", "26.2.15-1", "a68956c16c320ca3409104b0b1ec480639ad450d134537614e3504f04c3ebf8f",
    needs = ["glibc", "bash"],
    description = "Cloud-native, distributed SQL database")
chaotic("code-features", "1.119.0-1", "c727e91542708dc092c692081b7e6c4db44c5b6c44ab5c703363be792e03f451", arch = "any",
    needs = ["code", "python", "gnome-keyring"],
    description = "Unblock some features in Code OSS")
chaotic("code-marketplace", "1.119.0-1", "5df358df4e9d7399e03a358936c1cf50c64c242cbad900d9ff2046126c2156fd", arch = "any",
    needs = ["code", "python"],
    description = "Enable vscode marketplace in Code OSS")
chaotic("codeblocks-svn", "25.03.r14054-1", "4c8d678efe175495881a7159bb76d56611bc51ce737aa8bf9de7afe32ccef406",
    needs = ["glibc", "gcc-libs", "glib2", "bash", "gtk3", "wxwidgets-gtk3", "wxwidgets-common", "zlib", "bzip2", "hicolor-icon-theme", "hunspell", "boost-libs", "fontconfig", "gdk-pixbuf2", "cairo", "at-spi2-core", "harfbuzz", "pango", "libx11"],
    description = "An open source and cross-platform C/C++ IDE")
chaotic("codelite-unstable", "18.5.0-1", "d4d9ea435fdc7099534d9b68ca68b8f8d08782a54dbddc4b7d39ab1beed80971",
    needs = ["wxwidgets-gtk3", "wxwidgets-common", "libedit", "libssh", "zlib", "mariadb-libs", "ncurses", "patch", "uchardet", "hunspell", "glibc", "libstdc++", "libgcc", "glib2", "python", "openssl", "sqlite"],
    description = "Cross platform IDE for C, C++, Rust, Python, PHP and Node.js written in C++")
chaotic("codon-bin", "0.20.9-1", "88eef0721a9d80a973a6b89910b2c7ba62da3cdd2cf559cc14c4cb8a26452265",
    needs = ["cython", "gcc-libs", "python-astunparse", "python-setuptools", "bash"],
    description = "High-performance, zero-overhead, extensible Python compiler using LLVM")
chaotic("collabora-office-bin", "26.04.6.4-1", "5ea968b2473852240caf59915667f7510cfb83cbd47ea97fe0edee74ec2ae1cb",
    needs = ["qt6-base", "qt6-declarative", "qt6-positioning", "qt6-webchannel", "qt6-webengine", "qt6-websockets", "fontconfig", "glib2", "hicolor-icon-theme", "mpdecimal", "nspr", "nss", "util-linux-libs", "zlib"],
    description = "Collabora Office - Qt6 desktop document editor powered by Collabora Online (unofficial third-party build, not provided by Collabora)")
chaotic("colloid-catppuccin-gtk-theme-git", "2026.08.08.r0.g6c2dc65-1", "5cb89d4ae4813121454810a1fb7e1e1f92a566c7bc483b16e2ba57420f9f2dca", arch = "any",
    description = "Gtk Catppuccin theme for Linux")
chaotic("colloid-catppuccin-theme-git", "2026.08.10.r0.ge3a8f89-1", "f56cfc799e8cb0a56b417b5e60e61a74559cbaf695a4f40a3c40818fa917499f", arch = "any",
    needs = ["gtk-update-icon-cache", "hicolor-icon-theme"],
    description = "Catppuccin icon theme for Linux desktops")
chaotic("colloid-cursors-git", "2026.08.10.r0.ge3a8f89-1", "3e13665342484e7945cfc47baa8c35e6cfb461881d8f70ab4246bcf81a22f264", arch = "any",
    description = "An x-cursor theme inspired by Colloid theme and based on capitaine-cursors")
chaotic("colloid-dracula-gtk-theme-git", "2026.08.08.r0.g6c2dc65-1", "0c7e8800ae1a706ca25aed10ce703c24ce1cbe2151b2e437e831ca4db3ee9bc8", arch = "any",
    description = "Gtk Dracula theme for Linux")
chaotic("colloid-dracula-theme-git", "2026.08.10.r0.ge3a8f89-1", "40498bb20cfff913939c97b7e498cd7c94d32bbcf52466bdfb87b27067696c09", arch = "any",
    needs = ["gtk-update-icon-cache", "hicolor-icon-theme"],
    description = "Dracula icon theme for Linux desktops")
chaotic("colloid-everforest-gtk-theme-git", "2026.08.08.r0.g6c2dc65-1", "c9c0322b2cfa27af0aadbe5fe7b842bfbcd2ab96b57cb0371297e51187657453", arch = "any",
    description = "Gtk Everforest theme for Linux")
chaotic("colloid-everforest-theme-git", "2026.08.10.r0.ge3a8f89-1", "f7daeb24f6befb5e4b6d20780cc7321f0fde183e237ab0cfaf69574e136febec", arch = "any",
    needs = ["gtk-update-icon-cache", "hicolor-icon-theme"],
    description = "Everforest icon theme for Linux desktops")
chaotic("colloid-gruvbox-gtk-theme-git", "2026.08.08.r0.g6c2dc65-1", "dd44958970450e60629dc2fd70ca34054ad09d465fc9d4e0641b58db1434c68a", arch = "any",
    description = "Gtk Gruvbox theme for Linux")
chaotic("colloid-gruvbox-theme-git", "2026.08.10.r0.ge3a8f89-1", "d4fca7338a970f15bf865505dbbd8d4ca03a69ec1d346a4682e19df92ab2c909", arch = "any",
    needs = ["gtk-update-icon-cache", "hicolor-icon-theme"],
    description = "Gruvbox icon theme for Linux desktops")
chaotic("colloid-gtk-theme-git", "2026.08.08.r0.g6c2dc65-1", "d579142c9e253fa02fb009816c9952adc8d5a2a86c62b253fe8ff2d30b1ce079", arch = "any",
    description = "Gtk theme for Linux")
chaotic("colloid-icon-theme-git", "2026.08.10.r0.ge3a8f89-1", "ca4f5ac6ad1c315c92def4a7d36ba2f529d036f9388f33509b4b1011a8664584", arch = "any",
    needs = ["gtk-update-icon-cache", "hicolor-icon-theme"],
    description = "Icon theme for Linux desktops")
chaotic("colloid-nord-gtk-theme-git", "2026.08.08.r0.g6c2dc65-1", "201045e914ae0a200036b61dec345e243589774d075b18ec572ab00adeea066f", arch = "any",
    description = "Gtk Nord theme for Linux")
chaotic("colloid-nord-icon-theme-git", "2026.08.10.r0.ge3a8f89-1", "08f37b6948cc90c3e24eb84d085a425dcd4994aa913c4ba9454e376e8089faf4", arch = "any",
    needs = ["gtk-update-icon-cache", "hicolor-icon-theme"],
    description = "Nord icon theme for Linux desktops")
chaotic("comaps", "2026.11.07_16-1", "bd81a8427d11346b7cd287a7be88d2b58acc3fe0acdf7cc5ef0f687672e25bb0",
    needs = ["freetype2", "glibc", "harfbuzz", "hicolor-icon-theme", "icu", "libglvnd", "qt6-base", "qt6-positioning", "zlib"],
    description = "CoMaps: Offline Hike, Bike, Trails and Navigation")
chaotic("compiz", "0.9.14.2-12.8", "3fbee8caeaf7a3e6aee73e4b774224b273d0e35c0599345895730b7d0ae11896",
    needs = ["glibmm", "glu", "gtk3", "libice", "libnotify", "libsm", "libwnck3", "libxslt", "metacity", "protobuf", "python", "python-cairo", "python-dbus", "python-gobject"],
    description = "Composite manager for Aiglx and Xgl, with plugins and CCSM")
chaotic("compressonator-git", "4.6.0.r0.g095a143a-1", "8f5ef30ce71013d6dcf85c3dfb3076ad252d688342edadea8c066c4dd891b7c3",
    needs = ["glibc", "openexr", "libstdc++", "libgcc"],
    description = "Tool suite for Texture and 3D Model Compression, Optimization and Analysis")
chaotic("conserve-git", "24.8.0.r323.g32ed734c-1.1", "ebc599fee7624eab1b865fb6ffdf731e2397dd974618a433fa1282ae7e780eb2",
    needs = ["openssl", "zlib"],
    description = "Robust portable backup tool written in Rust (git)")
chaotic("consolekit", "2.0.0-1", "429d30bc37cd688ce8edf1751b37928611a9d0e4d0720115fa302e769b8875a8",
    needs = ["dbus", "glib2", "libx11", "polkit-consolekit", "udev", "zlib", "python"],
    description = "A framework for defining and tracking users, login sessions, and seats")
chaotic("converternow-bin", "4.7.1-1", "ddc8df78895011e940e887d66f4b1a1a4a241c9573bfcc7c9be5b81814ebf24c",
    needs = ["gtk3"],
    description = "The Unit Converter app: easy, immediate and multi-platform (binary release)")
chaotic("convey", "51.0-1", "5c7c593ef95126c5091b062ca7965772dd19a26ca568ab643f6c010b6edfca29",
    needs = ["evolution-data-server", "enchant", "folks", "gcr-4", "gmime3", "gnome-online-accounts", "gst-plugins-bad-libs", "gstreamer", "gtk4", "icu", "iso-codes", "json-glib", "libadwaita", "libgee", "libgoa", "libical", "libpeas-2", "libsecret", "libsoup3", "libstemmer", "libunwind", "libxml2", "libytnef", "gnome-keyring", "snowball", "sqlite", "webkitgtk-6.0"],
    description = "Email application built around conversations for the GNOME desktop.")
chaotic("coreimage", "5.0.0-1.7", "b22c872ff41dd4dcee2acfe125e746ecae9f87e03e1615206f3f8121af3e4410",
    needs = ["qt6-base", "hicolor-icon-theme", "libcprime"],
    description = "An image viewer from the C Suite")
chaotic("corekeyboard", "5.0.0-1.7", "ba9bd3f7b44ae21187f0583d7b30f6711e04c032f0b77b9a1c63a9f8811a5bee",
    needs = ["qt6-base", "hicolor-icon-theme", "libcprime", "libxtst", "libx11"],
    description = "A virtual keyboard for X11 from the C Suite")
chaotic("corepad", "5.0.0-1.7", "287dd650f98efc43e7b94d24ead75374dd9b66be40378f988acb5e53c265578b",
    needs = ["qt6-base", "hicolor-icon-theme", "libcprime"],
    description = "A document editor from the C Suite")
chaotic("corepaint", "5.0.0-1.7", "daf9bfaee0a3be41866a6b9c9298134c5cb49e673c1e98626a197b1a98bcfb72",
    needs = ["qt6-base", "hicolor-icon-theme", "libcprime"],
    description = "A paint app from the C Suite")
chaotic("corepdf", "5.0.0-1.7", "2365d2d56b7d4c306cc4b55c8303aaf3a350dee8c76b03bf57696cfde4c94975",
    needs = ["qt6-base", "poppler-qt6", "hicolor-icon-theme", "libcprime", "qdocumentview", "cups", "djvulibre"],
    description = "A PDF viewer from the C Suite")
chaotic("cosmic-app-library-git", "1.12.0.r3.gdec4bd6-1", "db3e7cd496bf3dc6984bfbe1641a857a45560ac3b7022f485077c92593cac39f",
    needs = ["cosmic-icons-git", "libxkbcommon"],
    description = "An application launcher for the COSMIC desktop")
chaotic("cosmic-applet-arch", "1.1.2-2", "d09629613f057e7a5e9ea231da5ea4a384b71c03fb43930157a00986f454b393",
    needs = ["cosmic-icon-theme", "git", "pacman-contrib", "openssl", "libxkbcommon"],
    description = "COSMIC applet to display Arch Linux package status")
chaotic("cosmic-applets-git", "1.12.0.r11.g645a634-1", "befac04e8bb3649b3bc52d25adeb16cd727a2190d7e4d777b90fd75550d82c6f",
    needs = ["cosmic-icons-git", "dbus", "libinput", "libpipewire", "libpulse", "libxkbcommon", "systemd-libs", "util-linux"],
    description = "Applets for COSMIC Panel")
chaotic("cosmic-bg-git", "1.12.0.r1.ga07580f-1", "e9f19af225a4f7dd2ff00d839978a4ebfb45f32bddfaaff2c483b5b509d9c26d",
    needs = ["cosmic-icons-git", "dav1d", "libxkbcommon"],
    description = "COSMIC session service which applies backgrounds to displays.")
chaotic("cosmic-comp-git", "1.12.0.r58.gc907151-1", "ce5816349c508e6eac991234be5a3274e0697f21a25ba05049bf2d1ccba2ba97",
    needs = ["fontconfig", "libdisplay-info", "seatd", "libinput", "libxcb", "libxkbcommon", "mesa", "pixman", "systemd-compat", "wayland"],
    description = "Compositor for the COSMIC desktop environment")
chaotic("cosmic-ctl", "1.6.0-2", "df4ff176bc7c325362ef23ac61f3996f3c7b02107e997bc4587ef71b2c9c7d2a",
    needs = ["libgcc"],
    description = "CLI for COSMIC Desktop configuration management")
chaotic("cosmic-edit-git", "1.12.0.r3.g6af0502-1", "a38b2b370e4e8d2115189b82d3b411c0a943052d14216881cbfcce3e7edf71ab",
    needs = ["cosmic-icons-git", "libxkbcommon", "oniguruma", "wayland"],
    description = "Text editor for the COSMIC desktop")
chaotic("cosmic-ext-forecast-git", "r191.d466540-1", "c35b2987012e6a5b3014a6c798601f3df673e50c5c8ba6d17d9823de9bdd92dc",
    needs = ["hicolor-icon-theme", "libxkbcommon", "openssl"],
    description = "Weather app written in rust and libcosmic")
chaotic("cosmic-ext-tweaks-git", "0.2.7.r2.g9a4cf4e-1", "6087f3b64d80c0db384d0f7f1ed91ea0b2e9ef84c2c548d7bcb737b6cdccbc86",
    needs = ["hicolor-icon-theme", "libxkbcommon"],
    description = "A tweaking tool for the COSMIC desktop.")
chaotic("cosmic-files-git", "1.12.0.r3.g6f249f9-1", "bb5c754779412d348362d7e6d9c7d2d4c9f5aed1b43bd63c80de3704cd923f24",
    needs = ["cosmic-icons-git", "glib2", "gvfs", "libxkbcommon", "xdg-utils", "zstd"],
    description = "File manager for the COSMIC desktop environment")
chaotic("cosmic-greeter-git", "1.12.0.r6.g355fa90-1", "b6a7dd6dcaddf681e57564173af8620dfcf9a7575099f25997772ee31c2c2bef",
    needs = ["cosmic-comp-git", "cosmic-icons-git", "cosmic-randr-git", "dav1d", "dbus", "greetd", "libxkbcommon", "pam", "wayland"],
    description = "COSMIC greeter for greetd")
chaotic("cosmic-icons-git", "1.9.0.r1.gf1a282a-1", "e7df113cf7e55b65fa545c7feb1aed19eca04237f83c4cb6b41e6ecdf3bad571", arch = "any",
    needs = ["pop-icon-theme-git"],
    description = "System76 Cosmic icon theme")
chaotic("cosmic-idle-git", "1.11.0.r2.g63a1605-1", "3eb6b1221c9745a8a18128fe2ba98eeae04e5d2fdd74a8da4b69de24ea94f99e",
    needs = ["libxkbcommon", "wayland"],
    description = "Cosmic idle daemon")
chaotic("cosmic-launcher-git", "1.12.0.r1.g778f894-1", "d2f6c9b7dc80205c38ec288cc1d956764d72269bcf37e9d8219bd6791d8ae485",
    needs = ["cosmic-icons-git", "libxkbcommon", "pop-launcher-git", "wayland"],
    description = "Layer Shell frontend for Pop Launcher.")
chaotic("cosmic-notifications-git", "1.12.0.r3.ge96d61b-1", "c0efb912cdc02af995160864edbab77a7aeb6307de62f398a8a7282dacf066ba",
    needs = ["cosmic-icons-git", "libxkbcommon", "wayland"],
    description = "Layer Shell notifications daemon which integrates with COSMIC.")
chaotic("cosmic-osd-git", "1.12.0.r2.g064fdce-1", "2330b69905ff51578f575e23e58398050dc905b758242e6dc55901fb649e4f2b",
    needs = ["cosmic-randr-git", "libinput", "libpipewire", "libpulse", "libxkbcommon", "sound-theme-freedesktop", "systemd-libs", "wayland"],
    description = "COSMIC On-Screen Display")
chaotic("cosmic-osk-git", "r70.588a52b-1", "b62d0cead79f40f079dc1e5b053604947070124013fada31e1ec1e786b6f9a9b",
    needs = ["cosmic-icons-git", "libxkbcommon", "systemd-libs"],
    description = "COSMIC On-Screen Keyboard")
chaotic("cosmic-panel-git", "1.12.0.r13.g52b13c3-1", "c2be5ac6b8bc58dde86d326b68cd24772c7d2a3350e98189186aaef265e77fd1",
    needs = ["libxkbcommon", "wayland"],
    description = "XDG Shell Wrapper Panel for COSMIC")
chaotic("cosmic-player-git", "1.12.0.r8.gee12b32-1", "8a200f19bc4c47ffdd28161189cff042d5894b8d691810d2977b4e5b8e91a145",
    needs = ["gstreamer", "gst-plugins-good", "gst-plugins-base", "libxkbcommon"],
    description = "WIP COSMIC media player")
chaotic("cosmic-randr-git", "1.11.0.r2.g51d8089-1", "7dd0622f468c7e0054ff47177a5c3a705e6f23e052ef09f29a0293fbc5329f28",
    needs = ["wayland"],
    description = "Library and utility for displaying and configuring Wayland outputs")
chaotic("cosmic-screenshot-git", "1.11.0.r3.g0c7eb57-1", "1f8d346c3af45e0e32d267f5632c82cae3dbdbe8f9e6a0f4fb2f844ae54babc2",
    needs = ["cosmic-icons-git", "xdg-desktop-portal-cosmic-git"],
    description = "Utility for capturing screenshots via XDG Desktop Portal")
chaotic("cosmic-session-git", "1.12.0.r1.g3b7be8f-1", "c45437efef1e603a412bcb224bd95afa8306e8e9f5c17b3cde396c61dc96f798",
    needs = ["cosmic-app-library-git", "cosmic-applets-git", "cosmic-bg-git", "cosmic-comp-git", "cosmic-files-git", "cosmic-greeter-git", "cosmic-icons-git", "cosmic-idle-git", "cosmic-launcher-git", "cosmic-notifications-git", "cosmic-osd-git", "cosmic-osk-git", "cosmic-panel-git", "cosmic-randr-git", "cosmic-screenshot-git", "cosmic-settings-daemon-git", "cosmic-settings-git", "cosmic-workspaces-git", "libsecret", "noto-fonts", "gnome-keyring", "otf-fira-mono", "otf-fira-sans", "switcheroo-control", "ttf-opensans", "ttf-roboto-slab", "xdg-desktop-portal-cosmic-git", "xorg-xwayland"],
    description = "Session manager for the COSMIC desktop environment")
chaotic("cosmic-settings-daemon-git", "1.12.0.r9.g966416c-1", "4f561ba9e4d4bd92a46ea603e69628cf823ee611af4c55a9869623e707d2ecce",
    needs = ["acpid", "adw-gtk-theme", "cosmic-sound-theme-git", "libinput", "libpipewire", "libpulse", "libxkbcommon", "openssl", "pipewire-pulse", "systemd-libs", "wireplumber", "xdg-utils"],
    description = "Cosmic settings daemon")
chaotic("cosmic-settings-git", "1.12.0.r29.g43822e8-1", "c663a013c563adfd41c35a20a9f21cdece3a55f0e68417d05374b4795d6ca2e8",
    needs = ["accountsservice", "adw-gtk-theme", "cosmic-icons-git", "cosmic-randr-git", "cosmic-settings-daemon-git", "cosmic-theme-bundles-git", "dav1d", "fontconfig", "iso-codes", "libinput", "libpipewire", "libpulse", "libxkbcommon", "nm-connection-editor", "pipewire-pulse", "systemd-libs", "ttf-opensans", "wayland"],
    description = "The settings application for the COSMIC desktop environment.")
chaotic("cosmic-sound-theme-git", "1.9.0.r1.gbf5335f-1", "eb7b66d33549ef2971875f88afad1ecf3f4a2cf0fbf173a676b6e4d834d84142", arch = "any",
    description = "System76 COSMIC Sound Theme")
chaotic("cosmic-store-git", "1.12.0.r5.g1fc9007-1", "0a0f62981c3880084d74d23029cc74c23fa4860b38471c07b8e3ab1a5179a8d4",
    needs = ["archlinux-appstream-data", "cosmic-icons-git", "flatpak", "glib2", "libxkbcommon", "openssl", "wayland", "zstd"],
    description = "COSMIC App Store")
chaotic("cosmic-term-git", "1.12.0.r11.g82c36f0-1", "1bf28a8cbc130552af8747b81a4361daf15aef740f0195f2da4882c13109d419",
    needs = ["cosmic-icons-git", "libgcc", "libxkbcommon", "wayland"],
    description = "COSMIC Terminal Emulator")
chaotic("cosmic-theme-bundles-git", "r5.c5eb213-1", "305eb7601f2899b8f72db301084451cd02e09627544f9df56ba1ed5071271199",
    needs = ["cosmic-icons-git", "noto-fonts", "ttf-opensans"],
    description = "Built-in theme bundles for the COSMIC desktop environment")
chaotic("cosmic-wallpapers-git", "1.12.0.r3.gb68c1ef-1", "713fc5542d008db3014fa81ec498db06dd74bd72cf678a26052f560a3cce922a", arch = "any",
    description = "Wallpapers for the COSMIC Desktop Environment")
chaotic("cosmic-workspaces-git", "1.12.0.r7.g2d64914-1", "f0597708942d8f2b24156e1fa119eca327d4feb57b26ef09d7418a48c9702bc2",
    needs = ["cosmic-icons-git", "libinput", "libxkbcommon", "mesa", "wayland"],
    description = "Cosmic workspaces")
chaotic("coulr", "2.3.1-1", "7edbd0e2ea77ed79176d14e8da766dc22e7fd9c645a067d6cdb16ff20c12e485",
    needs = ["python-gobject", "libadwaita", "libportal-gtk4"],
    description = "Color box to help developers and designers")
chaotic("cozette-otb", "1.30.0-1", "ac79b6e2cc21c3dbc348e5c3bd34049a08cf1f6d8653a842c3035b0b0dbaa868", arch = "any",
    description = "A bitmap programming font optimized for coziness")
chaotic("cozy-audiobooks", "1.3.0-2.2", "6a84a851715e3db348e9506e2351e1a67a689ad7238f8ea8baca561246edf52d", arch = "any",
    needs = ["appstream-glib", "libhandy", "libdazzle", "desktop-file-utils", "gst-python", "gstreamer", "gtk4", "libadwaita", "python-dbus", "python-distro", "python-requests", "python-pytz", "python-gobject", "python-mutagen", "python-cairo", "python-peewee", "gst-plugins-good", "python-apsw"],
    description = "A modern audio book player for Linux and macOS using GTK+ 3")
chaotic("cpr", "1.14.2-1", "a513f973e90fbf32ba6e55fc7d0cac97c36ac578b342f36e6e744510085cfc95",
    needs = ["curl"],
    description = "C++ Requests: Curl for People, a spiritual port of Python Requests.")
chaotic("cpu-x-git", "5.4.1.r0.gbef2c443-1", "1035026e01e6614c6c3fef2759e84d53c60cbd1301f577f9044a54328cbc38d2",
    needs = ["gtkmm3", "ncurses", "libcpuid", "pciutils", "libglvnd", "vulkan-icd-loader", "ocl-icd", "procps-ng"],
    description = "A Free software that gathers information on CPU, motherboard and more")
chaotic("cpuid", "20260503-1", "355f9cdcd49dc0f77307baa9a31c5f882ba494761c75a3f5408aacd0b837e89f",
    needs = ["glibc", "perl"],
    description = "Linux tool to dump x86 CPUID information about the CPU(s)")
chaotic("cpupower-gui", "1.0.0-5.5", "c2d1677926259d904ad811aa3e2884943ede54ac2ce5a7647ce5dd33a316e93e", arch = "any",
    needs = ["python", "gtk3", "hicolor-icon-theme", "polkit", "python-dbus", "python-gobject", "python-pyxdg", "libhandy"],
    description = "A GUI utility to set CPU frequency limits")
chaotic("crab-hole", "0.2.0-1", "c652bc6853cfe2a86ebb7e5b1b92251897ef4f10a8484963abbb393050cae68a",
    needs = ["libgcc"],
    description = "Pi-Hole clone written in rust using hickory-dns/trust-dns")
chaotic("crazydiskinfo", "1.1.0-2.3", "e6f9c2980095a64aebc86cd571a7b61e9c0aa8eea868c545e219583747dc644b",
    needs = ["libatasmart"],
    description = "An interactive TUI S.M.A.R.T viewer")
chaotic("creality-print-bin", "1:7.3.3.6465-1", "f1a85537e13a7ca050b84987213085a07579e0fadd97578912b3e1c4d9950dd6",
    needs = ["at-spi2-core", "bzip2", "cairo", "dbus", "fontconfig", "freetype2", "fribidi", "gdk-pixbuf2", "glib2", "glibc", "gst-plugins-base-libs", "gstreamer", "gtk3", "harfbuzz", "libatomic", "libdeflate", "libgcc", "libglvnd", "libice", "libsm", "libsoup3", "libstdc++", "libthai", "libtiff", "libx11", "libxext", "libxft", "libxkbcommon", "libxrender", "nspr", "nss", "bash", "wayland", "webkit2gtk-4.1", "zstd"],
    description = "3D slicer for Creality printers")
chaotic("crengine-ng", "0.9.15-1.1", "00f3af34e7ef9168ae0cd6f91380d94431339fa5b0a545a7843b0547d38f3144",
    needs = ["freetype2", "harfbuzz", "zlib", "zstd", "libpng", "libjpeg-turbo", "fribidi", "libunibreak", "libutf8proc", "fontconfig", "libwebp", "libjxl"],
    description = "crengine-ng is cross-platform library designed to implement text viewers and e-book readers")
chaotic("crispy-doom", "7.2-1", "095d9ff40a58ca9c6d0a0c1a8c3b2b0e3c80718b90a692862edbc061abecf848",
    needs = ["fluidsynth", "hicolor-icon-theme", "libpng", "libsamplerate", "sdl2_mixer", "sdl2_net"],
    description = "Vanilla-compatible enhanced Doom engine")
chaotic("crispy-doom-git", "7.2.r4.g0b35cc6a-1", "9c99b650968f620f83b8ca1efd99bc8786f1295446667757a7bf474ebee15b26",
    needs = ["sdl2-compat", "sdl2_mixer", "sdl2_net"],
    description = "Limit-removing enhanced-resolution Doom source port based on Chocolate Doom")
chaotic("crossover", "26.3.0-1.4", "f675995a367c941642e7ad2a0723d8365067c95ec97dd7a1680d4f0a5c5b79eb",
    needs = ["python", "desktop-file-utils", "python-gobject", "vte3", "python-cairo", "lib32-glibc", "lib32-libice", "lib32-libsm", "lib32-libx11", "lib32-libxext", "lib32-libxi", "lib32-freetype2", "lib32-libpng", "lib32-zlib", "lib32-lcms2", "lib32-libglvnd", "lib32-libxcursor", "lib32-libxrandr", "lib32-glu"],
    description = "Run Windows Programs on Linux")
chaotic("crowdsec", "1.8.3-1", "bb0967399a204906daaecddc45d7f14f4ef49ea595656bb58146f55cf8cd1e06",
    needs = ["bash", "glibc", "libgcc", "libstdc++", "re2"],
    description = "The open-source and collaborative security suite")
chaotic("crqt-ng", "1.0.15-5.4", "a3a313691ba762ffda345908221dca4bfe557a4541db510229108e13dbbbb0b9",
    needs = ["crengine-ng", "fribidi", "hicolor-icon-theme", "libunibreak", "qt6-base", "qt6-declarative"],
    description = "Cross-platform open source e-book reader using crengine-ng.")
chaotic("crudini", "0.9.6-2.1", "e066d9d94b5e393e9ac5edaa252402a14ef9eef05f3250dedc99a15d41fabd4b", arch = "any",
    needs = ["python", "python-iniparse-git"],
    description = "A utility for manipulating ini files")
chaotic("cryptomator", "1.20.0-1", "eb2f51e1832dc39badffa01b56f91a8995ed7adf5a3d7cecad76c2277d3b7478", arch = "any",
    needs = ["fuse3", "alsa-lib", "hicolor-icon-theme", "libxtst", "libnet", "libxrender"],
    description = "Multiplatform transparent client-side encryption of your files in the cloud.")
chaotic("crystal-dock-git", "2.16.r2.g14e7d88-1", "3a34c39e79c50f412a6383908ebca536ec935b38eec9b92c74793d296db7d12d",
    needs = ["qt6-base", "wayland", "layer-shell-qt"],
    description = "A cool desktop panel for Linux desktop")
chaotic("csxcad-git", "1:0.8.0.alpha1.r17.gff72b26-1", "b762c41b0513f509f4435f02279a2906fed97a36635f660b78a1e3903cd18665",
    needs = ["fmt", "fparser-git", "hdf5", "tinyxml", "verdict", "vtk"],
    description = "A C++ library to describe geometrical objects and their properties")
chaotic("cty", "3638-1", "d27bc9d679ec904b2b50d76249dffc546d36313cb56757b0e3d6e3312b740662", arch = "any",
    description = "The package represents databases of entities (countries), prefixes and callsigns that are used by amateur (ham) radio logging software - CONTESTING VERSION.")
chaotic("cudatext-git", "1.242.1.5.r1.g88d80f3-1", "92ef02f08b86037852fc5afec189887ff07b63d0feec538815e774ca4db4bdb6",
    needs = ["python", "qt6pas"],
    description = "Text editor written in Free Pascal with Lazarus (Qt6)")
chaotic("cura-bin", "5.14.1-1", "f38a92bbf65ca7baf19967bd72368d84a3a88e7002a30e44ed2bfffe00eaafa7",
    needs = ["fuse2", "xdg-desktop-portal"],
    description = "State-of-the-art slicer app to prepare your 3D models for your 3D printer")
chaotic("curlew", "0.2.5-4.3", "b8805d635c6325c74c8e4a3588a0982aa9df571584c2be710afcd5f24c3ff92f", arch = "any",
    needs = ["python", "python-gobject", "python-dbus", "python-pyxdg", "xdg-utils", "ffmpeg", "mediainfo"],
    description = "Easy to use, Free and Open-Source Multimedia converter for Linux in Python")
chaotic("cutechess", "1.5.1-1.1", "bc31f4445eee392eed4170c8efceb8c011c94c00db2371df71d1aa85ff194b05",
    needs = ["hicolor-icon-theme", "qt6-5compat", "qt6-base", "qt6-svg"],
    description = "Tools for working with chess engines")
chaotic("cvc5", "1.4.1-1", "e1daa3589f5b8ade5a1b9219d7a9e321834f7cb373a15b33c9ba9d455c939176",
    needs = ["gmp", "cadical", "libpoly", "symfpu-cvc5", "libedit", "libbsd", "mpfr"],
    description = "An open-source automatic theorem prover for Satisfiability Modulo Theories (SMT) problems")
chaotic("cvise-git", "2.12.0.r315.g7f7d6e9-1", "0337e5eb343723e7202bcf09e8b9d4b5baea85a08a4001be374b1c95c4709fb7",
    needs = ["clang", "flex", "python-chardet", "python-jsonschema", "python-msgspec", "python-pebble", "python-psutil", "python-zstandard", "tree-sitter-cli", "unifdef", "python"],
    description = "Super-parallel Python port of the C-Reduce")
chaotic("cyberchef-electron", "10.19.4-1.1", "517a1d0c120ca30d4f770d8e18462649b38bf166f049b4a441e2cae09882a682", arch = "any",
    needs = ["electron"],
    description = "The Cyber Swiss Army Knife (unofficial Electron wrapper).")
chaotic("czkawka-cli", "12.0.2-1", "f8d2e6c8fe462956436ac798f96ac37048489e9b7afa29b7d2f027fbebb97661",
    needs = ["dav1d", "glibc", "libgcc", "libheif"],
    description = "Multi functional app to find duplicates, empty folders, similar images etc. (CLI)")
chaotic("czkawka-gui", "12.0.2-1", "8a888ae0e0c962b042124734ab361670b2245ab070daa5cba19caecc4aeddafa",
    needs = ["dav1d", "glibc", "libgcc", "libheif", "gdk-pixbuf2", "glib2", "gtk4", "hicolor-icon-theme"],
    description = "Multi functional app to find duplicates, empty folders, similar images etc. (Desktop App) (Deprecated)")
chaotic("dahdi-linux-git", "3.4.0.rc1.r21.g276c914-1.20", "13fb6bf8372f05f09c38ff0ab3ad16a6b10cb1ddc8909905ea142e1ff7f97767",
    needs = ["dahdi-tools", "libusb", "linux", "perl"],
    description = "DAHDI drivers for Asterisk (Digium, OpenVox, Allo and Yeastar cards)")
chaotic("dahdi-tools", "3.4.0-2", "f6870d1a5fa02061e8b469f3f55d8ab53f95d5a6d462785e5ae0df287f3f1bce",
    needs = ["dahdi-linux-git", "libnewt", "libusb", "perl"],
    description = "DAHDI tools for Asterisk (Digium, OpenVox, Allo and Yeastar cards)")
chaotic("darkly-qt6-git", "0.5.49.r26.g4f9dbbf-1", "7eca95e276ec8b3ca0c4590ff68120a7d7e18c076e72f8b473508956cfd50890",
    needs = ["frameworkintegration", "hicolor-icon-theme", "kcmutils", "kcolorscheme", "kconfig", "kcoreaddons", "kdecoration", "kguiaddons", "kiconthemes", "kwindowsystem", "qt6-declarative"],
    description = "Modern style for KF6/Qt6 applications (fork of Lightly)")
chaotic("darktable-git", "5.7.0.r2748.ga2432bf6d2-1", "92b58fd71035ef4ef6c454fab75901e4f4967c47b08e01f765225c0a8f356c28",
    needs = ["colord-gtk", "exiv2", "gmic", "graphicsmagick", "iso-codes", "jasper", "lensfun", "libavif", "libgphoto2", "libjpeg-turbo", "libjxl", "libsecret", "lua54", "openexr", "openjpeg2", "openmp", "osm-gps-map", "potrace", "pugixml", "zlib"],
    description = "Utility to organize and develop raw images")
chaotic("das-keyboard-q", "4.3.0-1", "6483065b702f13696c50cb8d83c7e0b3f244337ebaeaff14d6b1945df37020e5",
    needs = ["alsa-lib", "at-spi2-core", "bash", "cairo", "dbus", "expat", "glib2", "gtk3", "libcups", "libdrm", "libx11", "libxcb", "libxcomposite", "libxdamage", "libxext", "libxfixes", "libxkbcommon", "libxrandr", "mesa", "nspr", "nss", "pango"],
    description = "Software for Das Keyboard 5Q, 5Qs, 4Q")
chaotic("dasel", "3.12.1-1", "1ec1a4ca3804f7b6ff43c91c2c94975dc3a21332389dd6e7d7ec43e2714e8692",
    needs = ["glibc"],
    description = "Select, put and delete data from CSV, HCL, INI, JSON, KDL, NDJSON, TOML, XML and YAML files with a single CLI tool")
chaotic("dashbinsh", "0.1-5.1", "5edee4394ed93cbad1493e7686015366c06c149dceace01c35e5e0c874584479", arch = "any",
    needs = ["dash"],
    description = "Relink /bin/sh to dash")
chaotic("davs2", "1.7-1.2", "e321a12a9e1e07678f56a1f6352d7b724d70d7f29f05099acdfaa6f1bda39f20",
    needs = ["glibc"],
    description = "Open-Source decoder of AVS2-P2/IEEE1857.4 video coding standard")
chaotic("dcamprof", "1.0.6-1.2", "c01512eee557fa003c9ee4b29c31ab8b9c8fe3041dde650ca02432188149eba9",
    needs = ["lcms2"],
    description = "A digital camera profiling tool")
chaotic("dcraw-thumbnailer", "0.1.0-1", "67a4ac48a718614650e92cd6f25f0074a54f7384616c0ef84d74e98a38488912", arch = "any",
    needs = ["dcraw", "gdk-pixbuf2"],
    description = "RAW thumbnailer using dcraw")
chaotic("ddcci-driver-linux-dkms", "0.4.5-1.1", "02b6f306a54e960a8662f3879339a6d4539101ea3bba9a5bb8b5e30487e150d5",
    needs = ["dkms"],
    description = "A pair of Linux kernel drivers for DDC/CI monitors (DKMS)")
chaotic("ddcci-driver-linux-dkms-git", "1:0.4.5.r8.gbbb7553-2", "b06fb876041d0383f21fe65ba46590f9ab2032045b9490f56d907ab9eefb262a",
    needs = ["dkms"],
    description = "A pair of Linux kernel drivers for DDC/CI monitors (DKMS) - git version")
chaotic("ddnet", "20.2.1-1", "b34df49b71efceba63b0fe8d2f068b0c81b2ae02874a15a132ef42c46d3193ba",
    needs = ["freetype2", "opusfile", "curl", "glew", "wavpack", "ffmpeg", "libnotify", "miniupnpc", "sqlite", "mariadb-libs", "vulkan-icd-loader"],
    description = "A Teeworlds modification with a unique cooperative gameplay.")
chaotic("deadbeef", "1.10.3-1.2", "6a7ec87e0e4703bde2f81ea71c4af1a13fa38f18e258b990d6ec7e2f65009064",
    needs = ["gtk3", "alsa-lib", "jansson", "libdispatch", "flac"],
    description = "Modular GTK audio player for GNU/Linux")
chaotic("deadd-notification-center-git", "2.1.1.r4.g6c3de46-1", "77b78fe436257012ce24f60410a8a806cee5f4ee5a3739969ac1d1c80ea68d27",
    needs = ["gobject-introspection-runtime", "gtk3"],
    description = "Customizable notification-daemon with notification center")
chaotic("debtap", "3.6.3-1", "fbec1ea90c00cc9c6b6b24ea7f336b3506ac44af306aa4e0f22eb5fd4e1ee575", arch = "any",
    needs = ["bash", "binutils", "pkgfile", "fakeroot", "namcap"],
    description = "A script to convert .deb packages to Arch Linux packages, focused on accuracy. Do not use it to convert packages that already exist on official repositories or can be built from AUR!")
chaotic("decent-sampler-bin", "1.46.0-1", "1f853d5e6b2ed80edd1b74de07ca66d5665a0103f417418632cbc743bb13542e",
    needs = ["alsa-lib", "freetype2"],
    description = "a sampling plugin that allows you to play samples in the Decent Sampler format")
chaotic("deckcraft", "0.20.0-1", "882bff58ba1cdd3416505fe44734b404b83bab02ffbddeca0368dd1ef6e2f0af",
    needs = ["alsa-lib", "glibc", "hicolor-icon-theme", "libgcc"],
    description = "vibe coded clean-room reimplementation of Microsoft PowerPoint")
chaotic("decklink-sdk", "1:16.6-1", "0c9f30dc35f7c165f5a3500ee41939a08f82457ab33469fc05c846368823b8b1", arch = "any",
    description = "Blackmagic DeckLink SDK")
chaotic("dee", "1.2.9-16.1", "071e66581c2d7c507d4aa7cb2b74857063222b38c8bf0b8e7a66c336806bf68e",
    needs = ["glib2", "icu"],
    description = "Model to synchronize multiple instances over DBus")
chaotic("delft-icon-theme-git", "1.15.r0.gdd693fcf-1.3", "cacee9525f37cba15b98a28f91595bfd05f3b20ace61c7de6831d9aea97fe2dd", arch = "any",
    needs = ["gtk-update-icon-cache", "librsvg"],
    description = "Continuation of Faenza icon theme with up to date app icons")
chaotic("delta-shell-git", "r338.9e26360-1", "e67cec0f8e4f0d66d75781fcd70ed37068be896adfee97e0b74ed47005487e57",
    needs = ["wireplumber", "networkmanager", "dart-sass", "wl-clipboard", "upower", "libadwaita", "aylurs-gtk-shell", "libastal-meta", "libastal-niri-git"],
    description = "A Desktop Shell for Niri and Hyprland")
chaotic("dendrite", "0.15.2-1", "688631743c1180ea14347a089e1ec2fb24bb9ce47b080362994bd1754a25e80e",
    description = "A second-generation Matrix homeserver written in Go")
chaotic("denise", "3.0-1", "70c8e0dbc20f365dfd2e7f4407f6ea6f2212eadc478b129b53b9a3d06c974df0",
    needs = ["gtk3", "openal", "libpulse", "libusb"],
    description = "Highly accurate C64/Amiga emulator")
chaotic("densify", "0.4.2-1", "0cd44f517787a63441bc5487415f7bd6e6a5494aa6a80740640c03e40ce4e70e", arch = "any",
    needs = ["ghostscript", "hicolor-icon-theme", "python-gobject", "xorg-xrandr"],
    description = "GTK+ application to easily compress pdf files using Ghostscript")
chaotic("depot-tools-git", "r12915.9c3cbc719d-1", "e9a50da476a13822b9825ebc518e4beda2cc6adbd98dab7e8b44e5cb9c8d2027", arch = "any",
    needs = ["bash", "git", "python"],
    description = "Tools for working with Chromium development")
chaotic("designcraft", "0.22.0-1", "a88cb26ab61df3b810c213d59d95a0c5ec2f7dd24eff4ce4ae7ca31ffa72427e",
    needs = ["glibc", "hicolor-icon-theme", "libgcc"],
    description = "vibe coded clean-room reimplementation of Adobe InDesign")
chaotic("desmume-git", "0.9.14.r433.gb549f71-1", "9e8ee9a0be82fcc038f2ffb12c35c6ed82096c607545f6115cd8fad0aee0b796",
    needs = ["gtk3", "openal", "libpcap", "sdl2-compat", "soundtouch", "zlib"],
    description = "Nintendo DS emulator")
chaotic("detect-it-easy-git", "4.0.0.r216.g653cbf0-1", "159cad3d81226d848367a8188d6e4f495180f066aac4a9daf950cfb425e75f9d",
    needs = ["hicolor-icon-theme", "qt6-5compat", "qt6-base", "qt6-declarative", "qt6-svg"],
    description = "Program to determine types of files")
chaotic("deutex", "5.2.3-1", "d60db1785f7f10c2cf541bc44e176cfd81aedbe13bdcf65e7a195b40bb12c7a9",
    needs = ["libpng"],
    description = "Composer and decomposer for Doom, Heretic, Hexen, Strife WAD files")
chaotic("devbox", "0.23.1-1", "8eee60d2b48c7e8ebfb5c11c7b75d210a8f6ff80dbcb48d1c8bb9c3f6b1b7852",
    needs = ["nix"],
    description = "A cli tool to easily create isolated shells and containers")
chaotic("dfl-applications", "0.3.0-1.2", "6e2b24938f33ed3238ec577d6bc19dadc650aff009816538a3f7676f50ed28a6",
    needs = ["qt6-base", "dfl-ipc"],
    description = "A class that extends QApplications")
chaotic("dfl-ipc", "0.3.0-1.2", "e89a4017ce59b3b034f1a94616a3481027952677f2b99b3b9400ad1867f0e40d",
    needs = ["qt6-base"],
    description = "A very simple set of IPC classes for inter-process communication")
chaotic("dfl-login1", "0.3.0-1.2", "90fc283c03889bca8d1a9215141b78ad3dd78f08298113c502353c8e4665fc11",
    needs = ["qt6-base"],
    description = "Implementation of systemd/elogind for DFL")
chaotic("dfl-utils", "0.3.0-1", "dbc721e407b0fa79236981f2399ffb8c172edaf1f52af097bcb35cb0f182ee80",
    needs = ["qt6-base"],
    description = "Some utilities for DFL")
chaotic("dfl-wayqt", "0.3.0-2.6", "72ef158e1aa10d8bdf6aaac31f1e8e2a081261bc9c2352f9467b44f9e23a78f3",
    needs = ["qt6-base", "qt6-wayland", "wayland-protocols", "wayland"],
    description = "A Qt-based wrapper for various wayland protocols")
chaotic("digital", "0.31-5.1", "75027c5177b10376592bbc5d365fe401d04bce929f6ed4c870f3b83462f44051",
    needs = ["fontconfig", "jdk-openjdk"],
    description = "A digital logic designer and circuit simulator.")
chaotic("dino-git", "0.5.1.r114.g9f3a973-1", "209ccfeedd422b0628e62ed2073626e568a2dec4b6f5bfed6c8f7e34793211d8",
    needs = ["glib2", "glib-networking", "gtk4", "gpgme", "libgee", "libgcrypt", "libsoup3", "sqlite", "qrencode", "libomemo-c", "gst-plugins-base", "gst-plugins-good", "gst-plugin-gtk4", "webrtc-audio-processing", "libnice", "libsrtp", "libadwaita"],
    description = "Modern XMPP (Jabber) chat client written in Vala")
chaotic("diodon", "1.14.0-1", "3699ad527b38d6487750fcf21c1d881b68e8d2bdeeea9f3a2b2d81f15be6b7bd",
    needs = ["gtk3", "libayatana-appindicator", "libpeas", "zeitgeist"],
    description = "GTK+ clipboard manager")
chaotic("discimagecreator-git", "20260101.r46.ge5fc422-1", "1eb192afcb59793411c6c64469cd32c94899aa2fe0f670f16a7d370b161a8e9d",
    needs = ["libarchive", "openssl", "zlib"],
    description = "A disk image creation tool supporting a large number of formats")
chaotic("discord-chat-exporter-cli", "2.48-1", "58d2e7dac9bedd168d6d5363bd4fafdb76e61680794b103dd8ba751e02883613",
    needs = ["dotnet-runtime-10.0", "discord-chat-exporter-core"],
    description = "Exports Discord chat logs to a file - CLI")
chaotic("discord-chat-exporter-core", "2.48-1", "974edb6e4b586a2caff75b85f85501025447048fe5c9268637e1e32ddd1d0612",
    needs = ["dotnet-runtime-10.0"],
    description = "Exports Discord chat logs to a file - Core")
chaotic("discord-chat-exporter-gui", "2.48-1", "dc014c84848acc21538fd7e317827c29f2d69ac9f16857d81de13c5e57be19ff",
    needs = ["dotnet-runtime-10.0", "discord-chat-exporter-core", "bash"],
    description = "Exports Discord chat logs to a file - GUI")
chaotic("discord-game-sdk", "3.2.1-1.1", "f429dbaf35012126393dc175b2590098986325eb0c405b1c3f619e58e2eea4ec",
    needs = ["gcc-libs"],
    description = "Discord game SDK")
chaotic("discord-ptb", "1.0.236-1", "1c594aa12b9ff43d59b46f8acf353e60d942ca689530d73fb0b7788800c40623",
    needs = ["libnotify", "libxss", "nspr", "nss", "gtk3"],
    description = "All-in-one voice and text chat for gamers - public test build")
chaotic("discord-rpc", "1:3.4.0+r10+g963aa9f-1", "4ca348141a4158034e8501c07696e696d7662943d2c6df44c3145e37c38245e6",
    needs = ["gcc-libs", "glibc"],
    description = "Discord Rich Presence library")
chaotic("discover-overlay", "0.7.8-1.2", "0516586a85e549cca1dbb9a5d59d55d477944d4b73745851c42c19df3c21d284",
    needs = ["gtk3", "libappindicator-gtk3", "python-gobject", "python-pyxdg", "python-requests", "python-websocket-client", "python-cairo", "python-pillow", "python-xlib", "python-setuptools", "python-pulsectl-asyncio"],
    description = "Yet another Discord overlay for Linux written in Python using GTK3")
chaotic("dislocker", "0.7.4-1", "a2fa576bd8e585e0dceb8192546fb684be6112cd8c20cc1c34697f91333402a0",
    needs = ["fuse3", "mbedtls3", "ruby"],
    description = "Read/write BitLocker-encrypted volumes")
chaotic("displaylink", "6.4-1", "85048635f3f96d85075bbf5d0ad5592df38502e49accb224de7ede77edab1069",
    needs = ["evdi-dkms", "libusb"],
    description = "Linux driver for DisplayLink devices")
chaotic("dnglab-git", "0.8.0.r652.gf8be529-1", "8222de41246104ca022dc3469bd0abbed1a021488b9a32d7c674b53134ea9d1a",
    needs = ["glibc", "libgcc"],
    description = "Camera RAW to DNG file format converter")
chaotic("dnslookup-git", "1.12.0.r0.gce7d398-1", "ec636cb29782ea83431d647efb533a34c04674d3f71e15a14834081c6945cdb6",
    needs = ["glibc"],
    description = "Simple command line utility to make DNS lookups to the specified server")
chaotic("dockbarx", "2:1.0beta4-1.2", "43751cee424afb785f450e0f3e5c66997a0f1c5a7d873c81c383415287bb7d04", arch = "any",
    needs = ["libkeybinder3", "python-cairo", "python-dbus", "python-gobject", "python-pillow", "python-xlib", "python-pyxdg"],
    description = "TaskBar with groupping and group manipulation")
chaotic("docker-credential-atcr", "0.1.4-2", "2454322f468961bef27f8a967b6c7f87e585573cd65d91c5677744115932049c",
    needs = ["glibc"],
    description = "Docker credential helper for ATCR (AT Container Registry)")
chaotic("docker-credential-secretservice-bin", "0.9.14-1", "76262fda15f3cecfbe839584b9046a5e0dc589a87678a09815a3384f2115201f",
    description = "Store docker credentials using the D-Bus Secret Service")
chaotic("docker-rootless-extras", "29.10.2-1", "ff66dbe39b74ba72812af9159e89bf002077d3202b3bece4474059c21b462dd3", arch = "any",
    needs = ["docker", "rootlesskit", "bash"],
    description = "Extras to run docker as non-root.")
chaotic("dolphin-emu-git", "2609.r391.g6402b99-1", "9f36a656f8d4d565b77978d8a03019a0de13f697518b4a3b3693530d7d769aab",
    needs = ["alsa-lib", "bluez-libs", "bzip2", "enet", "hidapi", "ffmpeg", "libevdev", "fmt", "libglvnd", "xz", "libpulse", "libspng", "libudev", "libusb", "libx11", "libxi", "libxrandr", "lz4", "lzo", "miniupnpc", "pugixml", "qt6-base", "qt6-svg", "sdl3", "speexdsp", "xxhash", "zlib-ng", "zstd"],
    description = "A Gamecube and Wii emulator")
chaotic("dolphin-emu-primehack-git", "2606.r7.g35313d1-1.3", "380f7ede934c4cd5f8f182887936cb93345e089924d33e4754e1e66942bb7da8",
    needs = ["alsa-lib", "bluez-libs", "bzip2", "enet", "hidapi", "ffmpeg", "libevdev", "fmt", "libglvnd", "xz", "libpulse", "libspng", "libudev", "libusb", "libx11", "libxi", "libxrandr", "lz4", "lzo", "miniupnpc", "pugixml", "qt6-base", "qt6-svg", "sdl3", "speexdsp", "xxhash", "zlib-ng", "zstd"],
    description = "A Gamecube and Wii emulator with mouselook controls")
chaotic("doomrunner", "1.9.2-3", "03c65da8864f3273d6697fd0f9161ffb66ae721774616d0174e4cca10d55fb59",
    needs = ["qt6-base", "minizip"],
    description = "Modern preset-oriented graphical launcher of ZDoom and derivatives")
chaotic("doomseeker-qt6-git", "1.5.3.r44.g95e79ef-1", "bd13bcf2a8e654821f5e6b58dc0f1b983db45c8edcb983ec24b91c9d51c1dc5a",
    needs = ["bzip2", "qt6-base", "qt6-multimedia", "zlib"],
    description = "A cross-platform Doom server browser")
chaotic("dosbox-staging", "1:0.83.1-1", "20852407feb1b3702ec48de33bde18690ed3da747643e5b4bcfdc39a92b69811",
    needs = ["sdl2-compat", "sdl2_net", "sdl2_image", "opusfile", "alsa-lib", "libpng", "iir1", "hicolor-icon-theme", "speexdsp", "libslirp", "fluidsynth", "munt", "zlib-ng", "libglvnd", "asio"],
    description = "DOS/x86 emulator focusing on ease of use. Based on DOSBox")
chaotic("dosbox-x", "2026.12.01-1", "d3e060ecc4dc0a304c54ed44f2a9378e94d78e2c4a9ee7c9f4716d36d321d017",
    needs = ["fluidsynth", "libxkbfile", "libpng", "libxrandr", "mesa", "ffmpeg", "physfs", "libslirp", "libpcap"],
    description = "x86 emulator with builtin DOS, with patches with more features")
chaotic("dosbox-x-git", "22641.05b0cfa68-1", "ca92564b6c9aa1437f04cab176d0246ed9dd7db6424e379f3f66fa65057b04a1",
    needs = ["fluidsynth", "libxkbfile", "libpng", "libxrandr", "mesa", "ffmpeg", "physfs", "libslirp"],
    description = "x86 emulator with builtin DOS, with patches with more features")
chaotic("dotnet-host-bin", "11.0.1.sdk101-1", "14333853c5e4f55b38996304eafaabc4002715f865afb9feb05e1fab7857e16c",
    needs = ["libgcc", "libstdc++", "glibc"],
    description = "A generic driver for the .NET Core Command Line Interface (binary)")
chaotic("dotnet-runtime-bin", "11.0.1.sdk101-1", "8e97bea428cfbc21f00ba85faaebd971b4e888c79a0b1ee18a6a7f18e28835cb",
    needs = ["dotnet-host", "libgcc", "libstdc++", "glibc", "icu", "krb5", "libunwind", "zlib", "openssl"],
    description = "The .NET Core runtime (binary)")
chaotic("dotnet-sdk-bin", "11.0.1.sdk101-1", "300fe7597ae856dbbbbf8d0c6a096c9c85e55ab22210b28846971e89cc20a647",
    needs = ["glibc", "libgcc", "libstdc++", "dotnet-runtime-bin", "dotnet-targeting-pack-bin"],
    description = "The .NET Core SDK (binary)")
chaotic("dotnet-targeting-pack-bin", "11.0.1.sdk101-1", "5f445ff7a65c91961173c87ae537ff9b8c97b0b6882c12af3e9042e767fb1137",
    description = "The .NET Core targeting pack (binary)")
chaotic("downgrade", "12.0.4-1", "d87c299ddda709206411f7b0d72b7dc9770c32abd8b083d0c7af5bd8d4f5bca2", arch = "any",
    needs = ["pacman-contrib", "fzf"],
    description = "Bash script for downgrading one or more packages to a version in your cache or the A.L.A.")
chaotic("downloader-cli", "0.3.4-0.3", "dbebff8bd68fcf079f1bc41508a17b4530fd3ac7f548a83b6509e57b700db6da", arch = "any",
    needs = ["python", "python-urllib3"],
    description = "A simple downloader with an awesome progressbar")
chaotic("dracula-colors-xfce4-terminal", "1.2-2", "4969b0eb6b356821c5a03f9aace2ec4582869c5e7082461873caa101c1927f0d", arch = "any",
    needs = ["xfce4-terminal"],
    description = "Dark theme for xfce4-terminal")
chaotic("dracula-cursors-git", "4.0.0.r148.g71640b9-1", "d0072405f67e5f78e05bdeeed41a474dd08342b59dfcdaf3e13348ea30961305", arch = "any",
    description = "Dracula theme cursors")
chaotic("dracula-grub-theme-git", "r11.0e721d9-1.1", "94957717b61794ca5f7a230fe293f6c23458948dff8d2af2b9771e376e534178", arch = "any",
    needs = ["grub"],
    description = "Dark theme for GRUB Bootloader")
chaotic("dracula-icons-git", "1:1.0.0.r24.gde2a8ed-1", "017423a4adf73082e82fced38782f1a85b446d3ef1f5ede7ed4faaee594559c1", arch = "any",
    description = "Dark icons theme for Linux desktops (development version)")
chaotic("dracula-xresources-git", "r12.539ef24-1.1", "737a9c167c20265382f24e56c8b1d473199113b09b50df9a60aa2b9e68643bb9", arch = "any",
    description = "Dark theme for X11 applications")
chaotic("dragon-drop-git", "1.2.0.r18.gfe0711d-1", "a0c1fe7480241246bd9657b84a6df31a53c6a7c56ce14d5d14b022c918059aa3",
    needs = ["gtk3"],
    description = "Simple drag-and-drop source/sink for X or Wayland")
chaotic("drawpile", "2.3.1-1", "faf7af2c99c29f3cdc5d8e395156c3a68ec51bce48b61e0760f2380524f0dc95",
    needs = ["ffmpeg", "libsodium", "libwebp", "zlib", "libzip", "zstd", "qt6-multimedia", "qt6-svg", "qt6-websockets"],
    description = "Collaborative drawing program specially made for use with pen tablets")
chaotic("driverctl", "0.121-1", "87abba94073415b91ecbd2c965bbc214ba468e9c7a5a9b5f3741075cd47e9749", arch = "any",
    needs = ["bash"],
    description = "Device driver control utility")
chaotic("droidcam", "1:2.2.0-1", "966ce5649d98bd207b78516cd8bb16096fe47479ca09905c66d059261e387343",
    needs = ["alsa-lib", "ffmpeg", "glib2", "glibc", "gtk3", "libappindicator-gtk3", "libjpeg-turbo", "libusbmuxd", "libx11", "pango", "speex", "v4l2loopback-dkms"],
    description = "A tool to turn your phone/tablet into a wireless/usb webcam")
chaotic("droidcam-obs-plugin", "2.5.1-1", "2e043a7fc046121b1dcc3bbf7621c2343e8cc1a58dc8647ecbc3669a8102352c",
    needs = ["obs-studio", "ffmpeg", "libusbmuxd", "libjpeg-turbo", "libimobiledevice", "glibc", "libgcc", "libstdc++"],
    description = "DroidCam camera source plugin for OBS Studio")
chaotic("dropbox", "274.4.4905-1", "1bc078a545d65d5a77ee0a8fad95c28adde6f01db3bc18e598374d91516c6384",
    needs = ["libsm", "libxslt", "libxmu", "libxdamage", "libxrender", "libxxf86vm", "libxcomposite", "fontconfig", "dbus"],
    description = "A free service that lets you bring your photos, docs, and videos anywhere and share them easily.")
chaotic("ds4u", "0.1.3-2", "69129dfa7f1053c90b6ea91f5421f99dcafab6a3d0abe7ec175ccd24b9c69e71",
    needs = ["hidapi", "libxkbcommon", "openssl"],
    description = "DualSense 4 You — DualSense controller manager for Linux")
chaotic("ds4u-git", "r76.g58eb799-1", "e58d5962945e459900e86b0e12baabfd269bf7024d3fb2114aa6e440fdb933e6",
    needs = ["hidapi", "libxkbcommon", "openssl", "alsa-lib"],
    description = "DualSense 4 You — DualSense controller manager (git)")
chaotic("dsda-doom", "0.30.2-1", "96916d273d7957454799c0951233de8c6b9b066f85ed7555ff18dc14c51c5d2f",
    needs = ["fluidsynth", "glu", "libmad", "sdl2_image", "sdl2_mixer", "sdl2_net", "libxmp", "portmidi", "libzip"],
    description = "Fork of PrBoom+ with extra tooling for demo recording and playback, with a focus on speedrunning")
chaotic("dsda-doom-git", "r9902.5a2f7208b-1", "f7d7e7f7ad0eee6dc49b10210151033b3e44dfc22184592175b87ccc0ed754d7",
    needs = ["fluidsynth", "glu", "libmad", "sdl2_image", "sdl2_mixer", "sdl2_net", "libxmp", "portmidi", "libzip"],
    description = "Fork of PrBoom+ with extra tooling for demo recording and playback, with a focus on speedrunning (git version)")
chaotic("dte", "1.11.1-1.1", "f67cc7e5be11cdbe6bb1942edb3bee9e3a0cf54779a5cbb601002ee1fb62fb1a",
    needs = ["glibc"],
    description = "A small, configurable console text editor")
chaotic("dtv-scan-tables-git", "r1315.9d31c27-1", "5eb4c16f87aee0ea0a2107d2849ea4161dac7199251a20e2d85f9a22cdc47bfc", arch = "any",
    description = "Digital TV scan tables")
chaotic("dualsensectl-git", "0.7.r10.gd3ae2fa-1", "7691f138467bf9cce83912faea71e30ccaa84f73252a5cecc72b91226d6dc3ae",
    needs = ["dbus", "hidapi"],
    description = "Tool for controlling PS5 DualSense controller")
chaotic("duckstation-gpl", "0.1.7465-6", "bbc79e5ac7308941c566d47365fa596e806ebbb9eed4d0eb1ab146d1ffc1f676",
    needs = ["libwebp", "libxrandr", "qt6-base", "sdl2-compat", "glslang", "spirv-tools"],
    description = "Playstation emulator")
chaotic("dumpasn1", "1:20210422.20220207-2.1", "7cae606a2f42bde42950987202f1042f5e6d037cdda6a87deb1c17c320255291",
    needs = ["glibc"],
    description = "ASN.1 object dump/syntax check program")
chaotic("duplicacy", "3.2.5-1", "3e879b002129417e3e203e5e59d6003f4e0d620c0e75c1e27bfab33d3de59628",
    needs = ["glibc"],
    description = "A new generation cloud backup tool based on lock-free deduplication")
chaotic("dux-qt-base-git", "0.4.88.r1037.gf87837a-1", "1faebb7f57a36812ce9b1e4fdb6916a621b4be6303e936f49c1619a82247ad9c",
    needs = ["cpptrace", "gcc-libs", "glib2", "libdrm", "libglvnd", "libpipewire", "libxcb", "libxkbcommon", "mesa", "pam", "polkit", "qt6-base", "qt6-declarative", "qt6-wayland", "wayland"],
    description = "Quickshell QML runtime as a shared library with a C entry point (git)")
chaotic("dux-shell-git", "2.1.0.r610.g77cb095-1", "746ec17ba6aefae4aea82b417946ca5432fcfede1b5e07dc4b130f890ffe651a",
    needs = ["dux-qt-base-git", "accountsservice"],
    description = "Desktop shell for wayland compositors built with Quickshell & GO (git)")
chaotic("dwarfs", "0.15.10-1", "06572a133c7de4a72e473987df60d8884cba317914b13d55d7ae1562e0c98857",
    needs = ["fuse3", "openssl", "boost-libs", "jemalloc", "xxhash", "fmt", "lz4", "xz", "zstd", "brotli", "libarchive", "flac", "glibc", "libgcc", "libstdc++"],
    description = "A fast high compression read-only file system")
chaotic("dwarfs-git", "0.15.3.r363.gfb2580c-1", "699d50823b512649fe7dda5dae819bfbbe52f16fd1fd2f4c542a99e8e0fe32a6",
    needs = ["boost-libs", "brotli", "double-conversion", "flac", "fmt", "fuse3", "gflags", "google-glog", "libarchive", "lz4", "openssl", "xxhash", "xz", "zstd"],
    description = "A fast high compression read-only file system")
chaotic("dwm", "6.8-3", "134cb679206a16fa8ae1c6ece869bffd98939281e52f89f4f89456b75c9e7367",
    needs = ["libx11", "libxinerama", "libxft", "freetype2"],
    description = "A dynamic window manager for X")
chaotic("dwm-git", "6.8.r16.gab7a337-1", "f5e44573d067062fbb56a41a11f880cc677c9588b84ff024562f07d3c5fbcd1e",
    needs = ["libx11", "libxinerama", "libxft"],
    description = "A dynamic window manager for X")
chaotic("dxvk-async-git", "3.2.1.r9.g882df46-1", "5017245808c9ac8c2bd99c9983579164bdf45a10910983a9e0a4fd8d07d9d64f",
    needs = ["bash", "vulkan-icd-loader"],
    description = "A Vulkan-based compatibility layer for Direct3D 9/10/11 - Windows DLL version")
chaotic("dxvk-mingw-git", "3.2.1.r9.g882df4655-1", "11da753a0576494c3e7d1c85a6c7448c0a01b137b8526b09224f50b3d3598a5c",
    needs = ["vulkan-icd-loader", "wine", "lib32-vulkan-icd-loader"],
    description = "A Vulkan-based compatibility layer for Direct3D 9/10/11 which allows running 3D applications on Linux using Wine. Windows DLL version)")
chaotic("dymo-cups-drivers", "1.4.0.5-5.1", "a4bdf7b4eb806df4d2b21bc06ddd10db83ba931bf9c9461c1d851a49648667b0",
    needs = ["libcups"],
    description = "Official Dymo supplied Linux Cups drivers for LabelWriter series")
chaotic("dynamic-wallpaper-editor", "2.7-3.1", "2862499ba190a245b80379592f98b813ce9a94195f6ea1a7b15ca3029941f5aa", arch = "any",
    needs = ["python", "hicolor-icon-theme", "dconf"],
    description = "Create or edit XML dynamic wallpapers (\"background slideshows\") for the GNOME desktop")
chaotic("easy-installer", "0.21.2-1.7", "8b0933cedbdd4c43d8f9799bbe4f62c8d2ce037b20d0701740e9e492e6e05a43",
    description = "The Easy Installer is a desktop application which helps users install Android /e/ (https://doc.e.foundation/what-s-e) on supported devices.")
chaotic("easyeffects-git", "8.3.3.r121.gdbfbd9a-1", "7d46a4602190aa1b55905c637daf80cc5573cc8a2070731f3c7d2fcadeb42f63",
    needs = ["breeze-icons", "fftw", "gsl", "kconfigwidgets", "kiconthemes", "kirigami", "kirigami-addons", "libbs2b", "libebur128", "libmysofa", "libsndfile", "lilv", "nlohmann-json", "pipewire-pulse", "qqc2-desktop-style", "qt6-base", "qt6-graphs", "rnnoise", "soundtouch", "speexdsp", "onetbb", "webrtc-audio-processing", "zita-convolver"],
    description = "Audio Effects for PipeWire applications")
chaotic("easystroke", "0.6.0-24.4", "dbdb12f669b3c7bd6a3df4942095bc96a39986a3d17264447093aa25d3945512",
    needs = ["gtkmm3", "boost-libs", "libxtst", "dbus-glib", "xorg-server"],
    description = "Use mouse gestures to initiate commands and hotkeys")
chaotic("easytether-bin", "0.8.9-1.1", "0cb2f734d4d3931acb521869fb9e092534fc34f0c8f492033989f87348fe89ef",
    needs = ["glibc", "libusb", "udev"],
    description = "Internet access via smartphone")
chaotic("ebou", "0.2.0-1.6", "7e2ae8f048f2e6b6b4959423303a3bb1333241feaa05098e58792640153a9e98",
    needs = ["cairo", "gcc-libs", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "libsoup3", "libxcb", "openssl", "pango", "webkit2gtk-4.1", "xdotool"],
    description = "A cross platform Mastodon Client written in Rust")
chaotic("eclipse-java-bin", "2:4.42-1", "ab6a8d78d2966a22112424d212d556b271127fba918785e12cd14252a7e6c407",
    needs = ["jdk-openjdk", "unzip", "webkit2gtk-4.1"],
    description = "Highly extensible IDE (Java version)")
chaotic("eclipse-mat", "1.17.0-1.1", "7bcecfc9251ed7e36bc247bd6ce60e361d01e35a631e7b44dc24bb4399a77038",
    needs = ["jdk-openjdk"],
    description = "Eclipse Memory Analyzer Tool (MAT), a toolkit for analyzing Java heap dumps.")
chaotic("eden-git", "0.2.1.r525.g8aeb5cd-1", "25226b56fa282db848fe75caf0dfceebb682ca88e0d6a55acca9f562d0d963d1",
    needs = ["enet", "ffmpeg", "boost-libs", "fmt", "opus", "qt6-charts", "qt6-multimedia", "qt6-svg", "qt6-webengine", "quazip-qt6"],
    description = "Yet another emulator fork")
chaotic("edopro-bin", "41.0.2-2", "19a26ac2b2d73e19d4507729a76dd4ed14ab0554636db5d2ccfa414f1e664192",
    needs = ["libglvnd"],
    description = "Project Ignis: EDOPro (official Linux binaries)")
chaotic("effectcraft", "0.26.0-1", "d5d67f85db0dd3709e2037da000c0f22387885b9c7cb8d2f948e41e8f5b75d9a",
    needs = ["alsa-lib", "glibc", "hicolor-icon-theme", "libgcc"],
    description = "vibe coded clean-room reimplementation of Adobe After Effects")
chaotic("efibooteditor", "1.5.7-2.5", "b8ad1f9095e3a19244c238d044dbe797d741942e6b2f763747aac140e9ec0743",
    needs = ["efivar", "zlib", "qt6-base", "qt6-svg"],
    description = "Boot Editor for (U)EFI based systems.")
chaotic("egl-wayland-git", "1.1.24.r0.gf6ea5d3-1.1", "ce68c9fafc87e86f4d58215706b41c3efa3115546c501cac93b3f4a0446d4dc5",
    needs = ["wayland"],
    description = "EGLStream-based Wayland external platform (git version)")
chaotic("ego", "1.2.0-1", "d65146b8526bd005a2221b321e04d129a31a3543c2d93ba559cfe46944c27bd7",
    needs = ["acl", "libxcb"],
    description = "Alter Ego: run Linux desktop applications under a different local user")
chaotic("eka2l1-git", "6846.cb22188fb-1", "2531913f2e32ad4468cd24a958a35379c8294a11c5c47a2482c421eaaaa6f1a7",
    needs = ["qt6-base", "qt6-svg", "sdl2-compat", "vulkan-icd-loader"],
    description = "Experimental Symbian OS emulator")
chaotic("elasticsearch", "9.6.0-1", "5c8ca3788ffedf21e66170a4647d9c25b6d4757377bcc57c8324c00df3838a0f",
    needs = ["jdk21-openjdk", "libxml2"],
    description = "Free and Open, Distributed, RESTful Search Engine")
chaotic("electron37-bin", "37.10.3-1", "2d2f5284ecdbe196217fc7b52b744169095540fc51e3227c6ec6c2405e774116",
    needs = ["alsa-lib", "gtk3", "nss"],
    description = "Build cross platform desktop apps with web technologies — prebuilt")
chaotic("electron38-bin", "38.8.6-1", "54beb420aa511415edda171c05e84972b6de5bd39c2bb41bbc1a612fac3157ed",
    needs = ["alsa-lib", "gtk3", "nss"],
    description = "Build cross platform desktop apps with web technologies — prebuilt")
chaotic("electron45-bin", "45.8.2-1", "2c81e55d27231f98a34e191fda369b10b76891ed569e27582a7f2df4308ab114",
    needs = ["alsa-lib", "gtk3", "nss"],
    description = "Build cross platform desktop apps with web technologies — prebuilt")
chaotic("electronmail-bin", "5.3.11-1", "b5005a31c624c80e2c033fb546ccef0f28d08fbdd6eb87f45e31f8274c510075",
    needs = ["electron", "libsecret"],
    description = "Unofficial ProtonMail Desktop App")
chaotic("element-desktop-git", "1.12.32.r338.g7016c6f788-1", "659e18411aa7dbc2d7b85264fd668197d8f479c025dc56a5ce1dee093b8fb0ab",
    needs = ["element-web-git", "electron", "libsecret"],
    description = "Glossy Matrix collaboration client — desktop version.")
chaotic("element-web-git", "1.12.32.r338.g7016c6f788-1", "5c995aac77303612a923b4fb93566966e171c8fbcd8c73ef619fa29f9552fd45",
    description = "Glossy Matrix collaboration client — web version.")
chaotic("elixir-ls", "0.30.0-1", "d37d0a22b06bd8939f998169fb236906cbf24fd4aa27ce20121b569f0bc09a5f", arch = "any",
    needs = ["elixir", "erlang-headless"],
    description = "A frontend-independent Language Server Protocol for Elixir")
chaotic("elm-platform-bin", "0.19.1-2.1", "5283f875e9646434064db9c1371a358ddeca21fd9e4d5f56618ee10701fa5c11",
    description = "Bundle of all core development tools for Elm")
chaotic("elyprismlauncher", "12.0.0-1", "9c60df09c6e900a214c07698edfd5560775d44778c92b640e9d0b76272eb404c",
    needs = ["glibc", "mesa-utils", "gcc-libs", "jdk-openjdk", "libarchive", "libglvnd", "pciutils", "qrencode", "qt6-base", "qt6-imageformats", "qt6-networkauth", "qt6-svg", "zlib", "hicolor-icon-theme", "tomlplusplus", "cmark"],
    description = "Prism Launcher fork with integrated support for Ely.by accounts")
chaotic("emote", "4.1.0-10", "973e4ce2b183e5ec13ff0f4dded7fc536d58eb8263d9c36cba92641e967181e5", arch = "any",
    needs = ["python", "gtk3", "python-gobject", "libkeybinder3", "python-setproctitle", "python-dbus", "hicolor-icon-theme", "noto-fonts-emoji"],
    description = "Modern popup emoji picker")
chaotic("emulationstation", "2.11.2-2.6", "7464a22d3f60bacb0b2554521d6f508bcd670ef474b215ae9d34ac21aef3f204",
    needs = ["vlc", "alsa-lib", "sdl2-compat", "boost-libs", "freeimage", "curl", "libraw", "libcec", "pugixml"],
    description = "Emulation Station is a flexible emulator front-end supporting keyboardless navigation and custom system themes.")
chaotic("emulationstation-de", "3.5.0-1", "fe4bcdc3531c26d228b5fe53066323089b14ac1d810c0634b889403152f4f2b8",
    needs = ["bluez-libs", "curl", "ffmpeg", "freeimage", "freetype2", "gettext", "harfbuzz", "icu", "libgit2", "poppler", "pugixml", "sdl2-compat"],
    description = "Frontend for browsing and launching games from your multi-platform collection")
chaotic("emulsion", "11.0.0-1", "51f398de6ad415c55831f3f8bb265c4386929af7bd4f09317765c22262b1efaf",
    needs = ["gcc-libs", "hicolor-icon-theme", "libavif"],
    description = "A fast and minimalistic image viewer")
chaotic("en-croissant", "0.15.1-1", "d2391d7fe67e7ff5b815433db46f4429f85ab0c60d5e9fd419f1386364be98ad",
    needs = ["bzip2", "cairo", "gdk-pixbuf2", "glib2", "glibc", "gst-plugins-good", "gtk3", "hicolor-icon-theme", "libgcc", "libsoup3", "openssl", "webkit2gtk-4.1"],
    description = "Modern chess GUI and analysis tool")
chaotic("ente-auth", "4.4.27-4", "bde82325591e10788f963475ee7e4621ec44e6b756857f80e38a3e9169d36483",
    needs = ["gtk3", "libayatana-appindicator", "libsecret", "libsodium", "gnome-keyring", "polkit", "sqlite", "xdg-user-dirs"],
    description = "Open source 2FA authenticator, with end-to-end encrypted backups")
chaotic("envision-xr-git", "3.2.0.r82.g5775152-1", "f8066915e2992bc5e06aea3f3ff9b2c98e203e485bebe8bb8a03583a1cbfd229",
    needs = ["gtk4", "libadwaita", "openxr", "libglvnd", "libdrm", "vulkan-icd-loader", "wayland", "wayland-protocols", "xr-hardware", "cmake", "eigen", "git", "ninja", "shaderc", "vulkan-headers", "vte4", "polkit", "base-devel", "jq", "libx11", "libxcb", "monado-git", "xrizer-git"],
    description = "GUI for Monado")
chaotic("envycontrol", "3.5.2-2", "efe3c913ca2704a9b4e2e27576bb58db53d834590203266696a26196bdbaf2a2", arch = "any",
    needs = ["python", "xorg-xrandr"],
    description = "CLI tool for Nvidia Optimus graphics mode switching on Linux")
chaotic("epdfview-git", "0.2.0.r28.g6f907bd-2.4", "0529b6e0667c3eb7e9fb4f78455b9597f40d880bfbb36df57e596bf33ee9b6c1",
    needs = ["gtk3", "hicolor-icon-theme", "poppler-glib"],
    description = "Lightweight PDF document viewer")
chaotic("epson-inkjet-printer-202101w", "1.0.3-1", "e3156d88413368a39b93a826afe99e196641ed0442003d3b0c63fd18a75217a3",
    needs = ["epson-inkjet-printer-filter", "glibc", "libgcc", "libstdc++"],
    description = "Epson inkjet printer driver (L1210, L1250, L3200, L3210)")
chaotic("epson-inkjet-printer-escpr", "1.8.10-1", "7e4b5330f6d0af2099f73e69c3359c60fbfedb314a254386beeeb441fb619b4f",
    needs = ["cups", "ghostscript"],
    description = "Epson Inkjet Printer Driver (ESC/P-R) for Linux")
chaotic("epson-inkjet-printer-escpr2", "1.2.44-1", "c3d0ee346c46969285e87784835227fb4329f8e87ea74458d80b7c5569833c3d",
    needs = ["cups", "ghostscript"],
    description = "Epson Inkjet Printer Driver 2 (ESC/P-R) for Linux")
chaotic("epson-inkjet-printer-filter", "1.0.2-8", "5cdcb3473ce8faf35bd07a23d5840a5af4e0d0a95306f9803cab3bbd7aba22ba",
    needs = ["cups", "glibc", "libcups", "libstdc++"],
    description = "Epson inkjet printer filter used with CUPS")
chaotic("epy-ereader-git", "2023.6.11.r0.g6b0e9fe-3.1", "e08a5207947fcd96d1efacab67484867af4dd20febd53ca8b3c911c0f6b7d082", arch = "any",
    needs = ["python", "python-standard-imghdr"],
    description = "CLI Ebook Reader")
chaotic("eqonomize", "1.5.14-1", "13f001d45b60986eb16b729ff37806276ef90233ddbd69f2f1c95aaa9620f3b1",
    needs = ["qt6-charts", "qt6-base", "hicolor-icon-theme"],
    description = "Efficient and easy accounting for the small household economy")
chaotic("equibop", "3.3.7-1", "fa9f8186a515cfec071be9264bf99453a759095da43521686a111d88d27b1651",
    needs = ["alsa-lib", "gtk3", "nss"],
    description = "A custom Discord desktop app with Equicord pre-installed")
chaotic("eruption", "0.3.6-3.3", "ac47f993372b3cda16cebec4765a6f5df143da371ad2a47672fb7d3fae77d3eb",
    needs = ["dbus", "gtksourceview4", "hidapi", "libevdev", "libpulse", "libusb", "lua54", "lua54-socket", "systemd-libs"],
    description = "Realtime RGB LED Driver for Linux")
chaotic("espanso-wayland-git", "2.4.1.r30.gaf114d98-1", "b1001320613cec6b6b25cd5237e366ff354e0d5fa94e9aa61b3ed17d953d7964",
    needs = ["bzip2", "dbus", "gcc-libs", "glibc", "libxkbcommon", "openssl", "wl-clipboard", "wxwidgets-common", "wxwidgets-gtk3"],
    description = "Cross-platform Text Expander written in Rust (built for Wayland)")
chaotic("espanso-x11-git", "2.4.1.r30.gaf114d98-1", "c080b71cc7a4c7e970845cbb75de88027b79ad508680cd57154707d870b14428",
    needs = ["bzip2", "dbus", "gcc-libs", "glibc", "libx11", "libxcb", "libxkbcommon", "libxtst", "openssl", "wxwidgets-common", "wxwidgets-gtk3", "xclip", "xdotool"],
    description = "Cross-platform Text Expander written in Rust (built for X11)")
chaotic("euphonica-git", "0.99.8.1.r156.g09777fa-1", "2c23ceb42b64faa9c7b618a84cbed9b99884cb05926864fea334d18cc16ce92e",
    needs = ["libadwaita", "libpipewire", "sqlite", "dbus", "xdg-desktop-portal-gtk", "dconf", "openssl", "mpd"],
    description = "Music player with visualiser, wikis and synced lyrics, powered by MPD")
chaotic("eureqa-bin", "1.24.0-1.1", "ad940832deff6f2036a6cf34d6e011b3dcf0f6b7174f0f571cfd5713a8c34c14",
    needs = ["libxext", "libsm", "fontconfig", "libxrender"],
    description = "Scientific data mining software using symbolic regression technique")
chaotic("evdev-right-click-emulation", "20190313.350939-1.1", "83a1337239b053fa4c6cb3a3e2b44f0703498d13316aedba6ecfc57047d16282",
    needs = ["libevdev"],
    description = "Implement Long-Press-to-Right-Click on Touchscreen Linux Device with Xorg or Wayland")
chaotic("evdi-dkms", "1.15.1-1", "839eac503f55a89430f1eca26661abe951e9ca0e346df2314a33da4799ba13f0",
    needs = ["dkms"],
    description = "Kernel module to enable management of multiple screens")
chaotic("evdi-dkms-git", "1.15.1.r13.gbd30781-1", "734093cf223ead737c8bc8736e12ac37433dd72f3920d1a545fc37911fa8de8c",
    needs = ["dkms"],
    description = "Kernel module to enable management of multiple screens")
chaotic("evremap-git", "r51.cc618e8-1", "3f8100dc13c2f45a4c9235659ee12e15041889333c9cb84ed6c12e20867ae0f5",
    needs = ["libevdev"],
    description = "Systemwide keyboard input remapper")
chaotic("eww", "0.6.0-1.3", "a791a76bef965f695338a97ca985a78c9ea0d58f344308603ce5d505b0f06009",
    needs = ["libdbusmenu-gtk3", "gtk3", "gtk-layer-shell"],
    description = "Standalone widget system made in Rust")
chaotic("eww-git", "0.6.0.r91.g48f5aa8-1", "fb5e2f6c614c00424df8583a4f2a9f2d527c1cd84d333fa1f2d0677cc4baeea9",
    needs = ["gtk3", "gtk-layer-shell", "libdbusmenu-glib", "libdbusmenu-gtk3"],
    description = "ElKowar's wacky widgets")
chaotic("execstack", "20130503-10", "676f0f2e2e26610d6f62b2a2a6b6e54b37eafae4f7185e5c569f40e42aaa122e",
    needs = ["glibc", "libelf", "elfutils"],
    description = "set the executable stack flag of ELF binaries and libraries")
chaotic("exfetch", "1.9.1-1", "e366f9bee2fe197c55cc0f2a64860fcf909c94244b8f7fa07ff5b6561d5961e8",
    needs = ["zlib", "pcre2", "gc", "pciutils"],
    description = "shell extensible fetching program written in Crystal")
chaotic("exhale", "1.2.2-2", "e50203f4331df5d642dfe5d1e13a8f06f859694fcbb735f84a4569d721dcd699",
    needs = ["glibc", "libgcc", "libstdc++"],
    description = "Open source xHE-AAC encoder")
chaotic("expressvpn", "5.0.1.11498-2.1", "994d542cca7002bd718a8a098441f912e8cac90f8cb9d65dc59b03908266185b",
    needs = ["bash", "dbus", "fontconfig", "freetype2", "gcc-libs", "glib2", "glibc", "iptables", "libatomic_ops", "libcap-ng", "libice", "libnl", "libsm", "libxkbcommon", "libxkbcommon-x11", "mesa", "psmisc", "qt6-3d", "qt6-base", "qt6-declarative", "qt6-lottie", "qt6-quicktimeline", "qt6-scxml", "qt6-svg", "qt6-virtualkeyboard", "qt6-wayland", "zlib"],
    description = "Proprietary VPN client for Linux")
chaotic("f3-qt-git", "2.1.0.r24.g65d58d0-1.1", "944ebc95a4d739332f84195b4454841327011bee09953bb505bdfcbb20449bdf",
    needs = ["f3", "qt6-base"],
    description = "A simple GUI for F3 - Fight Flash Fraud.")
chaotic("fabric-installer", "1.0.3-1", "26ac69822a354f9dda2ed42bd50bae39a4d85e41e7fa54ba7ebcb8ccf1951c39", arch = "any",
    needs = ["jdk-openjdk"],
    description = "installer for the Minecraft mod loader Fabric")
chaotic("facetimehd-data", "5.1.5769-2", "c81639010c34eedb91b2898a27271c53308e1ebc26fd858d066e72fd79663508", arch = "any",
    description = "Sensor calibration data for the FacetimeHD (Broadcom 1570) PCIe webcam")
chaotic("facetimehd-dkms", "0.7.2-1", "8d5480192fbadb01044cf2cb266d5d928f28b350438678d85deb8ad298f2fa49", arch = "any",
    needs = ["facetimehd-firmware", "dkms"],
    description = "Reverse engineered Linux driver for the FacetimeHD (Broadcom 1570) PCIe webcam")
chaotic("facetimehd-dkms-git", "0.7.2.r61.g4159eef-1", "18b13a3de22d40f5cdafac0db243d190e446f2232903b751a1f9278eeeb0bba8", arch = "any",
    needs = ["facetimehd-firmware", "dkms"],
    description = "Reverse engineered Linux driver for the FacetimeHD (Broadcom 1570) PCIe webcam")
chaotic("facetimehd-firmware", "1:1.43_5-2", "be0675434ce13c747d4db95827f1789feda8baae3b3bb4dd67fc252611c5e451", arch = "any",
    description = "Firmware for the FacetimeHD (Broadcom 1570) PCIe webcam")
chaotic("fairy-stockfish", "14.0.1-8", "7507a19f521f4f0b7a6a8b76920970aebff44d9dc9683ee5ee36fabe8deea120",
    needs = ["libnotify"],
    description = "Chess engine with support for Xiangqi, Shogi, Janggi, and many other variants")
chaotic("fairy-stockfish-git", "14.r315.gc19b5f6-1", "b92513ee2b9be550758b14fe3d871d20d47c69968b863436c1dde3508a2eb377",
    needs = ["libnotify"],
    description = "Chess engine with support for Xiangqi, Shogi, Janggi, and many other variants")
chaotic("falcond", "2.0.14-1", "3977e7ed1f8ee1fb71404600d196080222ad4274ebc4b3dd15ee01440af64208",
    needs = ["dbus", "falcond-profiles", "power-profiles-daemon", "sudo"],
    description = "Advanced Linux gaming performance daemon")
chaotic("falcond-gui", "1.0.3-2", "88f00cc0042fe46621135da3a7e544c8cf06732a00185aaccbd9afa5e97cbfa5",
    needs = ["falcond", "gtk4", "libadwaita"],
    description = "A GTK4/LibAdwaita application to control and monitor the Falcond gaming optimization daemon.")
chaotic("falcond-profiles", "r25.2c521cb-1", "ddf1da10bb48f4b7ddce3232c40e14a880724083a907177bc9882b9c8decd17a", arch = "any",
    description = "Default falcond profiles")
chaotic("fanficfare-git", "4.63.0.r14.g639a1fe-1", "569bbb27874117ea0f116b31fab1b08529b07d5a307a8b6926bf2462adbba6c6", arch = "any",
    needs = ["python", "python-apsw", "python-beautifulsoup4", "python-brotli", "python-chardet", "python-cloudscraper", "python-colorama", "python-html2text", "python-pillow", "python-requests", "python-requests-file", "python-six", "python-urllib3"],
    description = "Tool to make eBooks from stories on fanfiction and other websites")
chaotic("fastcompmgr-git", "0.6.1.r3.g8a71ec3-1", "be595f2e3af47bdb05665b65aae2f5891d222d932aa449e1a4c4e913dbd0a1ef",
    needs = ["glibc", "libx11", "libxcomposite", "libxdamage", "libxfixes", "libxrender"],
    description = "An early Compton-based compositor for X11 focused on performance. (git)")
chaotic("fastfetch-git", "2.73.0.r7.gd02f4cc65-1", "bd1739156d90f77581716e13e1eec37e6bd7d9d78b913a52529af04cf0b57d86",
    needs = ["glibc", "gcc-libs", "yyjson"],
    description = "Like neofetch, but much faster because written in c")
chaotic("faugus-launcher", "2.6.6-1", "13e280ed6012477f2ca6888c6adfcbe75b0ef850bc01dbd2e11469fe01fbcccb", arch = "any",
    needs = ["python-gobject", "python-requests", "python-pillow", "python-vdf", "python-psutil", "icoextract", "gtk4", "libadwaita", "libmanette", "webkitgtk-6.0"],
    description = "A lightweight and minimalist game launcher")
chaotic("fbterm", "1.7_5-5.1", "34c4237d4ae3a47c545bb6e09935a333da2c7c78e62e266fec8eb1bc698152ed",
    needs = ["freetype2", "fontconfig", "ncurses"],
    description = "Framebuffer terminal emulator")
chaotic("fcitx5-mozc-ut", "3.34.6345-1", "1fcb65883fa29ab939a035fbe4084278128bd1789f4ecc4177efbec78f50078e",
    needs = ["fcitx5", "mozc-ut", "qt6-base"],
    description = "The Open Source edition of Google Japanese Input (Fcitx5 module)")
chaotic("feishin-git", "1.17.0.r36.g947d5a1-1", "f8e19fc205fceca6e4e6ce595a2c2cf873e7c9496695b4199d44194c319c03f1",
    description = "Modern music player with support for navidrome servers.")
chaotic("ferdium-bin", "7.2.3-1", "7c04ef850e0b53acfd89346b97bfcbd2157acd28f8b3e2fb0a3329e88f8f24e0",
    needs = ["electron43", "hicolor-icon-theme"],
    description = "A messaging browser that allows you to combine your favorite messaging services into one application (binary release).")
chaotic("ferdium-nightly-bin", "7.2.4.nightly.3-1", "0acb7885d1143f778262ad07a4309125999690b4c662ae81f30646aacccd830a",
    needs = ["electron44", "hicolor-icon-theme"],
    description = "A messaging browser that allows you to combine your favorite messaging services into one application (nightly binary release).")
chaotic("ferium", "4.7.1-1.1", "ae30c1ea6ae0bfba3725de3a8e0bcb1e72dcf7007c48289c9fd5ff5a64116675",
    needs = ["gcc-libs"],
    description = "Fast and multi-source CLI program for managing Minecraft mods and modpacks from Modrinth, CurseForge, and Github Releases")
chaotic("ferium-gui", "4.7.1-1.1", "263edfc3646e7523218c51030f733db6c6d68a5eb767c570bae814a50326e72e",
    needs = ["gcc-libs"],
    description = "Fast and multi-source CLI program for managing Minecraft mods and modpacks from Modrinth, CurseForge, and Github Releases")
chaotic("ff2mpv-native-messaging-host-git", "r94.e2ec7b3-1", "57119436d4f67bd891f2a665a52c63a7d2243e31cdbfe5f263c5080b01fcad47", arch = "any",
    needs = ["python", "mpv"],
    description = "Native Messaging Host for ff2mpv firefox addon.")
chaotic("ffaudioconverter", "0.32.0-2.6", "e05da82c0de8fbd091d112468cadf15be98a8bac0645905b86715648ff148cab",
    needs = ["qt6-base", "qt6-tools", "ffmpeg"],
    description = "Graphical audio converter")
chaotic("ffcast", "1:2.5.1-1.1", "817bcf3f8b32e78952dec66e5bb5813b3449bf633edd901783cac3f4a75d12b8", arch = "any",
    needs = ["bash", "xorg-xdpyinfo", "xorg-xprop", "xorg-xwininfo", "xrectsel"],
    description = "run command on rectangular screen regions, e.g. screenshot, screencast")
chaotic("ffmpeg-audio-thumbnailer", "1.2.0-1.1", "7d4bf5f301a1b6cbd9cad74040c7ce8b1d6c6c0408451843b2a22576b5c59f5f", arch = "any",
    needs = ["ffmpeg"],
    description = "Lightweight audio thumbnailer that can be used by file managers")
chaotic("ffmpeg-obs", "9.1-2", "95643e00e17b50b0fa0c84cc3de2601ea82f36e684e10df1e0cf81f0362cc7c5",
    needs = ["aom", "srt", "alsa-lib", "bzip2", "cairo", "dav1d", "fontconfig", "freetype2", "fribidi", "glib2", "glibc", "gmp", "gnutls", "gsm", "harfbuzz", "jack2", "lame", "lcms2", "libass", "libavc1394", "libbluray", "libbs2b", "libdrm", "libdvdnav", "libdvdread", "libgcc", "libglvnd", "libiec61883", "libjxl", "libmodplug", "libopenmpt", "libplacebo", "libpulse", "libraw1394", "librsvg", "libsoxr", "libssh", "libtheora", "libva", "libvdpau", "libvorbis", "libvpl", "libvpx", "libwebp", "libx11", "libxcb", "libxext", "libxml2", "libxv", "ocl-icd", "opencore-amr", "openjpeg2", "opus", "rav1e", "rubberband", "sdl2-compat", "snappy", "sndio", "speex", "v4l-utils", "vapoursynth", "vid.stab", "vulkan-icd-loader", "x264", "x265", "xvidcore", "xz", "zeromq", "zimg", "zlib", "librist", "svt-av1", "vmaf"],
    description = "Complete solution to record, convert and stream audio and video with fixes for OBS Studio")
chaotic("ffsend-bin", "0.2.77-2", "c77ff3d089fd87edda0ac361025201d00cbed66b74bfb0e09999342acdaae8aa",
    needs = ["ca-certificates"],
    description = "Easily and securely share files from the command line. A Send client.")
chaotic("figcraft", "0.21.0-1", "e5730ba30a79c748edc7bab1197fd05092b287fcf8ea01c6b351a6756abbe21d",
    needs = ["glibc", "hicolor-icon-theme", "libgcc"],
    description = "vibe coded clean-room reimplementation of Figma Design")
chaotic("figlet-fonts", "1.1-1", "02c8d462bf3ab25aaa554523ecc17c80cd6f8306dd9fddc4711d47b04c7a8c22", arch = "any",
    needs = ["figlet"],
    description = "Additional asciiart fonts for figlet")
chaotic("fiji-bin", "2:20250302.2217-1", "3fd8cab40660ffbf9edb81cedf63118c8cea005c91c560ecb164f4f661d51e99",
    needs = ["freetype2", "libnet"],
    description = "ImageJ distribution with a lot of plugins for scientific (especially biology related) image processing.")
chaotic("filebot", "5.3.0-1", "028728b83c443b0b7235eb74a1ea0d34e9e7ac78b18da7f60c382bb624c86748",
    needs = ["jdk-openjdk", "fontconfig", "chromaprint"],
    description = "The ultimate TV and Movie Renamer")
chaotic("filmcraft", "0.21.1-1", "e52a6c63f3d66ca15d1e5a29d58227c250a6c1fb190643d376c35d25e0980256",
    needs = ["alsa-lib", "glibc", "hicolor-icon-theme", "libgcc"],
    description = "vibe coded clean-room reimplementation of Adobe Premiere Pro")
chaotic("find-the-command", "2.0.1-1.3", "6d30250147316aba88a4cf80287c0e5a668072ce809f173d3f2e64b38b209fde", arch = "any",
    needs = ["pacman"],
    description = "Advanced command-not-found hook for bash, fish and zsh using the power of pacman")
chaotic("find-the-command-git", "2.0.1.r0.gfecba1a-1.1", "430150519d5d21bbb1b604d846d193177a6f3bd49bb31d9ce387e43892d24290", arch = "any",
    needs = ["pacman"],
    description = "Advanced command-not-found hook for bash, fish and zsh using the power of pacman")
chaotic("findex-git", "0.8.3.r4.gdc7aa2f-1", "6ef36e3274329e97c28b87aeeb263fefec581b6388986829cf720d102645d8ae",
    needs = ["gtk3", "libkeybinder3"],
    description = "A customizable, high-performance finder")
chaotic("firedragon", "2:13.15.2-1", "1632d96f75576a1bf2b6aeb9fac6404e7647b02b25e1e59cb304a4291fee047e",
    needs = ["alsa-lib", "at-spi2-core", "bash", "cairo", "dbus", "ffmpeg", "fontconfig", "freetype2", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "libgcc", "libpulse", "libstdc++", "libx11", "libxcb", "libxcomposite", "libxdamage", "libxext", "libxfixes", "libxrandr", "libxss", "libxt", "mailcap", "nspr", "nss", "pango", "gnu-free-fonts"],
    description = "FireDragon is a cross-platform, feature-rich and privacy-focused web browser")
chaotic("firedragon-bin", "2:13.15.2-1", "790a6080307d9cdaf17486e42e4f1205347173fb5d0733de82e1aed1b1b9d75e",
    needs = ["alsa-lib", "at-spi2-core", "bash", "cairo", "dbus", "ffmpeg", "fontconfig", "freetype2", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "libgcc", "libpulse", "libstdc++", "libx11", "libxcb", "libxcomposite", "libxdamage", "libxext", "libxfixes", "libxrandr", "libxss", "libxt", "mailcap", "nspr", "nss", "pango", "gnu-free-fonts"],
    description = "FireDragon is a cross-platform, feature-rich and privacy-focused web browser")
chaotic("firedragon-extension-plasma-integration", "2.2.1-1", "185912e714b25149c9e87777260800c572f5ce5b052fc4bc185aed045dcd5f1e", arch = "any",
    needs = ["plasma-browser-integration", "firedragon"],
    description = "KDE plasma browser integration extension for FireDragon")
chaotic("firefly-iii", "6.7.15-1", "9d0687db92506d9b82579cbdaf4e3c922972ebd538923aef2d971a0619303719", arch = "any",
    needs = ["php", "php-gd"],
    description = "PHP personal finances manager")
chaotic("firefox-extension-localcdn", "2.6.87-1", "26477ebf4ad8fd16e53e8fd9a9f73d3d603defa3c8f68dfd81f0c33fcb11002c", arch = "any",
    description = "LocalCDN addon for Firefox")
chaotic("firefox-extension-plasma-integration-bin", "2.2.1-2", "e1aa74ba98c51c88dfa243813a40f18384417ff6eddb2c452ff2690d6953933b", arch = "any",
    needs = ["firefox"],
    description = "Multitask efficiently by controlling browser functions from the Plasma desktop.")
chaotic("firefox-nightly-bin", "164.0a1+20261218.21+had5ce5064-1", "22f04317eb9e07915c65e7b1b2b275dcab766b9cae0000ee452744ff5959c19b",
    needs = ["bash", "dbus", "glib2", "hicolor-icon-theme"],
    description = "Fast, Private & Safe Web Browser")
chaotic("firefox-tridactyl-native", "1.25.2-2", "e85a72f98f35dec3ed45e9d387cb80545362aab2672b7761759bbba8497148fb",
    needs = ["glibc", "gcc-libs"],
    description = "Native messaging host for the Tridactyl Firefox extension (native: 0.5.0)")
chaotic("firejail-pacman-hook", "1-2.4", "64d873af28c89dcb583937b3822b175a96751d79ac09cb02805db6a59a16ca7d", arch = "any",
    needs = ["firejail"],
    description = "Updates firejail symbolic links on pacman operations")
chaotic("fish-autopair", "1.0.4-2", "c9ae0c4e7222503cde82cc30718c472fdadc10fd51431922e877c46a64a63b9d", arch = "any",
    needs = ["fish"],
    description = "Auto-complete matching pairs in the Fish command line")
chaotic("fish-git", "2:4.9.3.r219.g7a130db99-1", "e9f83ceac49d87a083bb928d9b3a5412f43e797c8b7bf3c6adf944de9267b76d",
    needs = ["glibc", "libgcc", "pcre2"],
    description = "User friendly shell intended mostly for interactive use.")
chaotic("fityk", "1.3.2-2", "2ab14ca851ebcfc2c6eb417c6c6cefee8d091eb28e8227bcfb9578966429aef1",
    needs = ["lua54", "wxwidgets-gtk3", "xylib"],
    description = "A program for nonlinear fitting of analytical functions to data.")
chaotic("fjordlauncher", "12.0.0.0-1", "29289e0af0a50fd50efe217ef19235479fb076ed1da176f78a23cede8dfee727",
    needs = ["glibc", "libarchive", "libglvnd", "pciutils", "qrencode", "qt6-base", "qt6-imageformats", "qt6-networkauth", "qt6-svg", "zlib", "hicolor-icon-theme", "tomlplusplus", "cmark", "libstdc++", "libgcc"],
    description = "Prism Launcher fork with support for alternative auth servers")
chaotic("flacon", "13.0.2-1.3", "ce58a7def26fe3faf5c07d133b918bcba37cba44e8c1b294bf303bc3fc7d5d1a",
    needs = ["hicolor-icon-theme", "qt6-base", "uchardet", "taglib", "glibc", "libgcc"],
    description = "An Audio File Encoder. Extracts audio tracks from an audio CD image to separate tracks.")
chaotic("flare-engine", "1.15-1", "477f5efdba75ededff4af1c8cbb5ebdab65f78a29757fe525126b80cd3111095",
    needs = ["sdl2_image", "sdl2_mixer", "sdl2_ttf", "hicolor-icon-theme", "python"],
    description = "Free/Libre Action Roleplaying Engine")
chaotic("flare-game", "1.15-1", "14f93ebe4e7145060c08d6cce222da86d726054aea0bc9963431b655007fc11f", arch = "any",
    needs = ["flare-engine"],
    description = "Fantasy action RPG using the FLARE engine")
chaotic("flashfocus-git", "2.9.0.r0.gbecf8f5-1", "11c5b577759d78e865f7c87ccc2fe507cccbc368a75409f7e17f4a768cbf4119", arch = "any",
    needs = ["python-xcffib", "python-click", "python-xpybutil", "python-marshmallow", "python-yaml", "python-i3ipc"],
    description = "Simple focus animations for tiling window managers")
chaotic("flashrom-git", "1.8.0.r175.gc5fcdb8-1", "ca36ac94f833994aef15bcabf7f4e44134e4b0332449530f68226bdf224f57ae",
    needs = ["glibc", "libftdi", "libusb", "openssl", "pciutils"],
    description = "A utility to detect, read, erase, or write BIOS chips (DIP, PLCC, SPI)")
chaotic("flatpak-git", "1.19.4.r13.g7f83d9e-1", "e1403dbda147bb1652ad6db3e9f4de66c477f740d437ae1b3d9e15b341b2f185",
    needs = ["ostree", "libarchive", "bubblewrap", "appstream-glib", "polkit", "appstream", "xdg-dbus-proxy", "glib2-devel", "gobject-introspection", "socat"],
    description = "Linux application sandboxing and distribution framework (formerly xdg-app)")
chaotic("flclash-bin", "0.9.6-1", "821385f33ce557792bf85d8959d4e9f219ee4b7aa52b0984339dda8c956f53bd",
    needs = ["libayatana-appindicator", "ayatana-ido", "libdbusmenu-glib", "libkeybinder3", "libayatana-indicator", "libappindicator"],
    description = "A multi-platform proxy client based on ClashMeta,simple and easy to use, open-source and ad-free.")
chaotic("fldigi", "4.2.13-1", "ba8e72a4709ed1ed55f16b5284ab526886dde15bd6d274efdf4bbd1b01e873b8",
    needs = ["cty", "fltk", "libsamplerate", "flxmlrpc", "libsndfile", "portaudio", "libpulse", "libgpiod", "hamlib", "hamradio-menus"],
    description = "Digital Modem Program for Amateur Radio")
chaotic("fldigi-git", "4.2.13.r0.ge7c3ab37-1", "a4f3a663de1a902e031cc7e7c24bec9b121b96ae857ef3bb25a62d57e175a1f3",
    needs = ["cty", "fltk", "libsamplerate", "flxmlrpc", "portaudio", "libpulse", "hamlib", "hamradio-menus"],
    description = "Digital Modem Program for Amateur Radio, git version")
chaotic("flite1", "1.4-7.1", "0e1a28a2e0e56e29c7ac4375835ee4d5d728bddbcc717df3ec5b720246c9cec3",
    needs = ["glibc"],
    description = "A lighweight speech synthesis engine (version 1.x)")
chaotic("floorp", "12.21.6-1", "bf9ecad92c6036c04338030b0008fcac5af474404631b7f7da150a5aacee326e",
    needs = ["dbus", "ffmpeg", "gtk3", "libxss", "libxt", "mailcap", "gnu-free-fonts", "libffi", "libjpeg-turbo", "libpipewire", "pixman", "libvpx", "libwebp", "zlib", "nspr", "nss"],
    description = "Firefox-based web browser focused on performance and customizability")
chaotic("fluent-cursor-theme-git", "2026.07.27.r5.gc8a244f-1", "83916a0e66ad9894c001fce89401c8451f72254eb7bda4f60f7cd30743b130a0", arch = "any",
    description = "An x-cursor theme inspired by Qogir theme and based on capitaine-cursors.")
chaotic("fluent-gtk-theme-git", "2025.04.17.r44.g7a49a46-1", "bf32a615cb55db9954acdb6edc127cd1c43898ba91e8853cacb446b26b69e968", arch = "any",
    description = "Fluent design gtk theme for linux desktops")
chaotic("fluent-icon-theme-git", "2026.07.27.r5.gc8a244f-1", "49157a6dce2c6adabaff76e0ebbec3f54e64909ed40ed083f5e94d54c0c6a561", arch = "any",
    needs = ["gtk-update-icon-cache", "hicolor-icon-theme"],
    description = "A Fluent design icon theme")
chaotic("fluffychat", "2.11.6-1", "e52567608d07a432faf19c713afcaadb1452e6f8ab782abf52867803349e9622",
    needs = ["gtk3", "libpulse", "libsecret", "mpv", "openssl", "webkit2gtk-4.1", "xdg-user-dirs"],
    description = "The cutest instant messenger in the [matrix]")
chaotic("flutter-bin", "3.50.3-1", "b5639a6aa3bef92345e17b1efe538564861e7764dbae6845a4e9be425bc84c91",
    needs = ["clang", "cmake", "git", "lld", "llvm", "ninja", "unionfs-fuse"],
    description = "Cross platform widget toolkit for Dart (monolithic)")
chaotic("flux-bin", "2.10.2-1", "84e71a4f39502d4ff0ad04f01066d98d2cd6163c67c624ef7ee379e69aecc83e",
    description = "Open and extensible continuous delivery solution for Kubernetes")
chaotic("fluxer-bin", "2026.1219.40327-1", "877d1765390fc6171da066453c0357767337c3bdd50ff187a7a11ebee52d83c7",
    needs = ["gtk3", "nss", "alsa-lib", "libpipewire", "systemd-libs"],
    description = "Fluxer Desktop Application")
chaotic("flxmlrpc", "1.0.1-3.2", "894181ce007ecf6c2526edca5295238427634dda25328eb0ff4864525b78165c",
    needs = ["gcc-libs"],
    description = "XMLRPC for fldigi and other Ham Radio apps")
chaotic("flycast", "2.7-1.1", "275520bacee9b58509d0621aa054ff20fd90d72229a7acac3995f8ea13846cf7",
    needs = ["alsa-lib", "freetype2", "glslang", "hicolor-icon-theme", "libao", "libcdio", "libgomp", "libjuice", "libpulse", "libzip", "lua", "miniupnpc", "sdl2-compat", "systemd-libs", "zlib", "curl", "libudev"],
    description = "Sega Dreamcast, Naomi, and Atomiswave emulator")
chaotic("flycast-git", "2.7.r123.gfbe185a-1", "dca76e2187475f9181d877cae9ca904c350363eb555851b096035d0532d37215",
    needs = ["alsa-lib", "freetype2", "glslang", "hicolor-icon-theme", "libao", "libcdio", "libgomp", "libjuice", "libpulse", "libzip", "lua", "miniupnpc", "sdl2-compat", "systemd-libs", "zlib", "curl", "libudev"],
    description = "Sega Dreamcast, Naomi, and Atomiswave emulator")
chaotic("flyctl-bin", "0.5.37-1", "d2f666b7a96b24c61624a6a416faf46b8103f9308769838a61ce135f6fb993a7",
    needs = ["glibc"],
    description = "Command line tools for fly.io services")
chaotic("fmit", "1.3.3-1.2", "d2fc5f2b0111665a534ac4133e4b0a55e3fe64cb6958a6f78015a0ebf3f162fc",
    needs = ["fftw", "qt6-base", "qt6-svg", "portaudio", "hicolor-icon-theme", "qt6-multimedia"],
    description = "Free Music Instrument Tuner")
chaotic("fontdownloader", "10.0.0-1.5", "bcba15e31171f52446aa429e3454923a7bdccc36a1c598caa69fe3c608ccc2f7",
    needs = ["gtk3", "libhandy", "python-gobject"],
    description = "A simple GTK font downloader")
chaotic("fontobene-qt-qt6", "1.0.0-2.1", "7706f571dc878e06f3a4ff1f17b17036d0a456d17095317263b807613f15bb77", arch = "any",
    needs = ["qt6-base"],
    description = "A header-only library to parse FontoBene stroke fonts with C++/Qt")
chaotic("fonts-kalam", "2.001-1.1", "d371ab04c11e6bc96776490564e040535d026318b782f6d54b8bdf83b309439e", arch = "any",
    description = "Open-source unicode font for Devanagari.")
chaotic("fonts-tlwg", "0.7.4-1", "07b984356a0222a002b0ce9442c008e99b3d4f906efbebd42ebb8f66d6956db7", arch = "any",
    description = "Collection of scalable Thai fonts")
chaotic("fooyin-git", "0.16.2.r17.g463a616-1", "dcab5abcd9a5aa96332d54ae12d421a96e33f64d911cd4e99ae21f8d2525ef3a",
    needs = ["glibc", "icu", "libstdc++", "libgcc", "qt6-base", "alsa-lib", "taglib", "ffmpeg", "kdsingleapplication", "qcoro", "hicolor-icon-theme", "zlib", "libarchive"],
    description = "A customisable music player")
chaotic("forkgram", "7.5.0-1.1", "97148caa3b28e55940de962022dc19eb2d8250ce571a0f2b70136babea4a274d",
    needs = ["abseil-cpp", "ada", "ffmpeg", "hunspell", "kcoreaddons", "libavif", "libfido2", "libheif", "libjxl", "libsrtp", "libvpx", "libxdamage", "minizip", "openal", "openh264", "opus", "qt6-base", "qt6-imageformats", "qt6-svg", "qt6-wayland", "rnnoise", "tlottie", "xxhash", "libpipewire", "libxcomposite", "libxrandr", "libxtst", "cairo", "openssl", "fontconfig", "glib2", "libjpeg-turbo", "lz4", "pango", "wayland", "libxkbcommon", "zlib"],
    description = "Fork of the Telegram Desktop messaging app")
chaotic("fortls", "3.2.2-1.2", "82b88aebd6f419388053116fd383118e2da88b3dc3d4addb95c7f4f7195b0966", arch = "any",
    needs = ["python-json5"],
    description = "Language Server for Fortran providing code completion, diagnostics, hovering and more.")
chaotic("forum-scout", "0.6.6-3", "d3ddec585c7788cde8d30bb439cb42e382b6754b949f48cefa4d7eb00f488317", arch = "any",
    needs = ["gtk4", "python-gobject", "python-requests"],
    description = "Arch focused forum search tool (GTK4)")
chaotic("forum-scout-qt", "0.6.6-3", "b78186d2a1fc7328ce83cd16a1eda29628eb002c284d83a8ac45246f7c7a9a1d", arch = "any",
    needs = ["python-pyqt6", "python-requests"],
    description = "Arch-focused multi-forum search tool (Qt/PyQt6 edition)")
chaotic("fotokilof", "5.3.0-1", "da8691f949dc3669e53c3870e4f8ad4ffd670a39cdfa279f5eaf5c089bdcffb3", arch = "any",
    needs = ["imagemagick", "tk", "python-pillow", "python-wand", "python-ttkbootstrap", "python-requests", "python-findsystemfontsfilename", "python-pyperclipimg", "python-darkdetect", "xclip"],
    description = "GUI for ImageMagick")
chaotic("fparser-git", "r20.4b9c845-1", "d127b84abc315768e47a2508bbc30315f6f54b22c4e27dcbc9808ddc8fed4d75",
    needs = ["libgcc", "libstdc++"],
    description = "Function Parser for C++, Fork from http://warp.povusers.org/FunctionParser/")
chaotic("freac", "1.1.7-2", "c2c97c8cbb53716798a263b70dff4f3dae3f008bd453ec55904651149489d99d",
    needs = ["boca", "faac", "faad2", "hicolor-icon-theme", "lame", "libgudev", "libmp4v2", "libogg", "libpng", "libpulse", "libvorbis", "mpg123", "opus", "speex"],
    description = "Audio converter and CD ripper with support for various popular formats and encoders.")
chaotic("freecad-git", "26.3.r568.g6ea6910-1", "17e06114c27592621cd848ad36f4d02aa66453936f05cb653e5a30cf3d1b0f21",
    needs = ["coin", "hicolor-icon-theme", "libglvnd", "boost-libs", "fmt", "freetype2", "libspnav", "yaml-cpp", "zlib", "med", "opencascade", "pyside6", "python", "python-importlib-metadata", "python-lazy-loader", "python-matplotlib", "python-numpy", "python-packaging", "python-pip", "python-pivy", "python-ply", "python-requests", "python-typing_extensions", "python-yaml", "qt6-base", "qt6-svg", "qt6-tools", "shiboken6", "vtk", "xerces-c"],
    description = "A general purpose 3D CAD modeler")
chaotic("freedm-git", "0.13.0.r368.gcf61a52-1", "80457eaf7067c040efb76c98e2858b903e1eaca80e8c16509eaad5e5e5fc30ef", arch = "any",
    needs = ["bash"],
    description = "Free game data files for Doom gaming engines")
chaotic("freedoom-git", "0.13.0.r368.gcf61a52-1", "d5c6ea485dbde276edddd10ee420608aabc925c53cdff7ad0d4348fbcfeadc71", arch = "any",
    needs = ["bash"],
    description = "Free game data files for Doom gaming engines")
chaotic("freedownloadmanager", "6.37.0.7199-1", "0da22ca14bcc5c48e9d4a1d2fd42d32fae402202c35513a567022653d4c19264",
    needs = ["openssl", "xdg-utils", "ffmpeg", "libtorrent", "gst-plugins-base", "qt6-wayland"],
    description = "FDM is a powerful modern download accelerator and organizer.")
chaotic("freeimage", "3.18.0-26", "d5e8c67230e27d5ba68d86d331c8e11111e1fde4e6965c9e1837cebee8109a96",
    needs = ["libjpeg-turbo", "openexr", "openjpeg2", "libwebp", "libraw", "libtiff", "jxrlib"],
    description = "Library project for developers who would like to support popular graphics image formats")
chaotic("freeipa-client-common", "4.13.7-1", "8bbaaf86e25a6dd3da85c2348b75a73f7cdc9daeba68d1a65d2471d6653b4888", arch = "any",
    description = "Common files used by IPA client")
chaotic("freeipa-common", "4.13.7-1", "4b8436d878309b1e3a26dbc8df3e55316cbe6edf037af473e8e6cc98e54ca6c4", arch = "any",
    description = "Common files used by IPA")
chaotic("freeoffice", "1238-1", "d908e2042d468056d7b84c23e88afbb078ccf462c1d4c6c4ff9b9bb94f62e69c",
    needs = ["libxrandr", "libglvnd", "xdg-utils", "gtk-update-icon-cache", "desktop-file-utils", "curl"],
    description = "A complete, reliable, lightning-fast and Microsoft Office-compatible office suite with a word processor, spreadsheet, and presentation graphics software.")
chaotic("freerdp-git", "3.35.0.r52.g74a9473-1", "70d5b73e43db657e84044b771f3aef64e3c6f7ef459f8d66af49a78b002eb3a2",
    needs = ["alsa-lib", "ffmpeg", "fuse3", "glib2", "gtk3", "icu", "jansson", "krb5", "libcbor", "libcups", "libfido2", "libjpeg-turbo", "libpng", "libpulse", "libusb", "libwebp", "libx11", "libxcursor", "libxdamage", "libxext", "libxfixes", "libxi", "libxinerama", "libxkbcommon", "libxkbfile", "libxrandr", "libxrender", "libxtst", "openssl", "pam", "sdl3", "sdl3_ttf", "sndio", "wayland", "zlib", "uriparser", "webkit2gtk-4.1"],
    description = "Free implementation of the Remote Desktop Protocol (RDP)")
chaotic("freetube", "0.26.1-3", "e085e97f875124a860f2f011f6a1fe0fc0c1b9ee16e12f3802fb413d6fa1c6d6",
    needs = ["electron44"],
    description = "An open source desktop YouTube player built with privacy in mind.")
chaotic("fresh-editor", "0.5.13-1", "00eb6bad619d5908b350a738ac7b6f68687ed4549facd80bfc2fd6a436852529",
    needs = ["gcc-libs", "glibc"],
    description = "A lightweight, fast terminal-based text editor with LSP support and TypeScript plugins")
chaotic("fritzing", "1.0.8-1.4", "4e0e9193d5839d338c4cec09fa8d700f8bd854498efdc4bf7d47467b6da31e28",
    needs = ["glibc", "libgcc", "libgit2", "libstdc++", "polyclipping", "qt6-base", "qt6-serialport", "qt6-svg", "quazip-qt6", "ngspice", "zlib"],
    description = "PCB layout prototyping application")
chaotic("fsearch-git", "0.3.r112.gc07a96b-1", "29667f2d811a4eccfc485aca881c6061f1f0e576b60d337d51e8477e050e4b13",
    needs = ["gtk3", "icu", "pcre2"],
    description = "A fast graphical file search utility")
chaotic("ftl-sdk", "0.10.1-5.2", "3fcf5941b823e365df4a3555a29bd0e7318b79752e2e9aeb4ada7f87c8d991b3",
    needs = ["jansson", "curl"],
    description = "Software Development Kit for Mixer's FTL Protocol")
chaotic("fujprog", "4.8-1.1", "0de66e539d35e2fcc0afe960a570e8085ff609722199b77c10b86db97ca694fa",
    needs = ["libftdi"],
    description = "ULX2S / ULX3S JTAG programmer")
chaotic("fumosay", "1.2.3-1", "93eccfda00b69aa24bd92456bff4e94047326db3246efaddee2143c4e9747b39",
    needs = ["glibc", "libunistring"],
    description = "cowsay with fumofumos written in C.")
chaotic("funchook", "1.1.3-1.1", "b3d488d7cb28de0b59a5b01d6f6e75093bf9996f755d3cfa7972a50a1dc11544",
    needs = ["glibc"],
    description = "Hook function calls by inserting jump instructions at runtime")
chaotic("fuse-emulator", "1.9.1-1", "f276245b88b76f607ddf987c2cf6fc75e1c82dce5652e02c278cf3930ae989e4",
    needs = ["gtk3", "libspectrum", "sdl12-compat"],
    description = "ZX Spectrum emulator.")
chaotic("fuse-ext2-git", "0.0.11.r4.gae35afb-1.2", "6f22e0802de872192d17e0d05da9b62eaa1bec422ceb874de6422101c80767d6",
    needs = ["e2fsprogs", "fuse2"],
    description = "A multi OS FUSE module to mount ext2, ext3 and ext4 file system devices and/or images with read write support")
chaotic("fuse3-p7zip-git", "2.2.1.r0.gc39a694-1", "74e7e0f4d5f5b77a38fb5f22b94ad83dd9901be3c67dae9ec51e0d4bf38557d1",
    needs = ["7zip", "fuse3"],
    description = "A fuse3 file system that uses the 7zip library to mount archives")
chaotic("fvm-git", "4.3.2.r33.ge31e80e-1", "ec34f93f8557c2c9636e62082a6992b2d3b734f40a0eff58e7c4ec9bcb65294d",
    needs = ["git", "unzip"],
    description = "Flutter Version Management: A simple CLI to manage Flutter SDK versions")
chaotic("fvs2", "0.11.0-1", "2552266492fdb161d266c0c8987ab794369be8573e921a530f0b3f6ba2bc00dc",
    needs = ["glibc"],
    description = "Standalone CLI for FVS v2")
chaotic("fxload", "1.0.30-1.1", "a7496c4b2bf545db9365becddef58351882e3fdb6949d9bc70ed00cdef5ad9de",
    needs = ["libusb"],
    description = "libusb firmware loader for use with udev or devfs/hotplug")
chaotic("fzf-tab-git", "r298.24105b1-1", "e18c5eb8021dd1f362bfefaaddfa042be4c6db23659d92786b34f208217e6e74", arch = "any",
    needs = ["zsh", "fzf"],
    description = "Replace zsh's default completion selection menu with fzf (git version)")
chaotic("g4music-git", "4.6.2.r2.g697adc7-1", "fbd7cedd264f926ad2da6f8c8257af5310833bfac9125c5853d4305b6678eda2",
    needs = ["gstreamer", "libadwaita", "taglib", "tinysparql"],
    description = "Play your music")
chaotic("gaiasky", "4:4.0.2-1", "24c6b8056503f8c7d856176571fdc04338e00b54cd3f285587e6c518882236db",
    needs = ["jdk-openjdk", "xorg-xrandr"],
    description = "Open source 3D universe simulator for desktop and VR with support for more than a billion objects")
chaotic("gajim-git", "2.8.0.r38.g10ec5d4-1", "346443a5b1a43f998152512d5423d6cb5ac92d3f126617e4fc47539d8614b981", arch = "any",
    needs = ["libadwaita", "gtksourceview5", "python-cairo", "python-gobject", "python-keyring", "python-nbxmpp-git", "python-cryptography", "python-precis_i18n", "python-css-parser", "python-distro", "hicolor-icon-theme", "python-pillow", "python-gssapi", "python-netifaces", "python-qrcode", "python-omemo-dr", "python-packaging", "pango", "sqlite", "python-sqlalchemy", "python-setuptools", "python-emoji", "python-httpx2", "python-truststore", "python-h2", "python-socksio", "python-pysequoia"],
    description = "Jabber/XMPP instant messenger client written in Python with GTK+")
chaotic("galaxybudsclient-git", "6.0.0.r6.g9896f5e-1", "891a1ca234a100856b098e65821cb33bf754f0460bdc88e3cc1da317f6166c29",
    needs = ["zlib", "bluez"],
    description = "Unofficial manager for the Samsung Galaxy Buds, Buds+, Buds Live and Buds Pro")
chaotic("gale-bin", "1.24.0-1", "df2c33626c15bcfb0bf6327df298aa61593f74482af0b4c56207e50dbba0a60c",
    needs = ["cairo", "desktop-file-utils", "gdk-pixbuf2", "glib2", "gtk3", "hicolor-icon-theme", "libsoup3", "openssl", "pango", "webkit2gtk-4.1", "xdg-utils"],
    description = "Lightweight Thunderstore client")
chaotic("gallium-nine-git", "0.10.r1.g909f059-1.1", "2d75cd65d8c454ac8ed71c87580a8f2004db814fd47cc56067d8425bf7994a0b",
    needs = ["lib32-mesa", "wine"],
    description = "Gallium Nine Standalone")
chaotic("game-devices-udev", "1.1-1", "10eaa3f4f02cd37bbd27766d1c6ad49241b1bae633eac4844dd8ed5f9508156a", arch = "any",
    needs = ["udev"],
    description = "Udev rules for controllers")
chaotic("gamescope-git", "3.17.1.r30.g23f94cb-1", "d9a2e1cb275a2f6d2b0770ad32a37729b244d303b3353e0ee25291dc248235d8",
    needs = ["libavif", "libcap", "libdecor", "libdrm", "libei", "libinput", "libpipewire", "libx11", "libxcb", "libxcomposite", "libxcursor", "libxdamage", "libxext", "libxfixes", "libxi", "libxkbcommon", "libxmu", "libxrender", "libxres", "libxtst", "libxxf86vm", "lcms2", "luajit", "pixman", "seatd", "sdl2-compat", "systemd-libs", "vulkan-icd-loader", "wayland", "xcb-util-errors", "xcb-util-wm", "xorg-xwayland"],
    description = "SteamOS session compositing window manager")
chaotic("gamescope-session-git", "r393.c285a78-1", "e283f3b5f64c20ce8cfac8f8fbbb4a8ccc857aa9838e35e163ff754b3dc77742", arch = "any",
    needs = ["gamescope"],
    description = "Common gamescope session files")
chaotic("gamescope-session-steam-git", "r23.82c45fc-1", "535f085bc32632e070fb0bdae428856741baf39f356b4c45b1bf968ca08781d0", arch = "any",
    needs = ["gamescope", "gamescope-session-git"],
    description = "Steam Big Picture session based on gamescope")
chaotic("garden-tools", "2.8.0-1", "c864d2f12ad583d9116b7a8ad6115169fda4bbf218f74f84c0418d20ef366d02",
    needs = ["libgcc"],
    description = "Garden grows and cultivates collections of Git trees")
chaotic("gcc14", "14.4.1+r175+gafa9b4ecc082-1", "d0ae486519dc268627c5365f5bf43f832ca91fc556ec43688b551cd2c89bd907",
    needs = ["gcc14-libs", "binutils", "libmpc", "zstd", "libisl"],
    description = "The GNU Compiler Collection - C and C++ frontends (14.x.x)")
chaotic("gcc14-fortran", "14.4.1+r175+gafa9b4ecc082-1", "7ab75675a549f874911f1598023da68a202cea13bfedf42658c13bc5a0957ff4",
    needs = ["gcc14", "libisl"],
    description = "Fortran front-end for GCC (14.x.x)")
chaotic("gcc14-libs", "14.4.1+r175+gafa9b4ecc082-1", "c57c71553bb84bd376de5ff5a9bd8032f6b120f16a349b51a252ea5465d05d49",
    needs = ["glibc"],
    description = "Runtime libraries shipped by GCC (14.x.x)")
chaotic("gcdemu", "3.3.1-1", "345ed337c0b1ad450d3aa264eff072b7506b0d577bee516f6a88564c1f0d31d3", arch = "any",
    needs = ["cdemu-daemon", "python", "python-gobject", "gdk-pixbuf2", "glib2", "gtk3", "libappindicator", "libnotify"],
    description = "GNOME panel applet controlling cdemu-daemon")
chaotic("gdm-prime", "49.0.1-1.1", "08c3ef5c7497fa9ac2ba286d382053f74886854096241720be86d61ea67a7e57",
    needs = ["accountsservice", "audit", "bash", "gcc-libs", "gdk-pixbuf2", "glib2", "glibc", "gnome-session", "gnome-shell", "gtk3", "json-glib", "keyutils", "libcanberra", "libgudev", "libx11", "libxau", "libxcb", "libxdmcp", "pam", "systemd-compat", "systemd-libs", "upower", "libgdm"],
    description = "Display manager and login screen - patched with Prime support for Optimus laptops")
chaotic("gdm-settings", "5.0-1.2", "58146db49f187a42a36f0d0e64895a78bc8cedcb0dd119f38011de8cbc5656e3", arch = "any",
    needs = ["gdm", "libadwaita", "glib2-devel", "python-gobject", "gettext", "polkit"],
    description = "A settings app for Gnome's Login Manager, GDM")
chaotic("gdm-settings-git", "5.0.r13.g32eb7d2-1", "bfb46b292578b1cc6030c06078fb49ced3fa8a5aceca325a6c16464fbb194855", arch = "any",
    needs = ["gdm", "libadwaita", "glib2-devel", "python-gobject", "gettext", "polkit"],
    description = "A settings app for Gnome's Login Manager, GDM")
chaotic("gdmap", "1.4.0-1", "416f3a42959af2128be747b2e9a32758b4c8585926c3796d4072bf9d2c04cf6a",
    needs = ["libxml2", "glibc", "cairo", "glib2", "gdk-pixbuf2", "gtk3"],
    description = "Tool to inspect the used space of folders")
chaotic("geany-plugin-addons-git", "2.1.0.r67.g289d3fa-1", "a8ebe3f062f487e0168f38a074defe0932f2ac61ba755a0ae5c1ac89e1947333",
    needs = ["geany", "geany-plugin-utilslib-git"],
    description = "Plugin for Geany - addons")
chaotic("geany-plugin-autoclose-git", "2.1.0.r67.g289d3fa-1", "078ca6b7fe9268f81a2d9f185687491d228034259d9d3840436988f220290245",
    needs = ["geany", "geany-plugin-utilslib-git"],
    description = "Plugin for Geany - autoclose")
chaotic("geany-plugin-automark-git", "2.1.0.r67.g289d3fa-1", "9a57af9e6f7d3887bafccca073b074271105dff7fe95848a1f0a386c6442f7e8",
    needs = ["geany", "geany-plugin-utilslib-git"],
    description = "Plugin for Geany - automark")
chaotic("geany-plugin-geanylua-git", "2.1.0.r67.g289d3fa-1", "ba3478cd875c814d95efd1d41ad2a03e38bd9657a5c1e0ab022dca020b7c8d0a",
    needs = ["geany", "lua", "geany-plugin-utilslib-git"],
    description = "Plugin for Geany - geanylua (lua55)")
chaotic("geany-plugin-git-changebar-git", "2.1.0.r67.g289d3fa-1", "e82e5411d95a09cab6d99dbf2ec22e8ccbcb687b29141b31860d2612d4f48717",
    needs = ["geany", "libgit2", "geany-plugin-utilslib-git"],
    description = "Plugin for Geany - git-changebar")
chaotic("geany-plugin-lsp-git", "2.1.0.r67.g289d3fa-1", "69d360766656cb72ea2c13305fe2b692b4732bbbfdbc179fdba06db8262045b1",
    needs = ["geany", "geany-plugin-utilslib-git"],
    description = "Plugin for Geany - lsp")
chaotic("geany-plugin-overview-git", "2.1.0.r67.g289d3fa-1", "62cbfcc99039b51f406f9b218e7e6bd7a11fc5bb2a6f5f51c5bdd88d209f5276",
    needs = ["geany", "geany-plugin-utilslib-git"],
    description = "Plugin for Geany - overview")
chaotic("geany-plugin-preview-git", "0.2.4.r51.gf3ab293-1.3", "16538456ada6f2e4dd8010910f68c58eb05522ac64ed89c6076e1e53ee150fa3",
    needs = ["cmark-gfm", "geany", "podofo", "webkit2gtk-4.1"],
    description = "Plugin for Geany to preview markdown and other markup languages")
chaotic("geany-plugin-projectorganizer-git", "2.1.0.r67.g289d3fa-1", "df789c56352f65a2720d6d850a9a5435b1e6c0da215dc2eba34aa331d633cf7e",
    needs = ["geany", "geany-plugin-utilslib-git"],
    description = "Plugin for Geany - projectorganizer")
chaotic("geany-plugin-spellcheck-git", "2.1.0.r67.g289d3fa-1", "1b24b26d86ea3e190564dc1a3ff3e480fd45f5243479e8d063e7c2c7053e2f20",
    needs = ["geany", "enchant", "geany-plugin-utilslib-git"],
    description = "Plugin for Geany - spellcheck")
chaotic("geany-plugin-treebrowser-git", "2.1.0.r67.g289d3fa-1", "e02de6578258b45a183993e2ece4cf3a7ab8aafb22597075469b7e94a2a59002",
    needs = ["geany", "geany-plugin-utilslib-git", "vte3"],
    description = "Plugin for Geany - treebrowser")
chaotic("geany-plugin-utilslib-git", "2.1.0.r67.g289d3fa-1", "ef9ab83ffad4bc134c729dd5e28537f5a01bf825e27939b23eb37a4a9bc7c47a",
    needs = ["geany"],
    description = "Plugin for Geany - Utils Library")
chaotic("geany-plugin-webhelper-git", "2.1.0.r67.g289d3fa-1", "b2499aa7d8b65dc5c66280ca02a17169c92721e4399ed196b9001b647f509a5e",
    needs = ["geany", "webkit2gtk-4.1", "geany-plugin-utilslib-git"],
    description = "Plugin for Geany - webhelper")
chaotic("gearboy", "3.8.23-1", "864c94c1d58f328e435cc2c66a4a965ef21428e4d9593f15550f9b9bc51db383",
    needs = ["sdl3"],
    description = "Game Boy / Gameboy Color emulator")
chaotic("gearlever", "4.6.2-1", "cecba12fde7a747f3a4a2cf2e56e33018d8a0dbe5155302f62c2feffaa407a0c",
    needs = ["7zip", "binutils", "dconf", "fuse2", "gdk-pixbuf2", "glibc", "glib2", "gtk4", "hicolor-icon-theme", "libadwaita", "squashfs-tools", "pango", "python-dbus", "python-desktop-entry-lib", "python-ftputil", "python-gobject", "python-pyxdg", "python-requests", "zlib", "dwarfs", "python"],
    description = "Manage AppImages with ease")
chaotic("geeqie-git", "3.6.r36.gf929c46-1", "6349c06fcaea1a2651eaeb41fbd2c6201be571790aa3e669bd3127d23ff0a93f",
    needs = ["cfitsio", "djvulibre", "exiv2", "ffmpegthumbnailer", "gtk4", "imath", "libarchive", "libheif", "libraw", "libshumate", "libspelling", "lua", "openexr", "openjpeg2", "poppler-glib", "cairo", "gdk-pixbuf2", "glib2", "graphene", "gtksourceview5", "libjpeg-turbo", "libjxl", "lcms2", "pango", "libtiff", "libwebp"],
    description = "Lightweight image viewer")
chaotic("genymotion", "3.12.0-1", "c102bdc639e15add6bc4501d3101cee49bbfb19566b5c2e25f7e00438546a92b",
    needs = ["e2fsprogs", "keyutils", "krb5", "libgpg-error", "lz4", "systemd-libs", "xz", "zlib"],
    description = "Complete set of tools that provides a virtual environment for Android.")
chaotic("geph5-client", "0.5.7-1", "8f3b81cc41c93bbe14096b931d936cbb065c9f147d211ad249c97be7ac3cb5ff",
    needs = ["libgcc", "glibc"],
    description = "The command-line Geph5 client")
chaotic("gerrit", "3.14.5-1", "3298f4bd6a62484f858b97a6ccb7a1e5d6697c92654f36290a5ca8fbb46fb2f3", arch = "any",
    needs = ["jdk-openjdk", "libcups"],
    description = "Web-based code review tool built on top of Git")
chaotic("geticons-git", "1.2.2.r4.gc6b06fa-1.1", "1d645529a73d10be64260862941c707caf0bbdabfbbb642d1f46a203520a01ea",
    description = "CLI tool to get icons on Linux and other Freedesktop systems")
chaotic("getmail6", "6.21.04-1", "597f4da2fb6a0f2217315afc1ad576fd33bf2d9bbb3ab02b23a2b793ee523d87", arch = "any",
    needs = ["python"],
    description = "mail retriever with support for POP3, IMAP4, SDPS; fork of getmail 5.14 modified to support python3")
chaotic("getoptions-git", "3.3.2.r0.g139d121-1", "043c045655e6e53cb9a602888e5498bce9996030ed93c045474c9d27652a2653", arch = "any",
    needs = ["bash"],
    description = "An elegant option/argument parser for shell scripts")
chaotic("gfxreconstruct", "1.4.321.0-1", "9bdfa5b5e2971575e4c2260cfbdded0ad29f83ef4c19f7dee3379c72f4e8c589",
    needs = ["python", "zlib", "lz4", "zstd", "gcc-libs", "glibc"],
    description = "Graphics API Capture and Replay Tools for Reconstructing Graphics Application Behavior")
chaotic("ghostty-git", "1.4.0.r262.gf6cb4cf-1", "d979472436342fe2dfedffed7b7604e8553632f533246f959f9b78bc1d717a33",
    needs = ["bzip2", "fontconfig", "freetype2", "glibc", "glib2", "gtk4", "gtk4-layer-shell", "libx11", "harfbuzz", "libadwaita", "libpng", "oniguruma", "pixman", "wayland", "zlib", "ghostty-shell-integration-git", "ghostty-terminfo-git"],
    description = "Fast, native, feature-rich terminal emulator pushing modern features")
chaotic("ghostty-nautilus-git", "1.4.0.r262.gf6cb4cf-1", "8424f374176dc0e75a11ad81027d63550942e8b6544882cc4ca825749836de9f",
    needs = ["ghostty", "nautilus-python"],
    description = "Open in Ghostty for GNOME Files")
chaotic("ghostty-shell-integration-git", "1.4.0.r262.gf6cb4cf-1", "4294a7dd4550db95bb64b00467ea6f2f66cbd7d146e2b9314e5caa4a75e1c756",
    description = "Shell integration scripts for ghostty")
chaotic("ghostty-terminfo-git", "1.4.0.r262.gf6cb4cf-1", "7c322e70d9950e49b57f35268a8bc18fe4d1e3558c87eab74c771f4739587267",
    description = "Terminfo for ghostty")
chaotic("giada-git", "1.6.0.r159.g21fcaa4-1", "386ec57c164719c71badfc948aebd0145e2c94bf7c17ce47fbefebda47f9a1b1",
    needs = ["alsa-lib", "fmt", "jack2", "libpulse", "libsamplerate", "libsndfile", "libx11", "libxcursor", "libxft", "libxinerama", "rtmidi", "rubberband", "hicolor-icon-theme", "python"],
    description = "A free, minimal, hardcore audio tool for DJs, live performers and electronic musicians")
chaotic("giblib", "1.2.4-9.1", "c90fb9b1ebec9a8a324eafb292750b28fb384a0fc1de79ddd879608fbf843eb8",
    needs = ["imlib2", "libxext", "freetype2"],
    description = "A library that feh uses as a wrapper to imlib2")
chaotic("gimp-git", "3.2.4.r2420.g8d99735-1", "87041452e6055d2cc549662d39336c99a51048f6fe8727cd487f05647baf88b5",
    needs = ["appstream", "babl", "cairo", "cfitsio", "ffmpeg", "gegl", "lcms2", "libgexiv2", "libgudev", "librsvg", "libwmf", "libxmu", "mypaint-brushes", "openexr", "poppler-data", "poppler-glib", "python-gobject", "sdl2-compat"],
    description = "GNU Image Manipulation Program")
chaotic("gis-weather", "0.8.4.17-1.3", "18e2801370f32214cc58f3f1e1ea1d4a1e45186bd3fcce619aff9a557b97d6db", arch = "any",
    needs = ["gtk3", "libappindicator-gtk3", "python", "python-cairo", "python-distro", "python-gobject"],
    description = "Customizable weather widget")
chaotic("gis-weather-git", "0.8.4.25.r0.gc587055-1", "7b5e65c052096ab2157dfc12b9f6d087a15cfad56c45fbc5063678080b0d2df5", arch = "any",
    needs = ["gtk3", "libappindicator", "python", "python-cairo", "python-distro", "python-gobject"],
    description = "Customizable weather widget")
chaotic("git-cola", "4.20.1-1", "5ce5fc08025324775140ce12335a4c956a3b85af124193604dc2086828eaf709", arch = "any",
    needs = ["git", "hicolor-icon-theme", "python-numpy", "python-polib", "python-pyqt6", "python-qtpy", "qt6-svg"],
    description = "The highly caffeinated Git GUI")
chaotic("git-credential-manager-bin", "3.1.0-1", "7a8c22103f5063a4ace77ba4560dbd5f8236203ee3fbab240601f94e47e71acc",
    needs = ["fontconfig", "git", "icu", "krb5", "zlib"],
    description = "Secure, cross-platform Git credential storage with authentication to GitHub, Azure Repos, and other popular Git hosting services.")
chaotic("git-extras", "7.5.0-1", "0a0d84d70a7f24edb4fdebf46358ac9612421ec8cd76fbd30368acb2610674f2", arch = "any",
    needs = ["git"],
    description = "GIT utilities -- repo summary, commit counting, repl, changelog population and more")
chaotic("git-fixup-git", "1.6.1.r18.gdc7a10e-1", "6d2922708d517b8d33d5be79d2db47290a6364f72adc5331170ea41c16d15829", arch = "any",
    needs = ["git"],
    description = "Provide a likely candidate for git commit --fixup")
chaotic("git-interactive-rebase-tool-git", "2.4.1.r51.g4d16b29-1", "4d7e4979b70fd559c7e3bbde938aa81a0f12e8d1a44536c4a75cba40606babd3",
    needs = ["libgit2"],
    description = "Terminal-based sequence editor for git interactive rebase")
chaotic("github-copilot-cli", "1.0.129-1", "2b6e9355f85a78b5a8d3a76217c3bae839b6fd7bc9b20a6087aa8bb8c702152d",
    needs = ["glibc", "gcc-libs", "nodejs", "glib2", "libsecret"],
    description = "GitHub Copilot CLI brings the power of Copilot coding agent directly to your terminal.")
chaotic("github-desktop", "3.4.14-2", "9331cd5594748794a172380a393930bed7eab6e2ee75ea094a59f4b0ffbf4306",
    needs = ["curl", "git", "libsecret", "libxss", "nspr", "nss", "gnome-keyring", "unzip"],
    description = "GUI for managing Git and GitHub")
chaotic("gitify-git", "8.4.0.r0.ga14c574-1", "b9159471a98cb952d433eb73731ab1386116cbcf04eee4797a38a4208da9df18", arch = "any",
    needs = ["electron44"],
    description = "GitHub tray icon and notifications")
chaotic("gitkraken", "12.8.0-1", "df3beb1ae0982e5fb23943dfd26a6d8079717219e973afcdd4a3012835dea2b6",
    needs = ["alsa-lib", "nss", "gtk3", "libsecret", "libxkbfile"],
    description = "The intuitive, fast, and beautiful cross-platform Git client.")
chaotic("gittyup", "2.0.0-3", "f7eac7c76cd8b36917777e5fb4268bcb52d381d443e8c2d69f293f2070d1ab87",
    needs = ["cmark", "git", "hunspell", "hicolor-icon-theme", "icu", "libsecret", "libssh2", "lua", "lua-lpeg", "openssl", "qt6-base"],
    description = "Graphical Git client (GitAhead fork)")
chaotic("gklib", "1:0.0.1-2", "39ab66b9c4955f18221887817c039cb82ffd55102a329effe2b2ff23b76f1f8b",
    needs = ["glibc", "libgcc", "libgomp"],
    description = "A library of various helper routines and frameworks used by many of the lab's software")
chaotic("glaxnimate-git", "0.6.0.r572.gcf016dc-1", "c947959680844894c2f7de5acbf9e945146d4cdfa9393708c8e607566c24469f",
    needs = ["ffmpeg", "karchive", "kcompletion", "kcoreaddons", "kcrash", "ki18n", "kwidgetsaddons", "kxmlgui", "potrace", "python", "qt6-tools"],
    description = "Simple vector animation program")
chaotic("glfw-wayland-minecraft-cursorfix", "3.4-6", "eff76195041ffb76a2e84a8d8a8385569b466d62a3f51449ea10b843aa7d1fae",
    needs = ["wayland", "libxkbcommon", "libglvnd"],
    description = "A free, open source, portable framework for graphical application development (wayland, patched for Minecraft)")
chaotic("glib2-devel-git", "2.91.0.r76.gf35ec1f-1", "8c5560d509975169357a9f031d16e81e5c5a94ff79c6996de120e78dfd2bcd26",
    needs = ["glib2-git", "glibc", "libelf", "python", "python-packaging"],
    description = "Low level core library - development files")
chaotic("glib2-git", "2.91.0.r76.gf35ec1f-1", "e8be8974ac4973e89aff04923ebc89e8cf73e642f1d2b7eb306e4fc42d39ca3c",
    needs = ["bash", "glibc", "libffi", "libsysprof-capture", "pcre2", "util-linux-libs", "zlib"],
    description = "Low level core library")
chaotic("glibc-eac", "2.44+r95+ga19add984c22-1", "ffbe16b94d3168328ca8bbb631c2d1fe202c6e712384d6de1695cf7de323fdc7",
    needs = ["linux-api-headers", "tzdata", "filesystem"],
    description = "GNU C Library with DT_HASH enabled")
chaotic("glrnvim", "1.6.0-0", "bd8ee5dc1c78b73592c1c44ceb2e12055f6ea0b4057e79168dc117e47e3e7130",
    needs = ["neovim"],
    description = "A GPU-accelerated neovim GUI.")
chaotic("gmsh-bin", "4.15.2-1", "f07fb452c0f42c3778d1babe3f3c17792865d7073fcab6df5bf062285b199d1f",
    needs = ["libxft", "libxinerama", "libxcursor", "glu"],
    description = "An three-dimensional finite element mesh generator with built-in pre- and post-processing facilities (includes SDK)")
chaotic("gnirehtet-bin", "2.5.1-1", "6f1c82da05ed505438542259e9b54a7e2bbddee451935272680e35adb0ee2cef",
    needs = ["android-tools"],
    description = "Gnirehtet provides reverse tethering for Android")
chaotic("gnome-bluetooth", "3.34.5+r16+g61cfff1c-3", "5c76dc82fe628bd52a80908b06ac8a4e1ae999de55648bd4759f32aa4b1d4fd7",
    needs = ["bluez", "gtk3", "libcanberra", "libnotify", "systemd-compat"],
    description = "GNOME Bluetooth Subsystem (legacy)")
chaotic("gnome-encfs-manager-bzr", "1.9.r562.c1721-2.3", "b838e4685a05ca274a22e89bde72a3aa57eef59f93a7b87eb9beed58d3e8b6f1",
    needs = ["encfs", "gtk3", "libgee", "libice", "libsecret", "libsm"],
    description = "An easy to use manager and mounter for Encfs stashes")
chaotic("gnome-icon-theme", "3.12.0-9", "2c42fd64a4c4d906bf47f9e085f5195555c7eec3caffcdaf9c16725539c56386", arch = "any",
    needs = ["hicolor-icon-theme", "gtk-update-icon-cache", "gnome-icon-theme-symbolic"],
    description = "GNOME icon theme")
chaotic("gnome-icon-theme-symbolic", "3.12.0-6", "69f9a5c842b4aaf7fb0a704b5685c2c5aeb8b17f728f1ea479d4ee98f8166564", arch = "any",
    needs = ["gtk-update-icon-cache", "hicolor-icon-theme", "librsvg"],
    description = "GNOME icon theme, symbolic icons")
chaotic("gnome-network-displays", "0.99.0-2", "a267d9600f8057d0ef855c295c0e5c9adc0982bbb6ced07e37d869ff64b945a7",
    needs = ["avahi", "dnsmasq", "gst-plugin-pipewire", "gst-plugins-bad", "gst-plugins-good", "gst-plugins-ugly", "gst-rtsp-server", "gstreamer", "gtk4", "json-glib", "libadwaita", "libnm", "libportal", "libportal-gtk4", "libpulse", "libsoup3", "networkmanager", "protobuf-c", "xdg-desktop-portal"],
    description = "Screencasting for GNOME. Supports the Miracast and Chromecast protocols.")
chaotic("gnome-shell-extension-alphabetical-grid-extension", "46.0-1", "b0897ba47020e106e29e90852941fecc76e3bf3d9e1755e6183d35105b42c6e2", arch = "any",
    needs = ["gnome-shell"],
    description = "Alphabetically order GNOME's app grid and folders")
chaotic("gnome-shell-extension-arch-update", "67-2", "732968ef8b127dac9d43d0b3fc4e92ea2de149c35370b1b5449ea62dd849d539", arch = "any",
    needs = ["fakeroot", "gnome-shell", "pacman-contrib"],
    description = "Convenient indicator for Arch Linux updates in GNOME Shell.")
chaotic("gnome-shell-extension-bing-wallpaper", "54-1", "0ef06b64e9cc641421ff157d42597612e8b5331f149e88e6c05c743e3a8f74f2", arch = "any",
    needs = ["gnome-shell"],
    description = "Changes your wallpaper daily to the bing.com background image")
chaotic("gnome-shell-extension-blur-my-shell", "80-2", "1b344aaaa42f283603242db9d8103ab829b34f4fbab9792741a28aba4fb43594", arch = "any",
    needs = ["gnome-shell"],
    description = "Extension that adds a blur look to different parts of the GNOME Shell")
chaotic("gnome-shell-extension-compiz-windows-effect-git", "r41.891f372-1", "a4f67e214535e759d3efb5b66f9a0a40058887c1e1571471621e30f4f0755700", arch = "any",
    needs = ["gnome-shell"],
    description = "Compiz wobbly windows effect with libanimation engine.")
chaotic("gnome-shell-extension-dash-to-dock", "1:111-1", "1025ffb98659319935a8831e88c1dbb2fcf95331d150d0cc59626f0da74609a1", arch = "any",
    needs = ["gnome-shell"],
    description = "Move the dash out of the overview transforming it in a dock")
chaotic("gnome-shell-extension-fly-pie-git", "33.r5.g28ea7f4-1", "103df3b9e90a56ad6eccab6dd31839b5084666e3ca429e4ed8319ffb27768344", arch = "any",
    needs = ["gnome-shell"],
    description = "Fly-Pie is an innovative marking menu written as a GNOME Shell extension.")
chaotic("gnome-shell-extension-gnome-ui-tune-git", "1.13.1.r2.g8d72ff3-1", "31310c5cef35b9a41e7ec5b18651c4ae1e55eea67e82d1c8d6fecd44f582ac0f", arch = "any",
    needs = ["gnome-shell"],
    description = "Tunes GNOME Overview UI to make it more usable.")
chaotic("gnome-shell-extension-gsconnect", "2:74-1", "739e5c723a10811026784fca712134086643bf875990f8e30ad93f3ec4240e44", arch = "any",
    needs = ["gnome-shell"],
    description = "KDE Connect implementation with GNOME Shell integration")
chaotic("gnome-shell-extension-gsconnect-git", "74.r0.g61cc76b-1", "18f3b307e4b60ca7d17326435c26553fd5116d27eb2d9c8c77b114f67d016ee2", arch = "any",
    needs = ["gnome-shell"],
    description = "KDE Connect implementation with GNOME Shell integration")
chaotic("gnome-shell-extension-hide-activities-git", "51.r11.gc916236-1", "fecfd531a04abbefc4ce7cc93ff0aa7f47cef0860fd9b698301a2d8d1d2caa2d", arch = "any",
    needs = ["gnome-shell"],
    description = "A simple GNOME Shell extension to hide the Activities button from the status bar")
chaotic("gnome-shell-extension-logo-menu", "25.2-2", "0b82eddf02eade6c468f629e62550f1e750a416f44863648c2fbef9545edfdcb", arch = "any",
    needs = ["gnome-shell"],
    description = "Quick access menu for the GNOME panel that help ease the workflow for newcomers and power users alike.")
chaotic("gnome-shell-extension-pop-shell-git", "1.2.0.r316.g7898b65-2", "2c4102cefcdd70fee3383b8d2e2ae77972ebba45bbce2a33f289a256d0b178bc", arch = "any",
    needs = ["fd", "gnome-shell", "pop-launcher-git", "pop-shell-shortcuts-git", "xorg-xprop"],
    description = "GNOME Shell extension for advanced tiling window management")
chaotic("gnome-shell-extension-space-bar-git", "40.r0.g282db83-2", "9d29c1e4373317f5a32484218490d2ec8cb356e2cec6454911aae4a19e973cd0", arch = "any",
    needs = ["gnome-shell"],
    description = "GNOME Shell extension that shows workspaces buttons in top panel")
chaotic("gnome-shell-extension-strata", "0.11.0-1", "d286a91856aa208f490188a84d96f32e28c46474ee39469cf3c8367df3d5ffde", arch = "any",
    needs = ["gnome-shell", "strata-daemon"],
    description = "Strata clipboard manager GNOME Shell extension")
chaotic("gnome-shell-extension-tiling-assistant", "56-1", "c5a7653575ebeb9a91a8fc341baa2a4c0414f802929379186ef0d0fa4535b39d", arch = "any",
    needs = ["gnome-shell"],
    description = "A GNOME Shell extension which adds a Windows-like snap assist to the GNOME desktop")
chaotic("gnome-shell-extension-top-bar-organizer", "14-1", "0daefbd393bddd4721e29965a48c7214ea6d92c40eb3be90419a039c79ee54fa", arch = "any",
    needs = ["gnome-shell"],
    description = "Gnome: Organize the items of the top (menu)bar")
chaotic("gnome-shell-extension-ubuntu-dock-git", "111ubuntu1.r0.g26ff6525-1", "40bb7786db0e1b0f3bb63161197fd42c9313206a3711b05bb6895b4edde59a10", arch = "any",
    needs = ["gnome-shell"],
    description = "A dock for the Gnome Shell, default Ubuntu experience")
chaotic("gnome-shell-extension-wallpaper-slideshow", "14.3-1", "eb571aa2565560bcfd05170286a107809e1e857892546b6f4ecf2025061af594", arch = "any",
    needs = ["gnome-shell"],
    description = "Wallpaper slideshow extension for GNOME")
chaotic("gnome-shell-extension-waywallen", "0.4.10-1", "a7f69d9369d7876ebca19a3c2395b62083e4feea9efc8e4f419463ff649b2f3e", arch = "any",
    needs = ["waywallen-display", "gtk4", "graphene", "dconf", "gnome-shell"],
    description = "GNOME extension for waywallen.")
chaotic("gnome-shell-pomodoro", "1.1.0-1", "7dc7843a7fbdb5c97db1e615dba55d76eaf476de896f879cdacc6f59e854a0ff",
    needs = ["gobject-introspection", "glib2", "gom", "gtk4", "libadwaita", "cairo", "glibc", "sqlite", "gstreamer", "libpeas-2", "pango", "graphene", "json-glib"],
    description = "A time management utility for GNOME based on the pomodoro technique")
chaotic("gnome-terminal-transparency", "3.60.0-1", "76f1dc6687a3f08799c5aa835d6b41d2303601fdc92dae03a47b85cad183f146",
    needs = ["cairo", "dconf", "glib2", "glibc", "gsettings-desktop-schemas", "gtk3", "hicolor-icon-theme", "libgcc", "libhandy", "libstdc++", "libx11", "pango", "util-linux-libs", "vte3"],
    description = "The GNOME Terminal Emulator with background transparency")
chaotic("gnome-x11-gesture-daemon", "0.2.1-2.1", "b19c70f05da9ab18b8dc4944416ec1d5aa30f52194a699b2fd05732234636d0e",
    needs = ["libinput"],
    description = "GNOME gesture improvements daemon")
chaotic("go-mtpfs-git", "r229.90e1693-1", "2620aaeae03869aa804c648d9d848f9a0c8450189b9dae3703efdc9bfc9a6f9d",
    needs = ["libusb", "fuse2"],
    description = "Simple tool for viewing MTP devices as FUSE filesystems")
chaotic("godot-export-templates-android-bin", "4.8-1", "57e54fb43fe5408d92571f06d069e7af963d3f20cb33f342d6a728eed9b2c422", arch = "any",
    description = "Godot export templates - android")
chaotic("godot-export-templates-apple-bin", "4.8-1", "7f52437321c4c021fb78211cd2180658a482bb22921944433c09160f7dceec43", arch = "any",
    description = "Godot export templates - apple")
chaotic("godot-export-templates-linux", "4.8-1", "10ae79e2b595579bf0c55a5bb12063009ee93d8ff610c6355d40404c10589c9f", arch = "any",
    description = "Godot export templates - Linux x86_64")
chaotic("godot-export-templates-web-bin", "4.8-1", "afea8b33e400990a6d2d7fa4abf3ecfbb04216cd389da62903bd508dcb0e3178", arch = "any",
    description = "Godot export templates - web")
chaotic("godot-export-templates-windows-bin", "4.8-1", "b5efc0fc0710fae56314ad77e53e5343f831f9778265aceca7fbc5b54a54adbc", arch = "any",
    description = "Godot export templates - windows")
chaotic("godot-git", "4.9.r543.g1c20993-1", "dadde1e2bcb4197dac007d965a79719ba44ce441776e66517082007c4cc6c071",
    needs = ["embree", "freetype2", "graphite", "harfbuzz", "harfbuzz-icu", "hicolor-icon-theme", "libglvnd", "libspeechd", "libsquish", "libtheora", "libvorbis", "libwebp", "libwslay", "libxcursor", "libxi", "libxinerama", "libxrandr", "miniupnpc", "pcre2"],
    description = "Advanced cross-platform 2D and 3D game engine")
chaotic("godot-mono-git", "4.8.r543.g1c20993-1", "e7ae3f8fce8e67fcc454ac6518f96a8c086982ce79e38d9534cd59bc40fab7d1",
    needs = ["embree", "freetype2", "graphite", "libglvnd", "libspeechd", "libsquish", "libtheora", "libvorbis", "libwebp", "libwslay", "libxcursor", "libxi", "libxinerama", "libxrandr", "mbedtls", "pcre2", "dotnet-sdk", "hicolor-icon-theme", "bash"],
    description = "Advanced cross-platform 2D and 3D game engine")
chaotic("gojq", "0.12.21-1", "7af9e3a90c4b984d111dd5936458961dc0d34f08e9bebf904a31038cee77ab2e",
    needs = ["glibc"],
    description = "Pure go implementation of jq")
chaotic("golazo", "0.33.0-1", "5bd09207eebfbd36b71703646332296a86b8c94af94d528ba5aad448e628ff12",
    needs = ["glibc"],
    description = "A minimalist TUI for following football / soccer matches in real-time")
chaotic("goldendict-ng", "26.11.2-1", "b3ee326e6c07acf4b62d73fa61efad59fcdfddeb22db094deeb3739741cbadb8",
    needs = ["hunspell", "libvorbis", "libxtst", "lzo", "zlib", "xz", "libeb", "tomlplusplus", "fmt", "opencc", "xapian-core", "libzim", "qt6-base", "qt6-svg", "qt6-multimedia", "qt6-webengine", "qt6-speech", "qt6-5compat"],
    description = "The Next Generation GoldenDict (supports Qt WebEngine & Qt6)")
chaotic("gonic", "0.23.0-1", "9c0a9bd7f21fd71d405c5d6c2ccc69a7bf246bbc15f4b4d0911e4282deea7bfd",
    description = "A lightweight music streaming server which implements the Subsonic API")
chaotic("goocanvas2", "2.0.4-11.1", "85f65b75ac39ef2693b2096153824dc0dea00476ee92eb4627208d0b5d232601",
    needs = ["gtk3"],
    description = "A cairo canvas widget for GTK+, legacy version")
chaotic("goodvibes", "0.8.4-1", "1dc9be5f18d1a855d9c40d2cb057dfbfa0bb8a30d7ce172be7348df3c72e068f",
    needs = ["libkeybinder3", "libsoup3", "gst-plugins-base", "gst-plugins-bad", "gst-plugins-good", "gst-plugins-ugly"],
    description = "Lightweight internet radio player")
chaotic("goofcord-bin", "2.3.2-2", "e57f31662b86dd50333c76043ebf6161fb3f1e33588fed96d299de34a61af88e",
    needs = ["electron45-bin"],
    description = "Take control of your Discord experience with GoofCord – the highly configurable and privacy first discord client.")
chaotic("googerteller-git", "r46.985c9bb-1.1", "3ed4b7415b3822b705f43760ea4bc7eb06bd6a04fa09e221e52be83a1af655df",
    needs = ["pcaudiolib", "tcpdump"],
    description = "Audible feedback on just how much your browsing feeds into Google")
chaotic("google-chrome", "159.0.8154.112-1", "189a34410a7eee8feec04c54b59a608b1014589f46e8043d65425ef0591909c8",
    needs = ["alsa-lib", "gtk3", "libcups", "libxss", "libxtst", "nss", "ttf-liberation", "xdg-utils"],
    description = "The popular web browser by Google (Stable Channel)")
chaotic("google-earth-pro", "7.3.7.1463-2", "80c707eac43232b9ad0967701f54b94ecd34f5c99b1571b05f25a4fbd5d369e1",
    needs = ["alsa-lib", "desktop-file-utils", "fontconfig", "glu", "gst-plugins-base-libs", "hicolor-icon-theme", "libcups", "libsm", "libproxy", "libxi", "libxml2-legacy", "libxrender", "sqlite"],
    description = "3D interface to explore the globe, terrain, streets, buildings and other planets (Pro version)")
chaotic("gopher64", "1.2.6-1", "3fc4be4ee762c984652e479e0e21a90dc548909177dfa7c53812d2f408d64725",
    needs = ["fontconfig", "glibc", "hicolor-icon-theme", "libgcc", "libstdc++", "vulkan-icd-loader"],
    description = "A Nintendo64 emulator")
chaotic("gotop", "4.2.0-3", "cc51d83bba08e6a2d12b82976e88913bd2f2ef79a77b405d71d0d87540eeccb5",
    needs = ["glibc"],
    description = "A terminal based graphical activity monitor inspired by gtop and vtop")
chaotic("goverlay-git", "2.1.1.r8.g2d49aa7-1", "36c9106b674fd8b8769d2f3662061aa3b4a83d4f719e257a03e88b7b18bb566f",
    needs = ["7zip", "coreutils", "curl", "fontconfig", "git", "glu", "libgit2", "libnotify", "mangohud", "mesa-utils", "pciutils", "polkit", "qt6pas", "sdl2-compat", "ttf-nerd-fonts-symbols"],
    description = "A GUI to help manage Vulkan/OpenGL overlays")
chaotic("goxlr-utility", "1.2.4-2", "721b8978354c504f6e523756786e21a13d0aa3ef622a6396900214806216a9fd",
    needs = ["libusb", "bzip2", "libpulse", "speech-dispatcher"],
    description = "A utility for monitoring and controlling a TC-Helicon GoXLR or GoXLR Mini.")
chaotic("gpredict", "2.7-1", "3614c84066e949c7695dfa8dcf29ac3e902dca56b6376ba5ba0de6e64ca4467d",
    needs = ["curl", "gtk3", "hamradio-menus"],
    description = "Real-time satellite tracking and orbit prediction application")
chaotic("gpt4all-chat-data", "1.5-1", "257cc630603faa2a8bad024c7141830f3f5420d5df4107ce9869c34e73e6c1f5", arch = "any",
    description = "Embedding model for LocalDocs")
chaotic("gpt4all-chat-git", "3.10.0.r4.gb666d16-1.4", "2dec20a828afe4d07dd2a829baf04a13351a56c40a174e1f231c457e5e755154",
    needs = ["qt6-base", "qt6-declarative", "qt6-httpserver", "qt6-svg", "fmt", "qt6-webengine"],
    description = "Qt-based frontend to run LLMs locally")
chaotic("gpu-screen-recorder-git", "6.2.3.r4.gbcb651e-1", "501c82dccdf04b8341181b0fa50c6100981f60d12f0c87ba99170e79d81f6423",
    needs = ["dbus", "ffmpeg", "libcap", "libdrm", "libglvnd", "libjpeg-turbo", "libpipewire", "libpulse", "libva", "libx11", "libxcomposite", "libxdamage", "libxfixes", "libxrandr", "wayland"],
    description = "A shadowplay-like screen recorder for Linux. The fastest screen recorder for Linux")
chaotic("gpu-screen-recorder-gtk-git", "5.8.1.r2.g0de1761-1", "bb9d03f829d3a0504cab6bf0be39ddc63398a1c8b633ea399e615a8b496545c0",
    needs = ["gtk3", "libayatana-appindicator", "libx11", "gpu-screen-recorder"],
    description = "A GTK UI for GPU Screen Recorder in the style of ShadowPlay")
chaotic("gpu-screen-recorder-notification-git", "1.3.12.r0.g51b9d8f-1", "0375d3533a3b04c6c23929c48db352a9e3018a9040c1f0efcb601616567aca01",
    needs = ["libglvnd", "libx11", "libxext", "libxkbcommon", "libxrandr", "libxrender", "pango", "wayland"],
    description = "Notification in the style of ShadowPlay")
chaotic("gpu-screen-recorder-ui-git", "1.15.1.r4.g9bb550c-1", "b15424db40fa0fbe16c6ecd93585772cbe53d1b469a0ce688fdc086f21f0b7b4",
    needs = ["dbus", "libdrm", "libglvnd", "libpulse", "libx11", "libxcomposite", "libxcursor", "libxext", "libxfixes", "libxi", "libxkbcommon", "libxrandr", "libxrender", "pango", "wayland", "gpu-screen-recorder", "gpu-screen-recorder-notification"],
    description = "A fullscreen overlay UI for GPU Screen Recorder in the style of ShadowPlay")
chaotic("gr-foo-git", "r176.4c2a471-1.15", "571cd06ec52992128a25d1ed12621c63b456ee7fcb9cda722fcc84b15da7511f",
    needs = ["boost-libs", "gnuradio", "libuhd", "libvolk", "libsndfile", "log4cpp", "pybind11"],
    description = "gnuradio custom blocks by bastibl. Latest git checkout.")
chaotic("gr-ieee802-11-git", "r377.ad0598e-1.3", "193a4a06a22b771454bab9dfffa0bdff3b25b6b177c7b15262dd1d9a4588cff2",
    needs = ["gnuradio", "log4cpp", "gr-foo-git", "python-gnuradio"],
    description = "An IEEE 802.11 a/g/p transceiver for GNU Radio.")
chaotic("gr-limesdr-git", "3.0.1.r72.g79b4c2e-1.5", "8ee70032dffd0a07d716580234e5739d0a2e7b294d2053f1e77dceae67f7773b",
    needs = ["fmt", "gnuradio", "spdlog", "limesuite", "python", "python-gnuradio"],
    description = "gr-limesdr Plugin for GNURadio")
chaotic("gr-lora_sdr-git", "1.0.0.r139.g862746d-1.2", "d522a9d81105f1ddd14e289a12378032589f5c0c3766b5fdb877275d3c7f04f7",
    needs = ["gnuradio", "python", "python-gnuradio", "python-loudify-git", "python-pandas"],
    description = "GNU Radio blocks for fully-functional LoRa transceiver")
chaotic("gradle8", "8.14.8-1", "b5fbf0b57930a4b39705888ac2085064fdfeca0c7b55f569aa727a72f758d981", arch = "any",
    needs = ["bash", "coreutils", "findutils", "sed", "which", "jdk-openjdk"],
    description = "Powerful build system for the JVM")
chaotic("graphite-cursor-theme-git", "2021.11.26.r11.g0249b10-1", "3786c1cc7c0cd694eea1736c78f3ce1d7bf833bad8308b5a299b194af33eea6b", arch = "any",
    description = "An x-cursor theme inspired by Graphite gtk theme.")
chaotic("graphite-gtk-theme-black-compact-git", "2026.08.23.r5.g364173f-1", "673c0c3ce2430d8f216c31b7c2725374d9358920c31e61bed3b39df670e97cd3", arch = "any",
    needs = ["gnome-themes-extra"],
    description = "Graphite gtk theme")
chaotic("graphite-gtk-theme-black-git", "2026.08.23.r5.g364173f-1", "a83c2a4996e542c80b43074a4674bcd5d25bcb6c6c6123e1b84ca78a25e7dc76", arch = "any",
    needs = ["gnome-themes-extra"],
    description = "Graphite gtk theme")
chaotic("graphite-gtk-theme-black-normal-compact-git", "2026.08.23.r5.g364173f-1", "0a7f7d86966489a97fa710037f8709574d891742ac39268e224adec8153a2e49", arch = "any",
    needs = ["gnome-themes-extra"],
    description = "Graphite gtk theme")
chaotic("graphite-gtk-theme-black-normal-git", "2026.08.23.r5.g364173f-1", "cf4533907dfe3a6c1d072b1107803da22e0e58270c047c1d14d4273d232716c3", arch = "any",
    needs = ["gnome-themes-extra"],
    description = "Graphite gtk theme")
chaotic("graphite-gtk-theme-black-rimless-compact-git", "2026.08.23.r5.g364173f-1", "cf8fb893f35c6c112b1e04dccf3c97ac72122d470f1e2a89fd8b1250fd1911d2", arch = "any",
    needs = ["gnome-themes-extra"],
    description = "Graphite gtk theme")
chaotic("graphite-gtk-theme-black-rimless-git", "2026.08.23.r5.g364173f-1", "fb24a68de581bf28635f7e113e9c51c53646c0c638e5600cba688b7c8ad46abc", arch = "any",
    needs = ["gnome-themes-extra"],
    description = "Graphite gtk theme")
chaotic("graphite-gtk-theme-black-rimless-normal-compact-git", "2026.08.23.r5.g364173f-1", "0fff961d22b411c1e971d2a9bb12f590e158ce6cd0478496b9a65c155c92ae69", arch = "any",
    needs = ["gnome-themes-extra"],
    description = "Graphite gtk theme")
chaotic("graphite-gtk-theme-black-rimless-normal-git", "2026.08.23.r5.g364173f-1", "1c536db5a15dca5fdcaa43f3045e6d5e993879757301b404e9227e671c446db0", arch = "any",
    needs = ["gnome-themes-extra"],
    description = "Graphite gtk theme")
chaotic("graphite-gtk-theme-compact-git", "2026.08.23.r5.g364173f-1", "641b0fa60e062e15c7224887ee1c4b33f082b4b3a2cfbcd30476f58cd5ce84c9", arch = "any",
    needs = ["gnome-themes-extra"],
    description = "Graphite gtk theme")
chaotic("graphite-gtk-theme-git", "2026.08.23.r5.g364173f-1", "5f821e01258e7b5b0087283076fc9e02cb1e18178731a0e45e4f4779ce95a904", arch = "any",
    needs = ["gnome-themes-extra"],
    description = "Graphite gtk theme")
chaotic("graphite-gtk-theme-nord-compact-git", "2026.08.23.r5.g364173f-1", "d12ac66a11e799a003ef6bcb0de4ca254bf913831f83eb830dfb58f0f452830c", arch = "any",
    needs = ["gnome-themes-extra"],
    description = "Graphite gtk theme")
chaotic("graphite-gtk-theme-nord-git", "2026.08.23.r5.g364173f-1", "15579f1574b7e56b06df8d34931ecf2e7bade61e097352512cff0082a31ae5cc", arch = "any",
    needs = ["gnome-themes-extra"],
    description = "Graphite gtk theme")
chaotic("graphite-gtk-theme-nord-normal-compact-git", "2026.08.23.r5.g364173f-1", "622d8858de66c2e18c15fae010f2e087a11c5bef5c4ecbf85832b20f460e332a", arch = "any",
    needs = ["gnome-themes-extra"],
    description = "Graphite gtk theme")
chaotic("graphite-gtk-theme-nord-normal-git", "2026.08.23.r5.g364173f-1", "6366c47051f8082e8cf7a50ad1442b8490dd70d3ce835357694197c8e1de6429", arch = "any",
    needs = ["gnome-themes-extra"],
    description = "Graphite gtk theme")
chaotic("graphite-gtk-theme-nord-rimless-compact-git", "2026.08.23.r5.g364173f-1", "4d1ca37609d58cd43ec2af83740fd234cd13bed9ced094f1f0ad1364d3bc1ac0", arch = "any",
    needs = ["gnome-themes-extra"],
    description = "Graphite gtk theme")
chaotic("graphite-gtk-theme-nord-rimless-git", "2026.08.23.r5.g364173f-1", "3aa607a013f8bbb954ef2763baa03c79846b362d3152f47379e84663108e3151", arch = "any",
    needs = ["gnome-themes-extra"],
    description = "Graphite gtk theme")
chaotic("graphite-gtk-theme-nord-rimless-normal-compact-git", "2026.08.23.r5.g364173f-1", "7b500dbbd3fb023e595dd70d4a32842dddfef802f2389e8638a0736a7d7ec9a1", arch = "any",
    needs = ["gnome-themes-extra"],
    description = "Graphite gtk theme")
chaotic("graphite-gtk-theme-nord-rimless-normal-git", "2026.08.23.r5.g364173f-1", "4b38d086c0b4c02ab0dea02d9e6811d030ef3e8a3d9db6ff915e9467a836535c", arch = "any",
    needs = ["gnome-themes-extra"],
    description = "Graphite gtk theme")
chaotic("graphite-gtk-theme-normal-compact-git", "2026.08.23.r5.g364173f-1", "f349c211be88ae4f7a7fe2a542d6c9bb82845664451335c3d5bc3099665c2fcc", arch = "any",
    needs = ["gnome-themes-extra"],
    description = "Graphite gtk theme")
chaotic("graphite-gtk-theme-normal-git", "2026.08.23.r5.g364173f-1", "06272c469f3c345821c3fe57dac2b220603a665ad9b2eeaa741154c01df18945", arch = "any",
    needs = ["gnome-themes-extra"],
    description = "Graphite gtk theme")
chaotic("graphite-gtk-theme-rimless-compact-git", "2026.08.23.r5.g364173f-1", "3f50b1a752c62f3453e20a65ef06e60d624e046239f9e8eba7e154bbf54f008e", arch = "any",
    needs = ["gnome-themes-extra"],
    description = "Graphite gtk theme")
chaotic("graphite-gtk-theme-rimless-git", "2026.08.23.r5.g364173f-1", "ff083837ba39b9e7b00263b0d0c649606ba5a8aeedd9f00e2bdf7f5e5eae3afd", arch = "any",
    needs = ["gnome-themes-extra"],
    description = "Graphite gtk theme")
chaotic("graphite-gtk-theme-rimless-normal-compact-git", "2026.08.23.r5.g364173f-1", "bbf94e5409cf3fecfd6de2a9d5ee7f63b7574cb3e9cda6fd5e38d44f8e3fc7e0", arch = "any",
    needs = ["gnome-themes-extra"],
    description = "Graphite gtk theme")
chaotic("graphite-gtk-theme-rimless-normal-git", "2026.08.23.r5.g364173f-1", "367219e7ea207144e2a2fe6ce8026754fb6da2a6e3b1d18bfddbec0490509052", arch = "any",
    needs = ["gnome-themes-extra"],
    description = "Graphite gtk theme")
chaotic("graphite-gtk-theme-wallpaper-git", "2026.08.23.r5.g364173f-1", "2fd0a33912d690d128cc7f2814d349d16aaded3a53b1f15d47e3d9d0af49a006", arch = "any",
    needs = ["gnome-themes-extra"],
    description = "Graphite gtk theme")
chaotic("grass", "8.5.0-2.1", "814a836aeba92e51952ba668e32146567d3810c7b5306041f50c8202b44e0544",
    needs = ["bzip2", "cairo", "fftw", "fontconfig", "freetype2", "gcc-libs", "gdal", "geos", "glibc", "glu", "libpng", "libsvm", "libtiff", "libx11", "libglvnd", "netcdf", "openblas", "pdal", "proj", "python-gdal", "python-numpy", "python-pillow", "python-wxpython", "readline", "zlib", "zstd"],
    description = "Geospatial data management and analysis, image processing, graphics/maps production, spatial modeling and visualization")
chaotic("green-recorder", "3.2.10-1.7", "97c396850e760acb0d80b74da1dd02e9379ab61912e067f4a2086e936e4df933", arch = "any",
    needs = ["python-pydbus", "python-gobject", "python-urllib3", "ffmpeg", "imagemagick", "xorg-xdpyinfo", "xorg-xwininfo", "libappindicator-gtk3", "gawk"],
    description = "Simple screen recorder for Linux desktop, supports Wayland & Xorg")
chaotic("green-recorder-git", "3.2.10.r9.g01203e1-1.3", "06b9f5bde280aa46fc43f0c8f4969e6a3dfec7fff586cbf52feaf28f0725e314", arch = "any",
    needs = ["python-pydbus", "python-gobject", "python-urllib3", "ffmpeg", "imagemagick", "xorg-xdpyinfo", "xorg-xwininfo", "libappindicator-gtk3", "gawk"],
    description = "Simple screen recorder for Linux desktop, supports Wayland & Xorg")
chaotic("greenlight-bin", "2.4.2-1", "e463424aec968375d3d8203ddec277aaa13f4d8eb848e07033982feae4f2bf72",
    description = "Open-source client for xCloud and Xbox home streaming made in Typescript.")
chaotic("greetd-qtgreet", "2.0.4-3.3", "b50e1af615e32029fca20bcd9dc532bea71fe190825946ab7f748525c47630d1",
    needs = ["greetd", "qt6-base", "qt6-wayland", "dfl-applications", "dfl-ipc", "dfl-login1", "dfl-utils", "dfl-wayqt", "mpv"],
    description = "Qt-based greeter for greetd")
chaotic("gridcraft", "0.20.0-1", "cfa21b0740891a084ca4b0bbd34948af49d2dc98ce96f34d7b65ca64147e987d",
    needs = ["glibc", "hicolor-icon-theme", "libgcc"],
    description = "vibe coded clean-room reimplementation of Microsoft Excel")
chaotic("grimblast-git", "r175.3af3395-1", "c41bd1af954a6074e98d714e59369d4ac407748c8128d2ee7f9843ade08e45da", arch = "any",
    needs = ["hyprland", "grim", "slurp", "jq"],
    description = "A helper for screenshots within Hyprland.")
chaotic("gromit-mpx", "1.9.0-1", "8772af4649bb6553bba1c0ad24cd8111d55fa7ccce1d159f7c085bccced555e9",
    needs = ["cairo", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "libayatana-appindicator", "libx11", "libxi", "lz4"],
    description = "On-screen annotation tool")
chaotic("grub-shusher-git", "r29.853de57-1", "942b5758afee68b3f8fad8157e69c7895bb4682f2683728a93239c39c4770f4c",
    needs = ["glibc"],
    description = "Utilities to patch grub for silent boot")
chaotic("grub-theme-stylish-color-1080p-git", "2025.07.23.r8.g4c5a771-1", "54d51baa0e0875e75250d27d6aa60a9df0b43b8a8b3ad6b1a8d26117b42158fd", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-stylish-color-2k-git", "2025.07.23.r8.g4c5a771-1", "0fe17819237cfaba755ddae404100325862e8d97f1b696881f15a937205abb34", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-stylish-color-4k-git", "2025.07.23.r8.g4c5a771-1", "da1202366077ae69da28d42dd37506bfb3f069a064db36491da10b439b9dd135", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-stylish-color-ultrawide-git", "2025.07.23.r8.g4c5a771-1", "9dd337b9311702e6c1e6aa3aa142e8fc4a3c5559edb498f95d678e9b080c695a", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-stylish-color-ultrawide2k-git", "2025.07.23.r8.g4c5a771-1", "7237873a3eb57a70dc4eccf109941e7aaf2eb44a619c9653a660ad7f3a58f67b", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-stylish-white-1080p-git", "2025.07.23.r8.g4c5a771-1", "550781537be00d77c3a519a9ec34292b89918cc085172bb60f6a0392b0eebf96", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-stylish-white-2k-git", "2025.07.23.r8.g4c5a771-1", "135b21aa12a612dbca43a7726ab097f47f377dd3e17e5588f398552cca62c138", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-stylish-white-4k-git", "2025.07.23.r8.g4c5a771-1", "d100b0d346323ae0ede8cf8c2d9ced093dd42a9aa19a26e6f06c5a9fd674fb01", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-stylish-white-ultrawide-git", "2025.07.23.r8.g4c5a771-1", "1cb869b4d8a41ee3b486a4d334dc70e06076594487453b6579b44175a23ce1f9", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-stylish-white-ultrawide2k-git", "2025.07.23.r8.g4c5a771-1", "a88dd6bd076966f1ae185d2819697c6b43d84540100d7765a0f77b4181ab1b15", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-stylish-whitesur-1080p-git", "2025.07.23.r8.g4c5a771-1", "101f366feb44a83f3367bd2357344dd906131af5a943e8c1a8705a6642074c7f", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-stylish-whitesur-2k-git", "2025.07.23.r8.g4c5a771-1", "f2128f29a477f4d0d717acd5aeff1bbfb36dce7c9e087e82aefefd652a27fc64", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-stylish-whitesur-4k-git", "2025.07.23.r8.g4c5a771-1", "db2075f105b05bdfb91c3b5f7dd358093de9839e3b1c06cb77c1e300bf16eb13", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-stylish-whitesur-ultrawide-git", "2025.07.23.r8.g4c5a771-1", "7c9adb15ac0325a27a8de273865d3246b1f681b3833e488736a641aa5dbbe4e1", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-stylish-whitesur-ultrawide2k-git", "2025.07.23.r8.g4c5a771-1", "b036d2af1b8a4267867f6e84eb9fd04ec71d0477e903dfeb2c722acebbe76dff", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-tela-color-1080p-git", "2025.07.23.r8.g4c5a771-1", "4eaec75eeea3b147a1ac7673a9fd1571245e5c0f6910069800d9c88707caeee7", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-tela-color-2k-git", "2025.07.23.r8.g4c5a771-1", "8fd1ac718a6a858985c5e8271bd14e8907405ad4220cfb1cb2d3962b181c2558", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-tela-color-4k-git", "2025.07.23.r8.g4c5a771-1", "c6535a8fdff426a8bdfc59c053de188a9b2794774b00c6a4b2b4c5048d3d21ff", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-tela-color-ultrawide-git", "2025.07.23.r8.g4c5a771-1", "2226bf0431f7fa75b022acee43c62f2a28415c7f7948880e9405501436b38954", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-tela-color-ultrawide2k-git", "2025.07.23.r8.g4c5a771-1", "c89ece7fc112a2cd0db935057dc84df8874919b70aac43fe5a30cc56d051a795", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-tela-white-1080p-git", "2025.07.23.r8.g4c5a771-1", "87682b9224bcbcdcf0cda04e3a7c59ba3c232b4095e6c32752ef5d696f7e9713", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-tela-white-2k-git", "2025.07.23.r8.g4c5a771-1", "8cda5fd071a66cbc7c332521c039281d73746cf8688f6f60e6a1ad7ef9e53ac1", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-tela-white-4k-git", "2025.07.23.r8.g4c5a771-1", "d6da482bde37f3f1c7715428e5958c4865a79023321f3a0df7e77fdb73c2a8f7", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-tela-white-ultrawide-git", "2025.07.23.r8.g4c5a771-1", "163d87da9c361bbe83e00fc0b9b0fad07df5702f7e04ab5166d3861c79bfe68c", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-tela-white-ultrawide2k-git", "2025.07.23.r8.g4c5a771-1", "d21e3f0dd576d12aaa586b704b5309d092a556f21540d50d9df0bc8d8bf0f820", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-tela-whitesur-1080p-git", "2025.07.23.r8.g4c5a771-1", "953f194ffa8ea64f336fa37d7a62326814ec7bf8fe988ac4d7d089064c4455f5", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-tela-whitesur-2k-git", "2025.07.23.r8.g4c5a771-1", "09f806523fa02d4a2c2b7048ed9bcfe2ca7640d526413330fc924f6ba2773c88", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-tela-whitesur-4k-git", "2025.07.23.r8.g4c5a771-1", "904fd6ee8012a394c0660d336e11389e073b89cbd3f3e3a8d1e36d2b706135bb", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-tela-whitesur-ultrawide-git", "2025.07.23.r8.g4c5a771-1", "ae8131388e3d5876d87a5fccfc1cbb15b0ea7e595c1fad0f61fe8166f90a8f2f", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-tela-whitesur-ultrawide2k-git", "2025.07.23.r8.g4c5a771-1", "9495c68621bc8efba3a05a6f007896ca9f859d4f07c456b80f4e4ee0b7570121", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-vimix-color-1080p-git", "2025.07.23.r8.g4c5a771-1", "39fe1a7d66d0205898b6580112b394b3b52f7d847feceb67862b9cd062d97f26", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-vimix-color-2k-git", "2025.07.23.r8.g4c5a771-1", "04e19084c21c168b4f4338344fc6b4a1e48bc7fb9177ef41a2989fe8597ecbd6", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-vimix-color-4k-git", "2025.07.23.r8.g4c5a771-1", "51472cfbff824a4f947737f2d910e1107f401641cc427ebe4575ca5f1f991992", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-vimix-color-ultrawide-git", "2025.07.23.r8.g4c5a771-1", "2afc4f1844db604e9308788aced4e35fcbef45115dcf533a5441b9e7fc53344e", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-vimix-color-ultrawide2k-git", "2025.07.23.r8.g4c5a771-1", "b1fd44a7074f6cdfbf70ff56ff4a05aa47735fccc9da837c10e1d1e20c9789eb", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-vimix-white-1080p-git", "2025.07.23.r8.g4c5a771-1", "b186731aacdd309ed3f7d0d6d93778c0fa2953e157f1f7c6846c1ffc6f43959e", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-vimix-white-2k-git", "2025.07.23.r8.g4c5a771-1", "2de73cd64b8e3f3b8e5b7823ce9e5866d72ee179f4e7845d633201646f9b49e9", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-vimix-white-4k-git", "2025.07.23.r8.g4c5a771-1", "3d44d69a506776d45fb156f488f4ef48d3e2146c3842c73617527cc9cf845045", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-vimix-white-ultrawide-git", "2025.07.23.r8.g4c5a771-1", "99cfee6ba54b2635cdde737d1b7f576942d687a4b9b81113cb701daca59258f7", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-vimix-white-ultrawide2k-git", "2025.07.23.r8.g4c5a771-1", "26c029ea077b1069b2d1c02e8c2b4ef88fb712d57742c4657be7d931dedcfaa8", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-vimix-whitesur-1080p-git", "2025.07.23.r8.g4c5a771-1", "03b286314f149a7e08997b0a0c872938fa69b98e821d1fa532c7f8752332e90a", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-vimix-whitesur-2k-git", "2025.07.23.r8.g4c5a771-1", "24699d3a5fc28ba25c61d3fd6c954a1c0db8536d053eca8f078156a45b8e9ab1", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-vimix-whitesur-4k-git", "2025.07.23.r8.g4c5a771-1", "7970fea001fe636f80f4fb385adb915a24960ed89b76eaeb1089d687d44db8fb", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-vimix-whitesur-ultrawide-git", "2025.07.23.r8.g4c5a771-1", "01f56e85baeb52af0cbfc50c6527f524bd2465bba695706bcde4572c10842f25", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-vimix-whitesur-ultrawide2k-git", "2025.07.23.r8.g4c5a771-1", "847cbd4e11726fd305f2d761b4f17db78de722aaf32075c2b25c13638be44189", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-whitesur-color-1080p-git", "2025.07.23.r8.g4c5a771-1", "3825eaa17e4b0acddceadddf57cca4455472a137cc81b7372723680346e19d7b", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-whitesur-color-2k-git", "2025.07.23.r8.g4c5a771-1", "c047172f887eb25d2f0ccd33143bbbac02a6b6e225c42741124a8c9d93d52eda", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-whitesur-color-4k-git", "2025.07.23.r8.g4c5a771-1", "be437d31052d09a6fc8eb95b8f26b082ae2c3fa7a47db52f2f36f08e1142d254", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-whitesur-white-1080p-git", "2025.07.23.r8.g4c5a771-1", "51ac42874fe20ad0b95d639d5fdab67d24f038cb8ff3b1d0bc359fceddf0dfbd", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-whitesur-white-2k-git", "2025.07.23.r8.g4c5a771-1", "6e38b04886b03c412ca454ff7c8f873c3a7dd2a08bb9157feda934d66d2d1fff", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-whitesur-white-4k-git", "2025.07.23.r8.g4c5a771-1", "290c94c92df75b39991ccc470f03137ac90a7b4f4f04ccd8d0457db85f67b254", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-whitesur-whitesur-1080p-git", "2025.07.23.r8.g4c5a771-1", "34bd0f9dc930e72ec6546b967c472d621b8de1ccac452fbe04166fa02dae60c2", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-whitesur-whitesur-2k-git", "2025.07.23.r8.g4c5a771-1", "1a9d497d8620d8a197706598ab91de1701326b60915a594b816f6c9267f0ca47", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub-theme-whitesur-whitesur-4k-git", "2025.07.23.r8.g4c5a771-1", "f4a7ed78ba56645de3d61b4ec3346eb6c76ff8c624b08b3252a5492fcabf5b1e", arch = "any",
    needs = ["grub"],
    description = "Flat Design themes for Grub")
chaotic("grub2-signing-extension", "0.1.7-2.1", "0d4daf2aafab1dd1c3691a102f3889d0906191fe452be930f9093be3ff87f4b6", arch = "any",
    needs = ["gnupg", "grub"],
    description = "Scripts for signing and verifying grub2 files for grub2's check_signatures feature.")
chaotic("gruvbox-material-gtk-theme-git", "r25.bb306ae97-1", "2c4a32232a5697dd708b15d4deb584ec6b4399ebb8f761603103c2f3bc8dabde", arch = "any",
    needs = ["gtk3"],
    description = "Gruvbox Material theme for GTK, Gnome, Cinnamon, XFCE, Unity and Plank")
chaotic("gruvbox-material-icon-theme-git", "r25.bb306ae97-1", "123ef7937dea5356ff0d7b96aa4742c5804d493bf24aac1c05e6b65701595bc6", arch = "any",
    needs = ["gtk-update-icon-cache"],
    description = "Gruvbox Material icon theme")
chaotic("grype-bin", "0.122.1-1", "b6ed358af687a48a620d54cb839fb554cb45cf2d1b3015f11c8a8bd320f5831d",
    description = "A vulnerability scanner for container images and filesystems.")
chaotic("grype-db-bin", "0.55.0-1", "ad503a1fe1cebcfbd7cc81a54e2e1a2388dcce4c181fe5e52e0b4f2988c184e1",
    description = "Application to create a Grype vulnerability database from upstream vulnerability data sources")
chaotic("gtg", "0.6-9.1", "e6d1b481246b10272cb4cf8bb88440d3eee0aa86797a9bb71a81a050d4e4f9f5", arch = "any",
    needs = ["gtksourceview4", "gnome-icon-theme", "python-cairo", "python-dbus", "python-gobject", "python-liblarch", "python-lxml"],
    description = "Personal GTD like organizer for the GNOME desktop environment")
chaotic("gtk-update-icon-cache-git", "4.26.r221.gd16ea38-1", "4cff3939bf237b039e2d9e18200a014abaf7e0bb905fa510a1ac1f8286b47c73",
    needs = ["gdk-pixbuf2", "hicolor-icon-theme", "librsvg"],
    description = "GTK icon cache updater")
chaotic("gtk3-classic", "3.24.52-3", "afadc06e9f3e37a98dfb589277c3100eb4ebc6a15aaf5990e3f6eec3a24d76af",
    needs = ["at-spi2-core", "cairo", "desktop-file-utils", "fribidi", "gdk-pixbuf2", "gtk-update-icon-cache", "libepoxy", "librsvg", "libxcomposite", "libxcursor", "libxdamage", "libxi", "libxinerama", "libxkbcommon", "libxrandr", "pango", "shared-mime-info", "wayland"],
    description = "Patched GTK+3 that provides a more classic experience")
chaotic("gtk4-demos-git", "4.26.r221.gd16ea38-1", "a648599391ea977b1d00748b43513e00148304931975ed2b3c356b2794043b45",
    needs = ["cairo", "dconf", "gdk-pixbuf2", "graphene", "gtk4", "harfbuzz", "hicolor-icon-theme", "libepoxy", "librsvg", "pango"],
    description = "GObject-based multi-platform GUI toolkit (demo applications)")
chaotic("gtk4-git", "4.26.r221.gd16ea38-1", "218dabf7b8fac659a19c0b8ff548e6d109d7f16c4e4fc37e5df3c334ff2216fe",
    needs = ["adwaita-fonts", "adwaita-icon-theme", "at-spi2-core", "bash", "cairo", "dconf", "desktop-file-utils", "fontconfig", "fribidi", "gdk-pixbuf2", "glib2-git", "graphene", "gst-plugins-bad-libs", "gst-plugins-base-libs", "gstreamer", "gtk-update-icon-cache", "harfbuzz", "iso-codes", "libcloudproviders", "libcolord", "libcups", "libglvnd", "libepoxy", "libjpeg-turbo", "libpng", "librsvg", "libtiff", "libx11", "libxcursor", "libxdamage", "libxext", "libxfixes", "libxi", "libxinerama", "libxkbcommon", "libxrandr", "libxrender", "pango", "shared-mime-info", "tinysparql", "vulkan-icd-loader", "wayland", "xdg-desktop-portal-gtk"],
    description = "GObject-based multi-platform GUI toolkit")
chaotic("gtkd", "3.11.0-5", "6abf7bfbfe08cca5ed21e06452760f5fd485a7d9768efd5f151c2f4ef3044d79",
    needs = ["liblphobos", "gtk3"],
    description = "D bindings for GTK+ and related libraries.")
chaotic("gtkhash", "1.5-5", "0b125cda19ef5ec43efe08a118ccce6561048b364bc27431b3555f9c9412826f",
    needs = ["dconf", "gtk3", "libb2", "libgcrypt", "nettle3"],
    description = "A GTK+ utility for computing message digests or checksums")
chaotic("gtkhash-thunar", "1.5-5", "9bc11fb89fa794777171e394960a71791c164a0b496e986304df1f61a07582a9",
    needs = ["dconf", "gtk3", "libb2", "libgcrypt", "nettle3", "thunar"],
    description = "A GTK+ utility for computing message digests or checksums (Gtkhash with Thunar filemanager plugin)")
chaotic("gtklock-dpms-module", "4.0.1-1", "be8601f8e18c32334d67e3b15ce79808bfb265b9aec07df70049da365d3e93b0",
    needs = ["gtklock"],
    description = "GtkLock module which blanks monitors after idle")
chaotic("gtkwave-gtk3-tcl", "3.3.126-1", "4791c968eb260ed73afb560c88ba35f78d6609ac8aee52bf5ee3f4ab9bc7ff68",
    needs = ["bzip2", "xz", "gtk3", "dconf", "tcl", "tk"],
    description = "A wave viewer which reads LXT, LXT2, VZT, GHW and VCD/EVCD files (GTK+ 3 version, with Tcl/Tk support)")
chaotic("guile1.8", "1.8.8-11", "d601534b82364f03cbdd3c5f8467401a730b16231f36355bde3f1ae1f5cbfce0",
    needs = ["gcc-libs", "glibc", "gmp", "libtool", "openssl", "libxcrypt", "ncurses", "readline"],
    description = "Portable, embeddable Scheme implementation written in C. Legacy branch.")
chaotic("gwe", "0.15.9-1.2", "85ffe384c738f5b8bb96895a074ce804e20f101a6e14f6045616ed893b4f894c", arch = "any",
    needs = ["gobject-introspection", "libdazzle", "libnotify", "python", "python-cairo", "python-injector", "python-matplotlib", "python-peewee", "python-py3nvml", "python-gobject", "python-xlib", "python-pyxdg", "python-requests", "python-reactivex"],
    description = "A system utility for controlling NVIDIA GPUs")
chaotic("gyroflow-git", "1.7.1.r15.g0534e6a-1", "089a7335919973c44bee8f57c0251491e67f93b44219999c70135d612cb67166",
    needs = ["ffmpeg", "libc++", "ocl-icd", "opencv4", "qt6-declarative"],
    description = "Video stabilization using gyroscope data")
chaotic("gzdoom", "4.14.2-1.2", "7094feb084ad58b66564d3dde03caccbbf56a0cb4d0cb69e09d5cb27b1a51b2f",
    needs = ["gtk3", "hicolor-icon-theme", "libglvnd", "libvpx", "openal", "sdl2-compat", "zmusic"],
    description = "Feature centric port for all Doom engine games")
chaotic("haguichi", "1.5.5-1", "4163f21ca3382230cf107734608a139e55ae3ab7533fc7f3db8da233172c4409",
    needs = ["gtk4", "libadwaita", "libgee", "libportal", "libportal-gtk4", "logmein-hamachi"],
    description = "Provides a user friendly GUI to control the Hamachi client on Linux")
chaotic("hal-emsec-git", "4.5.0.r314.ge79b8a8-1", "a44fd8e7b31d8d4076b6752b1c5a3f2ec9779499f234a269338d582b475a5215",
    needs = ["abc", "bitwuzla", "graphviz", "igraph", "python", "qt6-svg", "quazip-qt6", "spdlog", "z3"],
    description = "Hardware Analyzer for Hardware Reversing from emsec")
chaotic("hamradio-menus", "1.0-3.1", "ebf3afeb75f64198c13d7432452133ae928f9309a08b448f8b338fda1fcd8d97", arch = "any",
    description = "Ham radio (specific) XDG-compliant menu")
chaotic("hardcode-tray", "4.3-3.7", "d77ef45b4ed3958197691d41edd9666ad5d4f7500aba74773083daa64cd26533",
    needs = ["python", "gobject-introspection", "python-gobject", "python-cairosvg", "librsvg", "gtk3"],
    description = "Fixes Hardcoded Tray Icons")
chaotic("hashcash", "1.22-5.2", "a910ac0e876b4c952bae712c221d1e2ff8ea23b23481c1779acaed5a1a13adb9",
    needs = ["glibc"],
    description = "a denial-of-service counter measure tool for email/spam.")
chaotic("haskell-strict-concurrency", "0.2.4.3-1.1", "f9cbb72f471451978e77319849bd5fee2cd7d1fcd7e9ea926467878e92d6ee2f",
    needs = ["ghc-libs"],
    description = "Strict concurrency abstractions")
chaotic("heimer", "4.5.0-2.7", "cb74f32a80d9c1cc215a21090babc4c6f9351494cf72f50e32242545a261a6c9",
    needs = ["hicolor-icon-theme", "qt6-svg"],
    description = "Cross-platform mind map, diagram, and note-taking tool")
chaotic("helion", "1.1.0.0-1", "b7b617de908eaa379f4ea8e637a7bff56cf76ff0fbd7ef5ba0b570bb04273dba",
    needs = ["libsndfile", "mpg123", "gcc-libs", "alsa-lib", "glibc", "glib2"],
    description = "A modern Doom FPS engine, made with C# and GPU usage in mind")
chaotic("helium-browser-bin", "0.23.4.1-1", "de3012a09067a71b684fc7e67543cf69289980af32577be6afd5d046984ae937",
    needs = ["alsa-lib", "dbus", "gtk3", "hicolor-icon-theme", "libcups", "libpulse", "libva", "libxss", "nss", "ttf-liberation", "udev", "xdg-utils"],
    description = "Private, fast, and honest web browser based on Chromium (Latest/Stable)")
chaotic("helix-git", "25.07.r1091.gffcec2ede-1", "5eb1eb7c7d20f655c4d1c805425b2a702f06ef654b7587f6480640c680b77fa9",
    description = "A post-modern modal text editor")
chaotic("heroic-games-launcher-bin", "2.22.4-1", "1e1847eea29690027791bc034c8e807cb8db37bdfcebfaecd2e24ee3d7bedf84",
    needs = ["which", "gtk3", "nss", "alsa-lib", "libcups", "nspr", "at-spi2-core", "python", "libgcc", "glibc", "zlib"],
    description = "An Open Source Launcher for GOG, Epic Games and Amazon Games")
chaotic("heroic-games-launcher-git", "3.0.0.beta.3.r2.g4bdc9e8-1", "7789ec91b8702192b1b722065475396a3ff58a0090a0d13ebc7a7943c348fd60",
    needs = ["electron44", "glibc", "libgcc", "python", "bash", "which", "zlib"],
    description = "Native GOG, Epic Games and Amazon games launcher for Linux")
chaotic("heroku-cli-bin", "11.14.0-1", "98424bf2db620a781962a7638908d36cc651a64a5a65c10439befc8be0e75b2a", arch = "any",
    needs = ["nodejs"],
    description = "CLI to Manage Heroku apps with forced auto-update removed. Packaged before release to save time and bandwidth.")
chaotic("hfsprogs", "540.1.linux3-5.6", "b6c70892b7925434089ee60aceaf39764038ebf5134372775bdefad8c4e81005",
    needs = ["openssl"],
    description = "User space utils for create and check Apple HFS/HFS+ filesystem")
chaotic("hidapi-hotplug", "0.15.0-1", "c6c8cefd838ac2547db5ff315b44425859845a919d4b1c186899c7b40a2be457",
    needs = ["systemd-libs"],
    description = "Simple library for communicating with USB and Bluetooth HID devices with hotplug support")
chaotic("hidapi-hotplug-git", "r700.296f5ef-1", "fcfaa977c472a4bc731ca74d47e5f77d046a29fbe3f694a454b78940c77c79d4",
    needs = ["systemd-libs"],
    description = "Simple library for communicating with USB and Bluetooth HID devices with hotplug support")
chaotic("hidviz", "0.2.1-1.18", "6e0237c608758259d9a5f770d6243421f15197f74b4c01f5030f4355c405e18a",
    needs = ["libusb", "protobuf", "qt6-base"],
    description = "Tool for in-depth analysis of USB HID devices communication")
chaotic("hlsdl", "0.27-3.4", "f167fb64ee5806ac1c9b39d1d06a96ce44fa9870831207de858b448aeb136edd",
    needs = ["curl", "openssl"],
    description = "C program to download VoD HLS (.m3u8) files")
chaotic("hotspot", "1:1.6.0-2.4", "0048c06217bf8f69ae5c08eb5954f9a2c3737baf1aa680c24363a7df1fab1339",
    needs = ["elfutils", "kconfig", "kconfigwidgets", "kcoreaddons", "kddockwidgets", "kgraphviewer", "ki18n", "kio", "kitemmodels", "kitemviews", "kparts", "libelf", "perf", "qcustomplot", "qcustomplot-qt6", "qt6-base", "solid", "syntax-highlighting", "threadweaver", "vulkan-headers"],
    description = "The Linux perf GUI for performance analysis")
chaotic("howdy-git", "3.0.1.r73.g15329d6-1", "b526e1f11b0de206c2e8b42e66a4a69ac8d946154598340b011c946635134c68",
    needs = ["libinih", "libevdev", "python", "python-dlib-git", "python-opencv"],
    description = "Windows Hello style facial authentication for Linux")
chaotic("hplip-lite", "3.26.4-1", "0cd6b194728d8ce557941714658d52212076817e3a935aae8e7409c068b3fb18",
    needs = ["libjpeg-turbo", "libcups"],
    description = "Only Print drivers for HP DeskJet, OfficeJet, Photosmart, Business Inkjet and some LaserJet")
chaotic("hplip-minimal", "3.26.4-1", "2f86e67abc73ec539c3a4ccf27339b63ad85cae96b425d6ecfa257a9aa0a039b",
    needs = ["libcups"],
    description = "Only printer drivers from HPLIP with proprietary binary plugin")
chaotic("hstr", "3.3-3", "a223a16b44131554b3407debd0f7ad39d7f1a7d2639358df3843a1219d6bb244",
    needs = ["readline"],
    description = "Bash and Zsh shell history suggest box - easily view, navigate, search and manage your command history.")
chaotic("ht-editor", "2.1.0-8.1", "c01751acf635a01fa4921e8df4d571caf7039ba6e2f014e73ceaa795fea2de00",
    needs = ["gcc-libs", "ncurses", "lzo"],
    description = "executable file editor viewer analyzer for MZ, PE and LE.")
chaotic("htop-git", "1:3.5.3.r120.g069c4dda-1", "75f49fdeafee8e7c667a313966cfc7caf6e364a8442f8db4e5c9f3187d49eac9",
    needs = ["libcap", "libnl", "ncurses"],
    description = "Interactive text-mode process viewer")
chaotic("htop-vim", "3.5.3-1", "c285175dea39cfdb679326b71e674bfb29e672ec50713b46486ad46443cf85a9",
    needs = ["libcap", "libnl", "ncurses"],
    description = "Interactive process viewer with a Vim keybindings patch")
chaotic("humanity-icon-theme", "0.6.16-2", "f1853d6f9a209fe518dda7c9b86cc4389f1c99f69b038689a60ff5d5ab5cae5b", arch = "any",
    description = "Humanity icons from Ubuntu without modification")
chaotic("huniq-git", "r63.1078e77-1.1", "ae6792313602a29fd84e522cf94171e4d6b3c3d1411c5a2754709805ae5ba6a1",
    needs = ["gcc-libs"],
    description = "Filter out duplicates on the command line (git)")
chaotic("hunspell-pt-br", "1:3.2.0-2", "cc553f706d4dfada4a2a7c27cff7546cd4017947ee9ca9a2fd3422b2a156b1eb", arch = "any",
    description = "Brazillian Portuguese grammar, spelling and hyphenation checker to hunspell")
chaotic("hunspell-sv", "2.42-2", "e3c05593e7258fab9301df44ccba3d5788b4a6844d7c4dd186c9da7ffda5c061", arch = "any",
    description = "Swedish dictionaries for Hunspell")
chaotic("hunspell-uk", "6.8.6-1", "e10098b15e100baf9d9a1dc507ba51aa64115243c78b6546ffed7943dba08b8c", arch = "any",
    description = "Ukrainian spelling dictionary")
chaotic("hw-probe", "1.6.6-3", "d794d7668c3660d44c5c2b9630608c5a032d0dea9edadd79cee730e086798c0a", arch = "any",
    needs = ["perl", "hwinfo", "curl", "dmidecode", "pciutils", "usbutils", "net-tools", "v4l-utils", "ddcutil", "acpica"],
    description = "A tool to probe for hardware, check operability and find drivers")
chaotic("hy3", "0.55.0-1", "6dd5c08356f95ca7d9cfe6986e3f394de4a947e28d95e4ebd68ee259ffc28e10",
    needs = ["hyprland"],
    description = "Hyprland plugin for i3 like tiling")
chaotic("hyprcursor-git", "0.1.14.r7.g1a81f2f-1", "48edd5292758cd39fe44d68f046c210596ae86fc20e2d090d11051d55ea18e3e",
    needs = ["cairo", "hyprlang-git", "librsvg", "libzip", "tomlplusplus"],
    description = "The hyprland cursor format, library and utilities")
chaotic("hyprgraphics-git", "0.8.0.r24.g0d76f17-1", "5f67de3064c688585ea758a57ae53271894b01932eda3ac0cc85a4a2d00c672c",
    needs = ["cairo", "file", "hyprutils-git", "libglvnd", "libheif", "libjpeg-turbo", "libjxl", "libpng", "librsvg", "libwebp", "pango", "pixman"],
    description = "Hyprland graphics / resource utilities")
chaotic("hypridle-git", "0.1.8.r9.g4dc3760-1", "9628753c5304c469fe27dc1c05ae42ed3502d50be8341f3e11934bd44f04f724",
    needs = ["hyprlang-git", "hyprutils-git", "sdbus-cpp", "systemd-compat", "wayland"],
    description = "Hyprland's idle daemon")
chaotic("hyprland-git", "0.57.2.r505.g4e734b4-1", "95b13c3eb72e13bb50e45619d64431b161a366918ec3c4346c11c664affdfdf2",
    needs = ["aquamarine-git", "cairo", "gcc-libs", "glib2", "glibc", "glslang", "hyprcursor-git", "hyprgraphics-git", "hyprland-guiutils-git", "hyprtoolkit-git", "hyprtoolkit-lua-git", "hyprutils-git", "hyprwire-git", "lcms2", "libcanberra", "libdisplay-info", "libdrm", "libglvnd", "libinput", "libx11", "libxcb", "libxcomposite", "libxcursor", "libxfixes", "libxkbcommon", "libxrender", "lua", "mesa", "muparser", "pango", "pixman", "polkit", "re2", "sdbus-cpp", "seatd", "systemd-libs", "tomlplusplus", "udis86-git", "util-linux-libs", "wayland", "wayland-protocols", "xcb-proto", "xcb-util", "xcb-util-errors", "xcb-util-image", "xcb-util-keysyms", "xcb-util-renderutil", "xcb-util-wm", "xorg-xwayland"],
    description = "Hyprland is an independent, highly customizable, dynamic tiling Wayland compositor that doesn't sacrifice on its looks")
chaotic("hyprland-guiutils-git", "0.2.2.r6.g8be003d-1", "e2cd4da97e6d8d38eaa379eb76dc833b5b5716a8ef1a5e792f953e4dbd991bdb",
    needs = ["hyprlang-git", "hyprtoolkit-git", "hyprutils-git", "libdrm", "pixman"],
    description = "Hyprland GUI utilities (successor to hyprland-qtutils)")
chaotic("hyprland-protocols-git", "0.8.0.r3.g825b713-1", "8f29dcf537607a0e71cf800625201548b9e8968423a970e3e6b132efe45057aa",
    description = "Wayland protocol extensions for Hyprland")
chaotic("hyprland-qt-support-git", "0.1.0.r11.g05a7be6-1.15", "ff077222fd295b38d1e6ceb4ef52307c9010aa7bb85099628213c5482cdc4b03",
    needs = ["qt6-wayland", "hyprlang-git"],
    description = "A qml style provider for hypr* qt apps")
chaotic("hyprlang-git", "0.6.8.r12.g42c0d60-1", "e639bb1f6589581bfaffc8541d7a1c6720751a853fcbabec44d24f099f58e6ca",
    needs = ["gcc-libs", "glibc", "hyprutils-git"],
    description = "The official implementation library for the hypr config language")
chaotic("hyprlang2lua", "0.7.3-1", "e7f3f5c4b6cf05f88b59a83f34198f5b9e2fe285dc748158aa134b0a4e32a86c",
    needs = ["glibc"],
    description = "Convert legacy Hyprland hyprlang (.conf) configuration to the Hyprland 0.55+ Lua format")
chaotic("hyprlock-git", "0.9.8.r1.gb9567ea-1", "54eb3592a77d6c4e9737ca1543048ab493ef6e88129fd2955b02a53a20df4b47",
    needs = ["sdbus-cpp", "hyprgraphics-git", "hyprlang-git", "hyprutils-git", "libdrm", "libglvnd", "libxkbcommon", "mesa", "pam", "pango", "wayland"],
    description = "Hyprland's GPU-accelerated screen locking utility")
chaotic("hyprpaper-git", "0.8.5.r7.ga37c13c-1", "ade4de9c985b582d157008c591ed7b1c5e37d1f478cd2ea4cc0cb8bc5e01e3df",
    needs = ["hyprgraphics-git", "hyprlang-git", "hyprtoolkit-git", "hyprutils-git", "hyprwire-git", "pango", "wayland"],
    description = "A blazing fast wayland wallpaper utility with IPC controls")
chaotic("hyprpicker-git", "0.4.8.r5.ge601526-1", "63b0466677b7dd6caccea859866ac50337e6fc562db6affbd66338bcc1c8e09a",
    needs = ["cairo", "glibc", "hyprutils-git", "libgcc", "libstdc++", "libxkbcommon", "wayland"],
    description = "A wlroots-compatible Wayland color picker that does not suck")
chaotic("hyprpm-git", "0.57.2.r505.g4e734b4-1", "61721a70b9935069e4ea1e76e4c99cd49cb4e7f781a664952780d1071245a901",
    needs = ["cmake", "cpio", "glaze", "hyprland-git", "hyprland-protocols-git", "hyprwayland-scanner-git", "meson"],
    description = "Plugin manager for Hyprland")
chaotic("hyprqt6engine-git", "0.1.0.r11.g2b521b6-1", "52d12ab34b6563057e46b5a16c2025ba579043038158b6b75dba38acf526a2d9",
    needs = ["hyprlang-git", "hyprutils-git", "qt6-base"],
    description = "QT6 Theme Provider for Hyprland")
chaotic("hyprquery-git", "0.6.8.r14.g002af78-1", "a2fd773f049ba307204f3dbd8bd66eaf77da5b54ab92c13667a9ef421b0f37b6",
    needs = ["gcc-libs", "glibc", "hyprlang", "cli11", "nlohmann-json", "libxkbcommon"],
    description = "CLI utility to query Hyprland config values")
chaotic("hyprshade", "5.0.0-1", "bd158ff84da4be47b1c648e15ca6b8c8f47262848ab33204a721fd702acc47df", arch = "any",
    needs = ["hyprland", "python-click", "python-more-itertools", "util-linux"],
    description = "Hyprland shade configuration tool")
chaotic("hyprshell", "4.10.11-1", "23c1ca6a2fbe305b3a429e897f427557777ed733c66eab4d408f5533225d20cb",
    needs = ["hyprland", "gtk4-layer-shell", "gtk4", "libadwaita", "zstd"],
    description = "A modern GTK4-based window switcher and application launcher for Hyprland")
chaotic("hyprtoolkit-git", "0.8.0.r24.gb5cd044-1", "4f34ec67f435bed561fc4e95252c29bc63903be0917318c3313a0c71c490a893",
    needs = ["abseil-cpp", "aquamarine-git", "egl-gbm", "iniparser", "hyprgraphics-git", "hyprlang-git", "hyprutils-git", "libdrm", "libxkbcommon", "pango", "pixman", "wayland"],
    description = "A modern C++ Wayland-native GUI toolkit")
chaotic("hyprtoolkit-lua-git", "0.1.0.r2.g71f36ad-1", "3a99ac7f84da1839d08a5be66baab13d8a01d2b3d6250514d8a64e2f402672d2",
    needs = ["gcc-libs", "glibc", "hyprtoolkit-git", "libdrm", "lua"],
    description = "Hyprtoolkit Lua bindings")
chaotic("hyprutils-git", "0.14.5.r29.g0663665-1", "a84f544945a3fe77675770dc5629776a1983a44643ee5d49f502e0e8969577d4",
    needs = ["pixman"],
    description = "Hyprland utilities library used across the ecosystem")
chaotic("hyprwayland-scanner-git", "0.4.6.r3.g21efccf-1", "9db308466f2e21b769234fd22a23df2a6a186516b3ed0b4902317e0b741fe90c",
    needs = ["pugixml"],
    description = "A Hyprland implementation of wayland-scanner, in and for C++")
chaotic("hyprwire-git", "0.3.1.r49.gbc33794-1", "52c1c8c1bf84a4a315e2fca6540e4a1c94ae5564863b5f6df715cad81c0335de",
    needs = ["hyprutils-git", "pugixml", "libffi"],
    description = "A fast and consistent wire protocol for IPC")
chaotic("i2p", "2.14.1-1", "3bd49cec2822de4b79e15e673b4788c04263c21c0f103dbc84e3ac22a87589a1", arch = "any",
    needs = ["jdk-openjdk", "java-service-wrapper"],
    description = "A distributed anonymous network")
chaotic("i3lock-color", "2.13.c.5-3.3", "000cba153d30e9971d8b57b3fe68885470a89af44206c574954dfaa4a138fb87",
    needs = ["xcb-util-image", "pam", "libev", "cairo", "libxkbcommon-x11", "libjpeg-turbo", "xcb-util-xrm", "pkgconf"],
    description = "The world's most popular non-default computer lockscreen.")
chaotic("i3lock-fancy-git", "r193.55f5c30-1.3", "8d73b5eebc7db1f54096de3245a1ac46c8a962e7084d069cc04b6b9b35ce48ce",
    needs = ["coreutils", "gawk", "bash", "util-linux", "imagemagick", "i3lock"],
    description = "i3lock-color script: blurs background, adds lock icon and text, offers dark/light background detection.")
chaotic("ialauncher-git", "r820.d30f4404-1", "8ec27aae3c67af74b422cd2ea591e8fd8d3fecd63b0e5f897aca3f4519bd08a8", arch = "any",
    needs = ["dosbox", "hicolor-icon-theme", "python", "python-pygame-ce", "python-pyxdg"],
    description = "Play all of the Internet Archive's MS-DOS games offline")
chaotic("iat", "0.1.7-4.1", "cb2d792fb38c6bdec8bd457ad5deef3e603a0d93952ecb38424c228d5c93c6a9",
    needs = ["glibc"],
    description = "Detects and converts DVD/CD images from BIN/MDF/PDI/CDI/NRG/B5I to ISO-9660")
chaotic("ibus-bamboo-git", "0.8.5+0+g49e03d7-1", "4701ad723f95ab19f1f3727c8edd7a7ef8e712946adee8f1204a3ec064d2d678", arch = "any",
    description = "A Vietnamese IME for IBus")
chaotic("ibus-mozc", "3.34.6345-1", "001ce2f4efb3b6b8bbf7b6f7e489bb0c40a01799a4efa5fedc2f967648ab794e",
    needs = ["ibus", "mozc-ut", "qt6-base"],
    description = "The Open Source edition of Google Japanese Input (IBus module)")
chaotic("ice-ssb", "6.0.8-1.5", "383bbe5df6d6df6e7568d3ccd44a7a2a24134c27e786979f159fb42629e1ec9e", arch = "any",
    needs = ["python-requests", "python-beautifulsoup4", "python-gobject", "python-lxml"],
    description = "A simple Site Specific Browser for Firefox, Chromium and Google Chrome from \"Peppermint OS\" Project")
chaotic("icecat", "153.9.0-1", "db3f0306bc8a78ccd438d91c23727c83b7bf35e953062e9fe7a9133a56c90ec2",
    needs = ["dbus", "ffmpeg", "gtk3", "libxss", "libxt", "mailcap", "gnu-free-fonts", "libffi", "libjpeg-turbo", "pixman", "libvpx", "libwebp", "zlib", "nspr", "nss"],
    description = "GNU version of the Firefox ESR browser")
chaotic("icestorm-git", "r882.3e2956f-1", "49ead7088ecb017a3ebc39df949a8eec3a6928aab09cc21520685a6ab0356970",
    needs = ["python", "libftdi-compat"],
    description = "Lattice iCE40 FPGAs Bitstream Documentation (Reverse Engineered)")
chaotic("icons-in-terminal-git", "r93.b12286d-1.1", "fd95f576007e9d50898510fba55128d6a62b1837bc4be7ad75f4fe7cead0f3b6", arch = "any",
    needs = ["bash"],
    description = "Icon fonts in terminal without a need for replacing or patching existing")
chaotic("icu69", "69.1-2", "fcce44a396b18dc2ca606e21eb7c0d3494a334b9de6ca0b9f7769db7fac2f832",
    needs = ["glibc", "libgcc", "libstdc++"],
    description = "International Components for Unicode library (legacy version 69)")
chaotic("igsc-legacy", "0.9.3-1.2", "c1530e1e8bf8df8fc7a023d8b7c96bdb5341d95480e71735c69d6a80dc978f86",
    needs = ["intel-metee", "systemd-libs"],
    description = "Intel graphics system controller firmware update library (legacy platforms)")
chaotic("iio-hyprland-git", "r98.460a7b5-1", "3197e8edc4c5b34ff2bb9098956dd45a17525b6d7ebbcee826c8f24818e6d676",
    needs = ["iio-sensor-proxy", "jq"],
    description = "Reads iio-proxy-sensor output to enable automatic touchscreen rotation in Hyprland")
chaotic("iir1", "1.10.0-1.1", "16cbb4c866507ea631b78e05c6f227182ab1c4f3d3985310050530c4b08b83ce",
    needs = ["gcc-libs"],
    description = "a DSP IIR realtime filter library written in C++")
chaotic("image-roll", "2.1.0-3", "e7ff12eb80a8a3036e775f7eba1eceff278bc68683fa54859fe6629841aa79ef",
    needs = ["gtk4"],
    description = "GTK image viewer with basic image manipulation tools")
chaotic("imd-git", "2.6.r19.g0e762f9-1", "94b5c16a4bd67d6a8c2b99207a3a393cca0f9eea92cd2afc3e9b7d7d7fcd8b9f", arch = "any",
    needs = ["glibc", "binutils", "make", "gcc"],
    description = "Improved MarkDown Reader")
chaotic("imgui", "1.93.1-1", "13a3e87c3fbcc4eea264bca7e49095a18acdbec10839b653f5f5eb1fb38fa946",
    needs = ["libgcc", "libstdc++"],
    description = "Bloat-free Graphical User interface for C++")
chaotic("imhex", "1.38.1-2", "23b0419d6116606791118194c0d4f21072fbd5b5423176e9eea08db0ecaed745",
    needs = ["glfw", "mbedtls", "curl", "dbus", "freetype2", "file", "hicolor-icon-theme", "xdg-desktop-portal", "fontconfig", "fmt", "yara", "capstone"],
    description = "A Hex Editor for Reverse Engineers, Programmers and people that value their eye sight when working at 3 AM")
chaotic("include-what-you-use", "0.27-2", "7150bc1f6d6b784327aff6467e7c920815f0441697efc0660a83d8d77b7c07dd",
    needs = ["clang-libs", "python", "libstdc++", "glibc", "llvm-libs"],
    description = "A tool for use with clang to analyze #includes in C and C++ source files")
chaotic("input-remapper-git", "2.2.1.r27.g19525f91-1", "949eefa705463f4052b1a466c9050a82e8b420f5d4a46df6773247445d855556", arch = "any",
    needs = ["gtk3", "gtksourceview4", "python-cairo", "python-evdev", "python-gobject", "python-packaging", "python-psutil", "python-pydantic", "python-dasbus", "libayatana-appindicator"],
    description = "A tool to change and program the mapping of your input device buttons.")
chaotic("inputactions-ctl", "0.9.0.0-1", "bbec6cfae27d347c61362b50e7da402ab76eab0bcf26f8ef3fefca4bc4c42b1b",
    needs = ["libgcc", "libstdc++", "qt6-base", "glibc"],
    description = "InputActions Control Tool")
chaotic("inputactions-kwin", "0.9.2.1-2.8", "8440813cf9bdf97264a70616fd091508134e2ea42df003ed46a13865a30fc977",
    needs = ["yaml-cpp", "libgcc", "libstdc++", "qt6-base", "glibc", "libevdev", "kwin", "kcmutils", "kcoreaddons", "ki18n", "inputactions-ctl"],
    description = "Bind keyboard, mouse, touchpad and touchscreen actions to system actions")
chaotic("inputactions-kwin-alpm-hook", "0.9.2.1-2.8", "3fa9352a682b499e792d26f5da49c6a17c64fc4c5d333813764661e181e26d9c", arch = "any",
    needs = ["libnotify", "bash"],
    description = "Send a configurable reminder to rebuild inputactions-kwin (unofficial)")
chaotic("insomnia", "13.5.0-1.1", "983d35c157fcc609a781c1707bbc3fd15539a53771d393672adf3aa77ce87cbe", arch = "any",
    description = "Cross-platform HTTP and GraphQL Client")
chaotic("inspircd", "4.12.1-1.1", "01c6d003d67faffe9f35086a3ae1cadb5096a023cdad7cc5db2b5867c2106164",
    needs = ["perl"],
    description = "Modular Internet Relay Chat (IRC) server")
chaotic("insync", "3.9.11.60043-1.7", "25351ce479535fa2601f734a3622ec79d4a8408125ce4d818afccafca7b2c4f8",
    needs = ["alsa-lib", "fontconfig", "glibc", "hicolor-icon-theme", "libglvnd", "nss", "xdg-utils", "libxcrypt"],
    description = "An unofficial Dropbox, Google Drive, and OneDrive client that runs on Linux, with support for various desktops")
chaotic("insync-caja", "3.9.5.60024-1", "ba15555d0b3d9ed9b973d88ce461e6934c15173a1994eee2a2a7acaf6338a9d4", arch = "any",
    needs = ["caja", "insync", "python-caja"],
    description = "Caja integration for insync")
chaotic("insync-dolphin", "1:3.9.8.60034-1", "5db3ad3908ebc2ce2534c3bccc595dc3d5b3b872012f3cffff5c6c602d11e228",
    needs = ["insync", "dolphin"],
    description = "Insync context menus and overlay icons for Dolphin - Plasma 6")
chaotic("insync-nautilus", "3.9.5.60024-1.1", "e52b7186a94a9984b39cc21a5e422308169a7cbd8342cceda7d83de24f70aa01", arch = "any",
    needs = ["insync", "nautilus", "nautilus-python"],
    description = "Python extension and icons for integrating Insync with Nautilus")
chaotic("insync-nemo", "3.7.9.50368-1.5", "5c60913a5e185af675b3e290cbeeabc1c7dd8e9062142a0bd42ffffaeef47fa0", arch = "any",
    needs = ["insync", "nemo-python"],
    description = "Nemo integration for insync")
chaotic("insync-thunar", "3.9.5.60024-1", "8de4700188e1126fcd1cdc0912d889430dbdf49a2c2d5c5b7f610576a21ada9d", arch = "any",
    needs = ["insync", "thunar", "thunarx-python"],
    description = "Thunar integration for insync")
chaotic("intel-compute-runtime-legacy", "24.35.30872.45-1", "754bb62ad76d0c30f6746a2fcc64ad44351120375e7245a06096ffb73adbe5b7",
    needs = ["glibc", "intel-gmmlib-legacy", "intel-graphics-compiler-legacy", "libgcc", "libstdc++"],
    description = "Intel Graphics Compute Runtime for oneAPI Level Zero and OpenCL Driver (legacy platforms)")
chaotic("intel-gmmlib-legacy", "22.5.0-2.1", "8ef3bb58cd678a7c720ca0ae2b3c8ddcac2295c5f493b4d12a804462c09d7292",
    needs = ["gcc-libs", "glibc"],
    description = "Intel Graphics Memory Management Library (legacy platforms)")
chaotic("intel-graphics-compiler-legacy", "1.0.17537.24-2.1", "543026f6ac2d65c5546d0203b8f0e12b5c0f375e05710adf3ee4633bc415e0ff",
    needs = ["gcc-libs", "glibc", "zlib"],
    description = "Intel Graphics Compiler for OpenCL (legacy platforms)")
chaotic("intel-hybrid-codec-driver-git", "2.0.0.r6.gb0c7970d-1.1", "56b2e7ab464ddf1d326f607418dc06ab3a4566f982cb1c93817cd9f575a44be5",
    needs = ["libva", "libcmrt"],
    description = "Libva support for partially hardware accelerated encode and decode on Haswell and newer")
chaotic("intel-media-driver-legacy", "24.3.4-1.1", "135b29d9aa0402ce150bd604dec008ddf1c738881f65fa7c0c2b418fb8bbcfa9",
    needs = ["gcc-libs", "glibc", "intel-gmmlib-legacy", "libva"],
    description = "Intel Media Driver for VAAPI (legacy platforms)")
chaotic("intel-sde", "10.17.0-1", "bb45f8dae033fadee564bf5177e2861b51005d423673021a88624ccf1309f284",
    needs = ["glibc"],
    description = "Intel Software Development Emulator")
chaotic("intel-xed", "2026.11.29-1", "c3cbd5a6333387f15142a15855f15e7e70a1c502b491cc2ff5f949c682da3613",
    needs = ["glibc"],
    description = "A library for encoding and decoding x86 instructions")
chaotic("intel-xed-git", "2026.11.29.r0.g65b44ab-1", "3dcce4cf700f6bebe32fa2b71dbad77e95110e6534a256dd04cbb14e8e6532e6",
    needs = ["glibc"],
    description = "A library for encoding and decoding x86 instructions")
chaotic("intelbacklight-git", "r4.39eaf40-1", "e5a75e3b171214e66fe596007f44572bf00e7e27e95c8ba0c0c939f917799844", arch = "any",
    needs = ["gcc"],
    description = "A tool that mimics the xbacklight functionality for intel_backlight.")
chaotic("ipfs-desktop", "1:0.50.1-4", "34213eeead817a2758f1820c83932e73098deb1b575212f508139b28ac9b125c",
    needs = ["electron44", "kubo", "libappindicator"],
    description = "Desktop client for the InterPlanetary File System")
chaotic("ipman", "0.1.0-1.1", "7774d41d6687a23cdb8b5c215a49d52ef2b6c270adb03c5560866ed0afccb237", arch = "any",
    needs = ["bash"],
    description = "Allows managing Lenovo Ideapad battery charging thresholds")
chaotic("ipscan", "3.12.2-1", "8cc614455f30b006a87ccfd585806f9878b7f32ce9e70ee834b3fbd33995346a",
    needs = ["jdk-openjdk"],
    description = "Angry IP Scanner (or simply ipscan) is an open-source and cross-platform network scanner designed to be fast and simple to use. It scans IP addresses and ports as well as has many other features.")
chaotic("iriunwebcam-bin", "2.9.3-2", "409315135802bf085dd4ba52ad0a439e11cc6cce8010afe0dadffb290c86fd12",
    needs = ["alsa-lib", "avahi", "libdrm", "qt6-base", "v4l2loopback-dkms"],
    description = "Use your phone's camera as a wireless webcam in your PC")
chaotic("ironbar-git", "0.19.1.r138.gfa13008-1", "ac42ab0b09dbbd8fa3c15aac2902bf5394b31af00a809f0fb90dff4bfdf495ab",
    needs = ["gtk4-layer-shell", "libinput", "libpulse", "lua51-lgi", "luajit"],
    description = "Customisable wlroots/sway bar written in rust")
chaotic("irpf", "2026.1.5-1", "dc1113be62666ae674b69e5390f00aaf46cba8d646ddeb493936fb923fffd28f", arch = "any",
    needs = ["hicolor-icon-theme", "jdk17-openjdk", "bash"],
    description = "Brazilian physical person income tax (IRPF) program")
chaotic("iso-flag-png", "1.0.4-1", "fa71e87a1e5fd035b265fedd47acf669f65f3fa1cf74e58379b14dd9057f50b1", arch = "any",
    description = "ISO country flags in PNG format")
chaotic("it87-dkms-git", "385.7acfdb0-1", "ae171be7c6fa3b72618a63c594db89e01114f80cd01a932fbfe0cf4172067030",
    needs = ["dkms"],
    description = "Linux Driver for ITE LPC chips")
chaotic("itch-setup-bin", "1.31.0-1", "678e5352797fa79223ede6018ce62bd339d35997b9c723b4358cf709d999062d",
    needs = ["cairo", "fontconfig", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "pango", "bash"],
    description = "Installer for the itch.io desktop app")
chaotic("itcl3", "3.4.4-1.1", "b41c401efe315fb31b6da96013d81e8d591cda910d04dff064c28e2ac11a1dbd",
    needs = ["glibc", "tcl"],
    description = "Provides the extra language support needed to build large Tcl/Tk applications, version 3.4")
chaotic("itk-snap-bin", "4.4.0-5", "b06615d4195fbe7b5d9d90c8c61cdfcde1848c45e46f67b4503c4417152a5910",
    needs = ["gcc-libs", "glib2", "glibc"],
    description = "A software application used to segment structures in 3D medical images")
chaotic("iverilog-git", "13.0.r1685.ged603a5-1", "f52745837383ad65202ea236dc35e84a6a155cdba693100a7fef3e536c683e7f",
    needs = ["bzip2", "bash", "gcc-libs", "zlib"],
    description = "Icarus Verilog compiler and simulation tool")
chaotic("jackett", "0.25.221-1", "ac9cfcaaf3989a1eb0718f466086025e1b0085da8602599d78ef9df7312fed4a",
    needs = ["aspnet-runtime-10.0", "gcc-libs", "glibc"],
    description = "Use many torrent trackers with software that supports torznab/potato feeds.")
chaotic("jadx-git", "1.5.6.r133.g63356dd-1", "e25dc7bbd09c94208a81a1ab3e5686ac66a1496878f92eb586c1bff5343c4ff7", arch = "any",
    needs = ["jdk-openjdk", "bash"],
    description = "Command line and GUI tools to produce Java source code from Android Dex and APK files")
chaotic("jameica", "2.14.0-1", "aed06ffc9a87ea4d6f6bf5db57b2f1b57a563e482bd3a0951d0a3bf5d0300b85",
    needs = ["jdk-openjdk", "gtk3"],
    description = "free runtime environment for java applications")
chaotic("jamesdsp", "2.7.0-5.3", "823f1013c39d5d1abb97fc6172744b5f5eff44d55606ffccb584bb2a2571e046",
    needs = ["glibmm", "hicolor-icon-theme", "libarchive", "libpipewire", "libxcb", "qt6-base", "qt6-svg"],
    description = "An audio effect processor for PipeWire clients")
chaotic("jamesdsp-git", "2.7.0.r87.g3b92457-1", "8ec24dbc5c2a3b9007d88feaddb6ee89b0d23d3aedb22f1d0a7b1855be6bbffe",
    needs = ["glibmm", "hicolor-icon-theme", "libarchive", "libpipewire", "libxcb", "qt6-base", "qt6-svg"],
    description = "An audio effect processor for PipeWire clients")
chaotic("jamesdsp-pulse", "2.7.0-6.3", "463b8422bd79fb199c5ea41f096626c8a62730441070057f9325d5c5ae678f2f",
    needs = ["glibmm", "gst-plugins-good", "hicolor-icon-theme", "libarchive", "libpulse", "libxcb", "qt6-base", "qt6-svg"],
    description = "An audio effect processor for PulseAudio clients")
chaotic("java-jce_ustrength", "8-3.1", "891b53cfc55139d17d6f99cbd3bbf6332d609c140faacbb62b2b57b0e716542d", arch = "any",
    needs = ["jdk-openjdk"],
    description = "Java Cryptography Extension (JCE) Unlimited Strength Jurisdiction Policy Files 8")
chaotic("java-openjfx", "28.21-1", "a73094758af8ce842f7a780e2b415ef27569a8deb1839cded2b2d45c06c02a79",
    needs = ["jdk-openjdk", "libglvnd", "libx11", "libxtst"],
    description = "Java OpenJFX client application platform (open-source implementation of JavaFX) - latest version")
chaotic("java-service-wrapper", "3.6.4-1", "2f932a9c34e502cb6ecb2c047eadb13bc0dc5623d48817c7638da6d27d46c2a7",
    description = "Enables a Java Application to be run as a Windows Service or Unix Daemon")
chaotic("jbig2enc-git", "0.32.23.g4eab211-1", "d18f41d4c5608621ac91828515da939aa012ced9a068b697bc08f5f4656fd330",
    needs = ["leptonica", "libpng", "libtiff"],
    description = "A JBIG2 image encoder")
chaotic("jdanimatedimageeditor", "1.4-1.2", "50aa1a908700b8a9d6704092ad313b52cb812747ad94d63da1602070b177f798", arch = "any",
    needs = ["python", "python-pyqt6", "python-pillow", "python-requests", "ffmpeg"],
    description = "A simple program for creating animated Images")
chaotic("jdk", "27.0.1.1-1", "08d6eef6c7c6cbf8430f86c61bd7165c5b747e341349d08c42c4685a773ddd5c",
    needs = ["java-environment-common", "ca-certificates-utils", "freetype2", "glibc", "java-runtime-common", "libx11", "libxext", "libxi", "libxtst", "libxrender", "zlib", "hicolor-icon-theme"],
    description = "Oracle Java Development Kit")
chaotic("jdk-doc", "27.0.1.1-1", "0bef81df74e01db637c38e14f1d8cb98254e3bea17340ab94f97f1001810a628", arch = "any",
    description = "Oracle Java documentation")
chaotic("jdk22-openjdk", "22.0.2.u9-5", "6ebfcba9f308699ca0defc8057f414e324e4554c79613ac824c56d88afcf2332",
    needs = ["java-runtime-common", "ca-certificates-utils", "nss", "libjpeg-turbo", "lcms2", "libnet", "freetype2", "harfbuzz", "glibc", "libgcc", "java-environment-common", "hicolor-icon-theme", "libelf", "giflib", "libpng"],
    description = "OpenJDK Java 22 development kit")
chaotic("jdk23-openjdk", "23.0.2.u7-4", "d171f129aa2ad4bbc95f26d3fc76bba1386856a1e5cbc03b3cead53ee43a1878",
    needs = ["java-runtime-common", "ca-certificates-utils", "nss", "libjpeg-turbo", "lcms2", "libnet", "freetype2", "harfbuzz", "glibc", "libgcc", "java-environment-common", "hicolor-icon-theme", "libelf", "giflib", "libpng"],
    description = "OpenJDK Java 23 development kit")
chaotic("jdk24-openjdk", "24.0.2.u12-3", "d41c283f8554204588080cb9b10d3a0a2cb337f4ad06b769ef4e866b6f5161e6",
    needs = ["java-runtime-common", "ca-certificates-utils", "freetype2", "libgcc", "glibc", "harfbuzz", "lcms2", "libjpeg-turbo", "libnet", "nss", "java-environment-common", "hicolor-icon-theme", "libelf", "giflib", "libpng"],
    description = "OpenJDK Java 24 development kit")
chaotic("jdminecraftlauncher", "7.0-1.1", "69bfde3d2cd5afcb21bf09496225c9662ea287078729abc63ec51b2bd6e13a79", arch = "any",
    needs = ["python", "python-pyqt6", "python-pyqt6-webengine", "python-minecraft-launcher-lib", "python-requests", "python-jeepney"],
    description = "An classic styled Minecraft Launcher")
chaotic("jellium-desktop-git", "r1156.1b73a13-1", "6b8cd1b7b2058630183a8ef2605ef34bd4cff4c4d5d800653530359ce318a9f1",
    needs = ["cef", "libglvnd", "libxcb", "libxkbcommon", "libxkbcommon-x11", "mpv", "wayland", "xdg-utils"],
    description = "A Jellyfin Desktop Client")
chaotic("jellyfin-desktop", "2.1.0_pre2-1", "945a6230a556155a07b00d449d84a58389ea67009038ff319229f946e9110ce7",
    needs = ["mpv", "mpvqt", "libcec", "sdl2-compat", "p8-platform", "protobuf", "qt6-webengine", "qt6-declarative"],
    description = "Jellyfin Desktop Client")
chaotic("jitsi", "2.11.5633-1.5", "24898711b6b48a94e8c7f9ca2407ff0bdd10e2ccb526e662dcd0471415c5d6d8",
    needs = ["jre8-openjdk"],
    description = "An audio/video SIP VoIP phone and instant messenger written in Java (formerly SIP-Communicator)")
chaotic("jitsi-meet-desktop", "2026.12.1-1", "1114cfbbc2562d14db2196597b1a8ce7d535a842835dbecfa8ad9b59ce2ddf1a",
    needs = ["electron44"],
    description = "Jitsi Meet desktop application")
chaotic("jmencode", "0.64-6.6", "30b8fca300108f8d9d99a0277568087ec87e5e74649e9f5c41cc6f3caa79b53e", arch = "any",
    needs = ["gpac", "jdk-openjdk", "mencoder", "mplayer", "mkvtoolnix-cli"],
    description = "Java GUI for encoding video with mencoder")
chaotic("joplin-beta", "3.8.6-1", "38bca8c2782d7518506201b64a3d75334404df1a0cc81a03588c5a9ca5d67ba6",
    needs = ["electron42"],
    description = "A note taking and to-do application with synchronization capabilities (beta version)")
chaotic("joshuto", "0.9.9-1", "4876ae93bfc62a32bfee0f2b685ef4dd41e75205951c9546ccbb8f320d713dcd",
    description = "ranger-like terminal file manager written in Rust")
chaotic("joshuto-git", "0.9.9.r46.g7de543e-1", "976e3affacc89d33b075e76653dd4dd074402dbe0f0194a2a6fc979766c78863",
    needs = ["glibc", "libgcc"],
    description = "ranger-like terminal file manager written in Rust")
chaotic("joystickwake", "1.0-1", "caf8714f63fa586090bea3ef30aafe114333eebaec209b0130f0bac9f124aed5", arch = "any",
    needs = ["python", "python-pyudev"],
    description = "A joystick-aware screen waker")
chaotic("jpdfbookmarks", "2.5.2-3", "073725f9d414c61f6551987e4d0b0c267425a7a18e71d55ae9ee940902479956", arch = "any",
    needs = ["jdk-openjdk"],
    description = "Java PDF bookmarks editor")
chaotic("jpdftweak", "1.1-2", "9725b9008dc7155ee9e6e4ab1466c1ac2b2f686403e1c021171d871fd5f4b62e", arch = "any",
    needs = ["jdk-openjdk"],
    description = "A Swiss Army Knife for PDF files")
chaotic("jpegli-git", "r2992.gc7d342c-1", "0b5827e50b139beefb23d08da15ce32566f49ba0fa046921275a2c604e8632e3",
    needs = ["glibc", "libgcc", "libstdc++"],
    description = "A JPEG encoder and decoder implementation that is API and ABI compatible with libjpeg62 (git version)")
chaotic("jre", "27.0.1.1-1", "91231f849d645f53e4d59ef5959bec2251b24aee032c7334babfe8b98eb0f54c",
    needs = ["ca-certificates-utils", "freetype2", "glibc", "java-runtime-common", "libx11", "libxext", "libxi", "libxtst", "libxrender", "zlib"],
    description = "Oracle Java Runtime Environment")
chaotic("jre22-openjdk", "22.0.2.u9-5", "94570bd8aadea76ba1b5f2e590141148be13b5aecd1f667693567667cc2a3b75",
    needs = ["java-runtime-common", "ca-certificates-utils", "nss", "libjpeg-turbo", "lcms2", "libnet", "freetype2", "harfbuzz", "glibc", "libgcc", "giflib", "libpng"],
    description = "OpenJDK Java 22 full runtime environment")
chaotic("jre22-openjdk-headless", "22.0.2.u9-5", "873d9b3ff452a66d43e793a5047f10237d40ac6bbbbd02745dc4ecb99fc38077",
    needs = ["java-runtime-common", "ca-certificates-utils", "nss", "libjpeg-turbo", "lcms2", "libnet", "freetype2", "harfbuzz", "glibc", "libgcc"],
    description = "OpenJDK Java 22 headless runtime environment")
chaotic("jre23-openjdk", "23.0.2.u7-4", "c6dfcd27d13d1cb4144c4c0750abc3a7afc2db069a72806f4e133a2fa2916ac4",
    needs = ["java-runtime-common", "ca-certificates-utils", "nss", "libjpeg-turbo", "lcms2", "libnet", "freetype2", "harfbuzz", "glibc", "libgcc", "giflib", "libpng"],
    description = "OpenJDK Java 23 full runtime environment")
chaotic("jre23-openjdk-headless", "23.0.2.u7-4", "3bcecf813b8940b20a536cc9e1bb2254b1b3f175bb9cabff24a1f956a0cf19ab",
    needs = ["java-runtime-common", "ca-certificates-utils", "nss", "libjpeg-turbo", "lcms2", "libnet", "freetype2", "harfbuzz", "glibc", "libgcc"],
    description = "OpenJDK Java 23 headless runtime environment")
chaotic("jre24-openjdk", "24.0.2.u12-3", "e009413fa8a6e6291b396094948d36a3d3e95aa065a02a4e1e2875a1e86c4761",
    needs = ["java-runtime-common", "ca-certificates-utils", "freetype2", "libgcc", "glibc", "harfbuzz", "lcms2", "libjpeg-turbo", "libnet", "nss", "giflib", "libpng"],
    description = "OpenJDK Java 24 full runtime environment")
chaotic("jre24-openjdk-headless", "24.0.2.u12-3", "5f165ee317ccb3c971ce22e8be366e84c083f881e03e7ee4681800e3729668fe",
    needs = ["java-runtime-common", "ca-certificates-utils", "freetype2", "libgcc", "glibc", "harfbuzz", "lcms2", "libjpeg-turbo", "libnet", "nss"],
    description = "OpenJDK Java 24 headless runtime environment")
chaotic("js8call", "2.3.1-1", "d2c2c177b3a544d7e9b79bbedfa3d2769b8bc615bcfa5c63308dfa6a1485a188",
    needs = ["fftw", "glibc", "hamlib", "libgcc", "libstdc++", "readline", "qt6-base", "qt6-multimedia", "qt6-serialport"],
    description = "Software for ragchewing and message-passing based on WSJT-X")
chaotic("juliaup", "1.24.0-1", "165af2769563b74ee97795406dd6fda164cefca3e19ee9b5b7a215e5d9cd02a0",
    description = "An experimental Julia version manager")
chaotic("jumpapp", "1.2-1.1", "f3412e9296ffe96332de2e65b8369bb7102a924155ed0f1846a419547c42c605", arch = "any",
    needs = ["inetutils", "wmctrl", "xdotool"],
    description = "A run-or-raise application switcher for any X11 desktop")
chaotic("juno-theme-git", "r299.3555797-1", "d23509f4240711004be64581c14a617da68f70ff8913cc8ce4481b3be2c9c767", arch = "any",
    description = "GTK themes inspired by epic vscode themes")
chaotic("k3s-bin", "1.37.4+k3s1-1", "1bfcc77e44d1e616bcbfaf1cea57e8bf20ea8d883136059a7c4e74af37f3fc4e",
    description = "Lightweight Kubernetes")
chaotic("kali-themes", "2026.1.1-1", "349ec257bec1e61a82eb1dc5e4ff0bdf1a89986deba21af447c22fda2c0d9458", arch = "any",
    description = "GTK and Qt themes included with Kali Linux")
chaotic("kanata", "1.13.0-1", "5c6b06397f1d1ef00ccf28df8fbcdaaa5494fb3c6becd819700c0323a703cb4f",
    needs = ["libevdev", "libgcc"],
    description = "Bring the customizability of a QMK board to any keyboard near you")
chaotic("kando-git", "3.0.1.r91.gcb6171b-1", "3e012d58d1dd2c5df9559fb4e48e3ca91b68a55ea946c8955ef02d2f31ec03f5", arch = "any",
    needs = ["electron44"],
    description = "Customizable desktop pie menu")
chaotic("kazam", "1.4.5-9.9", "d0eeae14d53767cd3e294d1488d22c1e3549c255fb506be3aa6d035279d21b3b", arch = "any",
    needs = ["python-cairo", "python-dbus", "python-gobject", "python-pyxdg", "python-distutils-extra", "libkeybinder3", "gstreamer", "gst-plugins-base", "gst-libav", "libwnck3", "libcanberra"],
    description = "Screencast and screenshot application created with design in mind")
chaotic("kde-cdemu-manager", "0.9-2.4", "3d2f9da011169991944c93c0526406393f4d28835b8ece498a2e9eae96fec61c",
    needs = ["gcc-libs", "glibc", "qt6-base", "kconfigwidgets", "kcoreaddons", "kdbusaddons", "ki18n", "knotifications", "kstatusnotifieritem", "kwidgetsaddons", "kxmlgui", "cdemu-daemon"],
    description = "KDE CDEmu Manager is a simple frontend for CDEmu.")
chaotic("kde-material-you-colors", "2.3.0-1", "d17ac1594ba324ea0ceeee7f95d735ee19a8193b0737afaea2e82b7ac6f237dd",
    needs = ["python", "python-dbus", "python-numpy", "python-materialyoucolor", "plasma5support", "python-pillow", "python-pywal16", "python-magic"],
    description = "Automatic Material You Colors Generator from your wallpaper for the Plasma Desktop")
chaotic("kde-thumbnailer-apk", "2.0-1.5", "6b6940efedf28253f4257e7d855a9261f5cbffad9e7ae6b32d5145f7593e4ca2",
    needs = ["kio", "libzip"],
    description = "Preview image generator plugin for Android Application Package files")
chaotic("kdeconnect-no-mdns", "26.08.0-1.9", "b5afe1dfee2659db0deaf1f643534825d8d74599b84a08e983e1dd6f5817fe4c",
    needs = ["dbus", "glib2", "glibc", "kconfig", "kcoreaddons", "kcrash", "kdbusaddons", "kdeclarative", "kguiaddons", "ki18n", "kio", "kirigami", "kirigami-addons", "kitemmodels", "kjobwidgets", "knotifications", "kpeople", "kservice", "kstatusnotifieritem", "kwindowsystem", "libei", "libevdev", "libfakekey", "libstdc++", "libx11", "libxkbcommon", "libxtst", "modemmanager-qt", "openssl", "pulseaudio-qt", "qqc2-desktop-style", "qt6-base", "qt6-connectivity", "qt6-declarative", "qt6-multimedia", "solid", "wayland"],
    description = "Adds communication between KDE and your smartphone. Version without MDNS support, for KDE bug 487719.")
chaotic("kdenlive-stabledeps-git", "26.12.0.r243.g260dc52-1", "73879f8c8426bb0c7135f1a916127d9604e42897e3f8edec92ff014c76b2ca85",
    needs = ["ffmpeg", "frei0r-plugins", "karchive", "kbookmarks", "kcodecs", "kcolorscheme", "kcompletion", "kconfig", "kconfigwidgets", "kcoreaddons", "kcrash", "kdbusaddons", "kddockwidgets", "kfilemetadata", "kguiaddons", "ki18n", "kiconthemes", "kio", "kitemviews", "knewstuff", "knotifications", "knotifyconfig", "ktextwidgets", "kwidgetsaddons", "kxmlgui", "mlt", "opentimelineio", "purpose", "qqc2-desktop-style", "qt6-base", "qt6-declarative", "qt6-multimedia", "qt6-networkauth", "qt6-svg", "solid"],
    description = "A non-linear video editor for Linux using the MLT video framework")
chaotic("kdocker", "6.2-1.7", "0a75949f0d8087b5a14375b3ae419eef81b0307d76d937f3d54d76d571e4f2bd",
    needs = ["qt6-base", "hicolor-icon-theme"],
    description = "An application to help you dock any application into the system tray")
chaotic("kdotool", "0.3.0-1", "3c843dc1900f2e7013a3455a54af5d980cf9286e9556fde8cb564df4c5fe590b",
    needs = ["dbus", "glibc", "libgcc"],
    description = "A xdotool clone for KDE Wayland")
chaotic("keepassxc-git", "2.8.0.r49.gba97817-1", "91559c6aa2a250e405c813af08a825148e23fe77c053522f62c28ee2c7645264",
    needs = ["qt6-base", "qt6-translations", "qt6-imageformats", "libxtst", "shared-mime-info", "hicolor-icon-theme", "desktop-file-utils", "libusb", "pcsclite", "qt6-svg", "qrencode", "minizip", "zlib", "botan", "argon2"],
    description = "Cross-platform community-driven port of Keepass password manager")
chaotic("kernel-install-mkinitcpio", "1.8-1.2", "e7338450a9125b1e8cb5013693897bf35194365af69d872763b4a6f169ecdc79", arch = "any",
    needs = ["systemd-compat", "mkinitcpio"],
    description = "A framework for enabling systemd-boot automation using kernel-install with mkinitcpio")
chaotic("keyboard-visualizer-git", "4.00.r28.g8424448-1", "edf683d8fbb2c24973bac497f125b2186ec5a209caae64f39d41c7325e7547e5",
    needs = ["openal", "openrgb"],
    description = "Turn your OpenRGB-supported RGB setup into a spectacular light show for your music")
chaotic("keymapper-git", "5.8.2.r1.gbd43c2d-1.1", "c227df0da7747fcdd4c43d9bb99529fc1c28ed900f323b1bbff1838bfa8c5722",
    needs = ["gcc-libs", "libxkbcommon", "libusb", "libx11", "dbus", "wayland", "libappindicator-gtk3", "libxkbcommon-x11"],
    description = "A cross-platform context-aware keyremapper")
chaotic("keystore-explorer", "5.7.1-1", "cad357997f467f053eeffddeb2c5ff403bc56717eee4d015d569845f010c4a9c", arch = "any",
    needs = ["jdk-openjdk"],
    description = "KeyStore Explorer is a free GUI replacement for the Java command-line utilities keytool and jarsigner")
chaotic("kf6-servicemenus-rootactions", "1.2.0-1", "48717cf5dc70ffc827b65846869c4785a1d764acfc6f06a19b068f08c4309911", arch = "any",
    needs = ["dolphin", "kdialog", "perl", "polkit"],
    description = "Allows admin users to perform several root only actions from dolphin via polkit agent.")
chaotic("kicad-git", "10.99.0.r7433.gec5329a-1", "4b4772507e011fe2c23d64e008d5fb2cb10f5f430d72b1eee54cd2cc8a53ff86",
    needs = ["glew", "wxwidgets-gtk3", "desktop-file-utils", "boost-libs", "python", "glm", "curl", "swig", "python-wxpython", "opencascade", "ngspice", "unixodbc", "libgit2", "protobuf", "zstd", "nng", "libspnav", "poppler", "poppler-glib", "webkit2gtk-4.1"],
    description = "Electronic schematic and printed circuit board (PCB) design tools")
chaotic("kindleunpack-git", "0.84.r0.gbf0ca6e-2", "15825caba70cd7faf011f9b5d91db8a4287e8e99621b32e48dd62a5272358df1", arch = "any",
    needs = ["python", "tk"],
    description = "Extract text, images, and metadata from Kindle and Mobi files")
chaotic("kissat", "4.0.4-1", "fea7fa933908a1e1cbf5ef8587d0bc2c5d0bd0a7f57d2c39f8f9d9c6b937582f",
    needs = ["glibc"],
    description = "A keep it simple and clean bare metal SAT solver written in C")
chaotic("kitty-git", "0.51.1.r980.g48b43e2b4-1", "990204a8744a72d1368f804ab1cbcfbe3b994ed7b7ae41a7c75a0c8606d42c96",
    needs = ["cairo", "dbus", "glibc", "harfbuzz", "hicolor-icon-theme", "lcms2", "libgcc", "libpng", "libx11", "libxcursor", "libxkbcommon", "libxkbcommon-x11", "openssl", "python", "wayland", "xxhash", "zlib", "kitty-terminfo-git", "kitty-shell-integration-git"],
    description = "Modern, hackable, featureful, OpenGL based terminal emulator")
chaotic("kitty-shell-integration-git", "0.51.1.r980.g48b43e2b4-1", "27e13b4619177cc2d4ac505bb7caa283079838e89c0c870c4192ca819cf10685", arch = "any",
    description = "Shell integration scripts for kitty, an OpenGL-based terminal emulator")
chaotic("kitty-terminfo-git", "0.51.1.r980.g48b43e2b4-1", "af9b606e41d0e4a6f1d21fc5059d5b8f5eaa68060a4066514279e10e4672661f", arch = "any",
    needs = ["ncurses"],
    description = "Terminfo for kitty, an OpenGL-based terminal emulator")
chaotic("klassy", "6.7.4-1", "97c99756ac917cda51b42b491fc6e0c8fa44d29055357e0ce73c1fe448cdac69",
    needs = ["breeze-icons", "hicolor-icon-theme", "frameworkintegration", "gcc-libs", "glibc", "kcmutils", "kcolorscheme", "kconfig", "kcoreaddons", "kdecoration", "kguiaddons", "ki18n", "kiconthemes", "kwidgetsaddons", "kwindowsystem", "qt6-base", "qt6-declarative", "qt6-svg", "xdg-utils"],
    description = "Highly customizable binary Window Decoration, Application Style and Global Theme plugin for recent versions of the KDE Plasma desktop.")
chaotic("klassy-git", "6.7.4.r14.gb1fc1be-1", "fe638c5ba2775aa738218512bcb628fbb33d761586193114afbe20a5314da59f",
    needs = ["breeze-icons", "hicolor-icon-theme", "frameworkintegration", "gcc-libs", "glibc", "kcmutils", "kcolorscheme", "kconfig", "kcoreaddons", "kdecoration", "kguiaddons", "ki18n", "kiconthemes", "kwidgetsaddons", "kwindowsystem", "qt6-base", "qt6-declarative", "qt6-svg", "xdg-utils"],
    description = "Highly customizable binary Window Decoration, Application Style and Global Theme plugin for recent versions of the KDE Plasma desktop.")
chaotic("klassy-qt5", "6.7.4-1", "029a4681d643444a0c7e3382641b7ab14f1b2bfd0407b9b498149eb5b027385a",
    needs = ["klassy", "breeze-icons", "gcc-libs", "glibc", "frameworkintegration5", "kconfig5", "kconfigwidgets5", "kguiaddons5", "kiconthemes5", "kwindowsystem5", "qt5-base", "qt5-declarative", "qt5-svg"],
    description = "Highly customizable binary Window Decoration, Application Style and Global Theme plugin for recent versions of the KDE Plasma desktop.")
chaotic("klassy-qt5-git", "6.7.4.r14.gb1fc1be-1", "65ecea7a0bddff27c9b3ffb837343d8f8e6dca5afe4299c43e4ed99090adbf64",
    needs = ["klassy-git", "breeze-icons", "gcc-libs", "glibc", "frameworkintegration5", "kconfig5", "kconfigwidgets5", "kguiaddons5", "kiconthemes5", "kwindowsystem5", "qt5-base", "qt5-declarative", "qt5-svg"],
    description = "Highly customizable binary Window Decoration, Application Style and Global Theme plugin for recent versions of the KDE Plasma desktop.")
chaotic("kmonad-git", "0.4.5.r8.g30b9705-1", "00ab499d6553e46ac6f0f1d9d09560ca0c9d58292ec7780d257767f1cc617d66", arch = "any",
    description = "An advanced keyboard manager")
chaotic("knowte-git", "3.0.1.r150.gb772d10-1", "2bd6d8ee1e7cc0f05b2e4b81da6e3a1163e175b4a127f668f888a74a108d7f33", arch = "any",
    needs = ["electron"],
    description = "Cross platform note taking application")
chaotic("kobodeluxe", "0.5.1-15.1", "6fce1daaca526f5420ce4d7655c8b300597ba618736e249436874b19026b13df",
    needs = ["hicolor-icon-theme", "sdl_image"],
    description = "3rd person scrolling 2D shooter")
chaotic("kodi-stable-git", "22.r8687.g6bc0127-1", "1723f554909207ef78cabd14adc51e9112533273f25fb7d6fbddf2597dbd6317",
    needs = ["avahi", "bluez-libs", "curl", "dav1d", "exiv2", "fmt", "hicolor-icon-theme", "lcms2", "libass", "libbluray", "libcdio", "libcec", "libdisplay-info", "libinput", "libmicrohttpd", "libnfs", "libpipewire", "libpulse", "libva", "libxkbcommon", "libxrandr", "libxslt", "lirc", "lzo", "mariadb-libs", "mesa", "pcre2", "python-pillow", "python-pycryptodomex", "python-simplejson", "smbclient", "sndio", "spdlog", "sqlite", "taglib", "tinyxml", "tinyxml2", "waylandpp", "libvdpau"],
    description = "A software media player and entertainment hub for digital media (Piers branch, gl renderer)")
chaotic("kodi-stable-git-dev", "22.r8687.g6bc0127-1", "f519ad5d398be6c4b54d0cdaa7f49540bfb0e788aab18f7225f42668be4f45c0",
    needs = ["kodi-stable-git"],
    description = "Kodi dev files (Piers branch)")
chaotic("kodi-stable-git-eventclients", "22.r8687.g6bc0127-1", "59077c441eb543fc98dff952ea58d85f8f0a1cc47cd397888dcfc1f06abfb5af",
    description = "Kodi Event Clients (Piers branch)")
chaotic("kodi-stable-git-tools-texturepacker", "22.r8687.g6bc0127-1", "7f2da959ac8f55e370ad9fa13452aa11bd1309a1c3cd705ab34ed25c839429f0",
    needs = ["giflib", "libjpeg-turbo", "libpng", "lzo"],
    description = "Kodi Texturepacker tool (Piers branch)")
chaotic("kodi-standalone-service", "2.1-1", "b97dfe9625f2fe9aebfa7e752c1e10ba16137fda0ef853b0f0e67d6302d62ffd", arch = "any",
    needs = ["polkit", "kodi"],
    description = "Systemd services to run kodi in stand-alone mode without a DE")
chaotic("koi-git", "0.7.r0.g06c92fc-1", "cfa2fdaee2f6751eaa72a673a92675026a86ebdfa14c02508e7331095ab5ee29",
    needs = ["hicolor-icon-theme", "kcoreaddons", "kwidgetsaddons", "qt6-base", "qt6-svg"],
    description = "Scheduled light/dark theme switcher for KDE Plasma")
chaotic("konsave", "2.3.0-1", "00dac15550c9dee4112088e6c6b0dc1e1ac5b98ee98264b620e5921a862976fe", arch = "any",
    needs = ["python-pyaml", "python-setuptools"],
    description = "Save and apply your KDE Plasma customizations with just one command!")
chaotic("konsole-dracula-git", "r19.d525667-1", "21d75ada9c0658a0c932dcc8d186bd3c011835104fdcd0a596335a42f712e204", arch = "any",
    description = "Dracula theme for konsole")
chaotic("kontainer-git", "1.7.0.r6.gd94d5be-1", "ebf400d49316be76ea4ad93af557db076ba5f16a582341d730ba06689bfb9286",
    needs = ["kirigami", "kirigami-addons", "kio", "qqc2-desktop-style", "distrobox"],
    description = "A simple Kirigami GUI for Distrobox")
chaotic("koodo-reader-bin", "2.4.9-1", "b62e19a1587c11dd170e10111c931af1bbfdc606ed776c1b8f6e6a421f4cb941",
    needs = ["gtk3", "libnotify", "nss", "libxss", "libxtst", "xdg-utils", "python-atspi", "util-linux-libs", "libappindicator-gtk3", "libsecret"],
    description = "A modern ebook manager and reader with sync and backup capacities")
chaotic("kopia-bin", "0.23.1-1", "44ae12c6614f0e9abd46a5ad2d0337938dd659eb79dfa9dcf322b154c237ded9",
    description = "A cross-platform backup-tool with encryption, deduplication, compression and cloud support.")
chaotic("kopia-ui-bin", "0.23.1-1", "53307edaa282d46d9815f1026ac4a3f0e167f392e9141b6216e5d387ecd226fd",
    description = "A cross-platform backup-tool with encryption, deduplication, compression and cloud support.")
chaotic("krathalans-apparmor-profiles-git", "r715.977186a-1", "3e7555bf35332334758fdd4560177f33ad30f7d44c85a5207cb7582580c97027", arch = "any",
    description = "Krathalan's apparmor profiles for server software")
chaotic("krename-git", "5.0.60.r982.e747ff5-1", "9010abbb46150170b99ecc601f6678a5a1058ad79f5880c55e6b013a5ad5c25c",
    needs = ["gcc-libs", "glibc", "karchive", "kcompletion", "kconfig", "kcoreaddons", "kcrash", "ki18n", "kio", "kitemviews", "kwidgetsaddons", "kxmlgui", "exiv2", "freetype2", "podofo", "qt6-base", "qt6-declarative", "qt6-5compat", "taglib", "hicolor-icon-theme"],
    description = "A very powerful batch file renamer for KDE. (GIT Version)")
chaotic("krokiet", "12.0.2-1", "13a1f8d76404833fea74d83b118a374d34c16a009c3c7ea124c3d8cb0a086f70",
    needs = ["dav1d", "glibc", "libgcc", "libheif", "hicolor-icon-theme"],
    description = "Multi functional app to find duplicates, empty folders, similar images etc. (Desktop App, Slint frontend)")
chaotic("krop", "0.7.0-1.1", "57c5c891ac28cd5a5284070a71074f2a477e70ae6bc1b262692f1ce6a33353f3", arch = "any",
    needs = ["python", "python-pypdf", "python-pyqt6", "python-pyqt6-sip", "python-pymupdf"],
    description = "A tool to crop PDF files, with an eye towards eReaders.")
chaotic("krunner-bazaar", "1.4.0-1", "8fea6ebed64d56f205c25af342e062b4eedf37d29fa1b786c1cb10e5d72c1d67",
    needs = ["qt6-base", "krunner", "ki18n", "kcoreaddons"],
    description = "KRunner plugin for bazaar")
chaotic("ksmoothdock", "6.3-4.1", "47ba2fe7f891bf9cd9a6e7d49f3ac070e2738660e5bae480aece193b11dde628",
    needs = ["kactivities5", "kdbusaddons5", "kxmlgui5"],
    description = "A cool desktop panel for KDE Plasma 5")
chaotic("ksnip-git", "1.10.1.r165.g0bec8d2-1", "a29c2fdb408991639488e4990e5a9689482c4a20b94822c8402e5bb10f069dfa",
    needs = ["hicolor-icon-theme", "kimageannotator", "qt6-base", "qt6-svg"],
    description = "Screenshot and annotation tool (Qt6)")
chaotic("ksuperkey", "0.4-2.1", "7b8424a357a72623a10872c41fc969b1dcbddf48ae8e5f2189669857b4030a7d",
    needs = ["libxtst"],
    description = "Allows you to open the application launcher in KDE Plasma Desktop using the Super key")
chaotic("ksysguard6-git", "r3621.1b76da8-1.8", "71b761d9f5b0808aff24afdf4bc37c14841aae52331468c4b6667b4719077f1e",
    needs = ["gcc-libs", "glibc", "kcompletion", "kconfig", "kconfigwidgets", "kcoreaddons", "kdbusaddons", "ki18n", "kiconthemes", "kio", "knewstuff", "knotifications", "ksystemstats", "kwidgetsaddons", "kwindowsystem", "kxmlgui", "libksysguard", "lm_sensors", "qt6-base", "zlib"],
    description = "Track and control the processes running in your system. KF6 version")
chaotic("kubetail", "1.6.22-1", "03b86473d694f550b986688ba67f33bb3a71cbac53d6b951056d98c48bf23a32", arch = "any",
    needs = ["bash", "kubectl"],
    description = "Tail Kubernetes logs from multiple pods")
chaotic("kuna-git", "1.2036.r2036.0c40f261a-1", "30a0a5d613250358d101b0494f2cabec6b2dd84b0f0cfe9cd0e544b632177214",
    needs = ["gcc-libs", "glibc"],
    description = "An agent-first decompiler designed to be refined by other agents (git version)")
chaotic("kvantum-git", "1.1.9.r8.gc40f0a7f-1", "25253358a06345f472ff9abe91b953067b16f3f0a9a196a23ede7f750a98a2fd",
    needs = ["gcc-libs", "glibc", "libx11", "qt6-base", "qt6-svg"],
    description = "SVG-based theme engine for Qt6 (including config tool and extra themes)")
chaotic("kvantum-qt5-git", "1.1.9.r8.gc40f0a7f-1", "18f913ebd57d1037ed399fd51b0f396669d6a2f5b18fa40fb55061d9390e1fe7",
    needs = ["gcc-libs", "glibc", "libx11", "kvantum-git", "kwindowsystem5", "qt5-base", "qt5-svg", "qt5-x11extras"],
    description = "SVG-based theme engine for Qt5")
chaotic("kvantum-theme-akava-git", "r16.0500493-1.1", "7ce3e726f5843b60942c77d7865622b1e6b860cf2202f306cc5985a45a37cdcc", arch = "any",
    description = "User oriented Kvantum theme for KDE")
chaotic("kvantum-theme-matcha-git", "r11.a3b247b-1.4", "a53459155750f20b2f94b46ac2e5b6d1859fa463f533f2dd961acae8200662f7", arch = "any",
    needs = ["kvantum"],
    description = "Matcha theme for Kvantum")
chaotic("kvantum-theme-orchis-git", "r75.b2a9691-1", "44bf7e409a2cc6c53215ac79bb2aa110a88ec7222012ecb0e87ba1eec36ffb18", arch = "any",
    needs = ["kvantum"],
    description = "Orchis theme for Kvantum")
chaotic("kvantum-theme-qogir-git", "r131.31e7bbf-1", "708bbf1d372bf708b6cd607cfad4fb4e1c752865bf5cf53cb83ed4ce5a8b0762", arch = "any",
    needs = ["kvantum"],
    description = "Qogir theme for Kvantum")
chaotic("kwi-git", "0.2.0.r64.g0cbcfa7-1", "94dec159ec8965d3fcd58655cf4871d3d50cfc32ed0dc1f2b1f5bf7384190e5e",
    needs = ["kirigami-app-components", "glibc", "qt6-declarative", "kxmlgui", "kparts", "kwindowsystem", "kwidgetsaddons", "kguiaddons", "kdbusaddons", "ki18n", "knotifications", "kcoreaddons", "qt6-base", "kirigami", "kirigami-addons", "hicolor-icon-theme", "libstdc++", "kconfig", "kpty", "libghostty-vt", "union", "kconfigwidgets", "kio", "kcolorscheme", "kiconthemes"],
    description = "Kwi is a modern and fast terminal for KDE Plasma and other desktops built on libghostty-vt")
chaotic("kwin-effect-rounded-corners-git", "0.11.0.r16.gf6a0864-1.1", "ed2a83cc6cb703610ca8380536a5513e2cd64d63c19815920f6556e9916af464",
    needs = ["kwin"],
    description = "Rounds the corners of your windows (wayland)")
chaotic("kwin-effects-better-blur-dx", "2.6.0-3.2", "f9bd19427072b92e839160842da1a14a4afb28719c76289179cff2c5e5cc9adf",
    needs = ["kio", "knotifications", "kcrash", "kglobalaccel", "kcmutils", "libepoxy", "kwin"],
    description = "KWin Better Blur DX effect fork with window class force blur feature (Wayland)")
chaotic("kwin-effects-glass-git", "r700.a589608-1.2", "eefabca3946d0a77251a9bcb3882f1c54f572acc1b24d7e1aed9a2442fea95d9",
    needs = ["kio", "knotifications", "kcrash", "kglobalaccel", "kcmutils", "libepoxy", "kwin"],
    description = "Fork of Plasma 6 blur effect with force blur, rounded corners, refraction (Wayland 6.6+)")
chaotic("kwin-effects-kinetic", "2.0-1.37", "536bc57a8b4d3f2e81f8a456bac1a63ac2e1ab59d2477bc2d137886f3936de73", arch = "any",
    needs = ["kwin"],
    description = "KWin effects optimized for a smooth and snappy KDE Plasma experience.")
chaotic("kwin-polonium", "1.2.1-2", "6ffcb863a25c5a9ead7bb208816eee876b7ed811622fb4a5a73683cf7b6d8539",
    needs = ["kwin"],
    description = "A tiling window manager for KWin")
chaotic("kwin-scripts-karousel-git", "0.19.r1.gbc80cfb-1", "4bc12048dba7609e9285af0e68f5941a26818bb2b85a0ee8e51e1fb9e3d9882a", arch = "any",
    needs = ["qt6-declarative", "knotifications"],
    description = "KWin tiling script with scrolling")
chaotic("kwin-scripts-krohnkite-git", "0.9.11.1.r14.gc0aeff2-1", "5825a939ba972ae41e35f67cc3ead4e8fd9804e8443fd2161180928055911152", arch = "any",
    needs = ["kwin"],
    description = "A dynamic tiling extension for KWin")
chaotic("kwin-scripts-truely-maximized", "1.1.0-1.36", "b16f9b14a79b64ebfeb4e68858787de6e7c5c1e06a31812b59ab07ded4f97696", arch = "any",
    needs = ["kwin"],
    description = "A Kwin script that truely maximizes your screen space by hiding the title bars of your windows when they are maximized.")
chaotic("la-capitaine-icon-theme", "0.6.2-1.2", "c6a183a37bee6cb43ccc78bd1bf4b067e2d207484537c2b1da28d20e7b46a3dc", arch = "any",
    description = "La Capitaine is an icon pack — designed to integrate with most desktop environments.")
chaotic("labwc-git", "0.20.3.r30.g873a614c-1", "a4ab96cc189caef93a5abdbf1b72c4a810e7d0fc2d37bc258e5cfb9cb52287b1",
    needs = ["libpng", "librsvg", "libsfdo", "pango", "seatd", "gnu-free-fonts", "wlroots0.20", "wayland"],
    description = "stacking wayland compositor with look and feel from openbox (git version)")
chaotic("lacuna-webpki", "2.17.0-1", "39d424be50580875dd2c3eef48bca2e080e53da19224512bed679042a7a6121f",
    needs = ["xdg-utils", "icu"],
    description = "The Lacuna WebPKI native application. An easy solution for using digital certificates in Web applications.")
chaotic("ladybird-git", "r102282.8351f9c8ce2-1", "c4214f77ca36dda9469165546bf4489b741341ac5c92ec255910d4e243dc6683",
    needs = ["curl", "fast_float", "ffmpeg", "harfbuzz", "icu", "libavif", "libedit", "libglvnd", "libjpeg-turbo", "libtiff", "libtommath", "libwebp", "qt6-base", "qt6-multimedia", "qt6-tools", "qt6-positioning", "qt6-wayland", "sdl3", "simdjson", "simdutf", "sqlite", "ttf-liberation", "wayland", "woff2", "mimalloc", "xcb-util-wm", "angle", "cpptrace", "fmt"],
    description = "Independent web browser in pre-alpha state")
chaotic("lanshare", "1.2.1-8.1", "e5a66d86506ae08a9bc0f5ec5416aaad0394d4b6aebde489a6ab813e4d0ea2ff",
    needs = ["qt5-base"],
    description = "LAN Share is a cross platform local area network file transfer application, built using Qt GUI framework.")
chaotic("lantern-bin", "11.0.1-1", "e6ab9386f9b7a1c6a1d4d263a62e8847eddaa8059559c93e5a2a4bd98ab0623c",
    needs = ["at-spi2-core", "cairo", "fontconfig", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "harfbuzz", "hicolor-icon-theme", "libepoxy", "libgcc", "libsecret", "libsoup3", "libstdc++", "pango", "wayland", "webkit2gtk-4.1", "zlib"],
    description = "Open-source VPN for speed, privacy, and censorship circumvention")
chaotic("lapce-git", "0.4.6.r42.g0a4078d-1", "043368eee00e16833b39597b8effa6730101ef95ed6986a6190b654633194fc5",
    needs = ["expat", "fontconfig", "freetype2", "gcc-libs", "gtk3", "libxcb", "libxkbcommon", "libxkbcommon-x11"],
    description = "Lightning-fast and Powerful Code Editor (Git version)")
chaotic("latte-dock-ng", "1.5.12-1", "066d06b3ac4046c1be43b76133722e6b52bea972b14cd909efa47e2ff6bec173",
    needs = ["karchive", "kconfig", "kcoreaddons", "kcrash", "kdbusaddons", "kdeclarative", "kglobalaccel", "kguiaddons", "kiconthemes", "ki18n", "kio", "kitemmodels", "knewstuff", "knotifications", "kpackage", "ksvg", "kwayland", "kwindowsystem", "kxmlgui", "layer-shell-qt", "libplasma", "plasma-activities", "plasma-activities-stats", "plasma-wayland-protocols", "plasma-workspace", "qt6-base", "qt6-declarative", "qt6-wayland", "wayland"],
    description = "Latte is a dock based on plasma frameworks that provides an elegant and intuitive experience for your tasks and plasmoids")
chaotic("latte-dock-ng-git", "1.5.11.r2.gb5ddedf-1", "a57af8831f140a67325e7e594d458000b803792f4cd0cef951df297eb77aa3e8",
    needs = ["karchive", "kconfig", "kcoreaddons", "kcrash", "kdbusaddons", "kdeclarative", "kglobalaccel", "kguiaddons", "kiconthemes", "ki18n", "kio", "kitemmodels", "knewstuff", "knotifications", "kpackage", "ksvg", "kwayland", "kwindowsystem", "kxmlgui", "layer-shell-qt", "libplasma", "plasma-activities", "plasma-activities-stats", "plasma-wayland-protocols", "plasma-workspace", "qt6-base", "qt6-declarative", "qt6-wayland", "wayland"],
    description = "Latte is a dock based on plasma frameworks that provides an elegant and intuitive experience for your tasks and plasmoids")
chaotic("launcher-curseforge-bin", "2.1.2-1", "adf03328ad92d26dbddf9ca0d51263c41514844fdb57c17fa6ccc899b576234f",
    description = "Integrates the Curseforge Modpack installation button to any MultiMC based launcher")
chaotic("layan-gtk-theme-git", "2023052345g745bf9a-1", "740cdb6892c451067a6fa08459a01e1cd25c30cb943d51f87006aa22dfef71d0", arch = "any",
    description = "An Flat Gtk+ theme based on Material Design")
chaotic("lazpaint-git", "7.3.r36.g4037635-1", "1d16f4878a79cc2fbfd69403e7149324d50e37f33ba497f2b9ddf051e7202cc5",
    needs = ["qt6pas", "python"],
    description = "Image editor written in Free Pascal with Lazarus (Qt6)")
chaotic("lazyjournal", "0.8.9-1", "2f78709786b800e74b49ec3df014f90c0fb56a7c2dd0c82ea3ae8bb5ca358759",
    description = "TUI for journalctl, file system logs, as well Docker and Podman containers for quick viewing and filtering with fuzzy find and regex support")
chaotic("lbreakouthd", "1.2.4-1", "8380cff7f0c7dde6cdf27524cca2da3ed7ddb0bd22cb52c1183eb0f02f058b1c",
    needs = ["glibc", "libgcc", "libstdc++", "sdl2-compat", "sdl2_ttf", "sdl2_image", "sdl2_mixer", "hicolor-icon-theme"],
    description = "Scalable 16:9 remake of LBreakout2")
chaotic("lcevcdec", "4.3.2-1", "1a5c0638c62f373224e14f330f353c291269eefc013f6b21c5a6d2f6cf652a0d",
    needs = ["glibc", "libgcc", "libstdc++"],
    description = "Low Complexity Enhancement Video Codec Decoder (LCEVC_DEC)")
chaotic("lean-git", "4.38.0.rc2.r33.gb04b6905320-1", "2b0f0c8c3cc9f3cec2fe67a9359acb43ccf4ae000ddd4a8708d6a6b19e6e90e7",
    needs = ["glibc", "gmp", "cadical"],
    description = "An interactive theorem prover")
chaotic("leftwm-git", "0.5.5.r4.gd652e2f4-1", "4f56b11c098d83f5c9e4c7e33b1a6188ad2153b7dd31af66a1824b4672877096",
    needs = ["gcc-libs", "systemd-compat"],
    description = "A tiling window manager for the adventurer (systemd init)")
chaotic("leftwm-nonsystemd", "0.5.5-3", "b4767bdf41dbaa0f0bfa7b62712b4637af680d928ea36a38e6294ccb2303b470",
    needs = ["gcc-libs"],
    description = "A tiling window manager for the adventurer (non-systemd init)")
chaotic("leftwm-nonsystemd-git", "0.5.5.r4.gd652e2f4-1", "ed04f92a42034dbe6225a234f5fbfcfef86a65070e41974bd372af24a00890eb",
    needs = ["gcc-libs"],
    description = "A tiling window manager for the adventurer (non-systemd init)")
chaotic("leftwm-theme-git", "1:r107.5035695-1", "4e9071f4f7e9777a5321d4a6ec5e626645461b373f712f206965b19e365ea29f",
    needs = ["leftwm", "openssl", "gcc-libs", "zlib"],
    description = "Theme manager for LeftWM")
chaotic("legcord", "1.3.1-1", "6b22727ce0b73386ce76b482551fe6b2d4f1891ebd247dbabcb607cc73849eb0", arch = "any",
    needs = ["electron44"],
    description = "Discord client with builtin client mod and theme support")
chaotic("legendary-rare", "1.12.0-2", "b474fac3e23471627925eeb18363403f916d300aac9983beb4dd08b0aa4558fa", arch = "any",
    needs = ["python-filelock", "python-requests", "python-requests-futures"],
    description = "A free and open-source replacement for the Epic Games Launcher (Rare fork)")
chaotic("lemminx", "0.40.1-1", "a2ce823f7e0953f6e61cc75c5eb4106fe6c80dc39ca6c7f0db4ee193952708c3", arch = "any",
    needs = ["jdk-openjdk"],
    description = "Eclipse XML language server")
chaotic("lemonade-git", "1.1.2.r0.gfb41f18-2.2", "694b5ba9cfdd1bf4501bf3d8baf39e398a7677b92294f87cacc1be26a6f95a91",
    description = "A remote utility tool (copy, paste and open browser) over TCP.")
chaotic("lemurs-git", "0.4.0.r20.g966a061-1", "639ea674c4058ed9fa76bcc589d14d132fd4eaa823bc90d8b822a6575b49f2fa",
    needs = ["pam", "systemd-compat"],
    description = "A customizable TUI display/login manager written in Rust")
chaotic("lenovolegionlinux-dkms-git", "0.1.11.r14.geaf8aae-1", "9100f579317f105de1a8fca0ef7e75b2941241276e65731121ffcd76800061ff", arch = "any",
    needs = ["bash", "dkms"],
    description = "Kernel module for Lenovo Legion laptops to control fan, power, and other hardware")
chaotic("lenovolegionlinux-git", "0.1.11.r14.geaf8aae-1", "66a840fb0a6fd5ab05db89a983622c28b0979db57fbe51f418894b975c78525a",
    needs = ["libinih", "python", "python-argcomplete", "python-yaml", "python-pyqt6", "python-pillow", "python-darkdetect"],
    description = "Tools for Lenovo Legion laptops to control fan, power, and other hardware")
chaotic("lensfun-git", "0.3.4.r3432.gf6becae-1", "e508b9f86ed80d634ded965552916d4a8d56ef567fe6c6066ae1b2f44c59b329",
    needs = ["glib2", "libpng"],
    description = "Database of photographic lenses and associated library")
chaotic("level-zero-headers-legacy", "1.17.44-1", "7460bdb20f7c1ff75ea8da48c8cadae0c5e2cfc9d969becf7fefc48a72fbf1d9", arch = "any",
    description = "API for accessing low level interfaces in oneAPI platform devices (legacy platforms; headers)")
chaotic("level-zero-loader-legacy", "1.17.44-1", "5984d1076aba35995df4deb6b6dcaad9e619d255fda2355b2e1a022ba9920d0b",
    needs = ["gcc-libs", "glibc"],
    description = "API for accessing low level interfaces in oneAPI platform devices (legacy platforms; loader)")
chaotic("lf-git", "42.r43.g8b878029-1", "7bf610cbe61f14741f0ed9acf960b7002034677f57d43373502f0e8837df4778",
    needs = ["glibc"],
    description = "lf is a terminal file manager written in Go")
chaotic("lib32-glibc-eac", "2.44+r95+ga19add984c22-1", "9f4f9bad5a421bf2a0542d48c8610beaa697f7cccf302b95a11a87f487c5764d",
    needs = ["glibc"],
    description = "GNU C Library with DT_HASH enabled (32-bit)")
chaotic("lib32-gperftools", "2.18.1-1", "3f96a7c45f7a8ce480246ca7c04966df5bd1124c53e2e57146dfe830f18e2a32",
    needs = ["gperftools", "lib32-libunwind"],
    description = "Fast, multi-threaded malloc and nifty performance analysis tools (32-bit)")
chaotic("lib32-libexif", "0.6.25-1", "30a679cb309f7a63779fcfb2eace36e10a4033d3bc14e7572f553f80befbeec8",
    needs = ["libexif", "lib32-glibc"],
    description = "A library to parse an EXIF file and read the data from those tags (32-bit)")
chaotic("lib32-lzo", "2.10-2.1", "dc028aa2da9f128de039b7b780a8e487afdd5d8665d342b8025c23ec92a7a0e2",
    needs = ["lib32-glibc", "lzo"],
    description = "Portable lossless data compression library (32 bit)")
chaotic("lib32-mesa-tkg-git", "27.0.0_devel.236798.286939ec6c4-1", "8d35ee027f31a0ab261e8b18d742c682663036a73ea78823137c72e38d904466",
    needs = ["lib32-libdrm", "lib32-libxxf86vm", "lib32-libxdamage", "lib32-libxshmfence", "lib32-lm_sensors", "lib32-libelf", "lib32-wayland", "lib32-libglvnd", "lib32-libx11", "mesa", "lib32-llvm-libs", "lib32-spirv-tools"],
    description = "an open-source implementation of the OpenGL specification, git version")
chaotic("lib32-nss-mdns", "0.15.1-1.1", "82ff7a35a3f6b4fbf3e99075bc7c9e3c10ee04c56c4cc339d2782821c875274d",
    needs = ["lib32-glibc"],
    description = "glibc plugin providing host name resolution via mDNS")
chaotic("lib32-nvidia-470xx-utils", "470.256.02-1.1", "a2aaca4ea65588ad3f76e1e69f410627b384d9dbac3e7a48a27e0a2346976c1a",
    needs = ["lib32-zlib", "lib32-gcc-libs", "lib32-libglvnd", "nvidia-470xx-utils"],
    description = "NVIDIA drivers utilities (32-bit)")
chaotic("lib32-obs-vkcapture-git", "1.5.6.r2.g8a2c432-1", "2906c2d8742810a6662978c25a953d6000d6b37b75396d6264188ea3af8a75c2",
    needs = ["lib32-vulkan-icd-loader", "lib32-libglvnd"],
    description = "OBS Linux Vulkan/OpenGL game capture (32-bit)")
chaotic("lib32-opencl-nvidia-470xx", "470.256.02-1.1", "0896f1a03fdc6701704300fc855396d1d1f099fbeac5468d89c055bf4f613d87",
    needs = ["lib32-zlib", "lib32-gcc-libs"],
    description = "OpenCL implemention for NVIDIA (32-bit)")
chaotic("lib32-primus-vk-git", "1.6.4.r0.g7076c2e-1", "e26579deedd7bb6ce4cd08aed9319af910594e57cbbaa3087b13c5e97f48a9cc",
    needs = ["lib32-nvidia-utils", "bumblebee", "primus-vk-git", "lib32-vulkan-icd-loader", "lib32-primus"],
    description = "Primus-Vk Nvidia Vulkan offloading for Bumblebee, 32bit libs")
chaotic("lib32-unixodbc", "2.3.14-1", "341bd8917c8be71e3b04b30ed3f6733227588b2e84552c49a7313e260ad89297",
    needs = ["lib32-libltdl", "unixodbc"],
    description = "ODBC is an open specification for providing application developers with a predictable API with which to access Data Sources")
chaotic("lib32-vkbasalt", "0.3.2.10-1.1", "c5a99c1845bef69fa992dc19eb6a0900b0e994bb7c45aca9144bef363d61cf6b",
    needs = ["lib32-glibc", "lib32-gcc-libs", "lib32-libx11", "vkbasalt"],
    description = "A Vulkan post-processing layer. Some of the effects are CAS, FXAA, SMAA, deband.")
chaotic("lib32-vulkan-nouveau-git", "26.3.2.r5828.g2cb8e8d-1", "d35bc18a8e080919f8ba0f305874fb2e4827e368bbc9caf1e8dd5200a183e7f3",
    needs = ["lib32-libdrm", "lib32-libelf", "lib32-libxcb", "lib32-libxshmfence", "lib32-libx11", "lib32-spirv-tools", "lib32-systemd", "lib32-vulkan-icd-loader", "lib32-wayland", "lib32-zlib", "lib32-zstd"],
    description = "Nouveau Vulkan (NVK) Mesa driver with some additions (32-bit Git version)")
chaotic("lib32-wivrn-server", "26.11-1", "b923b0f1cba62723c7291e719568e6057d81cf989f778786dc538737e6a29ed2",
    needs = ["lib32-gcc-libs", "lib32-glibc", "lib32-libglvnd", "lib32-vulkan-icd-loader", "wivrn-server"],
    description = "A wireless Monado-based OpenXR runtime for standalone headsets.")
chaotic("lib32-xrizer", "0.6-1", "89932a259e0facdc73256077f6cec02f8b38d3e6560a66f2303f925fe8f22665",
    needs = ["xrizer-common", "lib32-glibc", "lib32-gcc-libs"],
    description = "Reimplementation of OpenVR, translating calls to OpenXR (32-bit)")
chaotic("lib32-xrizer-git", "0.6.r10.gd01051e-1", "4aed5fee3eacd36f63d2d2b749e948901e8fe24531e8af178a07e3359dc9b0b9",
    needs = ["xrizer-common-git", "lib32-glibc", "lib32-gcc-libs"],
    description = "Reimplementation of OpenVR, translating calls to OpenXR (32-bit)")
chaotic("libadwaita-without-adwaita", "1.10.0-1", "fafe0f8aa9ba805aad2a15fb1656dedf742b70abec2ac66803d80ae9205fa947",
    needs = ["ministream", "fribidi", "glib2", "glibc", "graphene", "gtk4", "pango"],
    description = "Building blocks for modern adaptive GNOME applications - patched to respect system theme")
chaotic("libadwaita-without-adwaita-git", "1.11.r45.g494d9fc-1", "1483d85767e14eb88d8df15dd6e1c8cd32735b2269f6429012e1988647261d72",
    needs = ["fribidi", "glib2", "graphene", "gtk4-git", "pango"],
    description = "Building blocks for modern adaptive GNOME applications - patched to respect system theme")
chaotic("libajantv2", "1:18.0.0-1", "e271ab982850ef5dab56235ef4b023129e56e81aca769e761e7b6eaa8a44886f",
    needs = ["glibc", "libgcc", "libstdc++", "systemd-libs"],
    description = "Open-source SDK for discovering, interrogating and controlling NTV2 professional video I/O devices from AJA Video Systems, Inc")
chaotic("libaribcaption", "1.1.2-1.1", "1d512bced818493e18f7572dbcb6f320c2dd0d47e694db9633096d4bbe335c75",
    needs = ["glibc", "fontconfig", "freetype2", "libgcc", "libstdc++"],
    description = "Caption decoder/renderer library for handling ARIB STD-B24 based TV broadcast captions")
chaotic("libastal-4-git", "r1026.c1d0713-1", "fac0954f004ba80aa8599979484d77178c8cfa5633ebd3539240d17eb95c556f",
    needs = ["glib2", "glibc", "gtk4", "gtk4-layer-shell", "gdk-pixbuf2", "wayland", "libastal-io-git"],
    description = "Building blocks for building desktop shells using gtk4.")
chaotic("libastal-apps-git", "r1026.c1d0713-1", "2b7f6136ed63472cd77a5086bafa4a3b9e9dcfcfc0c14fdfe3aef1649e9e3c36",
    needs = ["glib2", "glibc", "json-glib"],
    description = "Library and cli tool for querying applications.")
chaotic("libastal-auth-git", "r1026.c1d0713-1", "e981c943438e0bd703e49c62fcce063473f24ab7b4ad3e564ad6b68e74f577c0",
    needs = ["glib2", "glibc", "pam"],
    description = "Authentication library intended for use with the libastal suite.")
chaotic("libastal-battery-git", "r1026.c1d0713-1", "214ea2c4f2d73812dd5066e836aeec432a024f87fb7bdfbaa5540117457a2912",
    needs = ["glib2", "glibc", "json-glib"],
    description = "DBus proxy library for upower daemon")
chaotic("libastal-bluetooth-git", "r1026.c1d0713-1", "b1af81e1a562f9e78d881cceb55145819b646039e7900acff857328eee57015f",
    needs = ["glib2", "glibc"],
    description = "library to control bluez over dbus")
chaotic("libastal-brightness-git", "r1026.c1d0713-1", "2e4d2f77bd2f4b124f6907d9b11686406b076d21eb553964cc6484f5a4e45992",
    needs = ["glib2", "glibc", "json-glib", "quarrel-git"],
    description = "Library and cli tool for controlling display brightness")
chaotic("libastal-cava-git", "r1026.c1d0713-1", "ae4f3cdf86c1f3f2437cd33552f3114abbd21f57f2dc3f3eb042e080c1d0f0e4",
    needs = ["glib2", "glibc", "libcava"],
    description = "Audio visaulization library using cava.")
chaotic("libastal-git", "r1026.c1d0713-1", "afbbee4a4c64c1c7ad9a77904700cb5b38dba54fe1d185529a0024c77bac04f4",
    needs = ["glib2", "glibc", "gtk3", "gtk-layer-shell", "gdk-pixbuf2", "wayland", "libastal-io-git"],
    description = "Building blocks for building desktop shells.")
chaotic("libastal-gjs-git", "r986.cbcd9f4-1", "32b15b680e2c968791d3f4c733edcb728184f40ecb29b1aca71ef19691ac42d0",
    needs = ["gjs", "libastal-git", "libastal-io-git"],
    description = "gjs bindings for libstal.")
chaotic("libastal-greetd-git", "r1026.c1d0713-1", "40aaaee0ae5660acd447df26a6f28ee7216e8ebaca5d4a6ffc7ff3a10db0fff8",
    needs = ["glib2", "glibc", "json-glib", "quarrel-git"],
    description = "IPC client for greetd")
chaotic("libastal-hyprland-git", "r1026.c1d0713-1", "f702d63aced2e1a933bc99c6dc6cf550c3bb39d876be24930f47d8b5f2a95112",
    needs = ["glib2", "glibc", "json-glib"],
    description = "Library and cli tool for Hyprland IPC sockets")
chaotic("libastal-idle-notify-git", "r1026.c1d0713-1", "ce50d51e03289fea3355952a9a20b627b8bb3daadf1b05e1dce6c80e9087eada",
    needs = ["glib2", "glibc", "libastal-wl-git", "wayland"],
    description = "Library implementing the ext-idle-notify wayland protocol")
chaotic("libastal-io-git", "r1026.c1d0713-1", "aeadbd22b1de22704f0bd7bf76ee366cb55b56257442781f773210917e072fc1",
    needs = ["glib2", "glibc"],
    description = "IO library for libastal")
chaotic("libastal-meta", "1-9", "c24a79d8039ba6782493d97bc34b8e5233196549198609428ada769d654a6dc8", arch = "any",
    needs = ["libastal-git", "libastal-4-git", "libastal-apps-git", "libastal-auth-git", "libastal-battery-git", "libastal-bluetooth-git", "libastal-brightness-git", "libastal-cava-git", "libastal-greetd-git", "libastal-hyprland-git", "libastal-idle-notify-git", "libastal-io-git", "libastal-mpris-git", "libastal-network-git", "libastal-notifd-git", "libastal-powerprofiles-git", "libastal-river-git", "libastal-tray-git", "libastal-wireplumber-git", "libastal-wl-git", "libastal-workspace-git"],
    description = "libastal meta package, including all libastal services")
chaotic("libastal-mpris-git", "r1026.c1d0713-1", "cc05eb07efafbef2fc7852c049b0fb0888cbefb40dfaae9c1c26b28058ce2cf4",
    needs = ["gdk-pixbuf2", "glib2", "glibc", "json-glib", "libsoup3", "quarrel-git"],
    description = "Library and cli tool for controlling media players")
chaotic("libastal-network-git", "r1026.c1d0713-1", "791269cb819d63396d8c25d762fbb059dcd7d60df7e12a2e9ae9735d4db21098",
    needs = ["glib2", "glibc", "libnm"],
    description = "NetworkManager wrapper library.")
chaotic("libastal-niri-git", "r922.a564eaf-1", "dcc91133b65fb2b266e9fa9185db0889e886328bfc08e30f6e8604447fd40332",
    needs = ["glib2", "glibc", "json-glib"],
    description = "Library and cli tool for Niri IPC sockets")
chaotic("libastal-notifd-git", "r1026.c1d0713-1", "f05071eabc5c66caa8fc9595e46fc3cca98b33ceb66b91ad66599e56d84b4376",
    needs = ["glib2", "glibc", "json-glib", "gdk-pixbuf2", "quarrel-git"],
    description = "A notification daemon library and cli tool")
chaotic("libastal-powerprofiles-git", "r1026.c1d0713-1", "d239e623f052437ae795ba47289114265734d243bdd6737bb99fb83e8468915f",
    needs = ["glib2", "glibc", "json-glib"],
    description = "Library and cli to control upowerd powerprofiles")
chaotic("libastal-river-git", "r1026.c1d0713-1", "28eef94f0b1834aa2c737fa0aee5d72b0125b28345de77d644bfbdaa6bb33a19",
    needs = ["glib2", "glibc", "wayland", "libastal-wl-git"],
    description = "a library and cli tool for getting status information of the river wayland compositor.")
chaotic("libastal-tray-git", "r1026.c1d0713-1", "8d0162d4ec67dd6be9b0a05461bdfa8958dae704f165434555b244a2cfc2f00b",
    needs = ["glib2", "glibc", "json-glib", "gtk3", "gdk-pixbuf2", "appmenu-glib-translator-git"],
    description = "Library and cli tool for managing the systemtray.")
chaotic("libastal-wireplumber-git", "r1026.c1d0713-1", "a177d9ceacaa4fd10bbbae8516a8e228d79f39381e1c6297388084b854b68ac0",
    needs = ["glib2", "glibc", "libwireplumber"],
    description = "A library for audio control using wireplumber")
chaotic("libastal-wl-git", "r1026.c1d0713-1", "ac48a46f54233aafee5647fd731aec9c54fa26cd28b1439d0536d461163bbd76",
    needs = ["glib2", "glibc", "wayland", "wayland-protocols"],
    description = "Provides a central lib to manage wayland objects for other astal libs")
chaotic("libastal-workspace-git", "r1026.c1d0713-1", "c754b385097004ccd2fda802c46ffd8b8cbee5a2f444af1639e8f2c599b74bec",
    needs = ["glib2", "glibc", "json-glib", "libastal-wl-git", "quarrel-git", "wayland"],
    description = "Library implementing the ext-workspace wayland protocol")
chaotic("libation", "14.3.2-1", "214f16ba0621e26a6746f523ad01c6649f4546d5dc94229f6a4d376ccae415a5",
    needs = ["bash", "dotnet-runtime", "fontconfig", "glibc", "hicolor-icon-theme", "libgcc", "libstdc++"],
    description = "A free, open-source application for downloading and managing your Audible audiobooks")
chaotic("libcava", "1.0.0-1.1", "1193ad3ca03f48af94728aca24fc01f643b8fe385e7b418a52ddece9b880fc88",
    needs = ["fftw", "ncurses", "alsa-lib", "iniparser", "libglvnd", "sdl2-compat", "portaudio", "sndio", "libpulse", "libpipewire"],
    description = "Fork to provide cava as a shared library, e.g. used by waybar. Cava is not provided as executable.")
chaotic("libcmrt", "1.0.6-3.2", "699dbd8401e08ef27c30e5784c48249ef4700da064bd2c21df66ba5e6a684b25",
    needs = ["libva"],
    description = "Intel C for Media RunTime GPU kernel manager")
chaotic("libcotp", "4.2.1-1", "272e28128fac204c393ef8e6866ea2e1074b5851fdb3c39a87e3ce1630db395d",
    needs = ["libgcrypt"],
    description = "C library that generates TOTP and HOTP")
chaotic("libcprime", "5.0.0-2", "7309eb1c01abb710d2e8147aa8a601c8b284f88220c35303af9698cfcfeaaf9a",
    needs = ["qt6-base"],
    description = "A library for bookmarking, saving recent activites, managing settings of C-Suite")
chaotic("libdigidocpp", "4.6.0.0.r39.g7ee5133-1", "fbe3930686c7a110f67b013a017b80c7a974c494a6767b53803586ad301db731",
    needs = ["minizip", "zlib", "openssl", "libxml2", "libxslt", "xmlsec"],
    description = "Library for creating, signing and verification of digitally signed documents, according to XAdES and XML-DSIG standards")
chaotic("libeb", "4.4.3-12", "50be2820924cfc6545fa8e3643bc8ea9be9ac2a172da4484b50fbae469ae93ff",
    needs = ["perl", "zlib"],
    description = "C library for accessing CD-ROM books. Supports EB, EBG, EBXA, EBXA-C, S-EBXA and EPWING formats.")
chaotic("libestr", "0.1.11-1.1", "a55af50c61f39a57f3eba9b286036c65afb6b66747ade9a4006b2121eb5e3564",
    description = "essentials for string handling (and a bit more)")
chaotic("libfastjson", "1.2304.0-1.1", "9f7c3f817a0a78eb9376e5c8e52992e1c6cb8d14b4bbe6cf46b011606dc14c56",
    description = "A performance-focused json library for C")
chaotic("libffi7", "3.3-3.1", "eddc58ddce9aa052ea38c78d6d139f0ba4989fd332425893085c38f1beb5b5cc",
    needs = ["glibc"],
    description = "Portable foreign function interface library (ABI version 7)")
chaotic("libfprint-git", "1.94.100.r14.ge7d5dff-1", "1a0717e29382728f7458f17acaa5974073182111009cc7158eec70a520263b86",
    needs = ["libgudev", "libgusb", "nss", "pixman"],
    description = "Library for fingerprint readers")
chaotic("libgdm-prime", "49.0.1-1.1", "6afe6141a8bcb0121a059e5443cd7e5be1ebf1d76d6efab66dd67d1b5ab4268f",
    needs = ["dconf", "gcc-libs", "glib2", "glibc", "systemd-libs"],
    description = "Display manager and login screen - patched with Prime support for Optimus laptops - support library")
chaotic("libggml-git", "1.3.0.r0.g1b7fc2e-1", "b5ef7beaad92c458ddcb082f26c6d050afc07e9f110d9e1a31677f02809d36f4",
    needs = ["openblas", "vulkan-icd-loader", "vulkan-intel"],
    description = "Tensor library for machine learning with OpenBLAS + Vulkan optimizations")
chaotic("libimobiledevice-git", "1:1.4.0.r43.g77deac0-1", "d8b2bf5dff03ab4bf7a09a653c6e01e4c328debe949035db02479e873b7cebc0",
    needs = ["glibc", "libplist-git", "libtatsu-git", "libusbmuxd-git", "libimobiledevice-glue-git", "openssl"],
    description = "Library that talks the protocols to support iPhone and iPod Touch devices on Linux")
chaotic("libimobiledevice-glue-git", "r119.864943c-1", "350b3c04a9d57b8e4dd004b4eca513e442db194ad14ccc17e67ec98ec68c1702",
    needs = ["libplist"],
    description = "Library with common code used by the libraries and tools around the libimobiledevice project")
chaotic("libinput-gestures", "2.81-1.1", "3387700f7e983bc9a508aa20c024bb702f2751a705738552bb136aa06d793617", arch = "any",
    needs = ["libinput-tools", "python", "python-dbus", "python-gobject"],
    description = "Actions gestures on your touchpad using libinput")
chaotic("libinput-gestures-git", "2.81.r5.g87e81bb-1", "ec37d71d70f137751cbbee560bc8e95177b9cfbfbb655c676df29af42bf60b70", arch = "any",
    needs = ["libinput-tools", "python", "python-dbus", "python-gobject"],
    description = "Actions gestures on your touchpad using libinput")
chaotic("libinput-gestures-qt", "0.4-2.1", "ccdacdc908202117489b227f04a1481995116c119221907138fb0d4df14b7a68", arch = "any",
    needs = ["libinput-gestures", "python-pyqt6", "qt6-tools"],
    description = "Qt-based GUI for libinput-gestures")
chaotic("libjpeg6-turbo", "1.5.3-3", "5b458b7ee971875d4947ceb240c74ad734d7a5f83b8c0c892a2e2532065abc34",
    needs = ["glibc"],
    description = "libjpeg derivative with accelerated baseline JPEG compression and decompression")
chaotic("libklvanc", "1.6.0-1.1", "e92ada75e80852ee4ab7cc2204741cda0b4240ad4a785daa79cf2ba16d324049",
    needs = ["glibc"],
    description = "Library for parsing/generation of Vertical Ancillary Data (VANC)")
chaotic("libliftoff-git", "0.5.0.r14.gc4226a7-1", "bd5f5e782eb08852d5a1cb9610ad4aae7307a5286b30229f8e09c0e7045ad57e",
    needs = ["libdrm", "glibc"],
    description = "Lightweight KMS plane library (git development version)")
chaotic("liblogging", "1.0.8-1", "e144d4716555c386b8b7250c2a41c51798a95d61155e6571c58f84cc466debe8",
    needs = ["systemd-compat"],
    description = "easy to use, portable, open source library for system logging")
chaotic("libmgba-git", "0.11.r1497.gd1ffd58-1", "630652dcfb4232ea7d210806f0c371b863603dd1d55a7050c81ee5c8ad2c7ddd",
    needs = ["ffmpeg", "glibc", "json-c", "libedit", "libelf", "libepoxy", "libpng", "libzip", "lua", "sqlite", "zlib"],
    description = "Shared library of mGBA")
chaotic("libmodule", "5.0.2-1", "b685f65d1066b8eba1d6dc0701d1265b33b34aac414095b6d903caf7f44e15d7",
    needs = ["glibc"],
    description = "C linux library to build simple and modular projects")
chaotic("libmongocrypt", "1.20.4-1.1", "5bd02a91346d72eb3bed4191d34dcf185f2b49393c1fb42580f165c049d03604",
    description = "C library for client side and queryable encryption in MongoDB")
chaotic("libmysqlclient", "26.10.0.1-2", "e0c7bb3968c613685c36f5983c44d5644e9fb60f19b203917a8d2f22b59ef7f6",
    needs = ["libsasl", "zlib", "zstd"],
    description = "MySQL client libraries")
chaotic("libnm-iwd", "1.58.1-1", "c4b85142e596e8a449b316dda3311494274bb08a451f4dbc3c39fa3a3249f629",
    needs = ["glib2", "glibc", "libgcc", "nspr", "nss", "systemd-libs", "util-linux-libs"],
    description = "NetworkManager client library with iwd backend")
chaotic("libopenglrecorder", "0.1.0-2.1", "841d59ebcdd49243218178c1ca23452bfebfc9de45b7d4be4e184b75dd59b46f",
    needs = ["libjpeg-turbo", "libpulse", "libvpx", "openh264"],
    description = "A library allowing optional async readback OpenGL frame buffer with optional audio recording")
chaotic("libopensles-standalone-git", "r283.c698262-1", "d9aa8e84eab98ad16466f3ed85640fe1af5059904191989504c1588a8675dd63",
    needs = ["glibc", "libsndfile", "sdl2-compat"],
    description = "A lightly patched version of Google's libOpenSLES implementation")
chaotic("libpdfium-nojs", "8154.r1.0e1e2a6f7b-1", "5bcad9803199a5c900c81582aa559237059610cfc7b7047ead0ae9e510960cea",
    needs = ["freetype2", "lcms2", "libjpeg-turbo", "openjpeg2", "icu", "harfbuzz", "highway"],
    description = "Open-source PDF rendering engine.")
chaotic("libplist-git", "1:2.8.1.r17.g5f87f06-1", "eef2b2cdfa1ddf659c31125184b8549a69b042d0a74f1fc4348c6d164b691715",
    needs = ["gcc-libs", "glibc"],
    description = "A library to handle Apple Property List format whereas it's binary or XML")
chaotic("libpng-apng", "1.6.58-1", "7f2e432a556eb8d447ce5cccf354f2076f5f01da64f08fc8755bc8618193a458",
    needs = ["zlib", "bash"],
    description = "A collection of routines used to create PNG format graphics files")
chaotic("libpri", "1.6.1-3", "a7556b709ea6b44a0f044058a9b801d9010f90d96d63e073dfe9030280ec8cfb",
    needs = ["glibc"],
    description = "library that encapsulates the protocols used to communicate over ISDN Primary Rate Interfaces")
chaotic("librelp", "2.0.0-1", "59f6661d6fddca0a07dc61054bad1d5a42e80f688adf55d6ddd81fc15a14a483",
    needs = ["gnutls"],
    description = "The Reliable Event Logging Protocol")
chaotic("libreoffice-dev-bin", "26.8.3.1-1", "3cbc63b8b6f72f2f83f51702dc1614e249fe162c109a9fdd09126730c354b33b",
    needs = ["dbus", "glib2", "hicolor-icon-theme", "libxml2-legacy"],
    description = "A free and powerful office suite - development branch")
chaotic("libreoffice-extension-languagetool", "6.4-2", "1ca0338a91b0e872578dec0aa44365d024b0792cfb79fa787140d5e8c15c2c78", arch = "any",
    needs = ["libreoffice-fresh", "jdk-openjdk"],
    description = "An Open Source style and grammar checker (more than 30 languages)")
chaotic("librepcb", "2.1.1-1", "4dbd3f6cc814fe5fc4aad21a85749d4720839cc70556b94118d33aecac1b735e",
    needs = ["glu", "hicolor-icon-theme", "muparser", "opencascade", "polyclipping", "qt6-base", "qt6-svg"],
    description = "A free EDA software to develop printed circuit boards")
chaotic("librepods", "1.0.4-1.2", "3983d6c88fb830e129161b2508db562e22fbb2b5ea301cf6516509bd8955d023",
    needs = ["glibc", "hicolor-icon-theme", "libgcc", "libpulse", "libstdc++", "openssl", "qt6-base", "qt6-connectivity", "qt6-declarative"],
    description = "AirPods liberated from Apple's ecosystem")
chaotic("librespot-git", "0.8.0.r41.g15e02e8-1", "77d744d44f4de2e79fe6d3722343344cd4c2cf91d6bdd97986f7fc68cf182b76",
    needs = ["alsa-lib", "avahi", "gcc-libs", "glibc", "gst-plugins-base-libs", "gstreamer", "libpulse", "portaudio", "sdl2-compat"],
    description = "Open source client library for Spotify")
chaotic("libresprite-git", "1.3.r86.gc8009f7-1", "34b852d86e9a358c8e97cfa18ee734962ed7cb11689aff47df507fbadf229c08",
    needs = ["freetype2", "giflib", "libjpeg-turbo", "libpng", "libwebp", "libxi", "pixman", "sdl2-compat", "sdl2_image", "tinyxml2"],
    description = "Animated sprite editor and pixel art tool, based on the last GPL2 commit of Aseprite")
chaotic("libreswan", "5.4.2-1", "0af3ed098459ddb2052280f505264efe906e223227d7f9ef8d9141e3b29c5046",
    needs = ["systemd-compat", "nss", "libcap-ng", "curl", "inetutils", "audit", "nspr", "pam", "libxcrypt", "libevent"],
    description = "IPsec implementation with IKEv1 and IKEv2 keying protocols")
chaotic("libretro-citra-git", "r10190.ffd1281-1", "52eba58bc6330f8add7daba56e53f892b3a1738e48ac5849b2cadfa317d105d1",
    needs = ["crypto++", "enet", "glslang", "libretro-core-info", "openssl", "soundtouch", "zstd"],
    description = "Nintendo 3DS core")
chaotic("libretro-lrps2-git", "r21823.2736d5a-1", "8c0e6832086f15782a9dcf0175dbadad13bb93ad900759165c698c345af06927",
    needs = ["glibc", "libretro-core-info", "libstdc++"],
    description = "Sony PlayStation 2 core (hard fork of PCSX2)")
chaotic("libretro-mesen-git", "0.9.9.r346.gdb07fcf-1", "38d7138b6629183b2ff2c094d171336c02355f53b83f0e9290e3669f1b3283ab",
    needs = ["glibc", "libretro-core-info", "libgcc", "libstdc++"],
    description = "Nintendo Entertainment System core")
chaotic("libretro-mupen64plus-next-git", "r552.8623e49-1", "2ee1e3073070ce9bb85509f82188eadbd33303dd8f33702772a99c90e344035c",
    needs = ["glibc", "libretro-core-info", "libgcc", "libglvnd", "libpng", "libstdc++", "zlib"],
    description = "Nintendo 64 core")
chaotic("libretro-opera-git", "r597.ad9d717-1", "203f93b866b3a438415833e60aa9bf2459bd76c9cf0284d8b18b52219cda34a7",
    needs = ["glibc", "libretro-core-info"],
    description = "libretro implementation of 4DO/libfreedo (3DO)")
chaotic("libretro-stella2014-git", "400.7d1361e-1", "5234a73afb74a7cd1893589c1a7c30962dd9632db2a10b94d03368a630f714c2",
    needs = ["zlib", "glibc", "libretro-core-info"],
    description = "libretro implementation of Stella. (Atari 2600)")
chaotic("librewolf-extension-gnome-shell-integration", "11.1-2.2", "2d8d3295b4680279c28d47b7511eb2a3d273541d6bf8735f157cf550a17f9c85", arch = "any",
    needs = ["librewolf", "gnome-browser-connector"],
    description = "GNOME shell integration addon for Librewolf")
chaotic("libsdrplay", "3.15.2-5", "89beb1878d2b7f5ce685c916bf8cde84aaae1c743f5619f4a97f2f8146037d4a",
    needs = ["libusb"],
    description = "Modules for the SDRplay receiver")
chaotic("libsearpc", "3.3.0-5.1", "f4be0e8f7a7bbf02193ede6b1867587b3fee27c6fba871bd63dae9fe052db6af",
    needs = ["glib2", "jansson"],
    description = "A simple C language RPC framework (including both server side & client side)")
chaotic("libsigrok-git", "0.5.2.r1862.g0bc2487-2", "382b2b745069fbee603103a67bf901ae001cc8f15a06179b5f3f5039d011fe4c",
    needs = ["bluez-libs", "glibmm", "hicolor-icon-theme", "hidapi", "libftdi", "libieee1284", "libserialport", "libsigc++", "libtirpc", "libusb", "libzip", "nettle", "glib2", "libstdc++", "zlib"],
    description = "Client software that supports various hardware logic analyzers, core library")
chaotic("libsigrokdecode-git", "0.5.3.r767.g71f4514-1", "ea9b6542dcc52697bae78bda475c7c2406179132a704ce3cf90bcc34bc487fb2",
    needs = ["python", "glib2"],
    description = "Client software that supports various hardware logic analyzers, protocol decoders library (git version)")
chaotic("libspectrum", "1.6.3-1", "4e0070e2e4103efc808c7168f5ad5cf2d58ee9b26a652edcc412cc153e07cfda",
    needs = ["libgcrypt", "glib2", "audiofile"],
    description = "ZX Spectrum emulator support library.")
chaotic("libtatsu-git", "1.2.0.r0.ga4b1627-1", "4ca4e556a11d045ea20f025b4e6ebf6bcf91a3bf4bda7572ea313eaa2c14cb62",
    needs = ["glibc", "libplist-git"],
    description = "Library handling the communication with Apple's Tatsu Signing Server (TSS)")
chaotic("libtiff5", "4.4.0-2.2", "2cc8ba4839dba3f161f481b93b0e1060896006838dcfd6cc32ce9423176b1089",
    needs = ["glibc", "libjpeg-turbo", "xz", "zlib", "zstd"],
    description = "Library for manipulation of TIFF images")
chaotic("libunarr", "1.2.1-1", "90cab81771dee06168742eae4003fcc227525bb8d73366c3b4ec290bb12f6836",
    needs = ["zlib", "bzip2", "xz"],
    description = "A lightweight decompression library with support for rar, tar and zip archives.")
chaotic("libunity", "7.2.6-18.1", "2f0c326dc38dace51be8de8f10ddab4264c9a99119956aaaf8f00d2c3f435b2e",
    needs = ["dee", "gtk3", "libdbusmenu-glib"],
    description = "Library for instrumenting and integrating with all aspects of the Unity shell")
chaotic("libusbmuxd-git", "2.1.1.r12.g9e277ff-1", "565ec0a52fdbc65f7b2cb5ee4870d12e06d299a7ad752bda5f97946286c411db",
    needs = ["gcc-libs", "glibc", "libplist-git", "libimobiledevice-glue-git"],
    description = "A client library to multiplex connections from and to iOS devices")
chaotic("libuvc", "0.0.9-1", "6d416a9b4e81b03f6ead692b5120ad8898457d72e5b7a66e1965a84bcf5342c5",
    needs = ["libusb", "libjpeg-turbo"],
    description = "a cross-platform library for USB video devices")
chaotic("libva-intel-driver-hybrid", "2.4.5-1", "988242a862e121785cf970332fa8313a145d307772d436de2a5aeca8628e5615",
    needs = ["libva", "libdrm"],
    description = "VA-API implementation for Intel G45 and HD Graphics family")
chaotic("libva-nvidia-driver-git", "0.0.19.r0.gc599fb8-1", "a67e30e42f2b2a24c7cfc8317a77bad497b36bcb3893aaea4578fbe561313c7b",
    needs = ["gst-plugins-bad-libs", "libglvnd"],
    description = "VA-API implementation that uses NVDEC as a backend (git version)")
chaotic("libvibrant", "1.1.1-1.1", "e05b640bfc1e2bcd44d5f18812aff818302b9285296e5e92c80e922b0c684a60",
    needs = ["libxrandr", "libxnvctrl"],
    description = "A simple library to adjust color saturation of X11 outputs.")
chaotic("libvterm-0.1", "0.1.4-1.1", "4bb314f1183298bbb5ecbeffefe07298e6355c90308b26a35765a4fc472209b3",
    needs = ["glibc"],
    description = "An abstract C99 library which implements a VT220 or xterm-like terminal emulator")
chaotic("libwacom-surface", "2.18.0-1.3", "2ce7b7db3e9c6091b5c6e28f44894520d1cb680984b11ae3b2708852f6e626bd",
    needs = ["glib2", "libevdev", "libgudev", "glibc"],
    description = "Library to identify Wacom tablets and their features - Patched for Microsoft Surface devices")
chaotic("libxcomp", "3.5.99.27-3.9", "d103e3d54a09c5cb74aadbec9f863e666b7586539b1ffa5d762c230d98251179",
    needs = ["libjpeg-turbo", "libpng", "gcc-libs"],
    description = "NX X compression library")
chaotic("libxcvt-git", "0.1.3+8+g049b79b-1", "029711ae371d2ea0e5fc3004e54dea3ceea9e621bbec415d69471a48efd86b35",
    needs = ["glibc"],
    description = "library providing a standalone version of the X server implementation of the VESA CVT standard timing modelines generator")
chaotic("libxmlrpc", "1:1.64.04-1", "a687e3592181e9fd79eb297cedb2ddb24d8953bee9fd9ae9dc820015a7d6a26c",
    needs = ["curl", "perl", "libxml2"],
    description = "XML-RPC for C and C++")
chaotic("libxnvctrl-340xx", "340.108-2.3", "f1b233a0d8797da38d44a8752beea576a1c1db4f0ae6c265c4942ac3f1e3cd44",
    needs = ["libxext"],
    description = "NVIDIA NV-CONTROL X extension, 340xx legacy branch")
chaotic("libxnvctrl-390xx", "390.157-1.5", "571a9868b61d6a43a1ab788baad8807bf09a3dc9c9fe97dc3d890e0a938f8629",
    needs = ["libxext"],
    description = "NVIDIA NV-CONTROL X extension, 390xx legacy branch")
chaotic("libxnvctrl-470xx", "470.256.02-3.3", "c1cbbac4978f4cea627f815600c0472d80c0c64231af46ba22a86272e0af5f77",
    needs = ["libxext"],
    description = "NVIDIA NV-CONTROL X extension")
chaotic("lightcraft", "0.22.0-1", "c8dc866058b586b375ad4cb9484d45bed3be89ed66f8f5e3125ad891ac0fbce0",
    needs = ["glibc", "hicolor-icon-theme", "libgcc"],
    description = "vibe coded clean-room reimplementation of Adobe Lightroom")
chaotic("lightdm-theme-neon", "0.2.4-1.1", "841ccf7f0d540fe04eb4f573f549c2f902204f64b920e5cc6fd0ecf69a8fbdd5", arch = "any",
    description = "Modern and customizable theme for web-greeter with a nostalgic neon look")
chaotic("lightspark-git", "0.10.0.r35.g51ae44d-1", "0d520c335efd960a1fba4fe555c11c2e93a94397350f638748ac22264d3b918d",
    needs = ["boost-libs", "glew", "ffmpeg", "rtmpdump", "sdl2_mixer", "glibmm", "pango"],
    description = "Open source Flash player implementation")
chaotic("limine-dracut-support", "1.41.1-1", "3b5eba8d692994a3436afd89663ab2f05475a24b1efe00b23b8d0c94da707ac0",
    needs = ["bash", "grep", "tar", "limine", "dracut", "efibootmgr"],
    description = "Install kernels for the Limine bootloader.")
chaotic("linux-firmware-bnx2x-git", "20261210.d01aa345-1", "fb10faf14502d7109d6d9156c0a7c9454aa46e831325e7bab99be96412a6e27d", arch = "any",
    needs = ["linux-firmware-whence"],
    description = "Firmware files for Linux - bnx2x / Firmware for Broadcom NetXtreme II 10Gb ethernet adapters")
chaotic("linux-firmware-git", "20261210.d01aa345-1", "e757227c489b739bd3f4d68da73252853a47b8e37cb605879bf2cf0c1d54384b", arch = "any",
    needs = ["linux-firmware-whence"],
    description = "Firmware files for Linux")
chaotic("linux-firmware-liquidio-git", "20261210.d01aa345-1", "95d1b133b86184428b47df011b806919a1ff19d4809a957fec26966a736d9ab7", arch = "any",
    needs = ["linux-firmware-whence"],
    description = "Firmware files for Linux - liquidio / Firmware for Cavium LiquidIO server adapters")
chaotic("linux-firmware-marvell-git", "20261210.d01aa345-1", "6e6e293cfb4e8c4f5d96a48210d096e88cb27d1da42b674d92ecd96026d97bdd", arch = "any",
    needs = ["linux-firmware-whence"],
    description = "Firmware files for Linux - marvell / Firmware for Marvell devices")
chaotic("linux-firmware-mellanox-git", "20261210.d01aa345-1", "50c62f9316e2ac359aa41fe566b8444d065a2dce86543624de673862b0bf2286", arch = "any",
    needs = ["linux-firmware-whence"],
    description = "Firmware files for Linux - mellanox / Firmware for Mellanox Spectrum switches")
chaotic("linux-firmware-nfp-git", "20261210.d01aa345-1", "70d11d1c5544340d6a9fb0dfa152264ea8f4d38d010fe62782cc8199d9537e54", arch = "any",
    needs = ["linux-firmware-whence"],
    description = "Firmware files for Linux - nfp / Firmware for Netronome Flow Processors")
chaotic("linux-firmware-qcom-git", "20261210.d01aa345-1", "4fad9d4d42b9b4c0398fc49bc26ad0e94dba38753acdb1a482fac6a07c20a3fb", arch = "any",
    needs = ["linux-firmware-whence"],
    description = "Firmware files for Linux - qcom / Firmware for Qualcomm SoCs")
chaotic("linux-firmware-qlogic-git", "20261210.d01aa345-1", "963be6358da80493a8a5e5fffed22df185d5354ef314c0ddf0950f0819a54e94", arch = "any",
    needs = ["linux-firmware-whence"],
    description = "Firmware files for Linux - qlogic / Firmware for QLogic devices")
chaotic("linux-firmware-whence-git", "20261210.d01aa345-1", "8a21129043bf7169be042ccef3348426cfe82674e81e8002cb59acf001bf68fe", arch = "any",
    description = "Firmware files for Linux - contains the WHENCE license file which documents the vendor license details")
chaotic("linuxtv-dvb-apps", "1.1.1+rev1500-1.1", "f80b98ceac42e74d37ec693d5eaafbc573d0b3690df5fce650cdb719668465f1",
    needs = ["libx11", "zvbi"],
    description = "Linux DVB API applications and utilities")
chaotic("lito", "0.8.22-1", "7d9e7f7159868745b48172348116538e84816baf0fd0f09b950c0fd7c44c9dbc",
    needs = ["glibc", "libgcc", "lua", "zstd"],
    description = "Module-first C++ build tool with manifest.")
chaotic("llama-cpp-git", "b13505.r1.gbdcde33-1", "bdab34430660d24b09234b2152d2b66724e8882e334cb782464424eb98678be5",
    needs = ["ggml", "openssl"],
    description = "LLM inference in C/C++")
chaotic("llvm-mingw", "23.1.0+20260826-1.1", "953ab58239443e4e8c8a21288f7ae022b2646a477d8706f4c38d1b6c8280b75a",
    needs = ["gcc-libs", "glibc", "zlib", "libffi", "libedit", "ncurses", "libxml2", "bash"],
    description = "A self-contained LLVM/Clang/LLD based mingw-w64 toolchain targeting i686, x86-64, armv7, and aarch64")
chaotic("lmms-git", "1.2.2.r1860.gfd73d5d-1", "d3b49de0e0168224dc5fa7476b7e86beb90f1f6e24c4fc7b4a470483f7f61726",
    needs = ["fftw", "fltk", "fluidsynth", "lame", "libgig", "libsamplerate", "qt6-svg", "sdl2-compat", "sndio", "stk"],
    description = "The Linux MultiMedia Studio")
chaotic("localsend", "1.19.1-1", "b3c38391413998bf3e41039e4aefd16693f968b5849627fd32a44203d52b8ffb",
    needs = ["at-spi2-core", "cairo", "fontconfig", "gdk-pixbuf2", "glib2", "gtk3", "hicolor-icon-theme", "libayatana-appindicator", "libepoxy", "pango"],
    description = "An open source cross-platform alternative to AirDrop")
chaotic("log4cpp", "1.1.6-1.1", "97968fbc09e702ab1676d7fc21c601434dcb3ccd6c405543eae93e657033a815",
    needs = ["libnsl"],
    description = "A library of C++ classes for flexible logging to files, syslog, IDSA and other destinations")
chaotic("logiops", "0.3.5-1.6", "09491ce5cc8b258636510c1b32b06fc7d5be859bbd5b4b1f79b2bf4a76ee9544",
    needs = ["libevdev", "systemd-libs", "libconfig", "libudev", "glib2"],
    description = "An unofficial driver for Logitech HID++>2.0 mice and keyboard")
chaotic("logmein-hamachi", "2.1.0.203-1.3", "15b9399fde3f1687963e61141b956c1a373918a35e0245b7374b43c16b432f95",
    description = "A zero-configuration VPN service")
chaotic("logseq-appimage", "2.0.2-1", "dc1a53b737e7a873c6e5e22cde17272e21ff8bc632e11177f633ca9a3157c2b6",
    description = "A privacy-first, open-source platform for knowledge management and collaboration.")
chaotic("logseq-desktop", "0.10.15-2", "cec1c3633d3ff17454131b5794e78cb183b1679071861062fc7f8b3a5d7c97a7",
    needs = ["electron38-bin"],
    description = "Privacy-first, open-source platform for knowledge sharing and management")
chaotic("looking-glass-git", "B8rc1.r0.g1b485305-1", "dcf6d1dbd57c8adce01d7b1fa2b1d03a7ab2c769d9ef28fbfbfd9a265b564fd9",
    needs = ["binutils", "fontconfig", "fuse3", "glibc", "gmp", "hicolor-icon-theme", "libglvnd", "libpipewire", "libpulse", "libsamplerate", "libunwind", "libx11", "libxcursor", "libxfixes", "libxi", "libxinerama", "libxkbcommon", "libxpresent", "libxss", "nettle", "usbredir", "wayland", "zlib", "zstd", "libdecor"],
    description = "A client application for accessing the LookingGlass IVSHMEM device of a VM")
chaotic("looking-glass-host-git", "B8rc1.r0.g1b485305-1", "0dbfa228fc4c631e9491bf5f3945ea31996bb4b7a90b18cb890bb24a4f2f4cae",
    needs = ["binutils", "glib2", "glibc", "libpipewire", "libunwind", "libxcb", "zlib", "zstd"],
    description = "Linux host application for pushing frame data to the LookingGlass IVSHMEM device")
chaotic("looking-glass-module-dkms-git", "B8rc1.r0.g1b485305-1", "a084caf85fa0ab14d5d677a60e3ec68ce665c32ad350995e3d07b451305e21e5",
    needs = ["dkms"],
    description = "A kernel module that implements a basic interface to the IVSHMEM device for when using LookingGlass in VM->VM mode")
chaotic("losslesscut-bin", "3.70.2-1", "23109e0d2512944f74a11363ddfabe8a0e8457f4f5145f13d63a58686d902c6a",
    needs = ["nss", "ffmpeg", "gtk3", "libxss"],
    description = "Crossplatform GUI tool for lossless trimming/cutting of video/audio files")
chaotic("lossywav-git", "1.4.2p.r21.g5c04ba3-1.1", "135f87071ff96167ff648d4eae69e01a754732a734ea51628aed0229a884e062",
    needs = ["fftw"],
    description = "lossy audio pre-processor to improve flac encoding efficiency")
chaotic("lsfg-vk-git", "2.0.0.r20.g8619b49-1", "b68c3f6cfe092e13e7c2de37b7f13ffbad951dc159f109ea6e5c138414d143ab",
    needs = ["hicolor-icon-theme", "qt6-base", "qt6-declarative", "vulkan-icd-loader"],
    description = "Lossless Scaling Frame Generation on Linux")
chaotic("lsp-dsp-lib", "1.0.20-1.1", "70dc75f7c6ee4ec2bc147b5e1e557524f24a3a3510fd6949d0ca0e72d11b7789",
    description = "DSP library for signal processing")
chaotic("ltex-ls-bin", "16.0.0-3.1", "63885c97edbd7f85fc192d4ad159b6c668c2889b3838f4c7e2e99a546df276e7", arch = "any",
    needs = ["jdk-openjdk", "bash"],
    description = "LTeX Language Server: LSP language server for LanguageTool with support for LaTeX, Markdown, and others")
chaotic("lua-format", "1.3.6-8.2", "d4a944dde33c1ef8716c40208e1e94b1f643a376ccdcf019d180dc262e0f78d9",
    description = "LuaFormatter - Code formatter for Lua")
chaotic("lua-lgi-git", "0.9.2.r134.g7a2276f-1", "be5a3e0b84fb6e494b8fc4cedb9b9b26c0d0c4fa4f8127ab4e980f0963b82829",
    needs = ["glibc", "glib2", "libffi", "lua", "gobject-introspection-runtime"],
    description = "Lua bindings for gnome/gobject using gobject-introspection library")
chaotic("lua-resty-core", "1:0.1.32R1-1", "b47f96dcddb710e4363c4cddd61986887a8fa16408026a070896ad46534a63fe", arch = "any",
    needs = ["luajit", "lua-resty-lrucache", "nginx"],
    description = "Lua script engine for nginx lua module")
chaotic("lua-resty-lrucache", "0.15-1.1", "b248a417a0ef8c2f5a450ac859d63a6382f8cd779b57704c68b92c411d888cd2", arch = "any",
    needs = ["luajit"],
    description = "Lua lrucache for nginx lua module")
chaotic("luanti-common-git", "5.18.0.r65.g3651999266-1", "e28648d7b8d557d94b82ce36368556efa4e78aaa952ebe09375473be063db298", arch = "any",
    description = "Common data files for luanti and luanti-server (git version)")
chaotic("luanti-git", "5.18.0.r65.g3651999266-1", "b217ccc3265b4ff93fc47ef59207fc8f84f440b874ceffd654af26d6d3b39c35",
    needs = ["curl", "freetype2", "gmp", "hicolor-icon-theme", "jsoncpp", "libglvnd", "libjpeg-turbo", "libspatialindex", "libvorbis", "libzip", "luajit", "luanti-common-git", "openal", "postgresql-libs", "sdl2-compat", "sqlite", "xdg-utils"],
    description = "Multiplayer infinite-world block sandbox game (git version)")
chaotic("luanti-server-git", "5.18.0.r65.g3651999266-1", "8635888ba766130f0880d87b624ae0c6101a103369c60e58ea804c19587f8e76",
    needs = ["curl", "gmp", "hiredis", "jsoncpp", "leveldb", "libspatialindex", "luajit", "luanti-common-git", "ncurses", "postgresql-libs", "sqlite"],
    description = "Server of infinite-world block sandbox game (git version)")
chaotic("luciole-git", "1.2.0.r766.g2ffb716f4-1", "f204ef80f217f1dcd867db994598f06cf318e982b3d6f22cf64e8b049f0d81eb",
    needs = ["acl", "adwaita-icon-theme", "cairo", "curl", "dconf", "fontconfig", "freetype2", "gdk-pixbuf2", "glib2", "glibc", "gsettings-desktop-schemas", "gvfs", "harfbuzz", "hicolor-icon-theme", "libarchive", "libgcc", "libglvnd", "libpng", "librsvg", "libstdc++", "libxkbcommon", "libxml2", "pango", "shared-mime-info", "tomlplusplus", "wayland", "xz"],
    description = "A smooth, native Wayland file manager with fast previews, tabs, split view and Miller columns")
chaotic("luckybackup", "0.5.0-1.11", "4952ef45fa4d18c1c7ead4e7d2c880a6e3f0744dbeaf7316bb877f196c2f068d", arch = "any",
    needs = ["qt5-base", "rsync", "openssh"],
    description = "Backup & Sync tool using Rsync and Qt5")
chaotic("ludusavi", "0.31.0-2", "c40fc7de785ee48450858afabfc47f7a736cb5eac63b2ec740f0aec71ba00f79",
    needs = ["bzip2", "gtk3", "hicolor-icon-theme", "libgcc", "zstd"],
    description = "Backup tool for PC game saves")
chaotic("lumafly", "3.3.0.0-2", "1e8244d292a71a73e505af07a6d18ea8f0e5814f72172b5be6d822b4323c8547",
    needs = ["fontconfig", "zlib"],
    description = "A cross platform mod manager for Hollow Knight written in Avalonia.")
chaotic("lunar-client", "3.8.4-1", "a68853f0ad49e5dcf3103bf73c23e5fd760e54ea5b0f4fa53fbaaf6bcd29e588",
    needs = ["fuse2", "xorg-xrandr"],
    description = "PvP modpack for all modern versions of Minecraft")
chaotic("lunarvim-git", "1.4.0.r5.gaa51c20-3", "a4e1a2c505e55eea311d57888f3a642dc8b642ce7e3cd8283655a4069d0e5187", arch = "any",
    needs = ["fzf", "git", "lua", "neovim", "neovim-remote", "nodejs", "tree-sitter", "yarn"],
    description = "An IDE layer for Neovim with sane defaults")
chaotic("lutris-git", "0.5.23.r308.g088c6d4-1", "e3fabdca5aa78d7a1b893fa89baad3820371ea7a666672c5313fe26402ff7476", arch = "any",
    needs = ["7zip", "cabextract", "curl", "glib2", "glib-networking", "gtk3", "hicolor-icon-theme", "libnotify", "mesa-utils", "pciutils", "psmisc", "python-cairo", "python-certifi", "python-dbus", "python-distro", "python-gobject", "python-lxml", "python-moddb", "python-pillow", "python-requests", "python-setproctitle", "python-urllib3", "python-yaml", "unzip", "webkit2gtk-4.1", "xdg-desktop-portal-wlr", "xdg-utils", "xorg-xrandr"],
    description = "Open Gaming Platform")
chaotic("luxtorpeda-git", "76.3.0.r5.g4ddde5d-1.3", "5938a3f53d9c79751a9b356a22314916540b6d976273f128a4df92a385bae9c8",
    needs = ["bash", "bzip2", "xz"],
    description = "Steam Play compatibility tool to run games using native Linux engines")
chaotic("lyrebird-proxy", "0.10.2-1", "14f96d00af74405af9cc5be631d5ce6b4491fbc88725ddfdde3b2eb7a277c75a",
    needs = ["glibc"],
    description = "pluggable transport proxy for Tor, implementing obfs4")
chaotic("lyx", "2.5.3-1", "f34fe819d971d9d33c8507df2cb79440dba7af32853780755c84aee789be13a6",
    needs = ["qt6-svg", "python", "imagemagick", "enchant", "hunspell", "libmythes", "file", "hicolor-icon-theme", "desktop-file-utils"],
    description = "An advanced WYSIWYM document processor & LaTeX front-end")
chaotic("m4b-tool-bin", "0.5.1-3", "eae00aa5c70bfbdd38574653bd8e339f9b78cafe957561460a80f44eda0374d1",
    needs = ["ffmpeg", "libmp4v2", "php"],
    description = "A command line utility to merge, split and chapterize audiobook files such as mp3, ogg, flac, m4a or m4b")
chaotic("macfanctld", "0.6-2.1", "f53b74bed33195556c7f0f5446da94843564c7db377070c9c005d22e33efb70d",
    needs = ["glibc"],
    description = "Fan control daemon for MacBook")
chaotic("magicavoxel", "0.99.7.2.r20230614-2", "02fa79003df7a54868f27fef70be2399621caade4e75f140ba24b9b8066bbeb0",
    needs = ["wine"],
    description = "A free lightweight 8-bit voxel art editor and GPU based interactive path tracing renderer")
chaotic("mailspring", "2.0.2-1", "e5985299a3d293eca6789b9f609c131dfd8e3f426701366b4624fe2824f3a48c",
    needs = ["db5.3", "gnome-keyring", "electron45-bin"],
    description = "A beautiful and fast mail client")
chaotic("makemkv", "2.0.0-1", "617e98e3b6757a9080a7f39aa342b4ea572d03f3cc1d5c2ceaf2463108b4e2aa",
    needs = ["qt5-base", "ffmpeg"],
    description = "DVD and Blu-ray to MKV converter")
chaotic("man-pages-ja", "20261015-1", "fcc84f26cdd523d793e93d72952413540e8548b85f8b1e6569b6b7df32495bde", arch = "any",
    description = "Man pages for Japanese")
chaotic("mangohud-git", "0.8.5.r54.ge453555-1", "54255e019fd29178a2614695d8b27fd34d18839da556ac3e673496a77535da3e",
    needs = ["glfw", "glibc", "hicolor-icon-theme", "libdrm", "libgcc", "libglvnd", "libstdc++", "libx11", "libxcb", "libxi", "libxkbcommon", "mesa", "python", "python-matplotlib", "python-numpy", "bash", "vulkan-icd-loader", "wayland", "yaml-cpp"],
    description = "A Vulkan overlay layer for monitoring FPS, temperatures, CPU/GPU load and more")
chaotic("mangojuice", "1.0.0-1", "c331c377dff995e9a0b8fbf551754162f934e6a1b2e139ff95152b92e0c495cc",
    needs = ["glib2", "glibc", "gtk4", "hicolor-icon-theme", "libadwaita", "libgee", "pango", "mangohud", "fontconfig"],
    description = "A convenient alternative to GOverlay for configuring MangoHud")
chaotic("mangoverlay", "0.4.0-1", "77965addba3ea64b87dfb20c17150cb3d9d0ceee116f406cd1446db7f355f771",
    needs = ["gtk3", "mangohud", "vulkan-tools", "webkit2gtk-4.1"],
    description = "GUI app for managing your MangoHud configuration.")
chaotic("mangowm-git", "0.19.18.r0.gdbd56f0-1", "08a256afba3e2c1b247dc94bc885688744485410eb49b11edb7c36ec8de655cf",
    needs = ["wayland", "libinput", "libdrm", "pixman", "libxkbcommon", "pcre2", "pango", "cjson", "libxcb", "scenefx", "xorg-xwayland", "wlroots0.20"],
    description = "A Wayland compositor with smooth animation")
chaotic("masterpdfeditor-free", "4.3.89-1.1", "3ee3bc01cc0f48d43235dd2004a619953877b4f48c80231affc12e1fbe69b164",
    needs = ["gcc-libs", "glibc", "qt5-base", "qt5-svg", "sane"],
    description = "A complete solution for creation and editing PDF files - Free version without watermark")
chaotic("mastodon", "4.7.9-1", "828bec13ed461c248fc9940d3e0b336c081f5de801ae314e044cea2a3c6840d5",
    needs = ["corepack", "ffmpeg", "git", "libidn", "libpqxx", "libvips", "libheif", "libxml2", "libxslt", "libyaml", "nodejs-lts-krypton", "postgresql", "protobuf", "ruby-bundler", "valkey", "zlib", "yarn-berry"],
    description = "Your self-hosted, globally interconnected microblogging community")
chaotic("mate-hud", "22.10.3-1.7", "8df05de854f88ea474e87c7b56ffb892c0fb0d00ec2e6b1f4ba61a79b888be78", arch = "any",
    needs = ["appmenu-gtk-module", "python-dbus", "hicolor-icon-theme", "mate-desktop", "python-gobject", "python-psutil", "python-pyinotify", "python-setproctitle", "python-xlib", "rofi"],
    description = "Run menubar commands, much like the unity 7 HUD")
chaotic("mate-tweak", "22.10.0-3.6", "fbdd50c619e4d573fc56b6c09253b8e4b11fc2e5e9950f7ceb7e6c852ff0e7a6", arch = "any",
    needs = ["gtk3", "libnotify", "mate-applets", "python-configobj", "python-distro", "python-gobject", "python-psutil", "python-setproctitle"],
    description = "Tweak tool for MATE (fork of MintDesktop)")
chaotic("material-gtk-theme-deepocean-git", "r38.4d828d5d-1.3", "2275a52fc6c63dab2ef1f381ec86d21cdaebb3ca3d5ea8b1cf122724b681baf4", arch = "any",
    needs = ["gnome-themes-extra"],
    description = "Material gtk themes")
chaotic("material-gtk-theme-git", "r38.4d828d5d-1.3", "6b69aa059e40b61dfa47e599f798d016a9b9f7d18c7a410c362be082352a96ec", arch = "any",
    needs = ["gnome-themes-extra"],
    description = "Material gtk themes")
chaotic("material-gtk-theme-palenight-git", "r38.4d828d5d-1.3", "b9cb2044d1bcc784f6447ed053162b97a0791bf6e615b80f37ef9f6adc06df1e", arch = "any",
    needs = ["gnome-themes-extra"],
    description = "Material gtk themes")
chaotic("material-icon-theme-deepocean-git", "r38.4d828d5d-1.3", "a328b819cae159cfa7580332f3099f331c138b5a34cba793ded73a6334a93021", arch = "any",
    needs = ["gtk-update-icon-cache"],
    description = "Material gtk themes")
chaotic("material-icon-theme-git", "r38.4d828d5d-1.3", "bbdec89a96b1946cb2ea32ba38fb9332eba26b3fb1e770e59df62b7ea2d3df09", arch = "any",
    needs = ["gtk-update-icon-cache"],
    description = "Material gtk themes")
chaotic("material-icon-theme-palenight-git", "r38.4d828d5d-1.3", "69435ba58cf2742ad25492272a30134be0d93acc6d5e2792bd5021a84c20014f", arch = "any",
    needs = ["gtk-update-icon-cache"],
    description = "Material gtk themes")
chaotic("material-kwin-decoration-git", "r914.4670e7a-1.1", "f9fb00b39e158f6c871a89e1988a6b42d10ec2cc4cf8a36e54be67923492ef8b",
    needs = ["kwin", "wayland"],
    description = "Material-ish window decoration for KWin, with LIM (Locally Integrated Menu) support")
chaotic("material-maker-bin", "1.8-1", "f4cd87ee85dade0f57d6303eaf58e3a4852efc35c89ab93e83448e37a2026483",
    needs = ["libxi", "libxrandr", "libglvnd", "libxcursor", "libxinerama", "vulkan-icd-loader", "hicolor-icon-theme"],
    description = "A tool for procedural texture generation and 3D model painting")
chaotic("mathics3", "10.0.1-1", "1f17edb0e389af02a9845fdad428ebe2b7cc976e56dd6129a48174da9001a539", arch = "any",
    needs = ["mathics3-scanner", "python-mpmath", "python-numpy", "python-palettable", "python-pillow", "python-pint", "python-dateutil", "python-pympler", "python-requests", "python-scipy", "python-sympy", "python-timed-threads"],
    description = "A general-purpose computer algebra system.")
chaotic("mathics3-scanner", "10.0.1-1", "93592b5e930778bd5cfdfdae2fe83dc0c95ae8a1e86d2541a43533d8c0ba847d", arch = "any",
    needs = ["python-chardet", "python-pyaml", "python-click"],
    description = "Mathics' tokeniser or scanner portion for the Wolfram Language.")
chaotic("matrix-registration", "0.9.1-2.3", "b94ea2f5d18243c04e1bdf53cbe07e3196c2b837ce2245bccb708d60f1c31639", arch = "any",
    needs = ["python-appdirs", "python-flask", "python-flask-sqlalchemy", "python-flask-cors", "python-flask-httpauth", "python-flask-limiter", "python-waitress", "python-alembic", "python-dateutil", "python-yaml", "python-requests", "python-wtforms", "systemd-compat"],
    description = "Webapp for token based matrix registration")
chaotic("matugen-git", "4.2.0.r20.g6c697b8-1", "4b972e92e9656620ac13e22860537a77106edf3a19037df02028625129cbdf82",
    needs = ["gcc-libs"],
    description = "A material you color generation tool with templates")
chaotic("mawk", "1.3.4_20260302-1", "aae599505aebc91dd3dd163ceceefd992c92af561b3da31c0df21ace8a1f75a9",
    needs = ["glibc"],
    description = "An interpreter for the AWK Programming Language")
chaotic("maxcso-git", "1.13.0.r36.961f232c-1.2", "5c92861226afb1078f19118363f44d493a78814bf5285d63b2cceb3699c16ee6",
    needs = ["gcc-libs", "glibc", "libuv", "lz4", "zlib"],
    description = "A fast ISO to CSO compression program for use with PSP and PS2 emulators")
chaotic("mbpfan-git", "2.5.0.r2.g8e4d7b0b-1", "0271e594d2b1de1d908525a6b019ef8bcd0722b43c5085ada9c8863312eb5730",
    needs = ["glibc"],
    description = "A simple daemon to control fan speed on all MacBook/MacBook Pros")
chaotic("mcmojave-circle-icon-theme-git", "2025.08.07.r8.a9e4b9b5-1", "abe8ba58425d3fab9570f1bf35054ffcc28e7835759b45a15e4ffc980872f67a", arch = "any",
    description = "MacOSX Mojave like circle icon theme for linux desktops")
chaotic("mcmojave-cursors-git", "r11.7d0bfc1-1.2", "a59f9442c0879246011a2fd602fae7c1b8a2e6a18c9d4cc3ae9512b0c3cec05b", arch = "any",
    description = "x-cursor theme inspired by macOS and based on capitaine-cursors")
chaotic("mcomix-git", "3.2.0.r8.g5b5850f-1", "dd3a452773460434b3d0d6b26fb1fec8d168624d486c90d5ff42c7ad61ce1888", arch = "any",
    needs = ["gtk3", "python-pillow", "xdg-utils", "python", "desktop-file-utils", "hicolor-icon-theme", "python-gobject", "python-cairo"],
    description = "A user-friendly, customizable image viewer specifically designed to handle comic books")
chaotic("mcpelauncher-linux-git", "1.8.8.r0.gd79e136-1", "4a5cfe95485b33d4a80c3d44de50d1c46d9f8f5267bb1cf353abfda2b6e36dd8",
    needs = ["curl", "libx11", "zlib", "libpng", "libevdev", "systemd-compat", "libxi", "libglvnd", "qt6-base", "qt6-declarative", "qt6-webengine", "libuv"],
    description = "Minecraft: Pocket Edition launcher for Linux")
chaotic("mcpelauncher-ui-git", "1.8.8.r0.g91a5436-1.1", "eef1f30a9ab8218ebb04f7f170e708eb662f2c8d741a045f4c1337fe0b5c150e",
    needs = ["qt6-base", "qt6-webengine", "qt6-declarative", "qt6-svg", "libzip", "protobuf", "libxi", "libxrandr", "libxinerama", "libxcursor", "mcpelauncher-linux-git"],
    description = "Minecraft: PE Linux launcher UI")
chaotic("mcstatus", "15.0.1-1", "063152c77bf7d7689eda0812f03895aa1d925a55c52f604a3056c9631ff18643", arch = "any",
    needs = ["python", "python-dnspython", "python-asyncio-dgram", "python-typing_extensions"],
    description = "Provides an easy way to query Minecraft servers for any information they can expose.")
chaotic("media-downloader", "5.6.9-1", "d73f10a753ba86b22926f361ca9c26357d93689af2481f83455aa0e32d35ef96",
    needs = ["qt6-base", "python-mutagen"],
    description = "A Qt/C++ front end to yt-dlp, youtube-dl, gallery-dl, lux, you-get, svtplay-dl, aria2c, wget and safari books.")
chaotic("media-downloader-git", "5.6.9.r25.g7465593-1", "8bd26d7ad28535297ae685f3024baad65553b4f8d53250a9b47c639a8ef7b0e2",
    needs = ["qt6-base"],
    description = "GUI front-end for downloading media files (yt-dlp, gallery-dl, lux-dl, you-get, svtplay-dl, aria2c, wget, safari books)")
chaotic("mediainfo-gui-qt", "26.05-1.2", "f2f14611db0833b83bce5b4adb13cf7bbe8ad04a1594aebb2afcbd5773e97a8e",
    needs = ["hicolor-icon-theme", "libmediainfo", "qt6-base", "qt6-webengine"],
    description = "Supplies technical and tag information about a video or audio file (Qt GUI interface)")
chaotic("mednaffe", "0.9.3-2.3", "b17e14b7048ef673e8dbbd01d0a1a4356bc7d3461973446b1248d90619cad876",
    needs = ["gdk-pixbuf2", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "mednafen"],
    description = "front-end (GUI) for mednafen emulator")
chaotic("megacli", "8.07.14-3.1", "cb4c41748e77633af7e1a4db860640eaf9be0692a3e40a269d55321f5a3cc0bc",
    needs = ["ncurses5-compat-libs"],
    description = "CLI program for LSI MegaRAID cards, also works with some Dell PERC RAID cards.")
chaotic("megasync", "7.0.1.0-1", "983fe5ae78ffbca648f0e566acc5077bebd88ee3d366117af5593d6700b8b7db",
    needs = ["crypto++", "curl", "glibc", "hicolor-icon-theme", "icu", "libgcc", "libmediainfo", "libsodium", "libstdc++", "libuv", "libzen", "openssl", "qt6-base", "qt6-declarative", "qt6-scxml", "qt6-svg", "sqlite", "zlib"],
    description = "Official MEGA desktop application for syncing with MEGA Cloud Drive")
chaotic("melonds-git", "1.1.r86.g068ef39-1", "17bee31862fcc1c95a4e881f1a61197f2f0da776c800589995a0a9c7fda82b98",
    needs = ["enet", "faad2", "libarchive", "libslirp", "qt6-base", "qt6-multimedia", "qt6-svg", "sdl2-compat"],
    description = "DS emulator, sorta")
chaotic("memavaild", "0.6-2.6", "6fe23e6235b617763e640ffcfbdd18aa56896bba89c588be4664662bc67b03b8", arch = "any",
    needs = ["python"],
    description = "Memory daemon that improves responsiveness during heavy swapping")
chaotic("memtest86-efi", "1:11.7build1000-1", "35b551ac4c06ceb7b7d6786010197aa0cd9bd7d70ef96f71a30f79e323316499", arch = "any",
    description = "A free, thorough, stand alone memory test as an EFI application")
chaotic("menulibre", "1:2.4.0-1.3", "a2b81bc353ed4b5560b294d7c657558343e243a2a2b7926579c5a92b854fce36", arch = "any",
    needs = ["gdk-pixbuf2", "gnome-menus", "gsettings-desktop-schemas", "gtksourceview3", "python", "python-gobject", "python-psutil", "python-pyxdg", "xdg-utils"],
    description = "An advanced menu editor that provides modern features in a clean, easy-to-use interface")
chaotic("mergerfs", "2.42.0-2", "4fc22b58732c73630cd72595b690d2ec72fef9eb251ecae7441d99a0b0a29d6d",
    needs = ["lshw"],
    description = "Featureful union filesystem. Combines directories from various filesystems into a storage pool")
chaotic("mesa-tkg-git", "27.0.0_devel.236798.286939ec6c4-1", "44720d4d49021afbd129e5b1d032ebca8a329c7753a3f1d19cbd595c08aa659e",
    needs = ["libdrm", "wayland", "libxxf86vm", "libxdamage", "libxshmfence", "libelf", "libomxil-bellagio", "libunwind", "lm_sensors", "libglvnd", "expat", "libclc", "libx11", "llvm-libs", "clang", "libdisplay-info", "spirv-tools"],
    description = "an open-source implementation of the OpenGL specification, git version")
chaotic("mesen-ce-git", "r3813.7756516-1", "bd14637cf7f93f81b426ad9aeb431b225ba9e295a96653100ba624b39af44390",
    needs = ["libevdev", "sdl2-compat"],
    description = "Multi-system emulator (NES, SNES, GB, GBA, PCE, SMS/GG, WS)")
chaotic("metals", "1.5.2-1.1", "fb10e69d6efb098d0f7955db9b17900f87a3a13cd0e0ddbb96c4a089eb8a13f0", arch = "any",
    needs = ["jdk-openjdk", "findutils", "python"],
    description = "Language Server For Scala")
chaotic("metis", "5.2.1-4", "1fe54db388507e77f7ccb2d6b864365b85b41b079a98f473265b10ced9257f82",
    needs = ["glibc", "gklib"],
    description = "Serial Graph Partitioning and Fill-reducing Matrix Ordering")
chaotic("mgba-qt-git", "0.11.r1497.gd1ffd58-1", "ea6aba5b526d900c209b526c963c8ec6030d951e31539a9b77854f4dd3379533",
    needs = ["ffmpeg", "gcc-libs", "glibc", "libglvnd", "libmgba-git", "sdl2-compat", "qt6-base", "qt6-multimedia"],
    description = "A Nintendo Gameboy Advance Emulator focusing on both speed and accuracy. Qt6 UI.")
chaotic("mgba-sdl-git", "0.11.r1497.gd1ffd58-1", "b94021b6181ddb24e466ba7f71e5111366ebcf64f35307b89614c42b72972140",
    needs = ["glibc", "libmgba-git", "libpng", "sdl2-compat"],
    description = "A Nintendo Gameboy Advance Emulator focusing on both speed and accuracy")
chaotic("micro-git", "2.0.15.r116.g4af7654-1", "33a0ac5b8c13a954f3f845b121ff0322ffc72637022673672a3032dc6fab8a38",
    needs = ["hicolor-icon-theme", "glibc"],
    description = "A modern and intuitive terminal-based text editor")
chaotic("micromamba-bin", "2.10.0.0-1", "7378043aa2ec8cc72cb05d30c146648faf4afbadbb4029a15dc79d77df5e6ecd",
    needs = ["glibc"],
    description = "Tiny version of mamba, the fast conda package installer")
chaotic("microsoft-edge-stable-bin", "159.0.4402.70-1", "ce0d6599546b0e2b5aadb41d1c1a98aa91236500ffd012f919ee09c84cf13fa4",
    needs = ["gtk3", "libcups", "nss", "alsa-lib", "libxtst", "libdrm", "mesa", "libxml2"],
    description = "A browser that combines a minimal design with sophisticated technology to make the web faster, safer, and easier")
chaotic("migrate", "4.20.1-1", "ee42471b8a6cbab429f791da48f83e11c267fdc730789d551d85598eb749759b",
    description = "Database migration handling")
chaotic("mihomo", "1.19.35-1", "48254f91460bf5c84186713a9f9ecdfa714c5bc2bd6de9f44df6061ce44628d8",
    needs = ["glibc", "clash-geoip"],
    description = "Mihomo Kernel by MetaCubeX, formerly known as Clash.Meta")
chaotic("millennium", "3.7.0-1", "13518fa3c02c79c39cd72c3a5963871dd6d1f1b85d89996647c725d53d4376dc",
    needs = ["steam"],
    description = "Millennium is an open-source low-code modding framework to create, manage and use themes/plugins for the desktop Steam Client without any low-level internal interaction or overhead.")
chaotic("millennium-x86", "3.7.0-1", "0d47f1823d2d3f636ab3521f11f302872601ec59eac10ac13df4fbcd9e5d9d1c",
    needs = ["steam", "millennium"],
    description = "Millennium is an open-source low-code modding framework to create, manage and use themes/plugins for the desktop Steam Client without any low-level internal interaction or overhead.")
chaotic("mindustry", "160.8-1", "02567da7da4848f6d93f8a375f0e5f7effcf678df56b8561d3bcbc2083d8b6bf", arch = "any",
    needs = ["jdk-openjdk", "hicolor-icon-theme"],
    description = "A sandbox tower defense game")
chaotic("mindustry-git", "160.7.r15.g19a0f40-1", "8a4cd9d27fb2cc4a3e8508aae338f2c38be831c43713e510a42a21dd465e8cb5", arch = "any",
    needs = ["jdk-openjdk", "hicolor-icon-theme"],
    description = "A sandbox tower defense game")
chaotic("mindustry-server", "160.8-1", "e07361f74a1430c1709fb2eb3ec55ae314140574fc504225d97f0b8e34e441ff", arch = "any",
    needs = ["jdk-openjdk", "hicolor-icon-theme"],
    description = "A sandbox tower defense game - server")
chaotic("mindustry-server-git", "160.7.r15.g19a0f40-1", "60690532453c9bca7d9c37016ea4eaa83b4c26b7d61daad33bbd81f56754facb", arch = "any",
    needs = ["jdk-openjdk", "hicolor-icon-theme"],
    description = "A sandbox tower defense game - server")
chaotic("minecraft-launcher", "1:2.1.3-4", "ad44eecc197ac61827368398fbbda6d14261e23b9e2ff71cfd69a5a7bf0d88de",
    needs = ["gtk3", "gcc-libs", "zlib", "libgpg-error"],
    description = "Official Minecraft Launcher")
chaotic("minecraft-technic-launcher", "4.1176-1", "f360c956b9a94fcbe6b022b145fbea0b75256389081f59894cd113c456de443c", arch = "any",
    needs = ["jre8-openjdk", "xorg-xrandr", "hicolor-icon-theme"],
    description = "Choose from thousands of community-made Minecraft modpacks")
chaotic("mingw-w64-tools", "14.0.0-1", "3e40a80d8098c3a30ba8f96d34d64ffd33f4e71bd7b4e72cb890c53038173e7d",
    needs = ["glibc"],
    description = "MinGW-w64 utilities")
chaotic("minigalaxy", "1.4.2-1", "5a3f1a0a0b55227924d40331671c19a2a48ef380f90380267ce5c2db1eb14ba7", arch = "any",
    needs = ["gtk3", "libnotify", "python-gobject", "python-requests", "unrar", "unzip", "webkit2gtk-4.1", "xdg-utils"],
    description = "A simple GOG client for Linux")
chaotic("minq-ananicy-git", "2.2.1.r331.g1568890-1.1", "bccd94507cd414f77ba63ec78e01e5770a092e183568dbf4b866451ba3310432", arch = "any",
    needs = ["systemd-compat", "bash", "schedtool"],
    description = "Minq Ananicy - fork of Ananicy with support for cmdline and more frequently updated rules")
chaotic("mint-l-icons", "1.8.7-1", "8ea6cbd71597ab6ef735bd2b775eaad41bf45a6686e432b34543d99f0f1c8ff3", arch = "any",
    needs = ["gtk-update-icon-cache", "hicolor-icon-theme"],
    description = "A flat, colorful, and modern theme based on Paper and Moka (legacy).")
chaotic("mint-l-theme", "2.0.9-1", "fd0be04b1e8fe8f6997f20e69f88e3d81032cce4811c313012b8904389fa78a3", arch = "any",
    needs = ["ttf-ubuntu-font-family"],
    description = "A collection of legacy mint themes.")
chaotic("mint-translations", "2026.12.14-1", "2e32bfef9561a8e265c72c2f4bf37ca3f3a2bfbbf9f45065cccf2b30dfe88471",
    description = "Translation files for Linux Mint applications")
chaotic("mintstick", "1.7.2-1", "d9db27d2234e21b63e3c84cfeaea43f89d0112fc52d622689aa2b64c1b232656", arch = "any",
    needs = ["coreutils", "desktop-file-utils", "dosfstools", "e2fsprogs", "exfatprogs", "glib2", "gtk3", "mint-translations", "ntfsprogs", "parted", "polkit", "procps-ng", "python", "python-dbus", "python-gobject", "python-pyparted", "python-xapp", "python-unidecode", "udisks2", "util-linux", "xapp"],
    description = "A graphical tool that allows you to format USB sticks and create bootable USB sticks.")
chaotic("mips64-elf-binutils", "2.47-1", "744fe5ccba7c79033268672c838251a31463f4bf9b33acdc27f8278d146da891",
    needs = ["libelf"],
    description = "A set of programs to assemble and manipulate binary and object files (mips64-elf)")
chaotic("miraclecast-git", "350.0b7f1f1-1", "7d8e88d08dfa77d02d336dd9d2da823dbe2580c255838c5464ef12e775aace5e",
    needs = ["git", "systemd-compat", "python", "glib2"],
    description = "Implementation of the Miracast Wi‑Fi Display protocol")
chaotic("miredo", "1.2.6+r159+ge5f5652-2.1", "21d570747a2a8ae6689ba3bf589a84da91bfce6e16abf66723867ddc41ae63ed",
    needs = ["judy", "iproute2", "libcap"],
    description = "Teredo client and server.")
chaotic("mkinitcpio-firmware", "1.6.0-1", "740e8f19bf407acccf8a8e33ca0ad23a8f6e81dac8d3e7f1f9321b12e491c8a1", arch = "any",
    needs = ["linux-firmware", "aic94xx-firmware", "ast-firmware", "linux-firmware-qlogic", "linux-firmware-bnx2x", "linux-firmware-liquidio", "linux-firmware-mellanox", "linux-firmware-nfp", "upd72020x-fw", "wd719x-firmware"],
    description = "Optional firmware for the default linux kernel to get rid of the annoying 'WARNING: Possibly missing firmware for module:' messages")
chaotic("mkinitcpio-numlock", "1.0.3-1", "8cd9c70725bc7ffd089bfc328bbcc1e5fa5459d1803f0002c7000f86000dde3a", arch = "any",
    needs = ["mkinitcpio", "kbd"],
    description = "Enable numlock in early userspace")
chaotic("mkosi-git", "27.1.r111.g6176a8e8-1", "1648f452d5653465dded46651188aaeb73cb0c396c84daf3de6c5eff3d03453f", arch = "any",
    needs = ["python", "util-linux"],
    description = "Build Legacy-Free OS Images")
chaotic("mobydroid", "0.7.2-1.7", "2ad00652c02d9b880c3034d96f65b5a55bf492fbe69c2f22de6d4dafa2d5fc31", arch = "any",
    needs = ["jdk-openjdk", "android-tools"],
    description = "GUI for Android SDK/ADB, Android phone manager")
chaotic("moc-pulse", "2.5.2-17.1", "a133850d1eecbb83dec36d5327ccb5d84a9292412fe3777a1ea91b76a450021e",
    needs = ["libmad", "libid3tag", "jack2", "curl", "libtool", "file", "sndio"],
    description = "An ncurses console audio player with support for pulseaudio")
chaotic("modprobed-db", "2.51-1", "f82b35033824905128be233b19b265cf962cb4df1cbe2b4c3f0d556163d7185e", arch = "any",
    needs = ["kmod"],
    description = "Keeps track of EVERY kernel module ever used - useful for make localmodconfig")
chaotic("modsecurity-crs", "4.31.0-1", "c38d6ef35118b0507d72c4b3f17c89f84145800128f16047180cc94d80aaf16b", arch = "any",
    needs = ["libmodsecurity"],
    description = "OWASP ModSecurity Core Rule Set")
chaotic("monado-git", "25.1.0.r1306.g3bb5acd1a-1", "01e5df35e9fe8aeb8a1d2718211257b88f25de770daaf561a94a27dd054ed644",
    needs = ["openxr", "vulkan-icd-loader", "libglvnd", "wayland", "xr-hardware", "libcap", "libbsd", "libdrm", "openvr"],
    description = "The open source OpenXR runtime.")
chaotic("mongodb-bin", "8.3.9-1", "7867d13228f8db71d3095d599ed8403ea0dc230da9bd908a866b1fad0f3b8a22",
    needs = ["mongosh", "curl", "openssl"],
    description = "A high-performance, open source, schema-free document-oriented database")
chaotic("mongodb-compass", "1.49.4-1", "a45143d7f7b59d36cddc63b6ed5fe9859bb029e75e718c1c18648aa523f77eea",
    needs = ["electron37-bin", "krb5", "libmongocrypt", "libsecret", "lsb-release", "nodejs"],
    description = "The official GUI for MongoDB")
chaotic("mongodb-tools", "1:100.16.0-1", "1660d0be633cfc6fcde6c1a75fb2f243d5374cea62883e9599b8e0e61f9701ff",
    needs = ["glibc", "krb5"],
    description = "Import, export, and diagnostic tools for MongoDB")
chaotic("mongosh", "2.14.4-1", "43a19b58975fc5420068b8bb3eb119a98fc551a04e24a26eb18ada54ee4b4d6d",
    needs = ["nodejs", "krb5"],
    description = "Rich Node.js REPL for interacting with MongoDB instances.")
chaotic("moon", "2.6.10-1", "07869accc14080041d9dcac08c7242479f7eef144be93b570dcecb2e49b33fc6",
    needs = ["glibc", "libgcc"],
    description = "Task runner and repo management tool for the web ecosystem")
chaotic("moonlight-qt-qiin2333", "1:6.4.5-1.1", "8ee093420e146d8832fc701ab7f09a9db46d8fb79e1310312f617f39f203a61f",
    needs = ["qt6-base", "qt6-declarative", "qt6-svg", "qt6-multimedia", "ffmpeg", "sdl2_ttf", "sdl2-compat", "openssl", "opus"],
    description = "GameStream client for PCs (qiin2333 fork with extra features)")
chaotic("morewaita-icon-theme", "50.1-1", "a96443371939380cb40485ffd6696fb49c3619d58eb3fca35c02963a5418e9ae", arch = "any",
    needs = ["adwaita-icon-theme"],
    description = "An expanded Adwaita-styled companion icon theme with extra icons for popular apps to complement Gnome Shell's original icons. AUR package maintained by upstream developer.")
chaotic("motivate", "1.5.0-2.2", "45a9571f06a8fc68021d1e2d6bfca6039a54f61cdb59fc25ae3e9784c36bab27",
    description = "Gives you a motivational quote")
chaotic("mozc-ut", "3.35.6354.20261219-1", "0749a517196d02efb53e07e0132c0cdf9c8f7ec7a9a40b116b7127e3e5f4c4f2",
    needs = ["qt6-base"],
    description = "The Open Source edition of Google Japanese Input bundled with the UT dictionary")
chaotic("mozillavpn", "2.41.0-2", "f9bef77e48b3c11e6cfd7f6b953e2ae781067ef48d8186d89da2ec495b5b6efe",
    needs = ["glib2", "glibc", "hicolor-icon-theme", "libgcc", "libstdc++", "gnome-keyring", "polkit", "qt6-base", "qt6-declarative", "qt6-networkauth", "qt6-svg", "qt6-websockets", "wireguard-tools"],
    description = "Fast, secure, and easy to use VPN from the makers of Firefox")
chaotic("mozillavpn-git", "2.41.0.r38.gcb8d2d2-1", "0379d743e22c245b1bc4c0e17ae090870c6c7e8dea1a6610ef42acf52d7156b8",
    needs = ["hicolor-icon-theme", "libsecret", "polkit", "qt6-5compat", "qt6-declarative", "qt6-networkauth", "qt6-svg", "qt6-websockets", "wireguard-tools"],
    description = "Fast, secure, and easy to use VPN from the makers of Firefox")
chaotic("mp3guessenc-beta", "0.27.6-1.1", "8acd1c0fd7aec49e28d3ba5fef382d4393a361284b5df28ddc3bd32fbe294102",
    needs = ["glibc"],
    description = "A program which guesses which MP3 encoder was used to encode a given MP3 file")
chaotic("mpc-qt", "26.07-1.3", "33c7858e3b15c6b340b82cad54cf6ae8feee7306542e16e3534545ed7e1aab35",
    needs = ["mpv", "qt6-svg"],
    description = "A clone of Media Player Classic reimplemented in Qt.")
chaotic("mpd-discord-rpc", "1.12.0-2", "769769c7d8ce65bdc054257906bc551b97a43def8f31747468b35a780acdf426",
    needs = ["libgcc", "openssl"],
    description = "Displays metadata of currently playing song from MPD in Discord using Rich Presence")
chaotic("mpd-sima", "0.18.2-2.2", "67ae94dc04492013e8ed50d524f42e4b7f929d09365d7cdf14dfced7a67226eb", arch = "any",
    needs = ["python", "python-musicpd", "python-requests"],
    description = "Automagically add title to mpd playlist based on last.fm recomendations")
chaotic("mpv-full", "0.42.0-1", "7adcc1b934b71aab98a3f68087faa401055682d74d308e12d86ff1a92b1f43f6",
    needs = ["alsa-lib", "ffmpeg", "glibc", "hicolor-icon-theme", "jack2", "lcms2", "libarchive", "libass", "libbluray", "libcaca", "libcdio", "libcdio-paranoia", "libdisplay-info", "libdrm", "libdvdnav", "libdvdread", "libglvnd", "libjpeg-turbo", "libpipewire", "libplacebo", "libpulse", "libsixel", "libva", "libvdpau", "libx11", "libxext", "libxfixes", "libxkbcommon", "libxpresent", "libxrandr", "libxss", "libxv", "lua52", "mesa", "mujs", "openal", "rubberband", "sdl2-compat", "bash", "sndio", "uchardet", "vapoursynth", "vulkan-icd-loader", "wayland", "zimg", "zlib"],
    description = "A free, open source, and cross-platform media player (with all possible libs)")
chaotic("mpv-thumbfast-git", "r134.330d25f-1", "b998e961d21f011fd89e1bed4403e126ec1f686795ea52f511b993fc55b217e7",
    needs = ["mpv"],
    description = "High-performance on-the-fly thumbnailer for mpv")
chaotic("mpv-uosc", "5.13.0-1", "f0890cd49f542085fc86fa24da7c096fa4fd04130f568d98f8f4442755010279",
    needs = ["mpv"],
    description = "Feature-rich minimalist proximity-based UI for MPV player.")
chaotic("mpvpaper", "1.9-1", "8dca5ddb02f3fb0e16a1f292448b9d5bfeaa19c8483fc0311ceff37c24f43d01",
    needs = ["mpv", "wayland"],
    description = "video wallpaper program for wlroots based wayland compositors")
chaotic("mrtg", "2.17.10-2.1", "3c532f0aa368b52e521f34c1f53222c61f9930b154e465b411a34f2edc11e85a",
    needs = ["gd", "perl"],
    description = "Multi Router Traffic Grapher.")
chaotic("mstflint", "4.38.1.1-1", "159d41d4ace5c98372eb6bda7969c66d5f7d54cb77bd793797784e7477bf80a7",
    needs = ["python", "iniparser", "openssl", "libxml2", "libidn2", "libpsl", "libunistring", "zlib", "xz", "icu", "keyutils", "brotli", "sqlite", "jsoncpp", "curl", "libnghttp2", "muparser"],
    description = "Open source version of MFT (Mellanox Firmware Tools)")
chaotic("mt7927-bt-firmware", "20260611-1", "6a8ce3f84038042d484ab0905a9a17956b1a0806f50d67590d32f3fb81f5476d", arch = "any",
    description = "Bluetooth firmware for MediaTek MT7927 (MT6639), extracted from the ASUS Windows driver")
chaotic("mtkclient-git", "2.1.4.1.r94.gf591dcf-1", "ecc76eeac4500d6b2667d6e9c6ee4d4a4261c0113e8c57cdc945ac7bab992a26", arch = "any",
    needs = ["pyside6", "python", "python-capstone", "python-colorama", "python-fusepy", "python-keystone", "python-pycryptodomex", "python-pyserial", "python-pyusb"],
    description = "Unofficial MTK reverse engineering and flash tool")
chaotic("mullvad-browser-bin", "16.0.4-1", "6c105b03464546c85179283e39fd9090a1b65343219aa2d5817a809657fc0064",
    needs = ["alsa-lib", "at-spi2-core", "bash", "cairo", "dbus", "fontconfig", "freetype2", "libgcc", "libstdc++", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "libpulse", "libx11", "libxcb", "libxcomposite", "libxcursor", "libxdamage", "libxext", "libxfixes", "libxi", "libxrandr", "libxrender", "libxss", "libxt", "mailcap", "nspr", "nss", "pango", "gnu-free-fonts"],
    description = "Privacy-focused web browser developed by Mullvad VPN and the Tor Project")
chaotic("mullvad-vpn-beta", "2026.7.beta1-1", "d4fec655d816abf16783d7bc9134789824e9908e6577176a2846d9dbd19bc7da",
    needs = ["alsa-lib", "gtk3", "iputils", "libnftnl", "libnotify", "nss", "mullvad-vpn-daemon-beta"],
    description = "The Mullvad VPN client app for desktop - beta channel (desktop application)")
chaotic("mullvad-vpn-daemon-beta", "2026.7.beta1-1", "09cc3947a6787c0cc74ceb2e9a1366ce1ec90c28847ec6d63a26c6227b76b2fb",
    needs = ["dbus", "iputils", "libnftnl"],
    description = "The Mullvad VPN client app for desktop - beta channel (daemon and CLI)")
chaotic("munt", "2.8.2-1.1", "e44782bc05eac853cf31104fbeed11db114153aceb749700d4465ca435798582",
    description = "Software synthesizer emulating pre-GM MIDI devices such as the Roland MT-32, CM-32L, CM-64 and LAPC-I (library)")
chaotic("munt-daemon", "2.8.2-1.1", "0c64408ed4068d9c6ed2c4f990132c3ff2dc4c6055c48b33a38b7300faf62667",
    needs = ["munt", "alsa-lib", "gcc-libs"],
    description = "Software synthesizer emulating pre-GM MIDI devices such as the Roland MT-32, CM-32L, CM-64 and LAPC-I (ALSA driver daemon)")
chaotic("munt-qt", "2.8.2-1.1", "4bc719db095a586acafa04dfa82b9cacb6192d6374b7edb1d7b67c41afa545be",
    needs = ["munt", "qt6-multimedia", "hicolor-icon-theme", "portaudio"],
    description = "Software synthesizer emulating pre-GM MIDI devices such as the Roland MT-32, CM-32L, CM-64 and LAPC-I (Qt GUI application)")
chaotic("munt-smf2wav", "2.8.2-1.1", "33edd5dc294f2fee3fa56319b42d76e7dfd5fe81c62c07931ce70962c1fa777c",
    needs = ["munt", "glib2"],
    description = "Software synthesizer emulating pre-GM MIDI devices such as the Roland MT-32, CM-32L, CM-64 and LAPC-I (smf2wav tool)")
chaotic("museeks", "0.23.4-1", "44e5cb8c99d7fa07633b085fe693d1f7d83d7e87db95f2a4904846de5338bb18", arch = "any",
    needs = ["webkit2gtk-4.1", "gtk3"],
    description = "🎵 A simple, clean and cross-platform music player.")
chaotic("musikcube", "3.0.5-1.2", "01c87f3df3aaccd928d9f7cdd9656dfe94dc5937fd2a91fb5fcf05e808e8f0c6",
    needs = ["faad2", "libogg", "libvorbis", "flac", "libmicrohttpd", "lame", "ncurses", "libpipewire", "pulse-native-provider", "libpulse", "libev", "alsa-lib", "curl", "ffmpeg", "taglib", "libgme"],
    description = "A terminal-based cross-platform music player, audio engine, metadata indexer, and server")
chaotic("mutter-performance", "49.0-1.2", "be648da7ab821a1f20012c07687a36b2124516cf178aa9b82e14de192cec7fc7",
    needs = ["at-spi2-core", "cairo", "colord", "dconf", "egl-wayland", "fontconfig", "fribidi", "gcc-libs", "gdk-pixbuf2", "glib2", "glibc", "glycin", "gnome-desktop-4", "gnome-settings-daemon", "graphene", "gsettings-desktop-schemas", "gtk4", "harfbuzz", "iio-sensor-proxy", "lcms2", "libcanberra", "libcolord", "libdisplay-info", "libdrm", "libei", "libgirepository", "libglvnd", "libgudev", "libice", "libinput", "libpipewire", "libsm", "libsysprof-capture", "libwacom", "libx11", "libxau", "libxcb", "libxcomposite", "libxcursor", "libxdamage", "libxext", "libxfixes", "libxi", "libxinerama", "libxkbcommon", "libxkbcommon-x11", "libxkbfile", "libxrandr", "libxtst", "mesa", "pango", "pipewire", "pixman", "python", "python-argcomplete", "python-dbus", "python-gobject", "startup-notification", "systemd-libs", "wayland", "xorg-xwayland"],
    description = "Window manager and compositor for GNOME")
chaotic("mutter-performance-devkit", "49.0-1.2", "fbb47114491a5aecc69dff0801a835839a877bd5eb744f540bc0162df6872ef3",
    needs = ["gcc-libs", "glib2", "glibc", "gtk4", "hicolor-icon-theme", "libadwaita", "libei", "libpipewire", "mutter"],
    description = "GNOME Mutter Development Kit")
chaotic("mutter-performance-docs", "49.0-1.2", "b44fd33e3a5c1edc4c55708b8da93821151bfd97c66fed60425bd49a4efadb6e",
    description = "Window manager and compositor for GNOME (documentation)")
chaotic("myman", "0.7.0-7.1", "1e0a205c6ce15d5888013ab6090d64414d98e88073eb5c659389875742f7f46f",
    needs = ["ncurses"],
    description = "Pacman clone with an ncurses and a \"graphic\" interface")
chaotic("mysql", "26.10.0.1-2", "fd8f758b3c417ca8833ef1d14b1bf10b1611c2ecf0611f5cce55093d3be17177",
    needs = ["mysql-clients", "libsasl", "zlib", "jemalloc", "libaio", "libtirpc", "icu", "lz4", "libevent", "systemd-libs", "zstd", "bash"],
    description = "Fast SQL database server, community edition")
chaotic("mysql-clients", "26.10.0.1-2", "d4d11e7349f2fd4f2e0f529027b0574d25d38b39ba20f7af937351994e8399d3",
    needs = ["libmysqlclient", "zlib", "openssl", "jemalloc", "libedit", "lz4", "zstd", "bash"],
    description = "MySQL client tools")
chaotic("mystiq", "25.04.17+1513-1.2", "531afa3249a17f9669cea8200d743079ef326139cf1709f22326489f765769e2",
    needs = ["ffmpeg", "libnotify", "qt6-base", "qt6-multimedia", "sox"],
    description = "FFmpeg GUI front-end based on Qt6")
chaotic("naiveproxy", "154.0.8037.49_5-1", "c9c40b82966ed2a7532c36a12229d106b9165f2ffee4ba6c5edb898b2d00c658",
    needs = ["gcc-libs", "glibc"],
    description = "A Proxy using Chrome's network stack to camouflage traffic with strong censorship resistence and low detectablility.")
chaotic("naps2", "8.6.1-1", "5bbffc3192d299065d1e153c9fc6eb1df9120d8b0121d8372803bedfce0caebc",
    needs = ["sane", "gtk3"],
    description = "NAPS2 - Not Another PDF Scanner. Scan documents to PDF and more, as simply as possible.")
chaotic("natron-bin", "2.5.0-1.1", "c680af5d5c7834a4adf09846036117068412c1ae79f256b72cf825b937c62978",
    needs = ["glu", "hicolor-icon-theme", "libxcrypt-compat"],
    description = "Node-graph video compositor")
chaotic("nats-server-bin", "2.15.3-1", "942e77ecc65e5d773be028e2655870d3615afb2cd7b95b525316b820c44e7773",
    description = "Simple, secure and high performance open source messaging system")
chaotic("nautilus-code-git", "0.5+56+g1589fe4-1", "afa2350247d0d9889e11ee050a054440e4d47688b1574d18c3d4d1ebfafd0c4e", arch = "any",
    needs = ["nautilus-python"],
    description = "Adds right-click menu items to open current folder in code editors")
chaotic("nautilus-open-any-terminal", "0.8.2-1", "246836ea094e0d08a15e255962367bd59c4e14495c4dd83dd9b115957531cf2b", arch = "any",
    needs = ["nautilus-python"],
    description = "context-menu entry for opening other terminal in nautilus")
chaotic("nbfc-gtk", "1.0.0-1", "ea0846810b5bc1c4809715f6466857ca1885ce990fa20a9d6ffb879de4a233d2", arch = "any",
    needs = ["nbfc-linux", "python-gobject", "gtk4", "polkit"],
    description = "Graphical User Interface (GUI) for NBFC-Linux (Gtk-based)")
chaotic("nbfc-linux", "1.1.0-1", "8cd36bd9bf86e5c186f82ad2a5ea2b8975bcd5a9959b208fa6a404c8417dd53c",
    needs = ["curl", "openssl", "acpica", "acpi_call", "libxml2", "lua", "stress-ng"],
    description = "Lightweight C port of NoteBook FanControl (no Mono required)")
chaotic("nbfc-qt", "1.1.0-1", "bc6cb3fcc5fa0e7dc0ac3b6c222eedd9a1537089349c00800fb9775ec1fb72c8", arch = "any",
    needs = ["nbfc-linux", "python-pyqt6", "polkit"],
    description = "Graphical User Interface (GUI) for NBFC-Linux (Qt-based)")
chaotic("nbtworkbench-git", "1.6.2.r41.g3f387c4-1", "1933b7b2bd9c522bc052fae6a891f6ae173c700a211185be3cba5077b701ff41",
    needs = ["hicolor-icon-theme", "libgcc"],
    description = "A modern editor for Minecraft's NBT data format")
chaotic("nchat", "5.21.36-1", "63c1222f95b53f8cefe9f8a660295b91ba93a4894c5c9a09af830f95aa26482f",
    needs = ["file", "ncurses", "openssl", "python", "sqlite", "zlib"],
    description = "Console-based chat client with support for Telegram")
chaotic("nchat-git", "5.21.36.r1.gab3e6c0-1", "bc3817566cb4caa4042e3cd1895a849e869eed605d4d1078083681d3c8b7e994",
    needs = ["file", "ncurses", "openssl", "python", "sqlite", "zlib"],
    description = "console-based chat client with support for Telegram")
chaotic("ncurses5-compat-libs", "6.6-3", "aaf1290a895baa32e0109d6cd9ec6ab87f8820dcc076ae1d629df1f64b852207",
    needs = ["glibc", "gcc-libs", "bash"],
    description = "System V Release 4.0 curses emulation library, ABI 5")
chaotic("ndiff-git", "7.993.r39.g049fc8a-1", "5011f8bf78c730f97ac3aaa86a3819ccdf4ba6ecb0f562f451f88b22e51fffe2", arch = "any",
    needs = ["python"],
    description = "Compare two Nmap XML files and display a list of their differences")
chaotic("neard", "0.20-1", "09c001bdd503d4a6bf67195328ca09752f93d12db7f00b35299b8714d5a7187a",
    needs = ["dbus", "libnl", "glib2", "glibc"],
    description = "Intel's Near Field Communication manager")
chaotic("needrestart", "3.11.1-1", "0633ed41887e6f87c96366e4b7e73fb54866aa898cf2fb9d6756bbcb7cb66088", arch = "any",
    needs = ["perl-module-find", "perl-term-readkey", "perl-proc-processtable", "perl-sort-naturally", "perl-module-scandeps", "perl-libintl-perl"],
    description = "Restart daemons after library updates.")
chaotic("nemo-engrampa", "6.8.0-1", "040593141b1d1a002da1f5b4184bf5bc53d86520cff992bc7826feaeffb29088",
    needs = ["nemo", "engrampa"],
    description = "Archive management plugin for Nemo using engrampa")
chaotic("neo-candy-icons-git", "r76.e547516-1", "a9f440cddb37cd74ed57536527ca37ed9051969a54f45ec726530f6aec8c2f04", arch = "any",
    description = "Neo candy icons (git version)")
chaotic("neo-matrix-git", "r34.6ba93ac-1.2", "7ed102fd002dc139f29baa7317495e30c7e4604cf8d23b6fdcb28871fa64e43b",
    needs = ["ncurses", "ttf-hanazono"],
    description = "Simulates the digital rain from \"The Matrix\" (cmatrix clone with 32-bit color and Unicode support)")
chaotic("neohtop", "1.2.0-1", "223313b25858a3a046f81a15f97baddce67dc0f66c1cc15f1ffe97e31691a6c2",
    needs = ["gtk3", "webkit2gtk-4.1"],
    description = "Blazing-fast system monitor for desktop")
chaotic("neovide-git", "0.17.7.r1.ge91965a4-1", "6eeb6ce83197eda9713f19f8f57355b89180a707e8117d62203679d651bcadd0",
    needs = ["gcc-libs", "glibc", "fontconfig", "freetype2", "hicolor-icon-theme", "libglvnd", "neovim", "sndio"],
    description = "No Nonsense Neovim Client in Rust")
chaotic("neovim-git", "0.14.0.r17.g16d361dbec-1", "a964378bc21c7b0ae7e2c092da717f2970f8d6c592bd02563b8a5ddf895efc30",
    needs = ["libluv", "libutf8proc", "libuv", "lua51-lpeg", "luajit", "msgpack-c", "tree-sitter", "unibilium"],
    description = "Fork of Vim aiming to improve user experience, plugins, and GUIs")
chaotic("neovim-nightly-bin", "0.14.0+dev+76+g0c941b0332-1", "4bfcde96c53b3ac74b7dc2ca60463ed3e9fab187e48579677162f4d18bde6f2f",
    needs = ["glibc", "hicolor-icon-theme", "libgcc"],
    description = "Fork of Vim aiming to improve user experience, plugins, and GUIs (nightly build)")
chaotic("neovim-plug", "0.14.0-1.1", "b2d43f95d2450c50863140a8a391f5d3c187eab65f91529ed733acc61730b0b8", arch = "any",
    needs = ["gvim"],
    description = "A Neovim plugin manager")
chaotic("neovim-plug-git", "0.14.0.r19.4c4e56b-1", "681d344df2f9eaabdf2c95ba6ffc4c62ae3a0745e15c07e18b6c62a7d275969d", arch = "any",
    needs = ["neovim"],
    description = "A minimalist Vim plugin manager")
chaotic("neovim-remote", "2.5.1-1.6", "0318d48a9dec2bfab9329409ea88db72985c57827f919bdbce33582dd58a44c5", arch = "any",
    needs = ["python-pynvim", "python-psutil"],
    description = "Support --remote and friends for Neovim")
chaotic("neovim-symlinks", "5-1.1", "f25430d58e591d6f89ad2030a6d95c323396850366b54f1e9eb92b7ab5aed08a", arch = "any",
    needs = ["neovim", "bash"],
    description = "Runs neovim if vi or vim is called")
chaotic("nerd-fonts-inter", "4.1_3.5.1-2", "a9b5a3b37f1ad06608d927df35a20d30de532ba1586b4b383a8329527456b3ef", arch = "any",
    description = "Inter Font, patched with the Nerd Fonts Patcher")
chaotic("nerd-fonts-noto-sans-mono", "3.2.1-1.1", "e88397a99f5a1d8005071528decb65bb4208037efe4104e53a9eaa1f819c046c", arch = "any",
    description = "Noto Sans Mono fonts, patched with Nerd Fonts Patcher")
chaotic("nerdfix", "0.4.2-1", "b16ed778c505ef159e2a4c5f227468e5040acd15d4549505e7e65951294fac68",
    description = "nerdfix helps you to find/fix obsolete Nerd Font icons in your project.")
chaotic("nestopia-git", "2.0.0.r23.g953bc5a-1", "ae18e0b771fbee4970de525d2ae60c1c6c5e9c2a0363d33c8b1ca4ef311b6262",
    needs = ["hicolor-icon-theme", "libarchive", "libepoxy", "qt6-base", "sdl3", "speexdsp"],
    description = "High-accuracy NES/Famicom emulator")
chaotic("netbird", "0.85.2-1", "3ad24b0859a38e26db88cbe9d407629de614a5582e8269a6778c1ceb10e45be3",
    needs = ["glibc"],
    description = "WireGuard-based overlay network: client")
chaotic("netbird-server", "0.85.2-1", "a86757b358bbd7e54221cb95ab8dc51f23c4147e07b384e245a477cad1499e75",
    needs = ["glibc", "ca-certificates"],
    description = "WireGuard-based overlay network: single-binary server")
chaotic("netlistsvg-git", "1.0.2.r11.gd3518f1-1.1", "c1a1f27d3404c45a9ed57aafe450cb8f88e06be66f22b6279dc34500f08394fd", arch = "any",
    needs = ["nodejs"],
    description = "Draws an SVG schematic from a yosys JSON netlist")
chaotic("network-manager-applet-nolibappindicator", "1.36.0-1.3", "d6937bf74d3662647acfe1c1865f2ba01833636b1a4086bdf45d5b61639d49fa",
    needs = ["libmm-glib", "libnma", "libsecret", "networkmanager", "nm-connection-editor"],
    description = "Applet for managing network connections")
chaotic("networkmanager-dmenu-git", "r285.acedf1a-1", "768f05d6a4104168934558cd96abc5d0704cde9b4f05b6d89c1fda712e9894ec", arch = "any",
    needs = ["python", "networkmanager", "python-gobject"],
    description = "Control NetworkManager via dmenu")
chaotic("networkmanager-iwd", "1.58.1-1", "6642c1697927618d4da926d1309ba4a3b90ba1109297864211fca3ae72eddf95",
    needs = ["audit", "bash", "curl", "glib2", "glibc", "iproute2", "jansson", "libbpf", "libgcc", "iwd", "libmm-glib", "libndp", "libnewt", "libnm-iwd", "libpsl", "libteam", "mobile-broadband-provider-info", "nspr", "nss", "readline", "slang", "systemd-libs"],
    description = "Network connection manager and user applications; using iwd backend instead of wpa_supplicant")
chaotic("newaita-icons-git", "r929.c2b596b09-1", "7736d478808257eaa23d9752b26061f06964b4a21360d40e4d74dedf5249dfbd",
    description = "Newaita icon theme is a Linux icon theme combining old style and color of material design. Request icons: https://store.kde.org/p/1243493/ Make a small donation to support the project: http://bit.do/Donate-Newaita-Paypal")
chaotic("nextcloud-client-git", "35.0.6.r1018.g15c22dd-1", "69fa51fac9674e4548bebe8e75b3b071e53a55adb02db36e5cef2f4834689775",
    needs = ["karchive", "kdsingleapplication", "kguiaddons", "libcloudproviders", "libp11", "qt6-5compat", "qt6-svg", "qt6-webengine", "qt6-websockets", "qtkeychain-qt6"],
    description = "Nextcloud desktop client")
chaotic("nextdns-unprivileged", "1.50.2-1", "32b242e98d5140875aa043c7d8932cf4ce9362c92cbcc97288e206b491af03da",
    description = "NextDNS DNS-over-HTTPS client running as unprivileged user")
chaotic("nextpnr-git", "0.11.1.r84.g5e1b0f1-1", "fe1d544315ab4e5549bd72e5d67231c2ac46d795b463b456d96547e13713cc82",
    needs = ["boost-libs", "python", "qt6-base"],
    description = "Portable FPGA place and route tool")
chaotic("nextpnr-xilinx-git", "2:r2996.8f178fc6-1.5", "35f037fbb6d0f83fbfac70987c37e60596581664edde0c1132972b5c7a4cfe6b",
    needs = ["python", "boost-libs"],
    description = "nextpnr portable FPGA place and route tool - for Xilinx")
chaotic("nexus-launcher", "0.6.1-1", "b58c1f4dcef843387430e55227307e362ea1b0301325e23c41b1caa379762df3",
    needs = ["fontconfig", "gtk3", "libx11", "libxcursor", "libxi", "libxkbcommon", "libxkbcommon-x11", "openssl-3", "python", "wayland", "xdg-desktop-portal", "xdg-utils"],
    description = "Xbox-inspired launcher for Microsoft Store PC games on Linux, built on Xodus")
chaotic("nghttp2", "1.71.0-1.1", "9eca47e888a9413d0f69d6cf5c2cdfac8df966b06206aaf767d6ba727982337a",
    needs = ["openssl", "libev", "zlib", "c-ares", "libxml2", "systemd-libs", "jansson", "jemalloc", "libnghttp2"],
    description = "Client, server and proxy programs from the nghttp2 library")
chaotic("nginx-mainline-mod-auth_pam", "1.5.5-1.2", "f87c8006531fe6de4c7c47eddd1d50ad45b1ef27d9aebaca766f85b2af0ca8d3",
    needs = ["nginx-mainline", "pam"],
    description = "Nginx mainline module to use PAM for simple http authentication")
chaotic("nginx-mainline-mod-brotli", "1:1.0.0rc-5.3", "86fa7f306fa61d026959afce85ca5c4c95eca5f90398785f8fccf750d5e1a489",
    needs = ["nginx-mainline", "brotli"],
    description = "Brotli compression filter module for mainline nginx")
chaotic("nginx-mainline-mod-dav-ext", "3.0.0-21.6", "af0f9c2fcae2e4dfc3474a32790d8dda50fc1f5be7412a397532de8e4e602412",
    needs = ["nginx-mainline", "libxslt"],
    description = "Nginx mainline module with support for missing PROPFIND and OPTIONS WebDAV methods")
chaotic("nginx-mainline-mod-echo", "0.61-37.2", "0ea9fe1b451f5a94040c9ba14ae8dd873838bad38bae1a535a26f73a7fabff3d",
    needs = ["nginx-mainline"],
    description = "Directives \"echo\", \"sleep\", \"time\" and more (module for mainline nginx)")
chaotic("nginx-mainline-mod-fancyindex", "0.6.0-1", "13cd65f2199321c33c571e9a918c06299899e739047b49725456ab3217529507",
    needs = ["nginx-mainline"],
    description = "Fancy index module for the nginx-mainline web server")
chaotic("nginx-mainline-mod-headers-more", "0.39-1", "9009f339fe84e22f14767f5ebbcc26f453b352c4bab35c11c1a30b40e7acb30a",
    needs = ["nginx-mainline"],
    description = "Set and clear input and output headers (module for mainline nginx)")
chaotic("nginx-mainline-mod-lua", "1:0.10.31-1", "4038a78030652eeea4b935e7450ecb16b82d36229090285ad77661b5f02cd3dd",
    needs = ["nginx-mainline", "nginx-mainline-mod-ndk", "luajit", "lua-resty-core", "pcre2"],
    description = "Lua script engine module for mainline nginx")
chaotic("nginx-mainline-mod-ndk", "0.3.4-1", "9867bdfb3004a776eb2db3f2edf9b9ce3b9629fd01b2672303bfb0dcd48c2fe3",
    needs = ["nginx-mainline"],
    description = "Module for mainline nginx that adds generic tools that module developers can use")
chaotic("nginx-mainline-mod-njs", "0.9.8-1", "e8b7f99b2fd9358531b22e23e5f856efbd4340d37f0d86c6ae0658c410df4569",
    needs = ["nginx-mainline", "libxslt"],
    description = "nginScript module for mainline nginx")
chaotic("ngrok", "3.39.16-1", "12b19077331a449d8fb23c160d47c674d07f597e03032f962710f5190e83ec40",
    description = "A tunneling, reverse proxy for developing and understanding networked, HTTP services")
chaotic("nheko-git", "0.12.1.1.r105.gb15dcd13-1.2", "aaf92d6778e6f84261d3ea6973a9a388035b158198d29d977f075dfbc045c077",
    needs = ["qt6-base", "lmdb", "qt6-multimedia", "qt6-svg", "qt6-declarative", "qtkeychain-qt6", "cmark", "openssl", "hicolor-icon-theme", "gstreamer", "gst-plugins-base", "gst-plugins-good", "gst-plugins-bad", "gst-plugin-qml6", "gst-plugin-pipewire", "libnice", "libolm", "spdlog", "curl", "libevent", "pkgconf", "re2", "kdsingleapplication"],
    description = "Desktop client for the Matrix protocol")
chaotic("nicotine-plus-git", "3.3.10.r1444.g3f2e446-1", "b1bf20dc6019c344842a38d1f5adf9a784964ba00ff6a5554e4115f129abfbf6", arch = "any",
    needs = ["gtk4", "python-gobject"],
    description = "A graphical client for the SoulSeek peer-to-peer system")
chaotic("niri-git", "26.04.r385.g5e10102-1", "5b395d2e2988cc24a588322fe36538f9f78ac2bb879f5d400d3b169bdd5aefc7",
    needs = ["cairo", "glib2", "libdisplay-info", "libinput", "libpipewire", "libxkbcommon", "mesa", "pango", "pixman", "seatd", "systemd-libs", "xdg-desktop-portal-wlr"],
    description = "Scrollable-tiling Wayland compositor")
chaotic("nix-init", "0.3.6-1", "615296a18399b12daba7ac414c167ddc418ef57d60732da1908296f03aee7c7b",
    needs = ["gcc-libs", "openssl", "curl", "bzip2", "zlib", "nurl", "sqlite"],
    description = "Generate Nix packages from URLs with hash prefetching, dependency inference, license detection, and more")
chaotic("nix-user-chroot", "2.1.1-2", "e9dc05a4c71ccbf6c7627cf54ec065e3775d7a2090b0eb98cdf42e529c699346",
    description = "Run and install nix as user without root permissions.")
chaotic("nixpacks", "1.41.0-1", "027362735418630e03c7ebb3a96448f211c8fcf53428fe2ae6816b0cb6821541",
    needs = ["gcc-libs", "glibc", "docker"],
    description = "App source + Nix packages + Docker = Image")
chaotic("nm-eduroam-ufscar", "20260825-1", "21b558865f44bd607772a770185c7e7acb232c3a44a4d8b5d5e78a9dc7c17dee", arch = "any",
    needs = ["networkmanager"],
    description = "NetworkManager pre-installed eduroam connection with ufscar.br domain.")
chaotic("nm-iwd-cloud-setup", "1.58.1-1", "471beb7e3ea15999c126b0d1c5fc2ed6d1806379d47cc6210693dc6a8b3f3e3d",
    needs = ["bash", "curl", "glib2", "glibc", "jansson", "libgcc", "libnm", "networkmanager-iwd"],
    description = "Automatically configure NetworkManager with iwd backend in cloud")
chaotic("nm-tray", "0.5.1-1.1", "189e96f544eab843a3e4e6b031dc1bb95c65aab0c83d17f72af65934584904a3",
    needs = ["networkmanager-qt"],
    description = "Simple Qt-based frontend for NetworkManager with icon in system tray")
chaotic("nmap-git", "7.993.r39.g049fc8a-1", "54b4a07f3ac1eb3fb636bd752d942976a7d89599ce80ab991feeef83f3154f0a",
    needs = ["libpcap", "libssh2", "lua54", "openssl", "pcre2", "zlib"],
    description = "Utility for network discovery and security auditing")
chaotic("nnn-icons", "5.3-1", "88f94bd57bdd4312dd3b83c7b7819ce575cbf3a3c10bbae9043db8b836668f0a",
    needs = ["icons-in-terminal-git", "hicolor-icon-theme"],
    description = "The fastest terminal file manager ever written. (with icon support)")
chaotic("nnn-nerd", "5.2-1", "d3808bdc6bef6e404ba8b452f46bdb0d4fbc9194b6e3305755431ecdf3228ce5",
    needs = ["bash"],
    description = "The fastest terminal file manager ever written (with icon support using a patched nerd font).")
chaotic("noctalia-git", "1:5.8.0.r6679.g98966b3fb-1", "934a09e680443a92a0904ee6a8172a102e0bbdbed249cb49ec00b9e48e3d7420",
    needs = ["cairo", "curl", "fontconfig", "freetype2", "gcc-libs", "git", "glib2", "glibc", "jemalloc", "libglvnd", "libical", "libjxl", "libpipewire", "libqalculate", "librsvg", "libsecret", "libsndfile", "libsodium", "libwebp", "libwireplumber", "libxkbcommon", "libxml2", "md4c", "pam", "polkit", "pango", "sdbus-cpp", "tomlplusplus", "wayland"],
    description = "A sleek, customizable desktop shell crafted for Wayland")
chaotic("noctalia-greeter-git", "1.7.3.r345.g6d716f502-1", "a29ae0b741c3c1bb1c281c57e740f9df216e432b744f5ed44636b5ae48a76b3f",
    needs = ["bash", "cairo", "dbus", "fontconfig", "freetype2", "gcc-libs", "glib2", "glibc", "greetd", "libglvnd", "libinput", "libjxl", "librsvg", "libwebp", "libxkbcommon", "libxml2", "pango", "tomlplusplus", "wayland", "wlroots0.20"],
    description = "Minimal greetd greeter matching the look and feel of Noctalia Shell")
chaotic("nodejs-cross-env", "10.1.0-1", "cfa2a37708b2324a225595aeb97c0c773d18a342e1225b9b3e275e81ef05024f",
    needs = ["nodejs"],
    description = "Node cross platform setting of environment scripts")
chaotic("nodejs-intelephense", "1.18.5-1", "98252aa1f5d105b0800e3bde571d62d07700e6218385ba2b8f62b8901e2a9526", arch = "any",
    needs = ["nodejs"],
    description = "Intelephense is a PHP language server adhering to the Language Server Protocol.")
chaotic("nodejs-nativefier", "52.0.0-1.1", "73bcaf84481a9aa5e0ad0c89023dab7987eb8712b6331acfc545f8d3e054dbc5", arch = "any",
    needs = ["nodejs", "unzip"],
    description = "A command-line tool to easily create a desktop app for any web site with minimal configuration")
chaotic("nohang", "0.3.0-2", "1c1c135efcc92422ce35d793bb8bbffbf7cf31b8b96bc7fd2ad6f0e860f5f217", arch = "any",
    needs = ["python", "systemd-compat"],
    description = "A sophisticated low memory handler.")
chaotic("noisetorch", "0.12.2-5", "f2730d8d1eb6152587775e8c13cc05add632cf0a22bfe9336fe2d2dfc590d9af",
    needs = ["pulse-native-provider", "polkit", "hicolor-icon-theme"],
    description = "Real-time microphone noise suppression on Linux.")
chaotic("noisetorch-git", "0.12.2.r47.g6d895f3-1", "f8eae4d2ed09907b0af9795eb9ff7781670dd38fc9ecbbb1364f871a4d4791c5",
    needs = ["polkit", "hicolor-icon-theme"],
    description = "Real-time microphone noise suppression on Linux.")
chaotic("nomachine", "9.8.2-1", "4480e81b18d3f4842314eaf05d62a76f4201c61bd680f3bf7b376ac08a10a12c",
    needs = ["bash", "openssh", "nawk", "polkit", "rpm-tools", "dkms"],
    description = "Remote desktop application")
chaotic("nomacs", "1:3.23.5-1", "3f5171cbbfdff18280828cb668c05a03ee19be4bd969961584d52ddeb1152fe2",
    needs = ["exiv2", "glibc", "hicolor-icon-theme", "libgcc", "libglvnd", "libraw", "libstdc++", "libtiff", "libxcb", "opencv", "qt6-base", "qt6-svg", "quazip-qt6"],
    description = "A Qt image viewer")
chaotic("non-euclidean-git", "r38.5e1923e-1.1", "4e4d4f48a326884b3371a2d2d8d1ee4c5f046f597815dbdae4770ac91e1af306",
    needs = ["glew", "sdl2-compat"],
    description = "Tiny Non-Euclidean engine")
chaotic("nordic-bluish-accent-standard-buttons-theme", "2.2.0-1.2", "aa711cdcf9d5b627ed183441cc661a62cd316691debd6497ae673d4ad44de90e", arch = "any",
    description = "Nord-derived themes for GTK and other platforms")
chaotic("nordic-bluish-accent-theme", "2.2.0-1.2", "36ae85ea66b4568191fb866776956d0ce9091055f9d9b91aec62617c3c37ae09", arch = "any",
    description = "Nord-derived themes for GTK and other platforms")
chaotic("nordic-darker-standard-buttons-theme", "2.2.0-1.2", "225aa245cba6e2afb9ef8cb6222b3028079fb3653c493d53109cca6ebdf81fc7", arch = "any",
    description = "Nord-derived themes for GTK and other platforms")
chaotic("nordic-darker-theme", "2.2.0-1.2", "a648a221cd597327ff12546496ec03e98f2b50955e3adc3e156db2796ed4f4b3", arch = "any",
    description = "Nord-derived themes for GTK and other platforms")
chaotic("nordic-polar-standard-buttons-theme", "2.2.0-1.2", "ec9ae78e5d2722771854bb5d8837be1d05fa5c34015729421f9d753e19bb60b5", arch = "any",
    description = "Nord-derived themes for GTK and other platforms")
chaotic("nordic-standard-buttons-theme", "2.2.0-1.2", "f2fc6905a43aed33c25acef6731a8dfc80a2e054c693cc354397cf71fdff1308", arch = "any",
    description = "Nord-derived themes for GTK and other platforms")
chaotic("nordic-theme", "2.2.0-1.2", "b301df9c02e70783c8efe6f7e717621016a30ab74afe73fd75753ffb426230ea", arch = "any",
    description = "Nord-derived themes for GTK and other platforms")
chaotic("nordic-theme-git", "2.2.0.r184.gbe5bda3-1", "962068980c556dc8599d720ec48068bfef600818dc18254c9ea8585eeddc5a38", arch = "any",
    description = "Nord-derived themes for GTK and other platforms")
chaotic("nordvpn-bin", "6.2.1-1", "d9b661f19b5143b29bc60c06cd8e4665233dc198623082c12b07137fc0b3fdf6",
    needs = ["libxslt"],
    description = "NordVPN CLI tool for Linux")
chaotic("nordvpn-gui", "6.2.1-1", "278031908bc6177c8647e663133e9a455eb455d474d08bd6e46b62304b596da5",
    needs = ["nordvpn-bin", "gtk3", "hicolor-icon-theme"],
    description = "GUI for NordVPN")
chaotic("nordzy-icon-theme-git", "1.8.7.r23.g53d70e6-1", "0de111ce52ba093564a821685147aab46ecf1a23c5b86827eed90c702d7bccfb", arch = "any",
    description = "An icon theme based on WhiteSur and Numix with Nord colors")
chaotic("normcap", "0.6.0-3.1", "903ebae0a15d9e93df63ed45b5a41adac54a17d968773bec3b0d1e6dcc36f00b", arch = "any",
    needs = ["hicolor-icon-theme", "leptonica", "libnotify", "pyside6", "python-jeepney", "python-pytesseract", "python-zxing-cpp", "shiboken6"],
    description = "OCR powered screen-capture tool to capture information instead of images")
chaotic("notepadnext", "0.14-1.2", "7c31eb42d060195f2e0a06e311ae5c1ab376cead225f295a2c49664cdd4a92db",
    needs = ["libgcc", "libstdc++", "glibc", "libxcb", "qt6-5compat", "hicolor-icon-theme", "qt6-base"],
    description = "Cross-platform reimplementation of Notepad++")
chaotic("notes", "2.3.1-5.6", "33e4b7e5051884af6ce40a766134cdac2c0ad3f84d2d86bd116b994a672d30d1",
    needs = ["libx11", "gcc-libs", "glibc", "hicolor-icon-theme", "qt6-base", "qt6-declarative"],
    description = "Note taking application, write down your thoughts")
chaotic("notesnook-bin", "3.4.12-1", "40e341098f6090a339a828ee7ec4230862b3ab53fc8ac6852314ce07db66dfe1",
    needs = ["alsa-lib", "gtk3", "hicolor-icon-theme", "libappindicator-gtk3", "libindicator-gtk3", "libnotify", "libxss", "libxtst", "mesa", "nss"],
    description = "A fully open source & end-to-end encrypted note taking alternative to Evernote (binary release)")
chaotic("noto-color-emoji-fontconfig", "1.0.0-2", "2812cec19d2daa23ab4e7cea0234df71c129203989271c40ae77f6d3033f9493", arch = "any",
    needs = ["noto-fonts-emoji"],
    description = "Fontconfig to enable Noto Color Emoji fonts where emojis can be displayed")
chaotic("notorious-git", "0.4.r8.g1cf8751-1.7", "dd1abfd2820ae23a8d7831e0317ebf7f36f8947716534e1a8c645a3f4af177cb", arch = "any",
    needs = ["gtk3", "python", "libhandy", "python-gobject", "gobject-introspection", "gtksourceview4"],
    description = "Keyboard centric notes")
chaotic("notparadoxlauncher", "1.3.1-4", "0bb9d0eceae716e5449b4abe86d08bf22b10789686f304f4573659c5feca0bdd",
    needs = ["qt6pas"],
    description = "Alternative for Paradox Launcher (QT6)")
chaotic("nouveau-fw", "340.108-1.1", "68c5762352202b16fc6ab85e22391e8156e005ba795d57b25153929dca9c21a0", arch = "any",
    description = "This package provides video & pgraph firmwares for all NVIDIA chipsets that need them")
chaotic("nsnake-git", "3.0.1.r50.gd018237-1", "cfb99e12b92acb1dbea08fa3d1f4d9e2a4047aab993cc46f63964307d3ea611b",
    needs = ["ncurses"],
    description = "The classic snake game with textual interface.")
chaotic("nspawn", "3.4.0-1", "8d124033bc1586699b66220dfd9643efec2c96a158e78c99eeb380274e84711b",
    needs = ["systemd-compat", "glibc", "gcc-libs", "iproute2", "nftables"],
    description = "Docker-like management of systemd-nspawn machines: OCI images from a hub, shared layers, a bridge network, driven over D-Bus")
chaotic("nspawn-git", "3.4.0.r0.g4e6e528-1", "1cabad71ac18cc259a181f747cfb27c6573ac9be4c81b4d41d6524c2da3bd1ab",
    needs = ["systemd-compat", "glibc", "gcc-libs", "iproute2", "nftables"],
    description = "Docker-like management of systemd-nspawn machines: OCI images from a hub, shared layers, a bridge network, driven over D-Bus")
chaotic("ntfs2btrfs-git", "20260810.r4.gec9a40a-1", "5ae75f6a3b97af7fea6665d98f74b228ef479a54d308ba8560627e70e5b598c1",
    needs = ["fmt", "zlib", "lzo", "zstd"],
    description = "In-place conversion of Microsoft's NTFS filesystem to the open-source filesystem Btrfs")
chaotic("ntfsprogs-plus", "1.0.0-4", "1042b2b77cc12989cc4352ecb211685eddc464b7a4c4cb22471a714bb1a25085",
    needs = ["util-linux-libs", "hwinfo"],
    description = "NTFS filesystem utilities.")
chaotic("ntfysh", "2.38.4-1", "b8bf04508bfae24bb5cb703c3fc80cf5ddc05bf9c3c45c960d30e242347d460e",
    description = "Send push notifications to your phone or desktop using PUT/POST")
chaotic("ntsc-rs", "0.9.7-2", "e8d074154ebcc0ad65ae158baf4e227b26ed0b02db812f79a1fe195ae0632e20",
    needs = ["glibc", "gst-plugins-base-libs", "libwebp", "glib2", "libgcc", "gstreamer", "hicolor-icon-theme", "fontconfig", "openssl"],
    description = "Free, open-source VHS effect. Standalone application.")
chaotic("ntsc-rs-gui-git", "0.9.7.r740.54c6e8e-1", "91fcc775388562727ee8d3229c8adc0f8ed7a3bfc92da36fff290cc3f9d435b7",
    needs = ["glibc", "glib2", "libgcc", "fontconfig", "gstreamer", "gst-plugins-base-libs", "hicolor-icon-theme", "openssl", "libwebp"],
    description = "A video effect which emulates NTSC and VHS video artifacts.")
chaotic("nudelta", "0.10.0-1", "5289bc9182294ae9f4c6ea765748f5fa82437d0f18bf03096f37da64efafc789",
    needs = ["electron", "hicolor-icon-theme"],
    description = "Open source NuPhy Console alternative")
chaotic("numbat-git", "1.24.0.r5.ge8abf32b-1", "13c6ab48e1e4d678c732390236d4492bde01209684fbd4e215506b90b2badf96",
    needs = ["glibc", "libgcc"],
    description = "A statically typed programming language for scientific computations with first class support for physical dimensions and units")
chaotic("numix-circle-icon-theme-git", "26.02.21.r0.g6d4a4aad-1", "0faf02cb2b94ba6b1caf61b2da7f33d4068be1a5a4719c2387f6f2937de10bd3", arch = "any",
    needs = ["numix-icon-theme-git"],
    description = "Circle icon theme from the Numix project")
chaotic("numix-icon-theme-git", "25.12.15.r1.gc876b6332-1", "c0e244c32e0bb0eeefaa6485e22c318d674eddaeb664d074ecf0929eaa395347", arch = "any",
    needs = ["gtk-update-icon-cache"],
    description = "Base icon theme from the Numix project")
chaotic("nurl", "0.4.1-1", "be1adcca020f53ee8ca6c90b97fe56b0fb679e29e6a399fb9bd0d37102e10111",
    needs = ["glibc", "libgcc"],
    description = "Generate Nix fetcher calls from repository URLs")
chaotic("nuvio-desktop-bin", "0.1.44beta-1", "2ada1b33d940923716782956d43fc8242a85c8c9b835d30be361e0790ab989b3",
    needs = ["alsa-lib", "brotli", "bzip2", "expat", "fontconfig", "freetype2", "gcc-libs", "glib-networking", "glibc", "gst-libav", "gst-plugins-good", "libglvnd", "libpng", "libx11", "libxcomposite", "libxext", "libxi", "libxrender", "libxtst", "mpv", "webkit2gtk-4.1", "xdg-utils"],
    description = "Desktop media app to browse, organize, and play media from sources you add")
chaotic("nvchad-git", "r35.e3572e1-1", "72a1f29899ced39ca443bf159adf5d6955f226cd1ac1263515c73028fafdbc51", arch = "any",
    needs = ["neovim", "xclip", "ripgrep", "ttf-jetbrains-mono-nerd"],
    description = "NvChad is a neovim config written in lua aiming to provide a base configuration with very beautiful UI and blazing fast startuptime.")
chaotic("nvidia-340xx", "340.108-39", "a41ab194d731b06e3cba6dd90942c262132fd1a4cde5779ee142ef8bb40149bd",
    needs = ["linux", "nvidia-340xx-utils", "libglvnd"],
    description = "NVIDIA drivers for linux, 340xx legacy branch")
chaotic("nvidia-340xx-dkms", "340.108-39", "734742bd6ad2d7a21531e33d66e30e5b22bd7a3d857335af0d7382b2c8fdc002",
    needs = ["dkms", "nvidia-340xx-utils", "libglvnd"],
    description = "NVIDIA driver sources for linux, 340xx legacy branch")
chaotic("nvidia-340xx-lts", "340.108-10", "9464c63e44941e81bc4ed7478cfa0ec599eb0046378690f9b188d0c4552dec20",
    needs = ["linux-lts", "nvidia-340xx-utils", "libglvnd"],
    description = "NVIDIA drivers for linux-lts, 340xx legacy branch.")
chaotic("nvidia-340xx-lts-dkms", "340.108-10", "e3c3208d4dee0ea5dd54f3176b81e75ba22b3c1aadb595d1ade332f1f0a53f39",
    needs = ["dkms", "nvidia-340xx-utils", "libglvnd"],
    description = "NVIDIA driver sources for linux-lts, 340xx legacy branch")
chaotic("nvidia-340xx-settings", "340.108-2.3", "22c53e1daabd3e2222df51d6d7e1454ba8e8f203687515ae2f6f0f0b37d2a18d",
    needs = ["jansson", "gtk3", "libxv", "libvdpau", "nvidia-340xx-utils", "libxnvctrl-340xx"],
    description = "Tool for configuring the NVIDIA graphics driver, 340xx legacy branch")
chaotic("nvidia-340xx-utils", "340.108-2.5", "3cc03350e71fd5c50dc7ccf03cd4c36bd46aa887155b7e5b19c9c930c14725c6",
    needs = ["xorg-server"],
    description = "NVIDIA drivers utilities")
chaotic("nvidia-390xx-dkms", "390.157-24", "051455172f3dc848c3f24fd4ca2d3aa466f699b696f3cd35df9af5bcea895c3c",
    needs = ["dkms", "nvidia-390xx-utils", "libglvnd"],
    description = "NVIDIA drivers - module sources")
chaotic("nvidia-390xx-settings", "390.157-1.5", "78bd06cbf18c8147a7b960dd1913aa55a21c424a0d66c21801d2aed6efe4001f",
    needs = ["jansson", "gtk3", "libxv", "libvdpau", "nvidia-390xx-utils", "libxnvctrl-390xx"],
    description = "Tool for configuring the NVIDIA graphics driver, 390xx legacy branch")
chaotic("nvidia-390xx-utils", "390.157-24", "8a3973c26daaddb6a1d6b71dba78c89df6f596600e52b9899fa018acd386404e",
    needs = ["xorg-server", "libglvnd", "egl-wayland"],
    description = "NVIDIA drivers utilities")
chaotic("nvidia-470xx-dkms", "470.256.02-8.05", "7700c33e2a68a87f1d1317a947d7232c71e3f50b1250cbce2ba6f5042b1970de",
    needs = ["dkms", "nvidia-470xx-utils", "libglvnd"],
    description = "NVIDIA drivers - module sources")
chaotic("nvidia-470xx-settings", "470.256.02-3.3", "25e023b69f83af2692fcf3acd0dbd0f2845721f39163054eff19eb05c7de6505",
    needs = ["jansson", "gtk3", "libxv", "libvdpau", "nvidia-470xx-utils", "libxnvctrl-470xx"],
    description = "Tool for configuring the NVIDIA graphics driver")
chaotic("nvidia-470xx-utils", "470.256.02-8.05", "13fede68a7cf9546625238ab874fbaf9dafd105f91c682ddc8ab334aa87f6f49",
    needs = ["xorg-server", "libglvnd", "egl-wayland"],
    description = "NVIDIA drivers utilities")
chaotic("nvidia-exec", "0.3.2-1.1", "2f5314ab1706455f365be86c4fb44c1b031b8fa57acfb4ac3fc8c5d1ce14a054",
    needs = ["nvidia-open", "python", "lshw", "lsof"],
    description = "Run programs in nvidia optimus setups with power management for Xorg and Wayland without log out")
chaotic("nvidia-patch-git", "r1267.5acfc6d-1", "8e6667a2e963bfc717a21646e597ef729de64c3e738d3fac52b60d1144d35af3",
    needs = ["nvidia-utils"],
    description = "apply nvidia-patch by keylase automatically, unlock nvfbc and nvenc limit")
chaotic("nvim-ghost-git", "0.5.3.r2.gbdba2a8-1", "c642c9d69adb9b34186f6a4539c4e0c4ead76ea03a196d2319dba6d34109468d", arch = "any",
    needs = ["neovim"],
    description = "Use your text editor to write in your browser. Everything you type in the editor will be instantly updated in the browser. This is the nvim-only plugin (git version)")
chaotic("nvim-yarp-git", "r59.bb5f5e0-2.2", "0a13db8ad214e96d9b36c1423d0ea398b3b4ab7a2039060627ab38100bbe75ec", arch = "any",
    needs = ["vim", "python-pynvim"],
    description = "(an) attempt (at) writing a remote plugin framework without :UpdateRemotePlugins.")
chaotic("nwg-launchers", "0.7.1.1-1", "472e56873d60937982b49dafc2d6841a7324da913ead41aa2ca77261c5452dc9",
    needs = ["gtk-layer-shell", "gtk3", "gtkmm3"],
    description = "GTK+ launchers for sway, i3 and some other WMs")
chaotic("nwg-wrapper", "0.1.3-3.2", "2326bf8842cfb7a444eabafca2eccf35f64bc51445f064a7234295f638c16bfc",
    needs = ["python", "python-gobject", "python-i3ipc", "gtk3", "gtk-layer-shell"],
    description = "Wrapper to display a script output or a text file content on the desktop in sway or other wlroots-based compositors")
chaotic("nx-headers", "3.5.99.27-3.9", "f883cf8c343fcdc6d801bb71355cf2546d2ab56f59721c47d62bb8630f9551f5",
    description = "NX headers")
chaotic("nx-x11", "3.5.99.27-3.9", "9afacc756036dabf4362efdfc2fa36926527aef9da853ac8cb24fd8f5e2a18d7",
    needs = ["libxcomp"],
    description = "NX-X11 lib for the NX framework")
chaotic("nxagent", "3.5.99.27-3.9", "a6f931cd63b94843a5d3b64f52345913724b123fbb1312694a073f6cb025aae1",
    needs = ["nx-x11", "libxcomp", "libxml2", "xkeyboard-config", "xorg-xkbcomp", "libxfont2", "libxinerama", "xorg-font-util", "pixman", "libxrandr", "libxtst", "libxcomposite", "libxpm", "libxdamage", "libtirpc"],
    description = "NX X server based on Xnest")
chaotic("nxproxy", "3.5.99.27-3.9", "5422fd97df850a566cf6084518370bf8dc95eb19a06e132e420de2a27418b0d3",
    needs = ["libxcomp"],
    description = "NX proxy")
chaotic("nyrna", "2.27.2-2", "703df1315b04a8fc9d28acf84d923a24e94289cd8ce68b08620a7178e2da2db3",
    needs = ["gtk3", "libappindicator-gtk3", "libkeybinder3", "util-linux", "wmctrl", "xdotool"],
    description = "Suspend games and applications at any time and resume whenever you wish")
chaotic("obfs4proxy", "0.0.14-2", "cf8eb5a698f827dce7fa13bbf5b2b72d15f80681ac501623a59517bbe98caa2f",
    description = "The obfourscator - a pluggable transport proxy written in Go")
chaotic("oblige-obsidian-stable-git", "20.20250522.r4.gf4c9345-1", "ea0d8f37954dc8ddaf7a635ef1d6a290f95aacb36e2f4342eabb464bd0f22d6d", arch = "any",
    needs = ["libx11", "fltk"],
    description = "Random level generator for classic Doom, also a fork of OBLIGE. Stable branch.")
chaotic("oblivion-desktop", "3.11.0-1", "30526d8a45399b3a7667f0b6af74c866a2a6e5fa5ac3a3a86d11f7e0a37fa635",
    needs = ["bash", "electron38-bin"],
    description = "Unofficial Warp Client")
chaotic("obs-backgroundremoval", "1.4.1-2.1", "b2e4a96d093ec41141ac28e9c9d0b2872406cc2049ebcf14144fc9713002bcad",
    needs = ["curl", "obs-studio", "onnxruntime-cpu", "opencv"],
    description = "Background removal plugin for OBS Studio")
chaotic("obs-gstreamer", "1:0.4.1-1.5", "684cc9a784e94f1d63c8b9434dd4932b2b9f5526c12c75a32f7fe403a4da6bf2",
    needs = ["glibc", "obs-studio", "glib2", "gstreamer", "gst-plugins-base-libs"],
    description = "An OBS Studio source plugin to feed GStreamer launch pipelines into OBS Studio.")
chaotic("obs-pipewire-audio-capture", "1.2.2-1", "fd471e445c73e0355dbe894ed2ad2bbe4f9b9e6e9f978e3076501e80a0fc0c3d",
    needs = ["obs-studio", "wireplumber"],
    description = "PipeWire audio capturing for OBS Studio")
chaotic("obs-plugin-input-overlay", "5.1.3.r0.g295a6f8-1", "da0dbe43e29b251f885c8b94ba46be66aa7f4ab83a64dd9d7f0d197c1d33baae",
    needs = ["obs-studio", "libxtst", "libxkbfile", "sdl2-compat", "qt6-base", "libxt", "libstdc++", "libgcc", "libxrandr"],
    description = "obs-studio plugin to show keyboard, gamepad and mouse input on stream.")
chaotic("obs-plugin-looking-glass-git", "B8rc1.r0.g1b485305-1", "e8f6e76572d6b44d97aeafc7257282e9bea1647b3351d72974c56d873e592a23",
    needs = ["glibc", "obs-studio"],
    description = "Plugin for OBS Studio to stream directly from Looking Glass without having to record the Looking Glass client")
chaotic("obs-rtspserver", "3.1.0-1.1", "585176081c48f6528051972b6160da4ed3e7bc5e592a82a37b24e39e403e3d00",
    needs = ["obs-studio", "gcc-libs", "glibc", "qt6-base"],
    description = "This is a plugin for obs-studio, encoding the output and publish rtsp stream")
chaotic("obs-studio-git", "33.0.3.r81.g8057a2e-1", "ddd96325442086c3b056618dd75642f072c645dfd8188e11a5dcf92cce80cc8e",
    needs = ["curl", "ffmpeg", "jack2", "jansson", "libdatachannel", "libpipewire", "librist", "libvpl", "libxcomposite", "mbedtls3", "pciutils", "qrcodegencpp-cmake", "qt6-svg", "rnnoise", "simde", "speexdsp", "at-spi2-core", "libxdamage", "libxrandr", "nspr", "nss"],
    description = "Free, open source software for live streaming and recording")
chaotic("obs-studio-tytan652", "33.0.2-2", "cc136a1e43fa2b8d99507e657edec820f6dd22719729e49f96f6cca124034039",
    needs = ["alsa-lib", "curl", "ffmpeg-obs", "fontconfig", "freetype2", "glib2", "glibc", "jack2", "jansson", "libajantv2", "libdatachannel", "libfdk-aac", "libgcc", "libglvnd", "libpipewire", "libpulse", "librist", "libstdc++", "libva", "libvpl", "libx11", "libxcb", "libxcomposite", "libxkbcommon", "luajit", "mbedtls3", "pciutils", "python", "qrcodegencpp-cmake", "qt6-base", "qt6-svg", "rnnoise", "simde", "sndio", "speexdsp", "srt", "systemd-libs", "util-linux-libs", "v4l-utils", "vlc-plugin-luajit", "wayland", "x264", "zlib", "at-spi2-core", "cairo", "dbus", "expat", "libcups", "libdrm", "libxdamage", "libxext", "libxfixes", "libxrandr", "mesa", "nspr", "nss", "pango"],
    description = "Free and open source software for video recording and live streaming. With everything except service integrations. Plus my bind interface PR, and sometimes backported fixes")
chaotic("obs-vaapi", "0.4.2-2", "39776dabe7286b2772d92312cc774829a14252810392104e467c871d16cc6937",
    needs = ["obs-studio", "gst-plugins-base-libs", "gst-plugin-va"],
    description = "OBS Studio VAAPI support via GStreamer")
chaotic("obs-vkcapture-git", "1.5.6.r2.g8a2c432-1", "b7dd86864bbf49303b4a850412166371f46bf4617de22e046eb936ff4d7c51bc",
    needs = ["vulkan-icd-loader", "libglvnd", "obs-studio"],
    description = "OBS Linux Vulkan/OpenGL game capture")
chaotic("obsbot-camera-control", "1.4.0-1", "27ff1bdc43fb8715af66efeda2f9ddc7c42bf7e29557200eefa6551aebd514dc",
    needs = ["qt6-base", "qt6-multimedia", "glibc", "gcc-libs", "hicolor-icon-theme"],
    description = "Native Linux control app for OBSBOT cameras with PTZ, auto-framing, presets, and live preview")
chaotic("obsidian-2-theme-git", "2.25.r308.g9071b3a-1", "16479527a7da6258004d06b45abfe22cdf978228ba4cdf8439c40aade843a5fd", arch = "any",
    description = "Obsidian 2 themes for Gnome 3.22+, all colors")
chaotic("ocaml-curses", "1.0.12-2", "df6370b98008aba0fc88973008cea30387d3a6e9ad4ebbf3d3ee002cdd4a5468",
    needs = ["ncurses", "glibc"],
    description = "Objective Caml libs for curses")
chaotic("ocaml-grain_dypgen", "0.2-3", "56afd8655e7b7c2e0fc9c5cb6fc3484099488544b32bb95354bf0bebab5561bb",
    needs = ["glibc", "ocaml", "perl"],
    description = "Self-extensible parsers and lexers for OCaml")
chaotic("ocaml-graphics", "5.2.0-1", "aeb4812a3bd43ef335a11f2f443e5dc140b277b0a78a5fc5fdf2deba955bce8d",
    needs = ["ocaml", "ocaml-compiler-libs", "dune", "libx11", "libxft", "pkgconf"],
    description = "OCaml graphics library")
chaotic("ocaml-iso8601", "0.2.6-2", "2e60f66a2b454d042fc279676e66c91f8f9a07db581a8236942a2ae7e12c8a14",
    needs = ["glibc", "ocaml"],
    description = "ISO 8601 and RFC 3339 date parsing for OCaml")
chaotic("ocaml-menhir", "20260209-1", "8ba7e6f6b3248437bb8ab64bb44e10177743ecf11788700aa4bef505ef454567",
    needs = ["ocaml"],
    description = "Menhir is a LR(1) parser generator for the OCaml.")
chaotic("ocaml-mula", "0.1.2-1", "710b2966d0dd82f40c292430d1daa875bc2b4317eadc7cc67708427428092220",
    needs = ["ocaml"],
    description = "ML's radishal Universal Levenshtein Automata library.")
chaotic("ocaml-ocamlgraph", "2.2.0-1", "fcfab1ff46a84752aedeab01b9ba0758a3d60876f1bc460202fb45d8a1e6f526",
    needs = ["glibc", "ocaml-stdlib-shims", "ocaml"],
    description = "Graph library for OCaml")
chaotic("ocaml-store", "0.2-1", "73dffb5ae560a7453840ff4e75888fec29750163b4a96b6664bcc8d123bd91b8",
    needs = ["ocaml"],
    description = "Snapshottable data structures for OCaml")
chaotic("ocaml-toml", "7.1.0-2", "d3ea6e8f84d27aa81d2daf2791f46e5850db858ce12c54baccd8115e950cad0a",
    needs = ["glibc", "ocaml", "ocaml-iso8601"],
    description = "OCaml library providing a parser, a serializer and a printer for TOML")
chaotic("ocaml-unionfind", "20260226-1", "86f0aaadf44a9b64724662a0b17cef74ec681e984b70578fef0ba9b1b50a3acb",
    needs = ["ocaml", "ocaml-store"],
    description = "OCaml implementations of the union-find data structure")
chaotic("ocaml-unisim_archisec", "0.0.14-1", "79b02002e199f646971a428de19fbcb43a62be0e93feb6bc62e2f2c11ddc3562",
    needs = ["glibc", "libgcc", "libstdc++", "ocaml"],
    description = "Disassembly metadata and DBA (Dynamic Bitvector Automata) semantics of several instruction set architectures")
chaotic("ocenaudio-bin", "3.22.4-1", "14d4b6d0781913198ce2c218451919ef6dfd8a8bbab678f63a005e860d06d281",
    needs = ["glibc", "hicolor-icon-theme"],
    description = "A fast, easy to use audio editor")
chaotic("ocrmypdf", "17.15.1-1", "4cb31fd969562e43bd08885f65bfca7e308ec2e384f71b5f9f21a6a41754956c", arch = "any",
    needs = ["python", "img2pdf", "python-pillow", "tesseract", "ghostscript", "unpaper", "pngquant", "python-pikepdf", "python-reportlab", "python-pdfminer", "python-tqdm", "python-pluggy", "python-rich", "python-importlib_resources", "python-packaging", "python-deprecation", "python-pydantic", "python-uharfbuzz", "python-fpdf2"],
    description = "A tool to add an OCR text layer to scanned PDF files, allowing them to be searched")
chaotic("octoprint-venv", "2.0.3-1", "8b32b588d48208a2112a4a45625a3ba1832dea501da3a0b10e4d7c3d5118980a",
    needs = ["python"],
    description = "Web interface for 3D printers (venv installation type)")
chaotic("odamex", "12.4.0-1", "983b5005a0bd6b8eec3c63445268a6154f33b4ac6d0e882ac23cd78ea7c5bbef",
    needs = ["curl", "fltk", "jsoncpp", "miniupnpc", "libpng", "portmidi", "zlib", "zstd", "sdl2-compat", "sdl2_mixer", "wxwidgets-gtk3"],
    description = "A free client/server multiplayer engine for the classic FPS Doom")
chaotic("odilia", "0.1.4-1.1", "31f6001d3a818b8815b1747988db437f5597170d01c2dc52c8da2043f675bd1a",
    needs = ["clang", "speech-dispatcher", "rust", "at-spi2-core"],
    description = "Building a better screen reader for the Linux desktop, one step at a time.")
chaotic("odr-dabmod-git", "3.2.1.r0.gf2b1c5b-1.2", "be31188b27265ba12f0690ebd64f9433e96f0720dd2a7d7c49e9af04def34f6c",
    needs = ["fftw", "boost-libs", "libuhd", "limesuite", "bladerf", "zeromq"],
    description = "Opendigitalradio DAB modulator")
chaotic("odr-dabmux-git", "5.5.1.r0.gce22f5b-1", "5b42c9fafaaf1ec275a99c99d61a8087df5debf088bef8cbb309244e3cb7cbea",
    needs = ["zeromq", "curl", "gcc-libs", "glibc"],
    description = "Opendigitalradio DAB multiplexer")
chaotic("oh-my-pi-git", "1:19.8.4.r151.g7ca07ae-1", "16078e7de09edef4c1fe11af8bcdee9b6f9c1d70e2dc40f6572fafc175be3222",
    needs = ["glibc", "gcc-libs"],
    description = "AI Coding agent for the terminal — hash-anchored edits, optimized tool harness, LSP, Python, browser, subagents, and more (git build)")
chaotic("oh-my-posh-bin", "33.4.2-1", "1a62c716ae9471111d2e1da7b9157b8ccdfebda4bf369ab1d020f592f7ad85d3",
    description = "A prompt theme engine for any shell.")
chaotic("oh-my-zsh-git", "r8139.00c141115-1", "db181d6afad5bfeb9f1676d63366e50d7e310155ca6371bade42b215512d9b73", arch = "any",
    needs = ["zsh"],
    description = "A community-driven framework for managing your zsh configuration. Includes 180+ optional plugins and over 120 themes to spice up your morning, and an auto-update tool so that makes it easy to keep up with the latest updates from the community")
chaotic("ola", "0.10.9-10.1", "e9d207e269e10df5ec81dcba570e482e7437862731d58550b32bce83f409bae9",
    needs = ["avahi", "libftdi-compat", "liblo", "libmicrohttpd", "ncurses", "protobuf-21", "util-linux-libs"],
    description = "Open Lighting Architecture for controlling entertainment lighting equipment")
chaotic("ola-docs", "0.10.9-10.1", "c770e1166ac6aa88167504318501b67d5f5ef066c04f2db57bc21252811fddf0", arch = "any",
    description = "Open Lighting Architecture for controlling entertainment lighting equipment (documentation)")
chaotic("omnisharp-roslyn", "2.0.0-1", "fb38c366d6cce3b106771c3005f757d1c0e7494a72e879107b819f128909d2a7",
    needs = ["dotnet-runtime"],
    description = "OmniSharp server (STDIO) based on Roslyn workspaces")
chaotic("onagre-git", "1.1.1.r1.gc68c716-1", "de13452e7ef5d382fe1a966d8d8031f27cedeb078a224ba5c6b76c0e404f3b9a",
    needs = ["fontconfig", "freetype2", "libxkbcommon", "pop-launcher"],
    description = "A general purpose application launcher for X and wayland inspired by rofi/wofi and alfred")
chaotic("onboard-git", "1.4.4.6.r13.g09aa3bd-1", "6549b2014ff344bf1c9c6f3213d33914c6d379a430396f50bf45b23444670cbf",
    needs = ["at-spi2-core", "cairo", "dconf", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "hunspell", "iso-codes", "libcanberra", "libgcc", "libstdc++", "libx11", "libxi", "libxkbfile", "libxtst", "pango", "python", "python-cairo", "python-dbus", "python-gobject", "systemd-libs"],
    description = "On-screen keyboard useful on tablet PCs or for mobility impaired users")
chaotic("onedrive-abraunegg", "2.5.12-1", "f7cb00dc1b4d512e8726b939c20e751bd823f679bba00bb82d6fd84bd03227ba",
    needs = ["libnotify", "sqlite", "liblphobos", "dbus"],
    description = "Free OneDrive client written in D - abraunegg's fork. Follows the releases on https://github.com/abraunegg/onedrive/releases")
chaotic("onedrivegui-git", "2.4.0.r2.g0437572-1", "f3ee0a779b262e562c9dbcb8b1929323650acb79bfca5332bf90d62f4aa1d2f9", arch = "any",
    needs = ["hicolor-icon-theme", "onedrive-abraunegg", "pyside6", "python", "python-requests", "qt6-webengine"],
    description = "A simple GUI for OneDrive Linux client, with multi-account support.")
chaotic("onedriver", "0.15.0-0", "ab6d2fcbaab7a22f3dec71ad7c6f24813ab09ccc61798eb67349a480530c9537",
    needs = ["fuse2", "webkit2gtk-4.1"],
    description = "Native Linux filesystem for Microsoft OneDrive")
chaotic("onefetch-git", "3.5.0.r0.g64e5d2b9-1", "012b8624a0535b4516e0dd08cc5f38ae68db624dbcd4d465c7e0ccc33eae8871",
    needs = ["libgit2"],
    description = "Git repository summary on your terminal (git)")
chaotic("oneko", "1.2.5-6", "99b4262a1e8c2f8410cb5ee73428cd3b34b09b106f337babc8ef8b2eb67d79bb",
    needs = ["libx11", "libxext"],
    description = "A cat that chases around your cursor")
chaotic("onlyoffice-bin", "10.0.0-1", "6c741beef7dc13144a1b9dfbb726f5ee407a9c55334da0ddcfd5d048f76b48cb",
    needs = ["alsa-lib", "at-spi2-core", "cairo", "curl", "dbus", "desktop-file-utils", "expat", "fontconfig", "freetype2", "glib2", "glibc", "gtk3", "gstreamer", "gst-plugins-base-libs", "gst-plugins-ugly", "hicolor-icon-theme", "libcups", "libdrm", "libgcc", "libglvnd", "libnotify", "libpulse", "libstdc++", "libx11", "libxcomposite", "libxdamage", "libxcb", "libxext", "libxfixes", "libxi", "libxkbcommon", "libxrandr", "libxss", "mesa", "nss", "nspr", "pango", "bash", "ttf-carlito", "ttf-dejavu", "ttf-liberation"],
    description = "An office suite that combines text, spreadsheet and presentation editors")
chaotic("oomox-qt5-styleplugin-git", "1.4.2.1.r5.gf545549-1", "2c4cebeea5cae51f6294ede031f034651b9f27621e313de9006a42aa155b3a3c",
    needs = ["qt5-base"],
    description = "A style to bend Qt5 applications to look like they belong into themix/oomox, git version")
chaotic("oomox-qt6-styleplugin-git", "1.4.2.1.r5.gf545549-1", "090d22d39c0f527ff0d628f22d3612dab8daaf41dd0e04a3ac001cd6a04874db",
    needs = ["qt6-base"],
    description = "A style to bend Qt6 applications to look like they belong into themix/oomox, git version")
chaotic("open-wallpaper-engine", "0.4.3-1", "058e55a3eb9e0e6fa9d50b44343823513a92c91e7a34c7f554d65519a7c466ec",
    needs = ["libgcc", "libstdc++", "glibc", "lz4", "freetype2", "ffmpeg", "vulkan-icd-loader", "libglvnd", "waywallen", "cef", "glslang", "fontconfig", "quickjs-ng", "glfw", "wayland", "harfbuzz"],
    description = "Open source scene renderer, mostly for linux.")
chaotic("openapv", "1.1.3.0-1", "d9cee47e13642bbd9572abcebf96a013a00424cbe6e79b8717761406c793fc9a",
    needs = ["glibc"],
    description = "The reference implementation of the APV codec")
chaotic("openasar-git", "r864.5a44615-1", "4372dd38910767aa6a702ba7ca1720bfc0af9114560413bd7c8b343806a6078b",
    needs = ["unzip"],
    description = "Open-source alternative of Discord desktop's app.asar")
chaotic("openbangla-keyboard", "2.0.0-10.2", "1a76c15ab4f92f9fa4b1a0798cf4a2588d60978e972efb0c21557e239518a6bd",
    needs = ["ibus", "qt5-base"],
    description = "An OpenSource, Unicode compliant Bengali Input Method")
chaotic("openboardview", "10.0.0-1", "a9cb048c50729db19529cf634ee64107f4c9ea92803378843e5e9c8110a22cdd",
    needs = ["sdl2-compat", "sqlite", "zlib", "fontconfig", "gtk3", "libpng"],
    description = "Linux SDL/ImGui edition software for viewing .brd files")
chaotic("opencl-amd", "1:10.2.0-1", "7322817810e1e97a61bf04a3b88fc9c1a276b02b2d68a55ac5605e7962940115",
    needs = ["ocl-icd", "gcc-libs"],
    description = "ROCm components repackaged from AMD's Ubuntu releases (ROCr runtime, OpenCL runtime, HIP runtime) - This package is intended to work along with the free amdgpu stack.")
chaotic("opencl-nvidia-340xx", "340.108-2.5", "5d57bbb28fc23a6f49cd4d9b23b5c94411eca89a44f353adbd7e556994238471",
    needs = ["zlib"],
    description = "OpenCL implemention for NVIDIA")
chaotic("opencl-nvidia-390xx", "390.157-24", "e92e65945a6ec9dd9d20c258991d324736eb401cdb43c63938b0b6176abad6da",
    needs = ["zlib"],
    description = "OpenCL implemention for NVIDIA")
chaotic("opencl-nvidia-470xx", "470.256.02-8.05", "6b48ee9d90dfcb2f97c37545acf172a5f9ddb2f844fe16e13495c809c5293b03",
    needs = ["zlib"],
    description = "OpenCL implemention for NVIDIA")
chaotic("opencode-desktop-bin", "2.6.5-1", "d5b290467f77d56f7552518d95e3a480ee3fce536e79548da47f6827fbd48fbe",
    needs = ["glibc", "alsa-lib", "fontconfig", "libxkbcommon", "wayland", "libx11", "nss", "nspr", "at-spi2-core", "libcups", "libdrm", "dbus", "libxcomposite", "libxdamage", "libxfixes", "libxrandr", "mesa", "pango", "cairo", "hicolor-icon-theme", "ripgrep"],
    description = "OpenCode desktop client")
chaotic("opencomposite-git", "r1232.cff07db-1", "1d5c8f3898e1a381b9e4565825c8f0690afb0553049489a3ec7aa5416f9fefb6",
    needs = ["glibc", "gcc-libs", "vulkan-icd-loader", "libglvnd", "libx11"],
    description = "Reimplementation of OpenVR, translating calls to OpenXR.")
chaotic("opencv4", "4.14.0-2.10", "ad33af6eca7b454ca8fdd4b53f567cb498291b05a84feafba8b64dc6132de160",
    needs = ["abseil-cpp", "cblas", "ffmpeg", "freetype2", "glib2", "gst-plugins-base", "gst-plugins-base-libs", "gstreamer", "harfbuzz", "lapack", "libdc1394", "libgcc", "libglvnd", "libjpeg-turbo", "libjxl", "libpng", "libstdc++", "libtiff", "libwebp", "openexr", "openjpeg2", "protobuf", "onetbb", "verdict", "zlib"],
    description = "Open Source Computer Vision Library (version 4.x)")
chaotic("openems-git", "1:0.37.0.r100.g6890c3a-1", "8097e4f26327a94cd3bad290fd425a58badb45bc3b2e1a48a810174a8e1accb0",
    needs = ["boost-libs", "csxcad-git", "fmt", "fparser-git", "hdf5", "libpng", "tinyxml", "verdict", "vtk"],
    description = "A free and open source EC-FDTD solver")
chaotic("openfoam-org", "13.20250911+cde978a-1.1", "fc63fbdfa452c9320525aec82e6f6fbc8742da03ea239e666f9728710233162f",
    needs = ["glibc", "qt6-base", "gcc-libs", "metis", "vtk", "bzip2", "paraview", "parmetis", "scotch", "boost", "cgal", "zoltan", "openmpi", "gnuplot", "libxt", "libxml2", "freetype2", "double-conversion", "glew", "utf8cpp", "gl2ps", "python", "hdf5", "zlib"],
    description = "The open source CFD toolbox (www.openfoam.org)")
chaotic("openhfta-git", "r7.7d62e86-1", "9f8a22fd1ea6fa260409b39f023d73680c8337ec067d208dcd8225974c8239c9",
    needs = ["gcc-libs", "python", "python-matplotlib", "python-numpy"],
    description = "HF terrain analysis tool using the OpenYTWCore Fortran numerical engine")
chaotic("openjdk22-doc", "22.0.2.u9-5", "f06471084a3485e083b1a824652e746e96ec4456f8b6627e8ad6f96360bb94ff",
    needs = ["jdk22-openjdk"],
    description = "OpenJDK Java 22 documentation")
chaotic("openjdk22-src", "22.0.2.u9-5", "1489e54cc1c8e701226632859607a5973c4ba889189e0d13ced4b082d798de61",
    needs = ["jdk22-openjdk"],
    description = "OpenJDK Java 22 sources")
chaotic("openjdk23-doc", "23.0.2.u7-4", "bdad72fab819e5839ed6f3f9ef5b58ef5d575e931194e991d0b3774d9e8ebdce",
    needs = ["jdk23-openjdk"],
    description = "OpenJDK Java 23 documentation")
chaotic("openjdk23-src", "23.0.2.u7-4", "8e8ffeeb97ba96034c3b38b93da7acf652ee26692ffafce9f631922661433d6b",
    needs = ["jdk23-openjdk"],
    description = "OpenJDK Java 23 sources")
chaotic("openlinkhub", "0.9.7-1", "34f360ef5c1012eab9eddf0d20fe75181038ea07a3cfaed7d502381a1ad14445",
    needs = ["i2c-tools", "libpipewire", "systemd-libs"],
    description = "Open source Linux interface for iCUE LINK Hub and other Corsair AIOs, Hubs.")
chaotic("openlogi", "0.9.0-1", "9a2fd311f2adc6177338c9b3baa5f07aeff2bea6fb44a987633a6c03bd6a4acf",
    needs = ["fontconfig", "freetype2", "libglvnd", "libxkbcommon", "libxkbcommon-x11", "wayland", "vulkan-icd-loader", "libxcb", "systemd-libs", "hicolor-icon-theme"],
    description = "Local-first companion for Logitech HID++ peripherals (native alternative to Logitech Options+)")
chaotic("openresty", "1.31.9.1-1", "24ec57eedf1789bbc0f8c09707b35005787e23ec34f8c74943fdb7582d483629",
    needs = ["perl", "readline", "pcre"],
    description = "A Fast and Scalable Web Platform by Extending NGINX with Lua")
chaotic("openrgb-git", "1.1.158.gb387c49-1", "371b850f99a9a70b7632e1bf0ea3041c5c808411be726f653241ec54d4bbb3fd",
    needs = ["glibc", "gcc-libs", "qt6-base", "libusb", "hidapi-hotplug", "mbedtls3", "hicolor-icon-theme"],
    description = "Open source RGB lighting control that doesn't depend on manufacturer software")
chaotic("openrgb-hotplug", "1.1-1", "f3147bff8671917393d313cfb97841652605f3a497c1b79ae57dffcfd33b0095",
    needs = ["glibc", "libgcc", "libstdc++", "qt6-base", "libusb", "hidapi-hotplug", "mbedtls3", "hicolor-icon-theme"],
    description = "Open source RGB lighting control that doesn't depend on manufacturer software. Built with hotplug support")
chaotic("openrgb-plugin-e131-receiver-git", "1.0.2.g34bd6d6-1", "46ab647b9607f026e3508791b8e0809babe65ed07d05c53d562477f8b11eb79b", arch = "any",
    needs = ["qt6-tools", "openrgb"],
    description = "E1.31 Receiver plugin for OpenRGB")
chaotic("openrgb-plugin-effects-git", "1.1.5.g64928a4-1", "f0640651dacf50a773cb9816df61a2202b3012843b8b8edfbf4c6919f14c0535", arch = "any",
    needs = ["qt6-tools", "qt6-5compat", "openrgb", "openal", "libpipewire"],
    description = "Effects plugin for OpenRGB")
chaotic("openrgb-plugin-hardware-sync-git", "1.0.2.gdb79f3c-1", "a6486056aededc499974b7c819c92185815ea4b4f1b35a1388effb8a2062cd55", arch = "any",
    needs = ["qt6-tools", "openrgb", "libgtop"],
    description = "Hardware Sync plugin for OpenRGB")
chaotic("openrgb-plugin-visual-map-git", "1.0.2.g72c1f56-1", "fa5fbbebf640ab5f44ce801348d67194cc1ca1d40c31913dcc842d3686a37930", arch = "any",
    needs = ["qt6-tools", "openrgb"],
    description = "Visual Map plugin for OpenRGB")
chaotic("openscq30-cli", "2.13.0-1", "cb57b1ab160598ab05346586c71ea66fca0f931c8305140c79d1f58bad738a91",
    needs = ["dbus", "sqlite", "systemd-libs"],
    description = "Cross platform application for controlling settings of Soundcore headphones - CLI application")
chaotic("openscq30-gui", "2.13.0-1", "2f16fde1aa0a9fa6d9a2ebcee1d6aeb410bdc22e9fbe3d828950522cc44b5109",
    needs = ["dbus", "sqlite", "systemd-libs", "cosmic-icon-theme", "libxkbcommon"],
    description = "Cross platform application for controlling settings of Soundcore headphones - Cosmic GUI application")
chaotic("opensiddur-hebrew-fonts", "1:20240803-1", "25f8cbb81daec66d08bf4771c26d7f8eebd2b2156debb950f5fd4bc83698c93a", arch = "any",
    description = "The Open Siddur Project's Unicode Hebrew font pack. A large collection of open source Hebrew fonts, as well as a few for Latin, Greek, Cyrillic, Arabic, and Amharic")
chaotic("opensnitch-git", "1.8.0.r224.ga135384-1", "f86b95aac64fe1d93438e242d3cb507a4d00f97608b7e073a677f22d4df70e86",
    needs = ["hicolor-icon-theme", "libnetfilter_queue", "libpcap", "python-grpcio", "python-protobuf", "python-slugify", "python-pyqt6", "python-pyinotify", "python-notify2"],
    description = "A GNU/Linux port of the Little Snitch application firewall")
chaotic("openssh-hpn", "10.6p2_hpn18.12.1-1", "70cdc6797622114c56dc373427d4420ee307d36a8e06b62d8807108c1590fb6b",
    needs = ["krb5", "ldns", "libedit", "openssl"],
    description = "A Secure SHell server/client fork with High Performance patches included")
chaotic("openssh-hpn-shim", "10.6p2_hpn18.12.1-1", "ab632c1a3f27c8586ae96e332df5a5f78106650c5bc2f8acbd7bf7ff73b96ac4",
    needs = ["openssh-hpn"],
    description = "A Secure SHell server/client fork with High Performance patches included")
chaotic("openstego", "0.8.6-1", "6b6bdd42e177f8319bb1d1dc8a98460f5a1bd713b76532646fb036f91c04c993", arch = "any",
    needs = ["bash", "jdk-openjdk"],
    description = "Steganography application that provides data hiding and watermarking functionality")
chaotic("opentabletdriver", "0.6.8.1-1", "b32cda63191b238d4a6c3d30d13087b027eb85a7f453ecbc0de0e7dd2be6f933",
    needs = ["dotnet-runtime-10.0", "gtk3", "libevdev"],
    description = "A cross-platform open source tablet driver")
chaotic("opentodolist", "3.52.0-1.5", "ade33fe6ab9aed2f60ff7e883db5a2844cfa639351ba1e5224f1a5639e2aa944",
    needs = ["qt6-base", "qt6-declarative", "qt6-remoteobjects", "qt6-networkauth", "libsecret", "ttf-roboto", "noto-fonts", "qtkeychain-qt6"],
    description = "Maintain todo lists, notes and images in libraries, which can be synced via various services like NextCloud between your devices.")
chaotic("opentrack", "2026.1.0-6", "78a0fc0bf5ba88db598517572facb655cf99829f8c452463f981e0e196a5b8c2",
    needs = ["qt6-base", "qt6-5compat", "opencv"],
    description = "Head tracking software")
chaotic("openttd-git", "15.3.r1388.gf541b67-1", "f5094e51ed7d644f7b99b3f7a2255af4b67e04b2ff0b273957398552cbaad247",
    needs = ["fluidsynth", "fontconfig", "hicolor-icon-theme", "sdl2-compat"],
    description = "Engine for running Transport Tycoon Deluxe")
chaotic("openutau", "0.1.576-1.7", "cb9c4fe9d5bab8851faf5b46ee245ce368ed53205870c3ab2b12fa334942d6c6",
    needs = ["dotnet-runtime", "hicolor-icon-theme"],
    description = "Open source UTAU successor")
chaotic("orbada", "1.2.5.395-1.1", "91170c0393ce2420a18a1651b3440a1d794100d8c31efff05357bc55e9dfd997",
    needs = ["jdk-openjdk"],
    description = "Database SQL, query tool, using JDBC for Oracle, SQLite, Firebird, etc")
chaotic("orca-slicer-bin", "2.5.4-1", "5cce2cde964b2992a4185b6c71baa7a6cf43970075ef27c49249af51c20cdaee",
    needs = ["glu", "cairo", "gtk3", "gstreamer", "gst-plugins-good", "wayland", "webkit2gtk-4.1", "mesa-utils", "libmspack", "libice", "libsm"],
    description = "G-code generator for 3D printers")
chaotic("organize", "3.4.0-1", "2bf5a47ae9fc5bf7a414a298966fd95bcd82d22ff0462ddcf312dbf87601fe20", arch = "any",
    needs = ["python", "python-arrow", "python-jinja", "python-natsort", "python-pdfminer", "python-platformdirs", "python-pydantic", "python-rich", "python-send2trash", "python-yaml", "python-docopt-ng", "python-docx2txt", "python-exifread", "python-simplematch"],
    description = "A command line utility to automate file organization tasks")
chaotic("orjail", "1.1-2.3", "816c0cb13373ae0c628070f446ed0f7806ba7754aec85a2abf14417153e46fc5",
    needs = ["tor"],
    description = "a more secure way to force programs to exclusively use tor network")
chaotic("os-prober-btrfs", "1.84-1", "3717c8659e65114f535ee82d89076fd94d29903454954aa427d4538561da1f51",
    needs = ["bash"],
    description = "Utility to detect other OSes with various patches to support btrfs and other fixes")
chaotic("otf-commissioner", "1.012-1", "c47449267d93171f8c160ec3506944daed04580f6cb0080635868b3719d1850b", arch = "any",
    description = "Sans typeface by Kostas Bartsokas (54 static cuts)")
chaotic("otf-cooper-hewitt", "1.000-5.1", "ee59ba7473c78f59281c53d0f07492c2dab5c0ae6dcab36e3fe1d6a3da15a17c", arch = "any",
    description = "sans-serif font by Chester Jenkins")
chaotic("otf-firamath", "0.3.4-1.1", "2b296cbf8771167a1b90e7aa08cf8ddf3238da6c8da8615bc9bab0b06b7fcc65", arch = "any",
    description = "A sans-serif font with Unicode math support, forked from Fira Sans")
chaotic("otf-font-awesome-4", "4.7.0-7.1", "c581fc7d7e0c78e5b0dfdef50798551a25c824afa306ed112a09be2baaa9394c", arch = "any",
    description = "Iconic font designed for Bootstrap (version 4.x)")
chaotic("otf-sora", "1.002-1.1", "a6f7608d97c04022c113f8ac264908f3c683bdbfd3f12c4fc2ea2c34c739e805", arch = "any",
    description = "Font for SORA (OpenType)")
chaotic("otf-stix", "2.13.b171-2", "9b861d836027b1c7dc519361b6d9638e97bf41d4c3ce325272c805bcda30747f", arch = "any",
    description = "OpenType Unicode fonts for Scientific, Technical, and Mathematical texts")
chaotic("otf-symbola", "14.00-2.7", "20b1302d60c365a7b6dc2c0a0e9798976955d346bf087c071e3b86f3b8f061ec", arch = "any",
    description = "Font for symbol blocks of the Unicode Standard (OTF)")
chaotic("otf-unifont", "18.0.02-1", "935612b5f3fe8b1e684cde59e05c6aa71a7867e9d0219b91ea2c5e79ff59c28c", arch = "any",
    description = "OpenType version of the GNU Unifont")
chaotic("otf-xcharter", "1.26-3", "8b6111bddb8c21afcf9a94bd2693a1eaba838218bcc16a6e38fa9cda8e25443c", arch = "any",
    description = "Extension of Bitstream Charter, which provides small caps, oldstyle figures and superior figures in all four styles, Cyrillic and Greek.")
chaotic("otpclient", "5.2.0-1", "32a3f8e76c46d19b202792743ea6ee785d1909c112b8f38b285595885e5b926e",
    needs = ["gtk4", "jansson", "libcotp", "zbar", "protobuf-c", "qrencode", "libadwaita", "libsecret", "libgcrypt"],
    description = "A simple GTK4 TOTP/HOTP client")
chaotic("overdue", "1.1.1-1.4", "260d31a08bff1da306e0eb244bf19495881d047e02ea0ca9a3be31ed91880e58", arch = "any",
    needs = ["lsof"],
    description = "Get notified about running daemons that reference outdated shared libraries")
chaotic("overskride-bin", "0.6.6-1", "c61cf2871a2f8b2fd6cf1437c0577afe6028f32065b30aba5f2a2dc72991c93a",
    needs = ["bluez", "libadwaita", "libpulse"],
    description = "A simple yet powerful bluetooth client (binary release)")
chaotic("oversteer", "0.8.3-3", "322e9055b0fad1ec7c19087255d6b46422efd66ba67acff07bffb9a8fc23e28f", arch = "any",
    needs = ["appstream-glib", "desktop-file-utils", "gettext", "python", "python-cairo", "python-evdev", "python-gobject", "python-matplotlib", "python-pyudev", "python-pyxdg", "python-scipy"],
    description = "Graphical application to configure Logitech Wheels")
chaotic("p7zip-gui", "16.02-11.1", "b8c7670a230d8935087f72aa150b1794b32573fb11adadf54d7fd19d2b28293c",
    needs = ["wxwidgets-gtk3"],
    description = "Graphic user interface (alpha quality) for the p7zip file archiver")
chaotic("pa-applet-git", "r19.3b4f8b3-8", "1d036cb297f59cd70263354c1e35ec5d6178c5825b96f4d6df75c945cbe545b2",
    needs = ["gtk3", "libnotify", "libpulse"],
    description = "PulseAudio control applet")
chaotic("paccache-hook", "1.2.0-1", "abe9ae92fe046ac781add34ab26d0a1c9a7b103fd422887a17ded778d63acdcd", arch = "any",
    needs = ["pacman-contrib"],
    description = "A configurable hook to cleanup the pacman package cache using paccache")
chaotic("pacdiff-pacman-hook-git", "r113.13c09ce-1", "800832f43fef73a84de80e9a66e14433ff04434f04774105b2a4d190f6cff0a3", arch = "any",
    needs = ["diffutils", "git-delta", "pacman-contrib"],
    description = "Pacman hook to review .pacnew files automatically")
chaotic("pace", "1.4.2-1.4", "e67d85e5c9a4e845670624e48c21131f06e0d2a1ac371250303ac6ad75931eaf",
    needs = ["gtksourceview4"],
    description = "A simple pacman.conf editor")
chaotic("pacgraph", "20110629-10.1", "ca7ead6e9ec2ef6d78b2da3ac1e698c6405609b1d9ba5146220b74cb9d907eb4", arch = "any",
    needs = ["python"],
    description = "Draws a graph of installed packages to PNG/SVG/GUI/console. Good for finding bloat.")
chaotic("packet", "0.7.3-1", "d97b042b7aa5ce269d9b80bce265ac6276fe60725b255f631d4cd577e09596a4",
    needs = ["gtk4", "libadwaita"],
    description = "A Quick Share client for Linux")
chaotic("packwiz-git", "r390.170b22d-1", "e7a2a04a995966a066594f0b870b476db3fdb9a090b25f2c95c78d0e2ad5748b",
    needs = ["glibc"],
    description = "A command line tool for creating minecraft modpacks.")
chaotic("pacman-git", "7.1.0.r19.g2662c21a-1", "c68e5c88f6ec37b3ff7f583b80feefba7872c19c4f9231c2b39a9336b4b1c582",
    needs = ["bash", "glibc", "libarchive", "curl", "gpgme", "pacman-mirrorlist", "gettext", "gawk", "coreutils", "gnupg", "grep"],
    description = "A library-based package manager with dependency support")
chaotic("pacman-hook-kernel-install", "0.16.0-1", "c0d1bee4cd88be21f719e25196a8e729eb85895c8b9469a949ed408b1db372ec", arch = "any",
    needs = ["bash", "systemd-compat"],
    description = "Pacman hooks for kernel-install.")
chaotic("pacseek", "1.8.7-1", "8fb82770925053a4b706cf28c0a50a9f4869bc9285ee71ba3eac8527dc647c2e", arch = "any",
    needs = ["pacman"],
    description = "A terminal user interface for searching and installing Arch Linux packages")
chaotic("pacui-git", "r1380.f75798d-1", "b2e7a80785558d2a8c2d281ff2a9c219d5ec0f911f22029f22a909feadc94616", arch = "any",
    needs = ["expac", "fzf", "jq", "less", "pacman-contrib", "sudo"],
    description = "A text-based frontend for pacman, AUR, Flatpak, and Snap")
chaotic("pacvis-git", "0.2.7.r12.g34f7494-3", "b18a58706d20832d1efce3295bca24d0514600ac7f22e384f2c0dde9c417b785", arch = "any",
    needs = ["python-tornado", "pyalpm", "python-setuptools", "systemd-compat"],
    description = "Visualize pacman local database using Vis.js, inspired by pacgraph")
chaotic("pakka", "0.0.2-1.3", "946c1c33298617b12c786fd0ada0d72a82694724cd1bd8cc97756d05a5bac936",
    needs = ["bash", "curl", "git", "jq"],
    description = "A simple bash based AUR helper for Arch Linux")
chaotic("palemoon-gtk3-bin", "1:35.1.0-1", "d3dc458f3f6663dc98dc75e908e3cc2ae6335e143814de4f0aabfe2e837b0347",
    needs = ["gtk3"],
    description = "Open source web browser based on Firefox focusing on efficiency")
chaotic("pam-fprint-grosshack", "0.3.0-1", "505963085de6b543af11267837e38ebe711c8694a1ee38815e769ecd964d34f6",
    needs = ["fprintd", "glib2", "libfprint", "polkit", "dbus", "dbus-glib", "systemd-compat"],
    description = "PAM module enabling simultaneous fingerprint (fprintd) and password authentication")
chaotic("paper-icon-theme-git", "832.aa3e8af7-1.4", "357a2bffd668dc14147992c429b259d9ee4eee866e5e580f281778adf3525039", arch = "any",
    needs = ["gtk-update-icon-cache"],
    description = "Paper is an icon theme for GTK based desktops and fits perfectly the paper-gtk-theme")
chaotic("paper-velocity", "4.2.1_SNAPSHOT+b36-1", "5ab815d63b408be65c398ca0a76303ca40523932610e658128c905443789ebdf", arch = "any",
    needs = ["jdk-openjdk", "tmux", "sudo", "bash", "gawk", "sed"],
    description = "The modern, next-generation Minecraft server proxy.")
chaotic("papirus-folders", "1.14.0-1", "b9e032494fe54629eed2d6c23f60195fe18ebabc40d3cc84c2d69c61f033c215", arch = "any",
    needs = ["bash", "papirus-icon-theme"],
    description = "Allows changing the color of folders in Papirus icon theme and its forks")
chaotic("parallel-hashmap", "2.1.0-1", "d092328a9408fe0613a740fd190441f8d407d367827929b6b6d5c6345e12e985", arch = "any",
    description = "A family of header-only, very fast and memory-friendly hashmap and btree containers.")
chaotic("parlatype", "4.3-1", "4ac020bef84f8d910a0f93cc6178bb76cfce9684346acc16b7351695630d338c",
    needs = ["gtk4", "libadwaita"],
    description = "GNOME audio player for transcription")
chaotic("parlatype-libreoffice-extension", "4.3-1", "2fcddd7d22567b61f334da0523a7856c3a762b1570261df2b448555ea2a0b991", arch = "any",
    needs = ["libreoffice-fresh", "parlatype"],
    description = "Parlatype LibreOffice Extension")
chaotic("parmetis", "1:4.0.3+p7-2", "8b8680683bd0261d3c69a6bfbe5d4352de213ccefc270ef958b8a480579a55f3",
    needs = ["openmpi", "metis", "gklib"],
    description = "A parallel graph partitioning library (debian patches)")
chaotic("parsec-bin", "150_104a-1", "14488eee9f8bffc1bb9588367e367674bd9b2458917d488a275d043304ec5d2e",
    needs = ["gcc-libs", "libglvnd", "libxext", "libxcb", "ffmpeg4.4", "openssl", "libxi", "pipewire-alsa"],
    description = "Remotely connect to a gaming pc for a low latency remote computing experience")
chaotic("paru", "2.2.1-1", "2812053b1e75c7ade2e7ff277abeb1cdfcf62d6fb8f52bfb49bed0374ea6c108",
    needs = ["git", "pacman", "openssl"],
    description = "Feature packed AUR helper")
chaotic("paru-git", "2.2.1.r38.g52aac03-1", "0ea236dcd473cb14a4d0f212fdeee2b77c9f5aace32f5f217fd6c0596be0f9b2",
    needs = ["git", "pacman"],
    description = "Feature packed AUR helper")
chaotic("pass-git-helper", "5.0.0-1", "44298185c519d07b3e2d109aaa38608301c8d2d47ad8a6138495855ccd1d4e6a", arch = "any",
    needs = ["python", "pass", "python-pyxdg"],
    description = "A git credential helper interfacing with pass, the standard unix password manager")
chaotic("path-of-building-community-git", "2.69.1.r3.g440bbac-1", "8c2d6fd8aee186214b0b4619f72b46fd15abf848210c284d1b2a9cc38711ef22",
    needs = ["zlib", "qt6-base", "luajit", "libglvnd", "curl", "ttf-liberation", "ttf-bitstream-vera", "lua51-luautf8"],
    description = "An offline build planner for Path of Exile using PoBFrontend, LocalIdentity's fork")
chaotic("patool", "4.1.0-1", "d96f4bedf942718f6e5638b8de202fe0f005e2626f50f38a83d8d3790cb69b87", arch = "any",
    needs = ["python", "python-argcomplete"],
    description = "portable command line archive file manager")
chaotic("pattn", "8.0.5.P49-1", "7e70d9a57927bfe356ce054b1eb114940430c8c08f83b40f054b68008d6d0c73",
    needs = ["bash", "dotnet-runtime", "fontconfig", "glibc", "libgcc", "libstdc++", "xray"],
    description = "A GUI client for Windows, Linux and macOS, support Xray and sing-box and others")
chaotic("pcem-git", "18.rc1.r21.gaba65f98-1", "0624ddb475a83cc8b3094167bdbcb1e039e80f03ddd883131f197958e07602d0",
    needs = ["wxwidgets-gtk3", "openal", "sdl2-compat", "alsa-lib", "libpcap", "libslirp"],
    description = "Emulator for various IBM PC computers and clones - development version")
chaotic("pcloudcc-lneely", "20260707T123504Z-1", "60b99e49706721a1798cdf8dedf5b12b75dc22bb5e09ecb794163cdbd05ed039",
    needs = ["readline", "zlib", "fuse3", "mbedtls", "sqlite"],
    description = "pcloudcc-lneely is a simple linux console client for pCloud cloud storage, forked from github.com/pcloudcom/console-client and independently maintained.")
chaotic("pcsx-redux-git", "r10576.4602ae4-1", "6b21d6dfa522bf2b7549ece7315c0873463160da718483a2165dbcb75cc05439",
    needs = ["capstone", "curl", "ffmpeg", "fmt", "freetype2", "libuv", "md4c", "sdl3", "zlib"],
    description = "Yet another fork of PCSX")
chaotic("pcsx2-git", "2.9.241.r0.g65c48e4-1", "97dee0a4c02cd5f4665aa814df75fa39c3f0241129459a2e8fcd1cdc3accb702",
    needs = ["ffmpeg", "kddockwidgets", "libpcap", "libpng", "libwebp", "libxi", "libxrandr", "plutosvg", "plutovg", "qt6-base", "qt6-svg", "rapidyaml", "sdl3", "shaderc", "curl", "dbus", "fontconfig", "freetype2", "libjpeg-turbo", "lz4", "libudev", "zlib", "zstd"],
    description = "PlayStation 2 emulator")
chaotic("pdf-xchange", "11.1.2.0-1", "828d5fc572d9b95da01dab9d6341c7602c26fee93fbea79bea2b11b6336da06c",
    needs = ["wine", "hicolor-icon-theme"],
    description = "Feature-rich PDF editor/viewer. Create, view, edit and annotate plus much more.")
chaotic("pdf2png", "0.5.3-1.5", "5f656bf91b7abd4a22dc49268d22089a220d65557e125922a45d7e8a0b72cb39", arch = "any",
    needs = ["python-gobject", "ghostscript"],
    description = "Convert PDFs to PNG, JPG, and other image formats")
chaotic("pdfbox", "3.0.8-1", "870996b54d4c6a2978453da3c87cc0e4edab81062e5c0830d835e57149c110c9", arch = "any",
    needs = ["jdk-openjdk"],
    description = "Java tool for working with PDF documents")
chaotic("pdfcpu", "0.16.4-1", "e01bc33892bae74805d1af7573da7f3b1c89be537e86bfa1290e42a749c6cf98",
    description = "A PDF processor written in Go.")
chaotic("pdfcraft", "0.23.2-1", "ca390a3f6841470160682bcf055d357050ed755ed655359980394923d630182d",
    needs = ["glibc", "hicolor-icon-theme", "libgcc"],
    description = "vibe coded clean-room reimplementation of Adobe Acrobat")
chaotic("pdfquirk-git", "0.95.r9.g8b46963-1.2", "6b0ac6c946139d018fd761ce5ef2d50b2201a2e39146f39f923eb4bc87e7e89a",
    needs = ["hicolor-icon-theme", "imagemagick", "qt6-base"],
    description = "Creating PDFs from images or scanner made easy")
chaotic("pear-desktop", "3.12.1-1", "d3b4fe6c8a3252af1b47bf3d9a451d616b256da29239807674c6bc0bf539e2dc",
    needs = ["electron45-bin", "libsecret"],
    description = "YouTube Music Desktop App - including custom plugins")
chaotic("pebbles", "3.1.1-1", "86355ec0c1540c7275074d859989aed95030c4c507e9d06d14f4b13dedb49a4c",
    needs = ["granite7", "gtk4", "libadwaita", "python", "python-dateutil", "python-gobject", "python-matplotlib", "python-numpy"],
    description = "An easy to use yet powerful calculator app")
chaotic("pegasus-frontend-git", "alpha16.r113.g3702598c-1", "9128a3367a51efe8492e0c08e217333e24768f3c16177351433d1be2ee8e447e",
    needs = ["qt5-declarative", "qt5-gamepad", "qt5-graphicaleffects", "qt5-imageformats", "qt5-multimedia", "qt5-quickcontrols", "qt5-svg", "qt5-tools", "sdl2-compat", "gst-libav", "gst-plugins-good"],
    description = "A cross platform, customizable graphical frontend for launching emulators and managing your game collection.")
chaotic("perl-authen-pam", "0.16-15", "dfbca598d31b20f8d11dc0b76bb6d9276db24906801abdd5b82c29b796ce6c21", arch = "any",
    needs = ["perl"],
    description = "Perl interface to PAM library")
chaotic("perl-crypt-rijndael", "1.16-3.7", "d55ff697b57646aa26b05460f475d9b11e8008bb549edbdaf0661b8467df30e0",
    needs = ["perl"],
    description = "AES/Rijndael Encryption Module")
chaotic("perl-encode-detect", "1.01-14", "76e24f09d698779a7039089ba85a5ad9af7eb867fb1610f42d55404e4845d8f5", arch = "any",
    needs = ["perl"],
    description = "An Encode::Encoding subclass that detects the encoding of data")
chaotic("perl-expect", "1.38-1.6", "7cc2fdb55ee10049ae58dc3985f9b5d151bb74cf916a4b76dbf7e2edb962374f", arch = "any",
    needs = ["perl-io-tty", "perl"],
    description = "automate interactions with command line programs that expose a text terminal interface.")
chaotic("perl-file-rename", "2.02-1.4", "440710c271be04f73aba3143385a4d33f99a118b3b636d879f36ade375df6e47", arch = "any",
    needs = ["perl"],
    description = "Renames multiple files using Perl regular expressions.")
chaotic("perl-io-stty", "1:0.04-1.2", "300e9399472702e7cf67c4a9437495a36c85c7e19d83dc13efec85fd4b2cb656", arch = "any",
    needs = ["perl"],
    description = "lib/IO/Stty.pm")
chaotic("perl-net-arp", "1.0.12-1.6", "70f69f3bee839f9e1c2198865f1144c4f995fbabb07a5681145302dd517cf9f9",
    needs = ["perl"],
    description = "Perl Module: Extension for creating ARP Packets")
chaotic("perl-x11-guitest", "0.29-1.1", "67d1a5af5f4bd621e2d45659fdacf764fd6ba141c094babe9e321c9761238311",
    needs = ["perl", "libx11", "libxtst"],
    description = "Provides GUI testing/interaction routines")
chaotic("pfetch", "1.11.0-1", "e0fd48ed2c989f964e5b48c848d9190bcb18eeba3f338e9593cab1ee5045bdb7", arch = "any",
    description = "A pretty system information tool written in POSIX sh.")
chaotic("pgloader", "3.6.10-2", "a729a8b6a5bf1a8b8d389de662f86ed791dd23dc081515cacfa273b20688e9be",
    needs = ["freetds", "zlib", "zstd"],
    description = "A data loading tool for PostgreSQL, using the COPY command.")
chaotic("pgmodeler", "2.0.1-1", "67e206c85a7d3390d91d96ea0df7b20a4640c788baa2060b001bd8ce0755cfa4",
    needs = ["qt6-svg", "postgresql-libs", "libxml2"],
    description = "An open source CASE tool for modeling PostgreSQL databases")
chaotic("phoenix-arch", "202611011-1", "824dd8d646080c718789362300196d0dd6fd3b6b354b76c44bba3b7db468c12c", arch = "any",
    description = "Phoenix is a suite of configurations & advanced modifications for Mozilla Firefox, designed to put the user first - with a focus on privacy, security, freedom, & usability.")
chaotic("phonon-qt6-gstreamer-git", "4.10.0_r3316.g2bfadef4-1.3", "be6a2298bb68a134de7fb3335e5ba315137c7ca1c8ce1ce41c9f81017c0cd3eb",
    needs = ["gst-plugins-base", "phonon-qt6"],
    description = "Phonon GStreamer backend for Qt6")
chaotic("phonon-qt6-mpv", "0.1.0-4", "2fd3d18d70c9242eb3c5426f8ea380623509b1272e773ab10e341ba83e196c43",
    needs = ["glibc", "mpv", "phonon-qt6"],
    description = "Phonon MPV backend for Qt6")
chaotic("phoronix-test-suite", "10.8.4-2", "7321afd6956365db72a3a2f2cf12460760a7fd6c28ec1693926e0b777503d95a", arch = "any",
    needs = ["php", "bash"],
    description = "The most comprehensive testing and benchmarking platform available for Linux")
chaotic("photocollage", "1.5.0-1.1", "56c80f85c0ed0c19f6f48d5662a999aaca57bf3d8058d61da0f0f5569ef39fa7", arch = "any",
    needs = ["python", "python-pillow", "python-gobject", "python-cairo", "hicolor-icon-theme"],
    description = "Graphical tool to make photo collage posters.")
chaotic("photocraft", "0.24.6-1", "a196a753eff9d9b5753638b5d48ee2008a0fa27493e3f70b7e9d8f01a69837a3",
    needs = ["glibc", "hicolor-icon-theme", "libgcc"],
    description = "vibe coded clean-room reimplementation of Adobe Photoshop")
chaotic("photoqt", "5.5-1.1", "f35aaf106cc268952fd0453d755a723c0efc934076c2fffa17515f98f43f92f3",
    needs = ["exiv2", "imagemagick", "qt6-imageformats", "qt6-multimedia", "qt6-svg", "qt6-declarative", "qt6-location", "qt6-positioning", "libraw", "hicolor-icon-theme", "libarchive", "kimageformats", "mpv", "python-pychromecast", "qt6-webengine", "zxing-cpp", "lcms2", "openmp", "yaml-cpp", "ffmpegthumbnailer", "qt6-quick3d", "resvg", "openslide"],
    description = "Fast and highly configurable image viewer with a simple and nice interface.")
chaotic("picom-git", "13.r24.g244c795-1", "83136237120f04ed65270c13df93bfb715d89dbe8a65bd6c82b32000e57e69ce",
    needs = ["gcc-libs", "glibc", "hicolor-icon-theme", "libconfig", "dbus", "libepoxy", "libev", "libx11", "libxcb", "pcre2", "pixman", "xcb-util", "xcb-util-image", "xcb-util-renderutil"],
    description = "Lightweight compositor for X11")
chaotic("picoscope7", "7.2.30.10560-1", "834cba628a3bd4fb73260b6bdf16d208a5dc242f3d43cea95f24140faa1d061c",
    needs = ["ttf-roboto", "ps7_libpicoipp", "ps7_libpicocv", "desktop-file-utils", "which", "fuse2"],
    description = "PicoScope 7 Test and Measurment Stable")
chaotic("pikaur-git", "1.34.r57.gc2a46f04-1", "57621271a2b17a5cb400ebf4b1c08e72fd58549eb7da0c9f5a7df5206b687a8b", arch = "any",
    needs = ["pyalpm", "git"],
    description = "AUR helper which asks all questions before installing/building. Inspired by pacaur, yaourt and yay.")
chaotic("pingu", "0.0.5-2.1", "98869f98be5754e5a14743a168f270e8e87c6fd6948b5b61beddf2d38d2d40d0",
    needs = ["glibc"],
    description = "ping command but with pingu")
chaotic("pip-tools", "7.7.0-1", "cbb9e502b8253057c20240a2f8f4ba3d949e466aa06559a8e735e9e3717564fc", arch = "any",
    needs = ["python", "python-build", "python-click", "python-pip", "python-pyproject-hooks", "python-setuptools", "python-wheel"],
    description = "A set of tools to keep your pinned Python dependencies fresh")
chaotic("pipe-viewer-git", "0.6.0.r0.ge83459c-1", "f1176b1a09a929404a8c0da1e27554b5c627cb8bf3661c0e39e434a1c0f7e205", arch = "any",
    needs = ["perl", "perl-data-dump", "perl-json", "perl-lwp-protocol-https", "perl-gtk3", "perl-libwww", "perl-file-sharedir", "perl-unicode-linebreak", "yt-dlp"],
    description = "A lightweight YouTube client for Linux (CLI/GTK) (fork of straw-viewer)")
chaotic("pipeline-gtk", "4.1.4-1", "2ee0cc2204765f094488ddce3255b020141bbb1c163199c277d07eea31f93aba",
    needs = ["clapper-enhancers", "gtk4", "libadwaita", "libclapper", "libclapper-gtk", "openssl", "sqlite", "yt-dlp"],
    description = "Watch YouTube and PeerTube videos in one place")
chaotic("piper-tts-git", "1:1.9.2.r6.gcb32f9b-1", "b00f78bbaf1984fba1b93467bd7d43c9da50ee64e85e5feea6901188fe87f53d",
    needs = ["python", "python-onnxruntime-cpu", "python-pathvalidate"],
    description = "A fast, local neural text to speech system")
chaotic("piper-voices-common", "1.0.0-7", "649911749176545512562a45c10ba36cbdf25723af433f37f0ff8edcf4b849d3", arch = "any",
    needs = ["piper-tts-git", "alsa-utils"],
    description = "Voices for Piper text to speech system (common files)")
chaotic("piper-voices-en-gb", "1.0.0-5", "32463dac43ba38f6f7ab60ec260b6b105ce23e6f6d1e6e0f06cf1c1315838643", arch = "any",
    needs = ["piper-voices-en-gb-alan", "piper-voices-en-gb-alba", "piper-voices-en-gb-aru", "piper-voices-en-gb-cori", "piper-voices-en-gb-jenny_dioco", "piper-voices-en-gb-northern_english_male", "piper-voices-en-gb-semaine", "piper-voices-en-gb-southern_english_female", "piper-voices-en-gb-vctk"],
    description = "Voices for Piper text to speech system - en_GB - metapackage")
chaotic("piper-voices-en-gb-alan", "1.0.0-5", "31e51c84cf36b97642ee7a7edf846e8d090d9f3fd51656c55fc670a70c702fa3", arch = "any",
    needs = ["piper-voices-common"],
    description = "Voices for Piper text to speech system - en_GB: alan")
chaotic("piper-voices-en-gb-alba", "1.0.0-5", "997d35cafb8335713984245cc45bb07d0d7089ce25827d67d5442b9366d3eeab", arch = "any",
    needs = ["piper-voices-common"],
    description = "Voices for Piper text to speech system - en_GB: alba")
chaotic("piper-voices-en-gb-aru", "1.0.0-5", "0be83c0f33a6af76b1a6d7857d5adb4132c26683128e97a8752e9911a88d2ff9", arch = "any",
    needs = ["piper-voices-common"],
    description = "Voices for Piper text to speech system - en_GB: aru")
chaotic("piper-voices-en-gb-cori", "1.0.0-5", "3f247c8d21f4c72591ba1357ef5b36ea1ed0771a1a6c0d24e80c050299ba22bd", arch = "any",
    needs = ["piper-voices-common"],
    description = "Voices for Piper text to speech system - en_GB: cori")
chaotic("piper-voices-en-gb-jenny_dioco", "1.0.0-5", "ab03b97e7bcd69f5f2308d3622e7e79420d44776100af9cabd409ff7b9bbc494", arch = "any",
    needs = ["piper-voices-common"],
    description = "Voices for Piper text to speech system - en_GB: jenny_dioco")
chaotic("piper-voices-en-gb-northern_english_male", "1.0.0-5", "147bc9636e6f5937b004ede3a6ce560ef5976bd7e9635f96c7b215e189241fe5", arch = "any",
    needs = ["piper-voices-common"],
    description = "Voices for Piper text to speech system - en_GB: northern_english_male")
chaotic("piper-voices-en-gb-semaine", "1.0.0-5", "1b6c014bcc2281a629b3731844f2165b71ca30884dc81a7464082ddf25b9f3c0", arch = "any",
    needs = ["piper-voices-common"],
    description = "Voices for Piper text to speech system - en_GB: semaine")
chaotic("piper-voices-en-gb-southern_english_female", "1.0.0-5", "fde8257a198e6c9da589bc563b70ddb401c1f28a2259cfd6ea9145ace6ee3e69", arch = "any",
    needs = ["piper-voices-common"],
    description = "Voices for Piper text to speech system - en_GB: southern_english_female")
chaotic("piper-voices-en-gb-vctk", "1.0.0-5", "e29de280b006a248e53d1d90769d961ac045829f7e2d5dc1dbc4258da112dad7", arch = "any",
    needs = ["piper-voices-common"],
    description = "Voices for Piper text to speech system - en_GB: vctk")
chaotic("piper-voices-en-us", "1.0.0-5", "9a98725aa290682d13c5179b2a3193935b4b7cea25a186c142ae02b1df1f2274", arch = "any",
    needs = ["piper-voices-en-us-amy", "piper-voices-en-us-arctic", "piper-voices-en-us-bryce", "piper-voices-en-us-danny", "piper-voices-en-us-hfc_female", "piper-voices-en-us-hfc_male", "piper-voices-en-us-joe", "piper-voices-en-us-john", "piper-voices-en-us-kathleen", "piper-voices-en-us-kristin", "piper-voices-en-us-kusal", "piper-voices-en-us-l2arctic", "piper-voices-en-us-lessac", "piper-voices-en-us-libritts_r", "piper-voices-en-us-ljspeech", "piper-voices-en-us-norman", "piper-voices-en-us-reza_ibrahim", "piper-voices-en-us-ryan", "piper-voices-en-us-sam"],
    description = "Voices for Piper text to speech system - en_US - metapackage")
chaotic("piper-voices-en-us-amy", "1.0.0-5", "9b5779297e3e0afbc1e7f8b825765ae4c6abc85e7162e470f5ac1e39affa24b0", arch = "any",
    needs = ["piper-voices-common"],
    description = "Voices for Piper text to speech system - en_US: amy")
chaotic("piper-voices-en-us-arctic", "1.0.0-5", "773cc9e8ba7c103235598c25c7e3a733be7c2cdc7edcb5113c604bf42090f756", arch = "any",
    needs = ["piper-voices-common"],
    description = "Voices for Piper text to speech system - en_US: arctic")
chaotic("piper-voices-en-us-bryce", "1.0.0-5", "6d1c92824c4c986f16763a76747bb4c8a77390e4ea1b8cf67cf2aa1e4171c300", arch = "any",
    needs = ["piper-voices-common"],
    description = "Voices for Piper text to speech system - en_US: bryce")
chaotic("piper-voices-en-us-danny", "1.0.0-5", "c71cf3d0994943643c2aac09a9cda27ab8db08a3d04229f2d9177c56d7247821", arch = "any",
    needs = ["piper-voices-common"],
    description = "Voices for Piper text to speech system - en_US: danny")
chaotic("piper-voices-en-us-hfc_female", "1.0.0-5", "b045787fd22ef619a8a8e40345e5f8ffc96d5dc3d21155161157775363c2d6cf", arch = "any",
    needs = ["piper-voices-common"],
    description = "Voices for Piper text to speech system - en_US: hfc_female")
chaotic("piper-voices-en-us-hfc_male", "1.0.0-5", "e6da71d63be34854a87d17b1b388c7216f9e76e6300f372e33639c834fea2158", arch = "any",
    needs = ["piper-voices-common"],
    description = "Voices for Piper text to speech system - en_US: hfc_male")
chaotic("piper-voices-en-us-joe", "1.0.0-5", "46cc523f445b0ae269e37b71627f3e358360be13b495c40a129069773fe23942", arch = "any",
    needs = ["piper-voices-common"],
    description = "Voices for Piper text to speech system - en_US: joe")
chaotic("piper-voices-en-us-john", "1.0.0-5", "a4c7fc2e68bdb58137251f3c0e58c38c51737b093c15356f3f34f346af75fb51", arch = "any",
    needs = ["piper-voices-common"],
    description = "Voices for Piper text to speech system - en_US: john")
chaotic("piper-voices-en-us-kathleen", "1.0.0-5", "29d94d1fa28569f033a8987e4593b80dda0dbeb99a5029933a81b2b22beef056", arch = "any",
    needs = ["piper-voices-common"],
    description = "Voices for Piper text to speech system - en_US: kathleen")
chaotic("piper-voices-en-us-kristin", "1.0.0-5", "597c671e9dc09208a27017af52b1f66bfd9f8471cb903aea8007961397a3c9da", arch = "any",
    needs = ["piper-voices-common"],
    description = "Voices for Piper text to speech system - en_US: kristin")
chaotic("piper-voices-en-us-kusal", "1.0.0-5", "674ba184617382a77de450e5d59c909a798914dc74fc419c92fc2d14580e6d98", arch = "any",
    needs = ["piper-voices-common"],
    description = "Voices for Piper text to speech system - en_US: kusal")
chaotic("piper-voices-en-us-l2arctic", "1.0.0-5", "3b605035bcf69ad73a9139b21d1e184b26a962f6d86152d37c221e21d79d9ed4", arch = "any",
    needs = ["piper-voices-common"],
    description = "Voices for Piper text to speech system - en_US: l2arctic")
chaotic("piper-voices-en-us-lessac", "1.0.0-5", "5531b3afd32df98ea2d082f7ccc047ec7a6365822f15904ca72a0c55d20c69b3", arch = "any",
    needs = ["piper-voices-common"],
    description = "Voices for Piper text to speech system - en_US: lessac")
chaotic("piper-voices-en-us-libritts_r", "1.0.0-5", "f60e09d6fec017083c53fd30d272ca6da15e4d0c5bb2dcddeca66c0bf361b267", arch = "any",
    needs = ["piper-voices-common"],
    description = "Voices for Piper text to speech system - en_US: libritts_r")
chaotic("piper-voices-en-us-ljspeech", "1.0.0-5", "d79aac4c097018672c68ae8a8c1c4ab09a73e9f017a399f1a9a466ed641c0b0c", arch = "any",
    needs = ["piper-voices-common"],
    description = "Voices for Piper text to speech system - en_US: ljspeech")
chaotic("piper-voices-en-us-norman", "1.0.0-5", "3b84c61487ba08e3f9770e4875ecdd4fc821bce8134c7ca719ff9fa52d129661", arch = "any",
    needs = ["piper-voices-common"],
    description = "Voices for Piper text to speech system - en_US: norman")
chaotic("piper-voices-en-us-reza_ibrahim", "1.0.0-5", "40b7b27cc7a5802a311cd3fbbd068dfc84dfb3dfe94ad661812a4f6298517d25", arch = "any",
    needs = ["piper-voices-common"],
    description = "Voices for Piper text to speech system - en_US: reza_ibrahim")
chaotic("piper-voices-en-us-ryan", "1.0.0-5", "4fee6dd3caa37f4cbbb82a3ec315eb52d5c12c3101e35b252eceb63f998caf2b", arch = "any",
    needs = ["piper-voices-common"],
    description = "Voices for Piper text to speech system - en_US: ryan")
chaotic("piper-voices-en-us-sam", "1.0.0-5", "d4fb54ff3ccfd8218e9046527f6e82e0f539f20b6bd3ea3e380e99fc3d97c088", arch = "any",
    needs = ["piper-voices-common"],
    description = "Voices for Piper text to speech system - en_US: sam")
chaotic("piper-voices-pt-br", "1.0.0-5", "4e73fa7e2d4f3b9198e567faa67c7995337639e13ab2a1c485c79cd0786b2cf8", arch = "any",
    needs = ["piper-voices-pt-br-cadu", "piper-voices-pt-br-edresson", "piper-voices-pt-br-faber", "piper-voices-pt-br-jeff"],
    description = "Voices for Piper text to speech system - pt_BR - metapackage")
chaotic("piper-voices-pt-br-cadu", "1.0.0-5", "8bfa8a918287bb95f765db9d6971abffd688879d58ed88204d5513675d525a90", arch = "any",
    needs = ["piper-voices-common"],
    description = "Voices for Piper text to speech system - pt_BR: cadu")
chaotic("piper-voices-pt-br-edresson", "1.0.0-5", "bad8d0d897dbcdbd65875b0b4e7335fbfe8b92ccd11e0e35d88f1712c3b723ae", arch = "any",
    needs = ["piper-voices-common"],
    description = "Voices for Piper text to speech system - pt_BR: edresson")
chaotic("piper-voices-pt-br-faber", "1.0.0-5", "56274b941ce9fb3f391250cf6e108af47c45936cde3447a21bdf957b471c9f81", arch = "any",
    needs = ["piper-voices-common"],
    description = "Voices for Piper text to speech system - pt_BR: faber")
chaotic("piper-voices-pt-br-jeff", "1.0.0-5", "ef9f35483ca7ec3038960a4ee61592fa51043ace6c52a364fa2971555d94a830", arch = "any",
    needs = ["piper-voices-common"],
    description = "Voices for Piper text to speech system - pt_BR: jeff")
chaotic("pipeweaver", "0.1.9-1", "664ddd346b3498ecdc24f7b4f6eeb8b31848e3a4a3d2b3745e46c93d63ebd29a",
    needs = ["pipewire"],
    description = "An audio management tool for Linux built on top of PipeWire, designed specifically with streaming and broadcasting in mind.")
chaotic("pipewire-module-xrdp", "0.2-1", "68ef9ce9779a8a1c7354eb84a5a674428748d48fbd879e182cccf8bf71f42ecc",
    needs = ["libpipewire", "bash", "glibc"],
    description = "xrdp pipewire module")
chaotic("pixelorama", "1.2.4-1", "29442abaf504f8e4a77708cf5536ae8b217eff9e6333975208281c148f329250", arch = "any",
    needs = ["bash", "godot-export-templates-linux"],
    description = "A 2D sprite editor made with the Godot Engine")
chaotic("pixelserv-tls", "2.4-3.2", "3f153c3297faab3cb792185690dd6cdf043568c9123f9b8fc00ebd303197c09e", arch = "any",
    needs = ["openssl"],
    description = "A tiny bespoke webserver for adblock with HTTP/1.1 and HTTPS support")
chaotic("pje-office", "2.5.16u-8", "56177b1d4e0678920dd738195f13e2296b293cf901b7bf73083cd94268fe2f9c", arch = "any",
    needs = ["jdk11-openjdk", "bash"],
    description = "PJeOffice is a software made available by CNJ for electronic signing PJe system's documents")
chaotic("pjproject", "2.18-1", "3f338f2fe0143f5de8647e30992718a3eb02dfc92568615ecd3af8fd427cb14b",
    needs = ["alsa-lib", "ffmpeg", "libsamplerate", "libsrtp", "libyuv", "openssl", "opus", "speex", "util-linux"],
    description = "Open source SIP stack and media stack")
chaotic("pkgbrowser", "0.29.1-1", "5b83b2ea821a7d41fd7f59595949919020e50f93792f9535107f7b8a46b3208b",
    needs = ["pacman", "python", "python-pyqt6"],
    description = "A utility for browsing pacman databases and the AUR")
chaotic("plank-reloaded-git", "0.11.179.r0.g051f98b-1", "158e02bfc5116e10eaef6d841df8e5a89a998d2e61437a58bcc965e8d0c78583",
    needs = ["at-spi2-core", "bamf", "cairo", "gdk-pixbuf2", "glib2", "glibc", "gnome-menus", "gtk3", "libgee", "libwnck3", "libx11", "libxfixes", "libxi", "pango", "libdbusmenu-gtk3", "libdbusmenu-glib", "libcanberra", "libxtst"],
    description = "Fork of the original Plank project, providing a simple dock for X11 desktop environments")
chaotic("plasma-wallpaper-waywallen", "0.4.10-1", "64890f36be17ac9a0b6deea662bd8dfb7d6ee0f77517094b7a0f97fe5e5a95ee", arch = "any",
    needs = ["waywallen-display", "qt6-base", "qt6-declarative", "libplasma", "kirigami", "plasma-workspace"],
    description = "Plasma 6 Wallpaper plugin for waywallen.")
chaotic("plasma5-themes-sweet-full-git", "r451.75a5441-1", "c600c6081f86dfa3571809499eda40c55fe1a7c5bcbfa58bf906e955413c8770",
    needs = ["plasma5-themes-sweet-kde-git", "kvantum", "candy-icons-git"],
    description = "Sweet KDE Plasma theme")
chaotic("plasma5-themes-sweet-kde-git", "r35.9f311e1-1", "db2ad3e1157c3474c9a665c65818c2c8f2ef0bc80e2d6f5ef5e9025fdf0cd83f",
    description = "Sweet KDE Plasma theme")
chaotic("plasma6-applets-appgrid", "1.9.8-1", "62d8ee664b588eeb6f14cdcb09600201beae3f424cfeb22aee275018512007c3",
    needs = ["plasma-workspace", "kservice", "layer-shell-qt", "qt6-base", "kirigami", "kiconthemes", "ksvg", "glibc", "kio", "krunner", "kdeclarative", "qt6-declarative", "libstdc++", "libgcc", "kcoreaddons", "kconfig", "kwindowsystem", "kglobalaccel", "kcmutils", "libplasma", "plasma-activities-stats", "appstream-qt", "ki18n", "plasma-activities", "kcompletion", "kjobwidgets", "kwidgetsaddons", "libx11", "libglvnd"],
    description = "A modern application launcher for KDE Plasma")
chaotic("plasma6-applets-arch-update-notifier", "6.6.1.r0.g173596d-2", "4cb93fc54e9d58eddb6f8f5176e629e1c25ecaba93f6ae2318e372ede15bd3a1", arch = "any",
    needs = ["pacman-contrib", "kdialog"],
    description = "KDE plasmoid that lets you know when arch updates are required. Takes all repo's into account (core, extra, aur, ...).")
chaotic("plasma6-applets-kurve", "3.6.0-1", "d4187807fca3fae1c0adf1df6c035b89d1107dd734ad5e9e19c94ff527b4e64c", arch = "any",
    needs = ["libplasma", "cava", "python", "python-websockets", "qt6-websockets"],
    description = "Audio visualizer widget powered by CAVA for the KDE Plasma Desktop")
chaotic("plasma6-applets-panel-colorizer", "8.3.0-1", "2b6b68a6ff13f0601bb2a18679d0617a5f8a1cdfcc5b9736eda4ffecaa32f788", arch = "any",
    needs = ["libplasma", "python", "python-dbus", "glib2"],
    description = "Latte-Dock and WM status bar customization features for the KDE Plasma panels")
chaotic("plasma6-applets-plasmusic-toolbar", "4.3.1-1", "00dd55167e6757de8bbcef24a05b2235d127d5ebc95c866c26409061f18d5f70", arch = "any",
    needs = ["plasma-desktop", "kdeplasma-addons"],
    description = "Widget that shows currently playing song information and provide playback controls.")
chaotic("plasma6-applets-supergfxctl", "2.1.1-2.1", "91391ba9e6fcf7272c5fa636270e7e4d641b128a0bcb76b4f42fa38ff09eb867",
    needs = ["hicolor-icon-theme", "glibc", "kcoreaddons", "kconfig", "ki18n", "kirigami", "ksvg", "libplasma", "qt6-base", "qt6-declarative", "solid", "gcc-libs", "supergfxctl"],
    description = "KDE Plasma plasmoid for supergfxctl")
chaotic("plasma6-applets-window-title", "0.9.0-2", "894a55ae9ae25681538e94357c4ec9002ae63d6b20dc5bf805ae88679bc99a98", arch = "any",
    needs = ["plasma-workspace"],
    description = "Plasma 6 applet that shows the application title and icon for active window")
chaotic("plasma6-themes-layan-git", "r99.a0b6a49-1", "d1051538c689123c08eda5229f2dce5b1ab1a4e913b1136a343e0f4429ad8a93", arch = "any",
    description = "A flat Design theme for KDE Plasma6 desktop")
chaotic("plasma6-wallpapers-blurredwallpaper", "3.6.0-2", "e7f313fd84e38537588515bdfe2923e3acd7a31c7662725d8b1a4b39dd62a4ab",
    needs = ["plasma-workspace"],
    description = "KDE Plasma wallpaper plugin that blurs or/and dim the wallpaper when a window is active")
chaotic("plasma6-wallpapers-smart-video-wallpaper-reborn", "2.17.0-1", "55a72b1120081a51e48b71d60ea6375182d41631e40c01f8e69ece8dfc1dd57c", arch = "any",
    needs = ["plasma-workspace", "qt6-multimedia", "qt6-multimedia-ffmpeg"],
    description = "Smart KDE Plasma 6 Wallpaper plugin to play videos on your Desktop/Lock Screen")
chaotic("plasma6-wallpapers-wallpaper-engine-git", "0.5.4.r124.gca50d24-1", "edb9a2b337492196b11071348cf25e1aa6674f508f6c1df5cd7ad82d646ae044",
    needs = ["gcc-libs", "glibc", "kcmutils", "kirigami", "libglvnd", "libplasma", "lz4", "qt6-base", "vulkan-icd-loader", "kdeclarative", "plasma-workspace", "plasma5support", "python", "python-websockets", "qt6-5compat", "qt6-declarative", "qt6-multimedia", "qt6-webchannel", "qt6-webengine", "qt6-websockets", "gst-libav"],
    description = "A simple kde wallpaper plugin integrating wallpaper engine")
chaotic("plasmatube-git", "26.12.0.r11.gc0a8d64-1", "5375f2bba1a09cc924b9fa97b5a7f6205be62431a9196cef1113b2770ed94558",
    needs = ["kconfig", "kcoreaddons", "kdbusaddons", "ki18n", "kirigami-addons", "kwindowsystem", "mpvqt", "purpose", "qtkeychain-qt6"],
    description = "YouTube video player based on mpv, yt-dlp, and Invidious")
chaotic("play-emu-git", "0.77.r22.gfcca0c4ad-1", "b1267fc768edfade756079357ade32a4a0b6fbd107e45b4d6672ba5210fbbe3d",
    needs = ["qt6-base", "openal", "glew", "hicolor-icon-theme", "sqlite", "libglvnd", "bzip2", "curl", "openssl", "libevdev", "glibc", "icu", "zlib"],
    description = "Experimental Playstation 2 emulator")
chaotic("playonlinux", "4.4.r56.gfde00fe-1", "bb4275208fda72bc38c82c5e1f2ac9eea375b13d6d8cf64e15cf481e214dad5e",
    needs = ["wine", "imagemagick", "xterm", "python-wxpython", "cabextract", "unzip", "mesa-utils", "gnupg", "icoutils", "xdg-user-dirs", "libxmu", "openbsd-netcat", "wget", "7zip", "jq", "perl", "python-natsort", "which", "python-standard-pipes"],
    description = "GUI for managing Windows programs under linux")
chaotic("playwright", "1.66.1-1", "ce3cb1bcda1989f7731dada95874c818c8ec81b2e4b646cbb8374253d7894f36", arch = "any",
    needs = ["nodejs", "bash"],
    description = "Node.js library to automate Chromium, Firefox and WebKit with a single API")
chaotic("plex-media-server", "1.43.6.11212-1", "3e7683c59a05c940dc1fb38ffafa96b3f004634c50231102598093cedd7bd2d4",
    description = "The back-end media server component of Plex.")
chaotic("plex-media-server-plexpass", "1.43.6.11212-1", "c7ea3e31fe55c71c65d13e0e4b34cd423513a4c319e9bd8b5a26a65627b9b6e4",
    description = "The back-end media server component of Plex.")
chaotic("plutosvg", "0.0.8-1", "38653db40ec9e934e02e7150b21c72a9d1d8df62c1c590b896f08a5463c13b4e",
    needs = ["freetype2", "plutovg"],
    description = "Tiny SVG rendering library in C")
chaotic("plutovg", "1.3.3-1", "188c40fe8c7f49f474e5d682dd94933382fba0038516bb021301ab56ed9056ab",
    needs = ["glibc"],
    description = "Tiny 2D vector graphics library in C")
chaotic("plymouth-git", "26.134.222.r632.g3d8a3934-1", "da93af6dba8967535dde5956bf5bd99739c46aaa8f3f1f2aab290824ab9d6c0a",
    needs = ["adwaita-fonts", "bash", "cairo", "filesystem", "fontconfig", "freetype2", "glib2", "glibc", "libdrm", "libevdev", "libpng", "libx11", "libxkbcommon", "pango", "systemd-libs", "xkeyboard-config"],
    description = "Graphical boot splash screen (git version)")
chaotic("plymouth-theme-abstract-ring-alt-git", "r47.5d881745-1", "d510e571bcba4e512982f9f9757c7195bb3cac9956250ee2bde0b56757552929", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-abstract-ring-git", "r47.5d881745-1", "b939c36a66698acc04148752e3e8f32acc2b726131ade8c9520a04872bfc7c0d", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-alienware-git", "r47.5d881745-1", "7e9bf9b2c82327245f4f99b31aabd4af81afa6577a6ece83e0e1e045cbb2f10c", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-angular-alt-git", "r47.5d881745-1", "22a68ab599b3652d840dbaa0c7efe33189e47cf6bc49c5f54a56cad7dbdef50e", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-angular-git", "r47.5d881745-1", "d994565acd59c28e05b7288ebf1cdfec35c77c3cd7a28756236b64c5a709cd8b", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-aregression", "2.1.0-1.1", "6f82cf0fd35d01fabd420f064bfd2f60c22667dff7b0ebb974ed947d30e31061", arch = "any",
    needs = ["plymouth"],
    description = "A sleek boot up plymouth progress bar")
chaotic("plymouth-theme-black-hud-git", "r47.5d881745-1", "ec4fc174886e9243a6888d2a3e1ed07afc28fc6c06c0aa043df9f583332fcdb2", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-blockchain-git", "r47.5d881745-1", "a04c3f9e3b1d9d2d36836ec29182278d292b7ec1dda240ae6c2c88ff209f8078", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-circle-alt-git", "r47.5d881745-1", "05b5657b833ec57109a7a81569b3095c82ff912cfb68afd7696fb434bb2ce227", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-circle-flow-git", "r47.5d881745-1", "8d3e92abefa092d6a782782dc2222484f8232c4e8d5257e801dcd944ac3fb236", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-circle-git", "r47.5d881745-1", "af45da80b4ba4b2b30d6c05ea0a1c3ab6b7a7dbd8cca736d024bb145a721fd43", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-circle-hud-git", "r47.5d881745-1", "3650639637df68b7b7639a7826d9203045b38fdf58a037b1ee741a6e93451755", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-circuit-git", "r47.5d881745-1", "be63ddbe1d78bb00a53e9e234c9f36691d27c4f216c1a9cec0fdeb6178612314", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-colorful-git", "r47.5d881745-1", "3fa9b1d2a8e511c39bbe3ceec52924552707f30679bc52f5dd99fb6451873fc7", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-colorful-loop-git", "r47.5d881745-1", "98dec19e02e4e8389a553e88033451b05827eee966ed8a9b35775e6930a18d85", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-colorful-sliced-git", "r47.5d881745-1", "e8d586786ae366b8a4c804b37108311ed323238aefc7c54db59db12f503316b7", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-connect-git", "r47.5d881745-1", "cf4e69913f09face92bd07d26673d3157e5ee409b8c48222a001705be8f022e0", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-cross-hud-git", "r47.5d881745-1", "1fe02c6103fe14e33efabb7d6f5f3e27349f0e4afc206a1e161fcc876c4848df", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-cubes-git", "r47.5d881745-1", "292bd74b839e3b67fa74d2dd6b9c8d095e0642aab1e0a6ec3bb1e4b4bc29729b", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-cuts-alt-git", "r47.5d881745-1", "1227bcb0c88b53e06cf779bdc551932df1edc1f724df50711014c3291e20cd1f", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-cuts-git", "r47.5d881745-1", "e123875326bccb64b9984d947f2f261ea76512a433dd171fe4317a6dcbb7b9f9", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-cyanide-git", "r47.5d881745-1", "f71e43dfab011ffe5b30c4d122b26d332a80273e4a3a6a502f03fe51d8b5d688", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-cybernetic-git", "r47.5d881745-1", "55a11c9e8566bdda24e2408d7e3ad27a39d79d58e6cc72d2463030472f9c1abb", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-dark-planet-git", "r47.5d881745-1", "bda91f863e25f52977add95d8b59b1e78a46b673f7908bf5ed5a5cbe2d05276b", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-darth-vader-git", "r47.5d881745-1", "475ea4ce6c15c437dd602821a59a5b0c4ae77a198710b2ab48f925f9a7fd7c87", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-deus-ex-git", "r47.5d881745-1", "20a0d28a95ce76d40aa13eb8213fa6debb0da08ce450b67a6fa98435d80d1847", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-dna-git", "r47.5d881745-1", "1f9930f9798a188c847eefc715783f9575b83af17747a64f07b6363250962619", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-double-git", "r47.5d881745-1", "d58f3a27138aab7796198eb6f36401ff2609d65d94219d3029d5631cad687fe1", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-dragon-git", "r47.5d881745-1", "f59d90c83bdf456497bd40dfd81d7aef49b1b5fa5709966f367b43886f587795", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-flame-git", "r47.5d881745-1", "704a6d31254d14e513ff7d997fde0710dd0097c7d7916d33a2959c1b2e0723f5", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-glitch-git", "r47.5d881745-1", "4b15be5120914e5dc60ccc3d0491e75884fac9d9eca010f26a952ee3b137f835", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-glowing-git", "r47.5d881745-1", "bc558cf923e0707e24bbec55104bd9166a5d9ff6f22197daafb46e4b3abd873d", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-green-blocks-git", "r47.5d881745-1", "7376133de61b8a868083263c93fa342d54a2b38b08a54edd70e219fb765c6a19", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-green-loader-git", "r47.5d881745-1", "66cb60f23caeb89e35c2641ee0f0388f4bfb51cfe18aaa96e120dd99aaccf68e", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-hexa-retro-git", "r47.5d881745-1", "5b8b54438a243f2032e6cdc174601a6aeab369db6e8560b044f1bc1d2ebbba90", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-hexagon-2-git", "r47.5d881745-1", "32a44556b9cc616a5edb205ef60ee1f2c651dd46a7c69a47aca52b44875ec946", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-hexagon-alt-git", "r47.5d881745-1", "b460761ef0876675d5484cd89bcbff9a9af8b21735ac6a7cd1a96df8e67102b9", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-hexagon-dots-alt-git", "r47.5d881745-1", "efdd9ba3de907583c6905544bbdb1b3862e9cff9e891a24d6499736355bd86c4", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-hexagon-dots-git", "r47.5d881745-1", "697da7c28a4e4db86079cd3107142b937ad9f96a2acb878ae7dab24b68ee6cfe", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-hexagon-git", "r47.5d881745-1", "b6b486fccc553372457c03b91039cf5a87349eecdd91c8256bc5181dfd3cfdf2", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-hexagon-hud-git", "r47.5d881745-1", "0803b46ea14e1eae1363428614c6343e5ed9a85c46f5fde9235c7ef343c8976b", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-hexagon-red-git", "r47.5d881745-1", "9833f93e64c39b984390fa7ae81d562c22db05007b4158d9a1b6b8bc833ba37d", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-hud-2-git", "r47.5d881745-1", "00b7926f355c91fa4eb41337b123e06c1435f0e367c40da88f8a3647dbd9fa58", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-hud-3-git", "r47.5d881745-1", "a84e7c346a02aa971456169cd2451feee8eb52a36250e4691041f839cfc5453c", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-hud-git", "r47.5d881745-1", "ccc267c6f6c206c9a84f45c314f6329ee2ddd22814bf6819de9775220a1d1559", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-hud-space-git", "r47.5d881745-1", "d9bc92a57de4322948cc4f5e981f48c2bab97e95631b07fde0e73d1f09a92ed4", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-ibm-git", "r47.5d881745-1", "a7e5b6ec7f7997912123e946b6c88c64284531d4cc9af35fb3d5cb58187abace", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-infinite-seal-git", "r47.5d881745-1", "e689e5f9c77f3e90549cbaf35ce9fe53ed4272fe9006c3029acff82f5f64f08c", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-ironman-git", "r47.5d881745-1", "56133b35dbb78a4237e1842f18c86d5006a13f439b48cb1360af5762709867b6", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-liquid-git", "r47.5d881745-1", "2a1450df418b0bea2a93d62c9d97915f412b6d6e0a42c3f4358607b43958aab6", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-loader-2-git", "r47.5d881745-1", "6a2e65fe16f831c91282143cc249844640a409161e414afd81530de9031aee2d", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-loader-alt-git", "r47.5d881745-1", "902449278345d7e5de41cbb0e29c565fc881db213a6e10995411938e3b3c08a5", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-loader-git", "r47.5d881745-1", "27a1a0d52cbb7bff588ac543d3066081d0a101bdb2fadf59203650a300dc961c", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-lone-git", "r47.5d881745-1", "d58346f9d99765add2539680f8b9311a2896ff7d49625137b753a89be402e6ba", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-metal-ball-git", "r47.5d881745-1", "90eb3a374fc8bc9fe2f4f75d25258fb98c24be1c14a19052dabcea99656ded0d", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-motion-git", "r47.5d881745-1", "1cd754a3a6d3505f0bd3c1585e2d2b5e9e5300ba36a317823f573e8b2fca387b", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-optimus-git", "r47.5d881745-1", "11e603cc0491415aba36dc5b9f289c0df3aa438911b2c71662ca2ef497a9c99a", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-owl-git", "r47.5d881745-1", "fa8c588737014c42e722d549e20ed2f680ebd929706e404c9eb9dea8242d5a5b", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-pie-git", "r47.5d881745-1", "bc72346d00c2af12e7bc8687596ee773bed94ddc2de0c608d3d24bc70fced061", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-pixels-git", "r47.5d881745-1", "b6df5344c11b9f22beb3857326f483c9b354dd8e93addbda45464d975d4f70ae", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-polaroid-git", "r47.5d881745-1", "ed60056b9873156285e9fb797176439b76d389743a48240ec75a219818c833a6", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-red-loader-git", "r47.5d881745-1", "e7315a7bb6e5a743a4232fdb21923e39d60038d8322e18b610f31c90ad8d3e4c", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-rings-2-git", "r47.5d881745-1", "cb784f6e243eb240367e2a0e2a4b98ef9b4dc47dd746d7b7b97c0f763e86de2d", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-rings-git", "r47.5d881745-1", "c67637709db7b1210f7280dd37eaeefdba87d1e14ba1e5907fd01dfefb0cb530", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-rog-2-git", "r47.5d881745-1", "7b79042a610031d9d5f99596ca3811c5452397611149988ae75a411092825f45", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-rog-git", "r47.5d881745-1", "f11581117145f2e310f6c95c4e80cc90d13ebd54fc8a9f0358b0c88153e0c455", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-seal-2-git", "r47.5d881745-1", "13d2041df4db719978badd54db8378713fdd7e5e1e1c80379fdd6802b51e0e0b", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-seal-3-git", "r47.5d881745-1", "b54792b8ea36f147bf96c6ff1898921b1479b0a3f72414103a3b9eb7292d25fa", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-seal-git", "r47.5d881745-1", "479d6deb52b2ef911a46dfefddbe07c00ff1aba03d11836447ce834b8d7621c9", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-sliced-git", "r47.5d881745-1", "ae81c1097571a9260d29f60503a59a784d547ebea8c4a519ed778c6a3b8ea19a", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-sphere-git", "r47.5d881745-1", "7bda6e9ec4961042fc649081978e833b4bf0e711084d6f3b8f03eb86fd415638", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-spin-git", "r47.5d881745-1", "3daf75ebdf9aeaa33e597816827bcdd359912d0a77e13144b5959ba4978dd6eb", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-spinner-alt-git", "r47.5d881745-1", "e7ca87ba769b8b5b093ef57162bd7746be485cf484c96658a2f5e1479efdd098", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-splash-git", "r47.5d881745-1", "d0849bf115c51c65624af2efbaf1ca4678f0b3ada553f9c438393776869f3b72", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-square-git", "r47.5d881745-1", "052d513677b3577c836de7ecf1ed3c0f510a3952d11974d849a68408550f34c2", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-square-hud-git", "r47.5d881745-1", "13310fca276b24645d232229f3414dc0fe6d9e1a706f09fd4fb0cbd6fc461829", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-target-2-git", "r47.5d881745-1", "251d1af2e8be8f9ec56e449d4d5cd8dd997a9a22ae4021f3dea07367cea2c51a", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-target-git", "r47.5d881745-1", "40dbf34e74542ff4e3b9b77bb1680b0be5d3e68d142d1eb5aefe440eec0c1204", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-tech-a-git", "r47.5d881745-1", "7bc8a528861a76de6a563ec4514d9835c27184c713c20089d2e75140a2faf804", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-tech-b-git", "r47.5d881745-1", "0680c6a14a8808ba9bd8ec6b7b21ad1c5d78649fde50440bc3e30c47eb485c8f", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plymouth-theme-unrap-git", "r47.5d881745-1", "d0e02c8d7fffbb6f751326ffc40da5fd47d333142653200b2c1c37390877e2ed", arch = "any",
    needs = ["plymouth"],
    description = "The plymouth theme collection by adi1090x")
chaotic("plzip", "1.13-1", "f1354c1da051f37816b808f26a923e0dece57baa802d2ddb4499de010a3b12f6",
    needs = ["lzlib"],
    description = "A massively parallel lossless data compressor based on the lzlib compression library")
chaotic("pm2ml", "2021.11.20.1-15.2", "63e42f05451be8fa05f52a0a0237bfd3828a0d7b98fa982b723e9d4328de67ee", arch = "any",
    needs = ["pyalpm", "python", "python3-xcgf", "python3-xcpf"],
    description = "Generate metalinks for downloading Pacman packages and databases.")
chaotic("pokego-git", "0.6.0.r4.gca409b2-1", "8121cc5ca466f716379d762dd697b11fb0c8e6d6b05a20ef49818b305fee14ed",
    description = "Tool to display Pokémon sprites in the terminal")
chaotic("pokemon-colorscripts-git", "r114.5802ff67-1.2", "451c17095f62236e9e505fe32e4e36f7d893431533eb1c12e53e1578cb3a7c8e", arch = "any",
    needs = ["python"],
    description = "Print Pokemon ASCII art in the terminal")
chaotic("pokerth", "2.1.12-3", "35b810f755eebfb0a9eae1ea5e35749da3479928764ee5a6ec622f76a50a9ad6",
    needs = ["boost-libs", "openssl", "protobuf", "qt6-base", "qt6-declarative", "qt6-multimedia"],
    description = "Client to online Poker game written in C++/Qt")
chaotic("pokete-git", "0.10.0.rc4.r128.g564d6f32-1", "d5cbc5a744ef6bd5eebe4327ad1eb6704fa17245f3d46d285d1be74bb4659341", arch = "any",
    needs = ["python", "python-scrap_engine-git", "alsa-lib"],
    description = "A terminal based Pokemon like game")
chaotic("polkit-consolekit", "128-1", "f76ab2ed168360db6a14ca073cc97d4d1873d262d8f8312f5ef02e0f2cbcb0c4",
    needs = ["glib2", "pam", "expat", "duktape"],
    description = "PolicyKit with ConsoleKit support for non-systemd systems")
chaotic("polybar-git", "3.7.2.r29.gf99e0b1c-1.1", "01937dae6f79648f32e81fbd3e0e00319a88ab70e10189f70270931bf906465a",
    needs = ["libuv", "cairo", "xcb-util-image", "xcb-util-wm", "xcb-util-xrm", "xcb-util-cursor", "alsa-lib", "libpulse", "libmpdclient", "libnl", "jsoncpp", "curl"],
    description = "A fast and easy-to-use status bar")
chaotic("polychromatic", "0.9.8-1", "e0d07b9791582b18d25dd2b09aad778a9e5de65552f89ed595a4ccbe82203273", arch = "any",
    needs = ["libappindicator", "python", "python-colorama", "python-colour", "python-gobject", "python-openrazer", "python-pyqt6", "python-pyqt6-webengine", "python-requests", "python-setproctitle", "qt6-svg"],
    description = "RGB lighting management front-end application for OpenRazer")
chaotic("polyclipping", "6.4.2-6", "22462f98c705502a1f1b18495a6ba1d0dbcd279ffdef0f0e53c3f6845f59e66f",
    needs = ["glibc", "libgcc", "libstdc++"],
    description = "Polygon clipping library")
chaotic("polyglot-winboard-git", "2.0.4.r11.g433d26d-1.1", "2243ad134a57334e701d3d2b9b8dd8786187e6ae7f068804b81ba6866c05b6c4",
    needs = ["glibc"],
    description = "UCI/USI/UCCI Chess Protocol to XBoard/WinBoard adapter")
chaotic("pop-icon-theme-git", "1:3.5.1.r0.g1a575a8-2", "22751f2b8455e0c9c2e7ca4df14e3c6fb9073e35e0c00ee3b946b61bd9ef8a0f", arch = "any",
    needs = ["adwaita-icon-theme"],
    description = "System76 Pop icon theme")
chaotic("pop-launcher-git", "1.11.0.r2.g4111617-1", "5ebd4d55767836186c7eae77cb5bebb75dc26bcb7f4d4bd65542eb9a078f35d6",
    needs = ["dbus", "fd", "libqalculate", "libglvnd", "libxkbcommon", "pop-icon-theme-git", "bash", "xdg-utils"],
    description = "Modular IPC-based desktop launcher service")
chaotic("pop-shell-plugin-system76-power-git", "1.11.0.r2.g4111617-1", "d8c92ad9af7f73271a9d6330783d9141d42ec277f4434d06f31030e1b7e3e379",
    needs = ["gnome-terminal", "pop-launcher-git", "system76-power"],
    description = "System76 Power scripts for the launcher")
chaotic("pop-shell-shortcuts-git", "1:r30.52cc83f-2", "5dd710fb8c6df31c3bc1ec3bdba6b0b0f531acbfa878a8b6d4b9a5ab0f08351a",
    needs = ["gtk3"],
    description = "Application for displaying and demoing Pop Shell shortcuts")
chaotic("pop-sound-theme-git", "5.5.1.r7.g25ea85d-1.1", "822d03537a6996b6b756af0f5c9238d0db9a5b43bc163207186d680f7a91f268", arch = "any",
    description = "System76 Pop sound theme")
chaotic("poppler-qt-lcd", "26.02.0-1.5", "c5726b608fd17412d626bf90956fe5b5cfe8c4cceb63312b5dfbe0a44a1196be",
    needs = ["qt5-base", "cairo", "poppler"],
    description = "Poppler Qt bindings, with patches to allow subpixel rendering via Cairo")
chaotic("popsicle-git", "1.12.0.r4.gc0cfdf3-1", "5cde9b00aee1646c812b8af17e8fd52406fb6b06096ee484135d0ab9efd0083d",
    needs = ["glibc", "hicolor-icon-theme", "libgcc", "libxkbcommon"],
    description = "Linux utility for flashing multiple USB devices in parallel, written in Rust")
chaotic("portainer-bin", "2:2.45.5-1", "f0a78e676d867358110c3be188743f3c925b6bb13e22ce57ad86ef65b721640f",
    needs = ["docker", "docker-compose"],
    description = "A lightweight docker management UI (STS)")
chaotic("postman-bin", "12.41.3-1", "cbcfebacb89aacfacb040d409ef3312a400bb51d12dfc9aa19fb21152acb446a",
    needs = ["libcups", "systemd-libs", "libxfixes", "libx11", "cairo", "nspr", "hicolor-icon-theme", "bash", "at-spi2-core", "expat", "libxkbcommon", "glib2", "pango", "libxcomposite", "mesa", "nss", "gcc-libs", "gtk3", "libxrandr", "libdrm", "libxcb", "libxext", "alsa-lib", "libxdamage", "dbus", "libsecret", "glibc"],
    description = "Build, test, and document your APIs faster")
chaotic("powerpanel", "1.4.2-3", "f9c16c28f5084d2c7660a8cbcbea623c754302f842b5560d214d55b0f58fa467",
    description = "CyberPower UPS daemon")
chaotic("powershell-bin", "7.7.1-1", "b515ae155c3e624bf151a8ebb1941ed386e7ec94c05f6e17dc0ee30a56c6a7d7",
    needs = ["gcc-libs", "glibc"],
    description = "A cross-platform automation and configuration tool/framework (binary package)")
chaotic("ppsspp-git", "2.0.1.r95.g101ac68-1", "c5ea1c896c6e216045c9bd017e6c8e3085be5249ca38bb4940eabfdfd3219d5f",
    needs = ["glew", "hicolor-icon-theme", "libglvnd", "libzip", "sdl3", "sdl3_ttf", "snappy"],
    description = "PSP emulator written in C++")
chaotic("prboom-plus", "2.6.66-3", "aa05a095d80a07fe10740f06899778fe67c77efb96002122200fd5009dca6e96",
    needs = ["sdl2-compat"],
    description = "An advanced, Vanilla-compatible Doom engine based on PrBoom")
chaotic("preload", "0.6.4-9.2", "a38e7cd2afc807856f9e8dcd649ce5347a927fe2bc1278f69b9b44d8af0fc5f8",
    needs = ["bash", "glib2"],
    description = "Makes applications run faster by prefetching binaries and shared objects")
chaotic("prelockd", "0.9-3.3", "0e55c05b700ec967daace7e81d16ae31332b4381a67f2502ffb5b74eb261a002", arch = "any",
    needs = ["python"],
    description = "Lock executables, shared libraries in memory to improve responsiveness")
chaotic("prestopalette", "0.1.31-1.6", "c74579c839ecc64684cb5c252aa09f2788de1d1bfd2e4948100d75fdd7d736cf",
    needs = ["hicolor-icon-theme", "qt5-multimedia"],
    description = "Tool for artists to create harmonious color palettes")
chaotic("primus-vk-git", "1.6.4.r0.g7076c2e-1", "add75fb6a15df57373bc5177488d39fad30111ded178c6aefdc716d0292b804a",
    needs = ["bumblebee", "libxrandr", "nvidia-utils", "primus", "vulkan-icd-loader"],
    description = "Nvidia Vulkan offloading for Bumblebee")
chaotic("prismlauncher-git", "12.0.0.r216.gca9f06f-1", "ad73296ab0bb396d48daafe3cb00720f03f0301f742dc5eb3207ed3122a89f12",
    needs = ["cmark", "gcc-libs", "glibc", "hicolor-icon-theme", "jdk17-openjdk", "libarchive", "libglvnd", "qrencode", "qt6-base", "qt6-imageformats", "qt6-networkauth", "qt6-svg", "qt6-wayland", "tomlplusplus", "zlib"],
    description = "Minecraft launcher with ability to manage multiple instances")
chaotic("privatebin-cli", "2.2.1-4", "079afc0cd51f5ca0eb2a585390941259039e8a8961e2de82753ce9958cccf684",
    needs = ["glibc"],
    description = "A powerful CLI for creating and managing PrivateBin pastes with ease")
chaotic("prjapicula", "0.34-1", "2b0144eff0ebad5a276b79cdeeac5e64f8eb8ee2552808094e2256db940ec297",
    needs = ["python", "python-msgspec", "python-fastcrc"],
    description = "Project Apicula bitstream documentation for Gowin FPGAs")
chaotic("prjapicula-git", "0.36.r33.g81d10fd-1", "03ba69e26b4d7dd2243cb7ef874662fa74e9eb64d664eb29c4534e0e74b51506",
    needs = ["python", "python-numpy", "python-msgspec", "python-fastcrc"],
    description = "Project Apicula bitstream documentation for Gowin FPGAs")
chaotic("prjoxide-git", "r465.ea3fe12-1", "bcf38f0dd89d7d770a673c08d7ed6592c495a23b5453835dea4340f8ac9d9570",
    description = "Project Oxide LatticeSemi 28nm Nexus FPGA Bitstream Database")
chaotic("prjtrellis-db-git", "r332.68acbbb-1", "52f945524e0662b7c25895cd42285f531c0dcd1906a0c1d29cd8bab9c52676a7", arch = "any",
    description = "Project Trellis (Lattice ECP5 bit-stream format) database")
chaotic("prjtrellis-git", "1.4.r94.g8e1feb3-1", "56431d741cdc2b93626ba011d2523f6d9cb439f385541a651e326a6561694709",
    needs = ["boost-libs"],
    description = "Tools for working with the Lattice ECP5 bit-stream format")
chaotic("prjxray-db-git", "r258.0a0adde-1", "dfc29251081c4025c931a370d59172f01a1d5a9320a64c1d5eb5fcff9afa6ab8", arch = "any",
    description = "Project X-Ray (Xilinx 7-series bit-stream format) database")
chaotic("prjxray-tools-git", "r3949.c9f02d85-1", "e16bdad744af569987538d48a93f1cf282b41c6b0f9c0095f03c19a1ce91ec73",
    needs = ["gcc-libs"],
    description = "Documenting the Xilinx 7-series bit-stream format")
chaotic("processing", "4.5.7-2", "68fe169fcd1b1c800f08d574dd52d82d82f5ccc4e34c998c4696e22eca83f6e8",
    needs = ["jdk17-openjdk", "ffmpeg", "bash", "glibc", "mesa", "libdrm", "libx11", "libxi", "libxrandr", "libxrender", "libxcursor", "libxxf86vm", "zlib"],
    description = "Programming environment for creating images, animations and interactions")
chaotic("profile-sync-daemon-git", "8.1.r0.gda29a6e-1", "59a67a92ed440ae7effe7f391b198fa191fad35e0893816b0265b7b8535dd60a", arch = "any",
    needs = ["git", "bash", "findutils", "procps-ng", "rsync", "systemd-compat"],
    description = "Symlinks and syncs browser profile dirs to RAM")
chaotic("proftpd", "2:1.3.9g-1", "dcf89e4cf9ad8a8bd93a25a689c8a7548863dcd04fa09b47e3298609aa8a5e0d",
    needs = ["mariadb-libs", "postgresql-libs", "libcap", "pam", "hiredis", "libsodium", "acl", "perl", "zlib", "libxcrypt", "libldap", "ncurses", "glibc", "openssl"],
    description = "High-performance, scalable FTP SSL TLS and SFTP server")
chaotic("properties-cpp", "0.0.4-1", "eae6160c6f49da993608fff5e8a6adf8fd34693d5dfda615933490c202b9817f", arch = "any",
    description = "A very simple convenience library for handling properties and signals in C++11")
chaotic("protobuf-21", "21.12-6", "d490ca04c0a3ed1bc3d3144ae611e1d6908738f0546dbc03e1af1098b479f29d",
    needs = ["abseil-cpp11", "gcc-libs", "glibc", "zlib"],
    description = "Protocol Buffers (legacy)")
chaotic("protoc-gen-go", "1.36.12-1.3", "f196174ec0187c17b33e634c71edc057cf765d441d67f2ea81c9fd4cab16a5a6",
    needs = ["glibc", "protobuf"],
    description = "Go support for Google's protocol buffers")
chaotic("protoc-gen-go-grpc", "1:1.6.2-1", "c39d63418dec29e92d1f05f773fa831bd4662a88e173e7719cd63ff4fdf9fcbf",
    needs = ["glibc", "protoc-gen-go"],
    description = "gRPC bindings generator for Go language")
chaotic("proton-cachyos-native", "1:11.0.20261204-1", "57d0c0a24ac98282f29df901e30ea59f2fef08a6ba0bb921a9a7f9e36ad45607",
    needs = ["attr", "cabextract", "desktop-file-utils", "fontconfig", "flac", "freetype2", "libgcc", "gettext", "glib2", "glibc", "libgudev", "libnsl", "libpcap", "libunwind", "libvpx", "libwebp", "libx11", "libxcursor", "libxext", "libxkbcommon", "libxml2", "libxi", "libxrandr", "mpg123", "pipewire", "python", "python-six", "rtkit", "speex", "speexdsp", "at-spi2-core", "cairo", "curl", "dbus-glib", "freeglut", "gdk-pixbuf2", "glu", "lcms2", "libcaca", "libcanberra", "dbus", "libdrm", "libice", "libibus", "libnm", "libusb", "libvdpau", "libvorbis", "libxft", "libxmu", "libxrender", "libxtst", "nspr", "openal", "pango", "sdl2-compat", "librsvg", "libsm", "libtheora", "vulkan-intel", "unzip", "wayland", "xz"],
    description = "A compatibility tool for Steam Play based on Wine and additional components, experimental branch with extra CachyOS flavour (native build)")
chaotic("proton-cachyos-slr", "1:11.0.20261204-1", "ae0245308114ab9aa6be0bcc7e09f39c1c9a603e79772f257974a5aa1a1b6c30",
    needs = ["bash", "coreutils", "curl", "dbus", "desktop-file-utils", "diffutils", "freetype2", "gdk-pixbuf2", "glibc", "hicolor-icon-theme", "libgcc", "libxcrypt", "libxcrypt-compat", "libxkbcommon-x11", "lsb-release", "lsof", "nss", "python", "rtkit", "gnu-free-fonts", "usbutils", "vulkan-intel", "vulkan-icd-loader", "xdg-user-dirs", "xorg-xrandr", "xz", "lib32-alsa-plugins", "lib32-fontconfig", "lib32-gcc-libs", "lib32-glibc", "lib32-libglvnd", "lib32-libgpg-error", "lib32-libnm", "lib32-libva", "lib32-libx11", "lib32-libxcrypt", "lib32-libxcrypt-compat", "lib32-libxinerama", "lib32-libxss", "lib32-nss", "lib32-pipewire", "lib32-systemd", "lib32-vulkan-intel", "lib32-vulkan-icd-loader"],
    description = "A compatibility tool for Steam Play based on Wine and additional components, experimental branch with extra CachyOS flavour (Steam Linux Runtime build)")
chaotic("protonplus", "0.6.10-1", "0899ae3187616fc825b87464602454219c36c2fde8824bcc08599f0769f9b7ce",
    needs = ["gtk4", "json-glib", "libadwaita", "libarchive", "libgee", "libnotify", "libsoup3", "libyaml", "sdl3", "which"],
    description = "A modern compatibility tools manager")
chaotic("protontricks-git", "1.15.2.r1.g4746749-1", "98182b4da207010f70e79647bc6e62c479c50515cec0eab4d78687a9ac7788c8", arch = "any",
    needs = ["python-pillow", "python-vdf", "winetricks"],
    description = "A simple wrapper that does winetricks things for Proton enabled games.")
chaotic("protonup-git", "0.1.5.r6.gd702a3e-2", "25344a952d07a546f60ee52124681f1f9c567b5f11ae5448fc85c879d9a4c8eb", arch = "any",
    needs = ["python", "python-requests"],
    description = "Install and Update Proton-GE")
chaotic("protonup-qt", "2.16.0-1", "573cbedae83a4dba4048b74e2caca43a0d6fe40295e5e68a3fe6ac09571ba0ec", arch = "any",
    needs = ["pyside6", "python-inputs", "python-pyxdg", "python-requests", "python-steam", "python-vdf", "python-yaml", "python-zstandard", "qt6-tools", "which"],
    description = "Install and manage GE-Proton, Luxtorpeda & more for Steam, Lutris and Heroic")
chaotic("proxmox-backup-client", "4.2.15-1", "af481a83c98b9c2a0968c560aac90b1c856a75c5afed118135d7a3850a014005",
    needs = ["acl", "fuse3", "gcc-libs", "openssl"],
    description = "Client for Proxmox Backup Server")
chaotic("proxy-ns", "2.4.5-1", "1e1fde88bba5a1288d288e1b6698a4f0f9d2cb6e6ec09d8f97e518b6ec53c4a7",
    description = "Run programs in a network namespace where all traffic go through proxy")
chaotic("ps7_libpicocv", "1.1.44_1r444-1", "da62569e3d481a80b0e35be21f75b7930e96feae7e92263618e1bec60a368840",
    needs = ["execstack"],
    description = "Library for Pico Technology PicoScope 7 Oscilloscope Software")
chaotic("ps7_libpicoipp", "1.4.1_0r45-1", "b599828e3608583e91bb6d31e43be1c40605db93f9948169b4f06962b5a20632",
    needs = ["gcc-libs", "execstack"],
    description = "Library for Pico Technology PicoScope 7 Oscilloscope Software")
chaotic("ps7_libps2000", "3.0.152_3r6217-1", "4e3522215ab1241e6210bbc2456b526c4ddd1950a2f89f5274cc34f21afa8b6b",
    needs = ["libusb"],
    description = "Library for PicoScope 2000 series in PicoScope 7")
chaotic("ps7_libps2000a", "2.2.159_5r6606-1", "7049542275259dc2f57dde6c5e9e5878c3ffcb9dcdeb59e3e01269680e2da6d3",
    needs = ["libusb"],
    description = "Library for PicoScope 2000a series in PicoScope 7")
chaotic("ps7_libps3000", "4.0.151_3r6217-1", "56b0270ac19c67e2cb2b12de67da3155c97819582b99745a61bed552056b3d5b",
    needs = ["libusb"],
    description = "Library for PicoScope 3000 series in PicoScope 7")
chaotic("ps7_libps3000a", "2.2.160_6r7569-1", "076bc07a59fe95b7789cfe1c3c447219e6f930d765574365ed656ecb27fc5e3a",
    needs = ["libusb"],
    description = "Library for PicoScope 3000a series in PicoScope 7")
chaotic("ps7_libps4000", "2.1.153_2r6217-1", "00232c4538a78423c8b4943fbe991fff81498e28745bbbfd0b2b910ba23970ff",
    needs = ["libusb"],
    description = "Library for PicoScope 4000 series in PicoScope 7")
chaotic("ps7_libps4000a", "2.2.265_2r7906-1", "3e8683a973cd9ce5c82477cc13a69e5364e58378328ef8d7800dd92e16f6d4df",
    needs = ["libusb"],
    description = "Library for PicoScope 4000a series in PicoScope 7")
chaotic("ps7_libps5000", "2.1.152_3r6217-1", "30d1844f2bcd0ce68bd96e31af428efa9705eac293217feace9edaaebed8bfbe",
    needs = ["libusb"],
    description = "Library for PicoScope 5000 series in PicoScope 7")
chaotic("ps7_libps5000a", "2.2.16_5r5110-1", "55670f58869e13fcfcdf137a80948169d7f9081640ff8eb5d0ede5108f09ad25",
    needs = ["libusb"],
    description = "Library for PicoScope 5000a series in PicoScope 7")
chaotic("ps7_libps6000", "2.1.152_6r6217-1", "e7d12bcb28f268b92c3bed6df4191c444b8aebfb87c20568c7daff37b145910c",
    needs = ["libusb"],
    description = "Library for PicoScope 6000 series in PicoScope 7")
chaotic("ps7_libps6000a", "2.1.3_0r232-1", "69fcd0f673ca6365fd18fc9a51fbb55e1ae69e3c8c0d449ee677f160f2eda72b",
    needs = ["libusb"],
    description = "Library for PicoScope 6000a series in PicoScope 7")
chaotic("pspp", "2.1.4-1", "022bf0d1be5d3ca68d4204f3634752889eacbbfc0e6c73d2ed216220277cfc6c",
    needs = ["cairo", "cblas", "glib2", "glibc", "gsl", "gtk3", "gtksourceview4", "harfbuzz", "hicolor-icon-theme", "libxml2", "pango", "postgresql-libs", "readline", "spread-sheet-widget", "zlib"],
    description = "Statistical analysis program. Free replacement for SPSS.")
chaotic("psst-git", "r656.064adf8-1", "b8852c39f4d39aaa46ac941caa12aabbbdcd17dfcff91920277b31562ba923e7",
    needs = ["gtk3", "openssl", "alsa-lib"],
    description = "Fast and multi-platform Spotify client with native GUI")
chaotic("pterodactyl-panel", "2.0.0-1", "5438d5762464ff68e2367843a89de880f82312d36c74c152cdf4ba52e094f37c", arch = "any",
    needs = ["php", "php-gd", "php-sodium"],
    description = "An open-source game server management panel")
chaotic("publii", "0.47.9-1.1", "d8c19dc0d03e85bc367b14313f75fc9b86fb08f741fa5fe83b7d8b00ac654c05",
    description = "Publii is a desktop-based CMS for Windows, Mac and Linux that makes creating static websites fast and hassle-free, even for beginners")
chaotic("pulseaudio-control", "3.1.1-2.1", "ddff03850988c1f369b5efcba26982b3f4e163959de29bdde6c379fe0ece13f7", arch = "any",
    needs = ["bash", "libpulse", "pulse-native-provider"],
    description = "Easily control PulseAudio from any status bar")
chaotic("pulseaudio-module-xrdp-git", "0.8.r9.gc27d539-1", "ebfbe383e405df957942bcad6b1d373d02fcf054563b42899bd17e8bb1918aa9",
    needs = ["pulseaudio", "xrdp"],
    description = "xrdp pulseaudio module")
chaotic("pulseview-qt6-git", "0.4.2.r832.gaf02198-1.5", "4ac87e8bcd8d89e67660e61857da9fe29b99150740e32a75b944a0852bb2648a",
    needs = ["boost-libs", "libsigrok-git", "libsigrokdecode-git", "qt6-base", "qt6-svg", "hicolor-icon-theme"],
    description = "A Qt based logic analyzer, oscilloscope and MSO GUI for sigrok. (git version built with Qt6)")
chaotic("pup", "0.4.0-3.1", "e24938c56ad103afcc9a5b1d0390a0cdcfb0fff97615eb58ad8c41b826e8fffe",
    needs = ["glibc"],
    description = "Command line tool for processing HTML")
chaotic("pw-viz", "0.3.0-1.1", "217fea544e9791fd4f9568e8efe1618ad121eb60000cdbda0c0dec1833819b77",
    needs = ["pipewire", "fontconfig"],
    description = "Pipewire graph editor")
chaotic("pyinfra", "3.11.3-1", "ff43c854e87c121d2c2ad98d16b5cdc672081139f1d5631126b9d5a654abd2b5", arch = "any",
    needs = ["python", "python-click", "python-dateutil", "python-distro", "python-gevent", "python-jinja", "python-packaging", "python-paramiko", "python-pydantic", "python-typeguard", "python-typing_extensions"],
    description = "Automate infrastructure super fast at massive scale")
chaotic("pyradio-git", "0.9.3.11.31.r4.gb5f0e33-1", "72bdb5d0bce3356863df15afb06c91c3f53550f2dcb1d833f88df45ba19a21e7", arch = "any",
    needs = ["python-dnspython", "python-requests", "python-psutil", "python-netifaces", "python-rich", "python-dateutil", "python-charset-normalizer", "python-rapidfuzz"],
    description = "Internet radio player for the command line")
chaotic("pyrefly", "1.5.3-1", "0faa449ced275bd6c598a790876569cc074dc635b8a7ce841b914c4bff92ce47",
    description = "A fast type checker and IDE for Python")
chaotic("python-acestream", "0.2.0-4.1", "66dd1085ee97906b43dafffd37d26a13a5037836d79328c2251b642fe4276c7c", arch = "any",
    needs = ["python", "python-setuptools"],
    description = "Python interface to interact with the AceStream Engine and the HTTP API")
chaotic("python-antenna-optimizer", "0.3-1", "12d2eadbf8ed30856e8ea539875c5832cb499d8ad37a21c47e1b4c717dcd4ea0", arch = "any",
    needs = ["python-matplotlib", "python-numpy", "python-pgapy", "python-pynec", "python-rsclib", "python-scipy"],
    description = "Optimize antennas using NEC and a genetic algorithm")
chaotic("python-asyncio-dgram", "3.0.0-1", "418c9bff014d2ea380f8412fc223497c5933b332b1f58ed26a3755cee67a324f", arch = "any",
    needs = ["python"],
    description = "Higher level Datagram support for Asyncio")
chaotic("python-auditok", "0.5.2-1", "dbd9c6736e467734de77b88771cd200036b942bfac29d894d7f63f89048f2820", arch = "any",
    needs = ["python", "python-matplotlib", "python-numpy", "python-sounddevice", "python-webrtcvad"],
    description = "An audio/acoustic activity detection and audio segmentation tool.")
chaotic("python-bandcamp-api", "0.2.3-2.2", "e14d411ed1dcf7a4757bbabc789e7945cd146268a59b6aa05aa26e138a3a2b3d", arch = "any",
    needs = ["python-beautifulsoup4", "python-demjson3", "python-html5lib", "python-lxml", "python-requests", "python-setuptools"],
    description = "A simple way to get info from Bandcamp")
chaotic("python-bempp-cl", "0.4.2-1.1", "2ef342f6a0d9a8e4d2e07b31367374be22b41368ba230266457714d4fcee7093",
    needs = ["python-numpy", "python-scipy", "python-numba", "python-meshio"],
    description = "A fast Python based just-in-time compiling boundary element library")
chaotic("python-bsdiff4", "1.4.4-1", "92ff4a74268587e0df971d46e627269e8954558749c94aeaf7c72c6ec15c31f5",
    needs = ["python"],
    description = "Binary diff and patch using the BSDIFF4-format")
chaotic("python-chess-git", "2.0.0.r0.g0ae24c07-1", "e308e6e7f73e9fc25904136aabd12b3a796dad1c27acc3a8d914ffbc3bff777b", arch = "any",
    needs = ["python"],
    description = "Chess library with move generation/validation and common format support")
chaotic("python-cinemagoer", "2023.05.01-1.3", "da6de4f3b7ee83475010b4c9abda4eb4ee2ee6b43e5dda591a61387983353831", arch = "any",
    needs = ["python-lxml", "python-sqlalchemy", "python-tqdm", "python-setuptools", "python-importlib-metadata"],
    description = "Python bindings for the Internet Movie Database (IMDb)")
chaotic("python-click-option-group", "0.5.10-1", "51c9fde4b5633667fa5aab8cc036111fadc4650b94c53b43e1acc95ab2b78a53", arch = "any",
    needs = ["python", "python-click"],
    description = "Option groups missing in Click")
chaotic("python-clickgen", "2.2.5-1.2", "e8d0f502c8a8e1a4ab2e8110801fad14ab94732013a4e0f28a705ce284bba3dd", arch = "any",
    needs = ["python-attrs", "python-numpy", "python-pillow", "python-toml", "python-yaml"],
    description = "X11 & Windows cursor building API")
chaotic("python-clickgen1", "1.2.0-1.4", "070847a4a123c6b3743554101645de3ddd385afe41e55d78ae590317505ef191",
    needs = ["libpng", "libx11", "libxcursor", "python-pillow"],
    description = "X11 & Windows cursor building API (legacy 1.X.X version)")
chaotic("python-climage", "0.2.2-1.2", "d83d92a2e80a230d58012df46b41813cd91257e844660719b40e507a98bf1702", arch = "any",
    needs = ["python", "python-kdtree", "python-pillow"],
    description = "Convert images to beautiful ANSI escape codes")
chaotic("python-cloudscraper", "3.0.0-2", "60e7e0933faa49c6852153c4fc7b5172788e20aa41edebfcdd7f38641647c58d", arch = "any",
    needs = ["nodejs", "python", "python-brotli", "python-pyparsing", "python-requests", "python-requests-toolbelt", "python-urllib3"],
    description = "Python module to bypass Cloudflare's anti-bot page")
chaotic("python-cmake", "4.5.1-1", "010463cdcbdb60233b6256300a901bd45c4dd7374ece2cf7e5935eb3138bacf6",
    needs = ["bash", "cmake", "glibc", "libgcc", "libstdc++", "libidn2", "openssl", "ncurses", "python"],
    description = "CMake is an open-source, cross-platform family of tools designed to build, test and package software")
chaotic("python-codegen", "1.0-5.4", "c66c2983f66c6bf32b269392d887432292d531cb7fdefc6949ae1eb10131a53f", arch = "any",
    description = "Extension to ast that allow ast -> python code generation.")
chaotic("python-crc", "7.1.0-1.2", "02bf2a4c1602e4574d0a848282f0dfd7efb3cc0c3267967e69a3331a999b9224", arch = "any",
    needs = ["python", "python-poetry"],
    description = "Library and CLI to calculate and verify all kinds of CRC checksums")
chaotic("python-csxcad-git", "1:0.8.0.alpha1.r17.gff72b26-1", "4cffbd3f19b385c2961fee10a5421f87144887511318636c75f78eee327d0f1d",
    needs = ["python", "python-matplotlib", "python-numpy", "csxcad-git"],
    description = "A C++ library to describe geometrical objects and their properties - python module")
chaotic("python-cvc5", "1.4.1-1", "bff69267357016e4ae5095cb2f2940ff6eefaac41a98c46c5bb52f74285ffbe7",
    needs = ["python", "gcc-libs", "glibc"],
    description = "Python bindings for cvc5")
chaotic("python-cxxheaderparser-git", "2.2.0.r0.gf2759fb-1", "8e5a0b87c9cb865c4d9000861a6fb1065b43eb4e5320741c19dd46aaec18950a", arch = "any",
    needs = ["python"],
    description = "Parse C++ header files and generate a data structure representing the class")
chaotic("python-dacite", "1.9.3-1", "fe29e6febf217cd06f7251a2176b397519cd35527295487e1db29445535c529a", arch = "any",
    needs = ["python"],
    description = "Simplify creation of data classes (PEP 557) from dictionaries.")
chaotic("python-deezer-py", "1.3.7-5.1", "becb689a5a08dc2288aeec498dfd6027e47fe97072f34a353edf096c52c84ea0", arch = "any",
    needs = ["python", "python-requests"],
    description = "A wrapper for all Deezer's APIs")
chaotic("python-demjson3", "3.0.6-2.2", "7ecc9b916cadee2fba3e06fb8ab37cd85fb52794826d8bb5a86e61a28882ebad", arch = "any",
    needs = ["python"],
    description = "encoder, decoder, and lint/validator for JSON (JavaScript Object Notation) compliant with RFC 7159")
chaotic("python-desktop-entry-lib", "5.0-2", "57bde6d993e7dc63b18cc998c99abcede90538b16d12d5fece45df7a41337981", arch = "any",
    needs = ["python", "xdg-user-dirs", "desktop-file-utils"],
    description = "A library for working with .desktop files")
chaotic("python-dlib-git", "20.1.r16.g6938e49-1", "4f1e7271d17eb791117f8d25bbfb56cfd3a01c14069ec855893afa79ec7f0aae",
    needs = ["cblas", "giflib", "lapack", "libjpeg-turbo", "libpng", "python", "ffmpeg"],
    description = "Dlib is a general purpose cross-platform C++ library designed using contract programming and modern C++ techniques. -- git non-CUDA version")
chaotic("python-docopt-ng", "0.9.0-1.2", "3326a437eac1bd9abab66407a8b560200853ccb03b5326fb46a8609bfeb388c9", arch = "any",
    needs = ["python"],
    description = "Jazzband fork of docopt, the humane command line arguments parser")
chaotic("python-docx2txt", "0.9-2.1", "ee338db0d239bea24669838ce10a508a5c9e89505d301b4c75ad73db16f8366c", arch = "any",
    needs = ["python"],
    description = "A pure python based utility to extract text and images from docx files")
chaotic("python-elgato-streamdeck", "0.9.8-1.1", "95627b4efe05a323e87fa0ad237f9c8b07e35e522a08bc190de3bba0a39f2247", arch = "any",
    needs = ["python", "python-pillow"],
    description = "Library to control Elgato Stream Deck devices")
chaotic("python-emoji-country-flag", "2.1.0-1", "cb30d64b89170e9c622138522f4730390e8d74f2da477b38120e5a4073aba2dc", arch = "any",
    needs = ["python"],
    description = "En/Decode unicode country flags emoji")
chaotic("python-enzyme", "0.5.2-1.2", "b95617a12d0d4d9acd907e74127ba491b3eefd59572ced396024d2f8c9053455", arch = "any",
    needs = ["python"],
    description = "Python module to parse metadata in video files.")
chaotic("python-ewmh", "0.1.6-8.1", "8944f3aef7d8dd4767f251eb7530077b1220d6fa6ac37c74a35f9c74d39b4226", arch = "any",
    needs = ["python", "python-xlib"],
    description = "Python implementation of EWMH (Extended Window Manager Hints)")
chaotic("python-fangfrisch", "1.9.3-2", "632df521e50fbccd981a7e04a741813c8abfb1ad16994621316c7b910a3d9a12", arch = "any",
    needs = ["clamav", "python-requests", "python-sqlalchemy", "sqlite"],
    description = "Freshclam like utility that allows downloading unofficial virus definition files")
chaotic("python-fasm-git", "0.0.2.r100.gffafe82-1.6", "0a4766c95e18282aceea2583ffeb869103789525d8d0664dd8f21c437d7170dc",
    needs = ["python", "python-textx", "antlr4-runtime"],
    description = "FPGA Assembly (FASM) Parser and Generation library")
chaotic("python-fastcrc", "0.5.0-1", "586112748d66ce963a4260f662bdfda857777259aae4f4194eaa37461869906d",
    needs = ["python"],
    description = "A hyper-fast Python module for computing CRC(8, 16, 32, 64) checksum")
chaotic("python-ffmpeg-python", "0.2.0-7.1", "f2241214a34d806aee22adf6ddf50e67d2344ba47d9b4c070be2592b2904b02f", arch = "any",
    needs = ["ffmpeg", "python", "python-graphviz"],
    description = "(old) Python bindings for FFmpeg with complex filtering support")
chaotic("python-ffsubsync", "0.5.1-2", "4909d3e56f9a306df2f9555aa21d71637deb84be062cc720080a0ec3f02ba4af", arch = "any",
    needs = ["python", "python-auditok", "python-chardet", "python-charset-normalizer", "python-faust-cchardet", "python-ffmpeg-python", "python-numpy", "python-pysubs2", "python-rich", "python-srt", "python-tqdm", "python-typing_extensions", "python-webrtcvad"],
    description = "Language-agnostic automatic synchronization of subtitles with video.")
chaotic("python-findsystemfontsfilename", "0.3.3-1.1", "e85c9d24cc30fb682a2f7082bd954390860cce470a0e67620271ddca6d124e0d", arch = "any",
    description = "Find the system fonts filename")
chaotic("python-flask-httpauth", "4.8.1-1", "aa065556c3932283440bbf160adc51a6c0dd960171817052c88ed4a88da25cdb", arch = "any",
    needs = ["python", "python-flask"],
    description = "Basic and Digest HTTP authentication for Flask routes")
chaotic("python-flask-limiter", "4.1.1-1", "b91a3c8d1b0b02e9a87f7c10bd5e4b2b3bd259c84c0c30e9cbfd7cdd14c28edb", arch = "any",
    needs = ["python", "python-flask", "python-limits", "python-ordered-set", "python-rich", "python-typing_extensions"],
    description = "Rate limiting for flask applications")
chaotic("python-fonttools-git", "4.69.1.r43.g1e57758-1", "def1015ffcc452b7aa2e7740a99b9194e2af568c1c380e3ee950836f8777aa52",
    needs = ["python"],
    description = "A library to manipulate font files from Python")
chaotic("python-fortune-python", "1.1.2-2", "85cb12054ae6c46ec5c22eb1539a2bdf15df1b5e8cdadf3f10a7601721c2311d", arch = "any",
    needs = ["python"],
    description = "A simple self-contained clone of fortune.")
chaotic("python-fpdf2", "2.9.0-1", "b0f213e38e15ae3725ccf4bd874bd69526354be03cc01d18d109ad2bb2a3bbf9", arch = "any",
    needs = ["python", "python-pillow", "python-defusedxml", "python-fonttools"],
    description = "Simple PDF generation for Python")
chaotic("python-ftputil", "5.2.0-1", "4bc4052bdf79aeaf1afcc09d48141060ca82be5954ec3a73f7c242ba075daee3", arch = "any",
    needs = ["python"],
    description = "High-level FTP client library")
chaotic("python-fusepy", "3.0.1-7.2", "c2431a15f77fd4ce3d36065eb14612ba42c816cf0d0974bd866351a11f19bcf5", arch = "any",
    needs = ["fuse2", "python"],
    description = "Simple ctypes bindings for FUSE (no active development)")
chaotic("python-fvs", "0.3.4-4.1", "3ac77761d6df72eff2c82cc5f1876782994d2138f3d534f44d4148e36cb62304", arch = "any",
    needs = ["python-orjson"],
    description = "File Versioning System with hash comparison, deduplication and data storage to create unlinked states that can be deleted")
chaotic("python-gevent-eventemitter", "2.1-6", "09999bdf4931e954f2ed6acb21913dc0c52e2936e042004c965a0037d7e5ffb1", arch = "any",
    needs = ["python", "python-gevent"],
    description = "EventEmitter using gevent")
chaotic("python-humblewx", "0.2.2-2.2", "7a5ff94be07667d9ba5782e670cdc254531c7bfecddcb2fa0a9e3c88e1ebafe8", arch = "any",
    needs = ["python"],
    description = "Library that simplifies creating user interfaces with wxPython.")
chaotic("python-hwdata", "2.4.3-2", "7c8f8f0c6fa2ed8e7c31cf1422ac91f570026250b0dee8e4705aa8e72c79acbb", arch = "any",
    needs = ["hwdata", "python"],
    description = "Python bindings to hwdata")
chaotic("python-imageio-ffmpeg", "0.8.2-1", "4c549125ba0565112b613b03a2f35fa73432524ef4ce730a12fc1be5358ec237", arch = "any",
    needs = ["python", "ffmpeg"],
    description = "FFMPEG wrapper for Python")
chaotic("python-iniparse-git", "0.5.3.r0.g89f6d3c-1", "28dbb7f42bc1fe67d0fefd1f1229512e114dac900645943155104b4a99c195f6", arch = "any",
    needs = ["python"],
    description = "Better INI parser library for Python")
chaotic("python-injector", "0.24.0-1", "5d30df37971180a2c5831a78d50283b55f830443f91a4c846c2cfa70d7c411cb", arch = "any",
    needs = ["python", "python-typing_extensions"],
    description = "Python dependency injection framework, inspired by Guice.")
chaotic("python-inputs", "0.5-4.3", "5a229eddd1e0ab2982568c9c228e68573c7182beb36ee6820a699385424bd7be", arch = "any",
    needs = ["python"],
    description = "Cross-platform Python support for keyboards, mice and gamepads")
chaotic("python-inquirerpy", "0.3.4-6.4", "79b8f3ab25c1e098b4b4dff6a0bd9d3cca9f1c3270f1f008275bca4a8f0d9757", arch = "any",
    needs = ["python", "python-pfzy", "python-prompt_toolkit"],
    description = "Python port of Inquirer.js (A collection of common interactive command-line user interfaces)")
chaotic("python-ipaclient", "4.13.7-1", "ff19737825597081b74abc2edb118a0a14110446f4de870be47e4bedee007ad7", arch = "any",
    needs = ["freeipa-client-common", "freeipa-common", "python-ipalib", "python-dnspython", "python-jinja"],
    description = "Python libraries used by IPA client")
chaotic("python-ipalib", "4.13.7-1", "8c30d37a2e2c9771839f0548a2f9321ee0921fae34c7e7fc0640a21b1bcba1fa", arch = "any",
    needs = ["freeipa-common", "python-gssapi", "gnupg", "keyutils", "python-cryptography", "python-netaddr", "sssd", "python-qrcode", "python-pyasn1", "python-pyasn1-modules", "python-dateutil", "python-yubico", "python-dbus", "python-setuptools", "python-six", "python-ldap", "python-dnspython", "python-netifaces", "python-pyusb", "python-urllib3", "python-ifaddr", "python-requests", "python-lxml", "python-pillow", "python-argcomplete", "python-systemd", "python-jwcrypto"],
    description = "Python libraries used by IPA")
chaotic("python-ite8291r3-ctl-git", "r30.4b43277-1", "2f5efe7a9d564e2d07e23a376f1fdff231e34f79340632e720033fc1832a44d4", arch = "any",
    needs = ["python", "python-pyusb"],
    description = "ITE 8291 (rev 0.03) userspace driver")
chaotic("python-itunespy", "1.6.1-1.2", "d24a9a25c5b7c64a0a3dab62b7c2be1af7ac5e2e9c5d7e4d8354c4079d0e297c", arch = "any",
    needs = ["python", "python-requests", "python-pycountry"],
    description = "itunespy is a simple library to fetch data from the iTunes Store API made for Python 3.X.")
chaotic("python-jaraco.vcs", "2.4.1-2", "5b6a83629d199cf3c0bc2d8c39e9f6dbc0337a500c8a782fccd08a604e7a29b1", arch = "any",
    needs = ["python-dateutil", "python-jaraco.classes", "python-jaraco.path", "python-jaraco.versioning", "python-more-itertools", "python-packaging", "python-tempora"],
    description = "Facilities for working with VCS repositories")
chaotic("python-jaraco.versioning", "1.1.0-3", "1c0f834631d59c66af7dd7dd9e00971f5ee910dc4ede00d8917f228039cdd9c8", arch = "any",
    needs = ["python-packaging"],
    description = "More sophisticated version manipulation (than packaging)")
chaotic("python-kdtree", "1.1.1-1", "9ca43d13c8520b32d87f40525291167ad5b98e4718230b1111c77176d0302274", arch = "any",
    needs = ["python"],
    description = "Construct, modify and search k-d trees")
chaotic("python-knowit", "0.5.11-1.1", "ed19e51238111554c047b3e398122821bfa86762aa4b4d4267b76866b61f987f", arch = "any",
    needs = ["python-babelfish", "python-enzyme", "python-pint", "python-pymediainfo", "python-yaml", "python-trakit"],
    description = "Know better your media files")
chaotic("python-landlock", "1.0.0.dev5-3", "3bb00f2b820ca25386128cab9d914315331db545f312959a46b605d5ee25b611", arch = "any",
    needs = ["python"],
    description = "Python interface to the Landlock Linux Security Module")
chaotic("python-liblarch", "3.2.0-2.3", "3b5c055e0bda294b4d7bb2c4029457290466d7ae99d58ebee9febc904f3fe857", arch = "any",
    needs = ["gtk3", "python", "python-gobject"],
    description = "Python library to easily handle data structure")
chaotic("python-libloot", "0.29.8-1", "ba199c432fa48b9a471900bdaf0e10b5402a48c67d022903d132eb37584dedba", arch = "any",
    needs = ["python"],
    description = "An experimental Python wrapper around libloot")
chaotic("python-libsass", "0.23.0-8", "eb276a7f429ac47c1f2c85e2c43c672d97ef30e65be92ed25fa143c55a5604ed",
    needs = ["glibc", "libsass", "python", "python-setuptools"],
    description = "Sass/SCSS for Python")
chaotic("python-limits", "5.8.0-1", "b477959cbf91e88e93b3136948e73d818c5948b7dd666b2f4b3c97a9b16481a4", arch = "any",
    needs = ["python-deprecated", "python-typing_extensions", "python-packaging"],
    description = "utilities to implement rate limiting")
chaotic("python-loudify-git", "1.0.r11.g11be80e-1", "7364c39a20e0fa2df71aaba47959be682a6feca6d41b395cfb366454330db2e4", arch = "any",
    needs = ["python", "python-coloredlogs", "python-pyzmq"],
    description = "Centralized Radio Acces Network (CRAN) gateway for LoRa")
chaotic("python-machine68k", "0.5.3-1", "5f467281f5516e95f46ab28410dad152e95ad07ffd44dff45e78a710e315569a",
    needs = ["python"],
    description = "Cython binding for a m68k system emulator")
chaotic("python-manimpango", "0.7.1-1", "2f791ddf55bfe6eee6df6a34755e1e3413c73b7b27cb55c36123c60540a99f92",
    needs = ["cairo", "fontconfig", "glib2", "pango", "python"],
    description = "C binding for Pango using Cython used in Manim to render (non-LaTeX) text.")
chaotic("python-materialyoucolor", "3.0.4-1", "d2f98be4cfdce18d14a37cc722fb60cf2792050466eefc7c938611be3ada524f", arch = "any",
    needs = ["glibc", "gcc-libs", "python", "python-pillow", "pybind11"],
    description = "Material You color algorithms for Python!")
chaotic("python-materialyoucolor-git", "3.0.4.r5.g6f582e5-1", "c20d16d106fbc29f473399c810fc54ff3c453f2504ba567ee188b55cd4ccb930",
    needs = ["glibc", "gcc-libs", "python", "python-pillow"],
    description = "Material You color algorithms for Python!")
chaotic("python-meshio", "5.3.5-1.1", "5c8e388681df38b50a3bb5d9289b9aa16f418924f8a5340fd5d6acd49119086f",
    needs = ["python-numpy", "python-rich"],
    description = "Input/output for many mesh formats")
chaotic("python-minecraft-launcher-lib", "8.0-1.1", "2c64c5d6c0955cf3e232ff3cb68a15f0d7f0a27a9549948aca39f43f4435bfb5", arch = "any",
    needs = ["python", "python-requests"],
    description = "A Python library for creating a custom minecraft launcher")
chaotic("python-minny", "0.1.0a1_r41.9ba1f2d-1", "b2ce5bc8c1ceae5a99a466e68a01606cd3556a08f952672df4552f75898fb04e", arch = "any",
    needs = ["pyrefly", "python-isort", "python-paramiko", "python-ptyprocess", "python-pytest", "python-ruff", "python-syrupy", "python-types-pyserial", "python-uv", "python-uv-build", "ty"],
    description = "Package and project manager for MicroPython and CircuitPython")
chaotic("python-mock", "5.2.0-1.1", "631458cbbce2558e75fa8b521994484e61a81e68c38d6611be33b0d3c3e53236", arch = "any",
    needs = ["python"],
    description = "Mocking and Patching Library for Testing")
chaotic("python-moviepy", "2.2.1-4", "6997d5d03871715b4dc53d8f99810851908e65aa9504d19378a49b7e055e8367", arch = "any",
    needs = ["python", "python-decorator", "python-numpy", "python-pillow", "python-imageio", "python-imageio-ffmpeg", "python-proglog", "python-dotenv"],
    description = "Video editing with Python")
chaotic("python-musicpd", "0.9.1-1.1", "189aac8dde09eb37e0fba1f2b1809215ed261c5ecbbc47c33a31cfccd1aaa587", arch = "any",
    needs = ["python"],
    description = "An MPD (Music Player Daemon) client library written in pure Python.")
chaotic("python-nbxmpp-git", "7.6.0.r0.g4f33082-1", "e9fa2afa4dae31cff7a04f50cb256f77b02fae2295c7a6dd66f9b1bee695d3db", arch = "any",
    needs = ["python", "python-precis_i18n", "python-gobject", "python-packaging", "python-idna", "libsoup3", "glib2"],
    description = "Nonblocking Jabber/XMPP library, used by Gajim")
chaotic("python-nototools", "0.2.13-1.6", "6e7b08bd239db431d87435aeed6dc17a84f0abb2194645f97fe468ead765e8b0", arch = "any",
    needs = ["python-booleanoperations", "python-defcon", "python-fonttools", "python-pillow", "python-pyclipper", "scour"],
    description = "Noto fonts support tools and scripts plus web site generation")
chaotic("python-omemo-dr-git", "r113.0af1b8b-1", "44bcbb0086199b71e4758e6e03281bc5872c45e25b66ea709db721d53f9e5c6a",
    needs = ["python-cryptography", "python-protobuf"],
    description = "Python port of libsignal-protocol-java originally written by Moxie Marlinspike")
chaotic("python-openai-whisper-git", "20250625.r7.g8609812-1", "2a3af627fcdf3b6ad38682c9d9da33e1a715abe221da9157c4c07cb4c21ae950", arch = "any",
    needs = ["ffmpeg", "python", "python-more-itertools", "python-numba", "python-numpy", "python-pytorch", "python-regex", "python-tiktoken", "python-tqdm"],
    description = "Robust speech recognition via large-scale weak supervision")
chaotic("python-openems-git", "1:0.37.0.r100.g6890c3a-1", "883c0fdef7f36d50e59934dc109228da03bb48ed82c1da717f6acaeb82410d4f",
    needs = ["python", "python-csxcad-git", "python-h5py", "python-matplotlib", "python-numpy", "openems-git"],
    description = "A free and open source EC-FDTD solver - python module")
chaotic("python-openrgb-git", "0.3.8.r0.g7b23654-1", "a6904a4a390cec24924625b42aafa042b98e2af68bbdfaf6f1c18701869cdf96", arch = "any",
    needs = ["openrgb", "python"],
    description = "A python client for the OpenRGB SDK")
chaotic("python-palettable", "3.3.3-4.1", "8e96d8984561f3edae5f76629745c027b9edbda115a9ce54d38fb7bc0e90ae8a", arch = "any",
    needs = ["python", "python-matplotlib"],
    description = "Color palettes for Python")
chaotic("python-pdf2image", "1.17.0-1.10", "689e79711feadac6661c0d382de3a939722ba74f4f7452c10fdf0c8363ff3822", arch = "any",
    needs = ["python", "python-pillow", "poppler"],
    description = "Python wrapper around the pdftoppm and pdftocairo command line tools to convert PDF to a PIL Image list")
chaotic("python-pebble", "5.2.3-1", "389efb269c49f7e7e2c0a1de685b9b867afbba80f9262401d982040e219a47a1", arch = "any",
    needs = ["python"],
    description = "Pebble provides a neat API to manage threads and processes within an application")
chaotic("python-pgapy", "2.9-1", "d9d0c4ff719947c47fa930dad70237e283fbd78851cfe80c97324d319d2be356",
    needs = ["python"],
    description = "Python wrapper for PGAPack, the parallel genetic algorithm library")
chaotic("python-pgzero", "1.2.1-2.4", "cabaeb69d85ed4f837917a8e20c57fbd27378fbea3aa994f15389736473b77b6", arch = "any",
    needs = ["python-numpy", "python-pygame"],
    description = "A zero-boilerplate 2D games framework")
chaotic("python-pid", "3.0.4-1.6", "9836edc6f2cab41b350a50580f8b0e1cd50a8b4ae16969a16ed799f6c8aa4c71", arch = "any",
    needs = ["python"],
    description = "Pidfile featuring stale detection and file-locking")
chaotic("python-pipe", "2.2-1.1", "cc48c59e2ef8eda60f9ba2a75d0db2b694865fcf86721caf9436244952f2e93e", arch = "any",
    needs = ["python"],
    description = "A Python library to use infix notation in Python")
chaotic("python-pjproject", "2.18-1", "28e3527b8a79af1e5bd0f2e5990c9e09461bbb34e28865f0dd0260195398400a",
    needs = ["pjproject", "python"],
    description = "Open source SIP stack and media stack")
chaotic("python-playsound", "1.3.0-2.6", "d6108337d5966b9cd56b81e5c6faf9e3f0976637bd2bd9bb119b0a8094b5789e", arch = "any",
    needs = ["python"],
    description = "Pure Python library for playing sounds")
chaotic("python-podman-git", "5.8.0.r296.g436afa1-1", "bbb050c6d96f931b86848ae62f124d7c6b9f4c8bc1fdfaf653736b59094c721f", arch = "any",
    needs = ["python", "python-requests", "python-rich", "python-urllib3"],
    description = "Python bindings for Podman's RESTful API")
chaotic("python-prjxray-git", "r3949.c9f02d85-1", "d80f30cf8238d00e48f306142d31526defefbcc10f0857ad56d3b0e85fd55126", arch = "any",
    needs = ["python", "python-fasm-git", "python-intervaltree", "python-numpy", "python-pyjson5", "python-simplejson", "python-yaml"],
    description = "Documenting the Xilinx 7-series bit-stream format")
chaotic("python-proglog", "0.1.12-2", "c74a7451e86034f46e77bea83b3fda36b92eebd1a7abd66913dfaed06c5d61c0", arch = "any",
    needs = ["python", "python-tqdm"],
    description = "Log and progress bar manager for console, notebooks, web...")
chaotic("python-protobuf-21", "21.12-6", "540193827e869f28dcff5cf7ac3c614372bb163c80fbce6c89105f1f9cfcd723", arch = "any",
    needs = ["protobuf-21"],
    description = "Python bindings for Google Protocol Buffers (legacy)")
chaotic("python-pulsectl", "1:24.12.0-1.1", "5041eb61104465259b1285c8b5abbc7cd117b49af29f7b34069773bcc3193b29", arch = "any",
    needs = ["python", "libpulse"],
    description = "Python high-level interface and ctypes-based bindings for PulseAudio (libpulse)")
chaotic("python-pulsectl-asyncio", "1.3.2-1", "34f677a02359b00e43927c7c40a4200a29ad0d57884a08e109cf8220f53d87d3", arch = "any",
    needs = ["python", "python-pulsectl"],
    description = "Asyncio frontend for pulsectl, a Python bindings library for PulseAudio (libpulse)")
chaotic("python-py3nvml", "0.2.7-1.6", "9286e4911a46a85686d46451bdd9eb0d23e907b6fea51be0ecd6e2061089664f", arch = "any",
    needs = ["nvidia-utils", "python"],
    description = "Bindings for NVML library.")
chaotic("python-pyciede2000", "0.0.21-1", "0564594c4204616dc50772fa3153e77745a5db18310c3e3cea4f59a8978863a7", arch = "any",
    needs = ["python"],
    description = "Python library to calculate CIEDE2000 color difference.")
chaotic("python-pydes", "2.0.1-5.1", "e9dfa22e1a5681cfd8900f567bfb655f641ab7bfbfd7cf953492548b5a48e34b", arch = "any",
    needs = ["python"],
    description = "Pure python implementation of DES and TRIPLE DES encryption algorithm")
chaotic("python-pygame-ce", "2.5.8-2", "7e8797948fa05b96100a983de042115ef94c87fb9e95ed74cc406e72e327fa34",
    needs = ["glibc", "libpng", "portmidi", "python", "sdl2-compat", "sdl2_image", "sdl2_mixer", "sdl2_ttf"],
    description = "Python game library - Community Edition")
chaotic("python-pyjson5", "2.1.0-1", "941b6decf25b5cc7ddfd356b93e55a12e16e257a1c2b7d6b4b9d987060204aee", arch = "any",
    needs = ["cython", "python-more-itertools"],
    description = "A JSON5 serializer and parser library for Python 3 written in Cython.")
chaotic("python-pympler", "1.1-1.1", "a4112b240765d36c34fb37dd48fffd7c45dec48d8b676d71fe741da957946f4f", arch = "any",
    needs = ["python"],
    description = "A development tool to measure, monitor and analyze the memory behavior of Python objects")
chaotic("python-pynec", "1.7.4-1", "abc3993a3db6b2cebaffc653549fd9342b6fc0d4a17aa76537c319ecd4fdb31b",
    needs = ["python", "python-numpy"],
    description = "Python antenna simulation module for NEC2++")
chaotic("python-pynput", "1.8.2-1", "20efadc696425500943527986c49a65048ccf2c22b7c8431801ea30d1b43cc09", arch = "any",
    needs = ["python-evdev", "python-six", "python-xlib"],
    description = "Python library to monitor and control user input devices")
chaotic("python-pypdf2", "3.0.1-2", "f3c5959d98dffa8bde48de77c53768f9d535b8eabe6d6fc5c4ef2b095e1b8932", arch = "any",
    needs = ["python-typing_extensions", "python-pillow"],
    description = "Python library for manipulating pages of PDF files (legacy v2)")
chaotic("python-pyperclipimg", "0.2.0-2.1", "c8f8e0469982dbddd5f08d3dc785ba56e51fc57888cdbc3708e873b5eb9cdc69", arch = "any",
    needs = ["python", "python-pillow"],
    description = "Cross-platform copy and paste functions for images")
chaotic("python-pysubs2", "1.9.1-1", "8d04544b6c38e10f7515d8a987e126743aa88fedee1ead7b0e986c1ed296d148", arch = "any",
    needs = ["python"],
    description = "A Python library for editing subtitle files")
chaotic("python-python-vlc", "3.0.21203-2", "7dbd2208225d6dfc8e02c33b40ff8678620bfd2c5bbc9e329c3af9c2e3f87096", arch = "any",
    needs = ["python", "vlc"],
    description = "VLC bindings for python")
chaotic("python-pywal16", "1:3.8.15-1", "3e7ff99a6057d29507fd030a1e6fa880426906b9d1abbbe8161b8054e1b6ad19", arch = "any",
    needs = ["imagemagick", "procps-ng", "python", "bash"],
    description = "Generate and change color-schemes on the fly (fork that uses 16 colors)")
chaotic("python-pywhat", "5.1.0-4.5", "eee43de2c0bc7eced2a08ab0f5670aae3415452ca543fc2bdf5812a31fd2d9de", arch = "any",
    needs = ["python", "python-click", "python-rich"],
    description = "Identify emails, IP addresses and more")
chaotic("python-rapidyaml", "0.11.1-2", "8cf5ee9e6fdfb5950b4458f3e6bed6f426a60c71c2e038f9e7fc4744dd446c71",
    needs = ["python", "rapidyaml"],
    description = "Python bindings for rapidyaml (via SWIG)")
chaotic("python-recommonmark", "0.7.1-9.2", "deb75f590882aee4f220d304eb19d65b02f9f278ceee1cf22ae4defb818185e6", arch = "any",
    needs = ["python", "python-commonmark", "python-docutils", "python-sphinx"],
    description = "Markdown parser for docutils")
chaotic("python-retry", "0.9.3-3.1", "d15f152334738c4ab23ea3ac45ae1f9ebbc6554e9a1728fda9d8559cefc277c8", arch = "any",
    needs = ["python"],
    description = "Easy to use retry decorator")
chaotic("python-rsclib", "0.68-1", "52148c65ae247d91bd04deba7440b1d85989b5421f2a38152a49da06f6d3d8ba", arch = "any",
    needs = ["python"],
    description = "Miscellaneous basic utilities used by RSC tools")
chaotic("python-rst.linker", "2.6.0-3", "a67a5af3032b2cf54ca898273c1c4d422cdd2cd504295f4b6c8dbdddb308533d", arch = "any",
    needs = ["python-jaraco.vcs", "python-jaraco.context", "python-six"],
    description = "Tools for adding metadata and hyperlinks to reStructuredText")
chaotic("python-rtslib-fb", "2.2.4-1", "f0e6ec7cd8be52c7ffc277080b88a5094aad3b4bd3706776172178ba2c561189", arch = "any",
    needs = ["python", "python-pyudev"],
    description = "free branch version of the LIO target API")
chaotic("python-sabctools", "10.5.0-1", "7315f90fa6d4ba86cd484de94b508d5b6994a9192455858842a9c58c0cd87e84", arch = "any",
    description = "implements three main sets of C implementations that are used within SABnzbd")
chaotic("python-scrap_engine-git", "1.5.4.r11.gdc463c6-1", "95fe5a6ccb6577fda7954e007cd09c5492cd57728781ffed551d11a1658ff280", arch = "any",
    needs = ["python"],
    description = "Python scrap_engine module")
chaotic("python-screeninfo", "0.8.1-2.2", "6706c855c8c26ae91c965bf0a4be03e217540a0bf8b6e93b30c6f93908eb1a41", arch = "any",
    needs = ["python"],
    description = "Python library to fetch location and size of physical screens")
chaotic("python-setuptools-reproducible", "0.1-1.1", "f5158561cc7e9e623cffe6c1f601ec46b02cfb9f60e827eb42f142d76dfce946", arch = "any",
    needs = ["python-setuptools"],
    description = "Extension of setuptools to support reproducible builds")
chaotic("python-simber", "0.2.6-0.5", "db6cd3532c873be4a4dac32d4fc4bffee0272ca936cead0c4576268e59e24cc2", arch = "any",
    needs = ["python", "python-colorama"],
    description = "Simple, minimal, powerful logging library for Python")
chaotic("python-simplediff", "1.1-1.6", "a21ec49028c4c81dbc5faec9109beb70885eaf6eb064f2ddd74173b41c240c8a", arch = "any",
    needs = ["python"],
    description = "A Python module to annotate two versions of a list with the values that have been changed between the versions, similar to unix's diff but with a dead-simple Python interface.")
chaotic("python-simplematch", "1.4-1.1", "632519078f2c22594b25e5209726f87cf55983f7777eb289a412c7a59b1b6330", arch = "any",
    needs = ["python"],
    description = "Minimal, super readable string pattern matching for Python.")
chaotic("python-sip4", "4.19.25-7.2", "ff33e219ff59545a706a9b7127f8d5077dc3d180d74c0b11bd6acc0d4588b547",
    needs = ["python"],
    description = "Python SIP4 bindings for C and C++ libraries")
chaotic("python-soundcloud-v2", "1.7.0-1", "64de030454437fe62589ec0131a83c2cc6115eb395d1b889b0653083a76cb17e", arch = "any",
    needs = ["python", "python-dateutil", "python-dacite", "python-requests"],
    description = "Python wrapper for the v2 SoundCloud API")
chaotic("python-sounddevice", "0.5.6-1", "a288ed8e0c95bdcf7a6afe1098e8beac7a71fc8a4e8f10a7e7d209589c345977", arch = "any",
    needs = ["portaudio", "python-cffi"],
    description = "Record and play back sound")
chaotic("python-sphinx-automodapi", "0.22.1-1", "9180db8157edf9bb7a995398e1688194c7b31f8e17b9ceb30af2f1e7961458ae", arch = "any",
    needs = ["python-sphinx", "python-packaging"],
    description = "Sphinx extension for generating API documentation.")
chaotic("python-sphinx-automodapi-doc", "0.22.1-1", "34e5221ef9239d5c020e09983edf87c854bd27126503088c9c00337ff42d4a84", arch = "any",
    description = "Documentation for sphinx-automodapi")
chaotic("python-sphinx_design", "0.8.0-1", "7f6defbd129d887c262fef11af3387817663e6344e1c455997c258221074607e", arch = "any",
    needs = ["python-sphinx"],
    description = "A sphinx extension for designing beautiful, screen-size responsive web components")
chaotic("python-sphinx_design-doc", "0.8.0-1", "eee2549e43f5063ec6acee0b45a44358edc8a35ca1594770d205a16f8b048fa7", arch = "any",
    description = "Documentation for sphinx_design")
chaotic("python-spotipy", "2.26.0-2", "7ad5141489257610792df6a3a0ed13c5ee0da3ff6af1e855af06467e2d393371", arch = "any",
    needs = ["python", "python-requests", "python-redis", "python-urllib3"],
    description = "A light weight Python library for the Spotify Web API")
chaotic("python-sqlalchemy-git", "2.1.10.r13.gee6b3f9620-1", "7932c4ce16795730030be131043bf14c14fc8f3a96eab773646126a73caaec8f",
    needs = ["python", "python-greenlet", "python-typing_extensions"],
    description = "Python SQL toolkit and Object Relational Mapper")
chaotic("python-steam", "2.0.0.alpha1-3", "3e0030729f59f8e5a9cc090207ec55482d6ab8ee1c9937074470fed5ba5ac4f7", arch = "any",
    needs = ["python", "python-cachetools", "python-certifi", "python-gevent", "python-lxml", "python-protobuf", "python-pycryptodomex", "python-requests", "python-six", "python-vdf", "python-wsproto", "python-zstandard"],
    description = "Python package for interacting with Steam")
chaotic("python-steamgriddb", "1.0.5-5", "424a41a9e1c9408c4203f7945dc49a8a845fc2e26c0e6aebdb63dfa50dbf05df", arch = "any",
    needs = ["python", "python-requests"],
    description = "Python API wrapper for SteamGridDB.com")
chaotic("python-suntime", "1.4.0-1", "964398b729a2f664b19b401a057cf9cfcd06e677d1569dacde7ced80ca6121d4", arch = "any",
    needs = ["python"],
    description = "Simple sunset and sunrise time calculation python library")
chaotic("python-sv-ttk", "2.6.1-2", "23f4f85915448905344b8c88504fb20c09f0717bf1a0be4297032651e2551761", arch = "any",
    needs = ["python", "tk"],
    description = "A gorgeous theme for ttk, based on Microsoft's Sun Valley visual styles")
chaotic("python-syncedlyrics", "1.0.1-1.2", "efb7cc88c097493ab60fa4e2c439e4d8b337693fed9fcd8a1301362d916f8c9c", arch = "any",
    needs = ["python-beautifulsoup4", "python-rapidfuzz", "python-requests", "python"],
    description = "Get an LRC format (synchronized) lyrics for your music")
chaotic("python-telegram-bot", "22.8-1", "e6e98c698e6403825dbcd493e08b5d8900ce17212775af841b7eaf1f7074fe60", arch = "any",
    needs = ["python-httpx"],
    description = "A library that provides a Python interface to the Telegram Bot API")
chaotic("python-telegram-send", "0.37-1.4", "90ac2e1d5044444d119e5dd8f1b9f3c6c0d273c4ca9e5bda64c9b0c8bfca7531", arch = "any",
    needs = ["python-telegram-bot", "python-colorama", "python-appdirs"],
    description = "Send messages and files over Telegram from the command-line")
chaotic("python-textx", "4.2.0-1.1", "4b2ae5f02fc0a6ab43707aa282dd1321a6a4e298815f3407f680f9ab628a1b84", arch = "any",
    needs = ["python", "python-setuptools", "python-arpeggio"],
    description = "Python library for building Domain-Specific Languages and parsers")
chaotic("python-thefuzz", "0.22.1-3.1", "4e17e975a585c6db8581e37f5b8340b2835e954da94c011c986d081049bb808e", arch = "any",
    needs = ["python", "python-rapidfuzz"],
    description = "Fuzzy string matching in Python")
chaotic("python-timeago", "1.0.16-3.3", "e80c9f5e220822e2cc9647d9ae95b2e7f46e5c76a0a1a9278b442fcd531b7729", arch = "any",
    needs = ["python"],
    description = "Simple library used to format datetime with `***time ago` statement.")
chaotic("python-timed-threads", "2.0.0-2", "79b36d3f49489a5ca3ee511a430d9b2b2be516e2c1141012e97240631741d488", arch = "any",
    needs = ["python"],
    description = "Absolute time deadlines and thread cancelling for Python asynchronous threads")
chaotic("python-timeout-decorator", "0.5.0-2.1", "454dd23421dd0ec457d9ce2b5d2b1c0c8d579830c4755e71b3454bfc414e4a63", arch = "any",
    needs = ["python"],
    description = "Timeout decorator for Python")
chaotic("python-traceback-with-variables", "2.2.0-1.1", "3dbe70b72ab1e035f902a7237e7058dec06fe3c5925249ee7e56dbf837efef72", arch = "any",
    needs = ["python"],
    description = "Adds variables to python traceback")
chaotic("python-trakit", "0.3.0-1", "f749affd6eafc050d750483169640531358a3a514816a1155153ab8b82f244d9", arch = "any",
    needs = ["python-babelfish", "python-rebulk", "python-yaml"],
    description = "Guess additional information from titles in media tracks")
chaotic("python-transitions", "0.9.3-1", "0be7552c8c629ee176886fc65c117d5be5c5f811e2af2a98b23a1fd3a6118106", arch = "any",
    needs = ["python-six"],
    description = "A lightweight, object-oriented finite state machine implementation in Python")
chaotic("python-ttkbootstrap", "2.2.8-1", "1096553d70eecfeff209cf9b51806e381a39149aaed92df61c9c7389149f55ea", arch = "any",
    needs = ["python", "python-pillow", "tk"],
    description = "Theme extension for tkinter inspired by Bootstrap")
chaotic("python-types-pyserial", "3.5.0.20261030-1", "153303dfb06120d1e61f78c20b161731eff77bbe69cc54587159de52f44447e5", arch = "any",
    needs = ["python"],
    description = "Typing stubs for pyserial")
chaotic("python-ufonormalizer", "0.6.3-2", "a6df6257d855762620c0106f2c2344786c4253a4fb1993d010675deb218acf16", arch = "any",
    needs = ["python"],
    description = "A tool that will normalize XML and other data inside of a UFO")
chaotic("python-wordcloud", "1.9.6-1", "ce94d97e1d735101a295e43d2d87af3b1751f196457bde8302b005345e146ae3",
    needs = ["python", "python-matplotlib", "python-pillow", "python-numpy"],
    description = "A little word cloud generator in Python")
chaotic("python-xpybutil", "0.0.6-5.3", "e1f569e2f1c5882417b4c690a74ea9e9ad993aff2f7dfe8a865baefdc401cedc", arch = "any",
    needs = ["python-xcffib"],
    description = "An incomplete xcb-util port plus some extras")
chaotic("python-xvfbwrapper", "0.2.38-1", "65844ce0bf8af25427da0c75a9d990bab70ad848b2317bae1780cede3fb8d18f", arch = "any",
    needs = ["python", "python-psutil", "xorg-server-xvfb"],
    description = "Manage headless displays with Xvfb (X virtual framebuffer)")
chaotic("python-yattag", "1.16.1-1.1", "a177bd2b8ead8eeeb3c33819979733fb9ee8ff7de002b9b166ed0a7b78450c1b", arch = "any",
    needs = ["python"],
    description = "Python library for generating HTML or XML in a pythonic way.")
chaotic("python-zxing-cpp", "3.2.2-1", "a0a66f3557d17bba33aea7ab3e1ebc72cc10051c5d60cfde7f4f2aaea6fbd601",
    needs = ["python", "zxing-cpp"],
    description = "Python bindings for zxing-cpp")
chaotic("python3-memoizedb", "2021-15.2", "89cfd6a1ede81377f50839671f23feda933ad0d12f46fb373a998c72547915ca", arch = "any",
    needs = ["python"],
    description = "Generic data retrieval memoizer that uses an sqlite database to cache data.")
chaotic("python3-xcgf", "2021-15.2", "8c2cb9031ae52d6a6c844908aef314a85b10079d46c2adf429bba9f69fb157c7", arch = "any",
    needs = ["python"],
    description = "Xyne's common generic functions, for internal use.")
chaotic("python3-xcpf", "2021.12-14.2", "f9da16de38d6e2dbf5cb3481ba0e3e54367bf74e30f4bb6c514908ed8f357066", arch = "any",
    needs = ["pyalpm", "python-pyxdg", "python", "python3-memoizedb", "python3-xcgf"],
    description = "Xyne's common Pacman functions, for internal use.")
chaotic("q-dns-git", "r583.8fa3956-1", "0dc594b672c3d27f0c22961537c35f806db060ce30006b1a307000fd477b9f78",
    description = "A tiny command line DNS client with support for UDP, DoT, DoH, DoQ and ODoH.")
chaotic("q4wine-git", "1.4.2.2.ga77eec5-1.3", "3ecd7e8e11a8241090303cc512b8a802df1e7abf5ec8b8875d92f6ec8289b634",
    needs = ["gcc-libs", "glibc", "qt6-base", "icoutils", "wine", "which", "hicolor-icon-theme"],
    description = "A Qt GUI for Wine. (GIT Version)")
chaotic("qadwaitadecorations-qt6", "0.1.7-3.5", "1004909471a08d37760ccea65134edd548587bbec57fe2e52faf003a7e2054c0",
    needs = ["qt6-base", "qt6-svg", "qt6-wayland"],
    description = "Qt6 decoration plugin implementing Adwaita-like client-side decorations")
chaotic("qadwaitadecorations-qt6-git", "0.1.7.r4.g440d4b0-1.5", "90488285de1b7b5f6c3a133edc50af88af12768613234daab94162194d30e5ae",
    needs = ["qt6-base", "qt6-wayland", "qt6-svg"],
    description = "Qt6 decoration plugin implementing Adwaita-like client-side decorations")
chaotic("qbittorrent-enhanced", "5.3.1.10-1", "3c6e3916b497975e2655bc4507e2d70babb90a5d59ab42adb200c7c09389efaf",
    needs = ["glibc", "libgcc", "libstdc++", "libtorrent-rasterbar", "openssl", "qt6-base", "hicolor-icon-theme", "zlib"],
    description = "A bittorrent client powered by C++, Qt and libtorrent (Enhanced Edition)")
chaotic("qbittorrent-enhanced-git", "5.3.1.10.r1.g4521235ed-1", "daaeb198d12d1f8c2a3cfa78aa62af75e565aa9e1daf8cba6aa938e441c00826",
    needs = ["libtorrent-rasterbar", "qt6-base", "qt6-svg"],
    description = "A bittorrent client powered by C++, Qt6 and the good libtorrent library (Enhanced Edition)")
chaotic("qbittorrent-git", "5.3.1.r141.g06b83d49-1", "31a99152cb71796fda8ede08b215348ffb33f7182d4354c314434fb0ac6a679d",
    needs = ["gcc-libs", "glibc", "libtorrent-rasterbar", "openssl", "qt6-base", "zlib", "qt6-svg", "hicolor-icon-theme"],
    description = "An advanced BitTorrent client programmed in C++, based on Qt toolkit and libtorrent-rasterbar (git version)")
chaotic("qbittorrent-nox-git", "5.3.1.r141.g06b83d49-1", "9bc848d2cdb39209e27f1d826488047d5e81b8380969af80204b3d4a096517aa",
    needs = ["gcc-libs", "glibc", "libtorrent-rasterbar", "openssl", "qt6-base", "zlib"],
    description = "An advanced BitTorrent client programmed in C++, based on Qt toolkit and libtorrent-rasterbar, w/o gui (git version)")
chaotic("qcsxcad-git", "0.7.0.r2.g6a22e41-1", "35a3d23b05a35658be56ff6cd7e393eb2c7a6fcb3acc465656100dfccb8ab712",
    needs = ["csxcad-git", "qt6-5compat", "qt6-base", "vtk"],
    description = "Qt-GUI for CSXCAD")
chaotic("qcustomplot-qt6", "2.1.1-6", "1ee5124703009f34d170c536c741e874b8e62a37f9c0990b1d87d4942cc9c9a6",
    needs = ["qt6-base"],
    description = "Qt C++ widget for plotting and data visualization (built with Qt6)")
chaotic("qdigidoc4", "4.12.0.0.r52.ge372090-1", "c4b4ccce3630de9acf3151d1b66891f7f37777d30f0249869ee866ef1023cd69",
    needs = ["zlib", "openssl", "libdigidocpp", "libldap", "pcsclite", "opensc", "qt6-base", "qt6-svg", "hicolor-icon-theme"],
    description = "DigiDoc4 Client is an application for digitally signing and encrypting documents; the software includes functionality to manage Estonian ID-card - change pin codes, update certificates etc.")
chaotic("qdiskinfo", "0.4-2.2", "9ffb1b9a191646887bded5ddf4db309fd19e02993960b4fc9a4c30f0248d363f",
    needs = ["qt6-base", "qt6-svg", "smartmontools", "polkit", "hicolor-icon-theme", "vulkan-icd-loader"],
    description = "CrystalDiskInfo alternative for Linux")
chaotic("qdocumentview", "0.3.0.1-1.3", "262760a7cde961bd64b1c939a9cc8a69735159781a868abb18636cc2ad9ff97b",
    needs = ["qt6-base", "poppler-qt6"],
    description = "Simple widget to display paged documents, like PDF and DjVu")
chaotic("qemu-arch-extra-git", "11.2.0.r168.g84440ca-1", "6e71c1073b25921fb19affa9eda4e120b11f6f08c859351b931fd50f91e36405",
    needs = ["dtc", "fuse3", "gcc-libs", "gnutls", "libaio", "libbpf", "glib2", "libjpeg-turbo", "libpng", "libsasl", "libseccomp", "libslirp", "liburing", "lzo", "ndctl", "numactl", "pam", "pixman", "snappy", "systemd-libs", "libudev", "qemu-git", "vde2", "zlib", "zstd"],
    description = "QEMU for foreign architectures")
chaotic("qemu-block-iscsi-git", "11.2.0.r168.g84440ca-1", "425d1a23ee22c38adb0b1a8e666bbf7827b793b5b887ca89d8f45e7669aecc16",
    needs = ["glibc", "libiscsi"],
    description = "QEMU iSCSI block module")
chaotic("qemu-git", "11.2.0.r168.g84440ca-1", "c34bbc6449fd50fc5251e92a6e4c54e1b55cf62a501e23d986b6c5ab0aac3dc0",
    needs = ["alsa-lib", "bzip2", "cairo", "capstone", "curl", "dtc", "fuse3", "gcc-libs", "gdk-pixbuf2", "glib2", "gnutls", "gtk3", "jack2", "libaio", "libbpf", "libcacard", "libcap-ng", "libepoxy", "libjpeg-turbo", "libnfs", "libpng", "libpulse", "libsasl", "libseccomp", "libslirp", "libssh", "libusb", "liburing", "libx11", "libxdp", "libxkbcommon", "lzo", "mesa", "ncurses", "ndctl", "numactl", "pam", "pixman", "seabios", "sdl2-compat", "sdl2_image", "snappy", "spice", "systemd-libs", "libudev", "usbredir", "virglrenderer", "vde2", "vte3", "zlib", "zstd"],
    description = "QEMU Git version")
chaotic("qemu-guest-agent-git", "11.2.0.r168.g84440ca-1", "ee4208a63e480763dc3a93c8cc64891d410858743798f84a890a481f849e9665",
    needs = ["gcc-libs", "glib2", "libudev", "liburing"],
    description = "QEMU Guest Agent")
chaotic("qemu-headless-arch-extra-git", "11.2.0.r168.g84440ca-1", "f667e2bd8c74c60c67b06e137cdd2563eab318b0f636d1a2c01d0de6058e8ce6",
    needs = ["dtc", "fuse3", "gcc-libs", "gnutls", "libaio", "libbpf", "glib2", "libjpeg-turbo", "libpng", "libsasl", "libseccomp", "libslirp", "liburing", "lzo", "ndctl", "numactl", "pam", "pixman", "snappy", "qemu-headless-git", "systemd-libs", "libudev", "vde2", "zlib", "zstd"],
    description = "QEMU without GUI, for foreign architectures")
chaotic("qemu-headless-git", "11.2.0.r168.g84440ca-1", "6f0b0b8eb5e59d4586b9ee58fdc67784682886283cbec7ef043465b8c99ec7d7",
    needs = ["bzip2", "curl", "dtc", "fuse3", "gcc-libs", "glib2", "gnutls", "libaio", "libbpf", "libcacard", "libcap-ng", "libjpeg-turbo", "libnfs", "libpng", "libsasl", "libseccomp", "libslirp", "libssh", "libusb", "liburing", "libxkbcommon", "lzo", "ndctl", "numactl", "ncurses", "pam", "pixman", "seabios", "snappy", "spice", "systemd-libs", "libudev", "usbredir", "vde2", "zlib", "zstd"],
    description = "QEMU without GUI")
chaotic("qhostty", "1.4.0-1.4", "fa17d3b2a9fe95b0d82f0697f6ed9b680dc8b539c242c48922bcca40bc67c9b7",
    needs = ["fontconfig", "gcc-libs", "ghostty-shell-integration", "ghostty-terminfo", "glibc", "hicolor-icon-theme", "kglobalaccel", "kwindowsystem", "layer-shell-qt", "libglvnd", "libxkbcommon", "qt6-base", "qt6-multimedia"],
    description = "Native Qt 6 frontend for the Ghostty terminal core")
chaotic("qimgv-git", "1.0.2.r190.g3127a2d-1.23", "8b8e3d2b82de8a97644bd8f576e8cf3231eb0ae16492d1819ca7f147b7b2c381",
    needs = ["exiv2", "mpv", "opencv", "qt6-base", "qt6-imageformats", "qt6-multimedia", "qt6-svg"],
    description = "Qt6 image viewer with video playback")
chaotic("qlcplus-git", "5.3.1.r82.g1bd1e92-1", "ac928016513cf2b16e950e3a82a21b7577b588d01210d129777b14d995138e92",
    needs = ["fftw", "libftdi", "libmad", "libsndfile", "qt6-3d", "qt6-multimedia", "qt6-serialport", "qt6-svg", "qt6-websockets"],
    description = "Q Light Controller Plus to control professional DMX lighting fixtures (v4/v5)")
chaotic("qlog-git", "0.55.1.r0.gfa8e87b-1", "71a03fd41ae0e1e0c1cc5fe8538bdfeff5f5d6c8620ed891ee3e61b2190be91f",
    needs = ["hamlib", "libglvnd", "qt6-charts", "qt6-declarative", "qt6-positioning", "qt6-serialport", "qt6-webchannel", "qt6-webengine", "qt6-websockets", "qtkeychain-qt6", "sqlite"],
    description = "Amateur radio logbook software")
chaotic("qmplay2-git", "26.08.02.r71.g860a704c-1", "66953cbbc792b131cb63a04dd3daacc746c14a5a3fe633fdb54b1b44c9069bcc",
    needs = ["qt6-base", "qt6-svg", "qt6-declarative", "qt6-5compat", "ffmpeg", "libass", "libglvnd", "libva", "libxv", "alsa-lib", "libcdio", "taglib", "libcddb", "libpulse", "libgme", "libsidplayfp", "pipewire", "rubberband", "libopenmpt"],
    description = "QMPlay2 is a video and audio player which can play most formats and codecs")
chaotic("qogir-gtk-theme-git", "2025.08.17.r8.ge7b3146-2", "0e780eead59bc42c90f0b14087a16d96c8d0c93a6c05b054f17d433aad6a01b1", arch = "any",
    description = "Qogir is a flat Design theme for GTK")
chaotic("qogir-icon-theme-git", "2025.02.15.r26.gc633057b-2", "4da116902895dff90a8313c80de202b4d6ddbb5ce717898addde2b7b20183ee5", arch = "any",
    description = "A colorful design icon theme for linux desktops")
chaotic("qoob-git", "0.2.1.r0.g2e3ed22-1.10", "da8a87386a676ddd50fa93ba8777ee461f079738964f902aa18d316c42fefe9f", arch = "any",
    needs = ["python", "python-setuptools", "python-pyqt5", "qt5-svg", "qt5-multimedia", "python-mutagen", "gst-plugins-base", "gst-plugins-good"],
    description = "foobar-like music player for Linux")
chaotic("qpdftools", "3.1.3-1.3", "36dd97b8518beb0bfe600bdc0e6416f35e7b24359a3a5814f47cb4eac460ae72",
    needs = ["ghostscript", "hicolor-icon-theme", "qpdf", "qt6-base", "qt6-svg"],
    description = "An easy-to-use Qt interface for Ghostscript and QPDF")
chaotic("qrcp", "0.12.0-1", "3c05179f3678e072ba0af0196ca46b4eabf91a8032fb230e71de2f217186f1ea",
    description = "Transfer files over WiFi from computer to mobile by scanning a QR code at the terminal")
chaotic("qt5-gamepad", "5.15.19-1.4", "5378c305e8100332651c2affcef099f973fea4eb62d39fed33f350984fadb274",
    needs = ["qt5-base", "sdl2-compat"],
    description = "Adds support for getting events from gamepad devices")
chaotic("qt5-heic-image-plugin", "0.7.4-1", "fbc4fef3c3f53dce0877ce652a9346a9dae14d56e45d9d9e68da0fb64a179dea",
    needs = ["libheif", "qt5-base"],
    description = "Qt plug-in to allow Qt and KDE based applications to read/write HEIF/HEIC images. (QT5 version)")
chaotic("qt6-base-headless", "6.12.1-1", "b347389a8f551ddbdd2f08aaa0ca1dbfc21b0673235ee0eab717332b305eb989",
    needs = ["brotli", "double-conversion", "libb2", "liburing", "sqlite", "zlib", "zstd"],
    description = "A cross-platform application and UI framework - headless build, no QtGui or QtWidgets")
chaotic("qt6-heic-image-plugin", "0.7.4-1", "91ead83d71dd1e6c8e630dfbf0f44dc5c78ee2218171215bef306062c392afd8",
    needs = ["libheif", "qt6-base"],
    description = "Qt plug-in to allow Qt and KDE based applications to read/write HEIF/HEIC images. (QT6 version)")
chaotic("qt6-jdenticon", "0.3.1-1", "896a93d7f92f56432b2a8a45e9e5678a1d293fc8f97c607bb3228ebac83c9bcf",
    needs = ["qt6-base"],
    description = "Qt6 / C++14 Port of Jdenticon")
chaotic("qt6-m3shapes-git", "r50.8a6fe89-1", "0bdb3e5ce2f6975e73c21aa8b1dceb428e03cf695f46ade591359e91d12f6e4e",
    needs = ["qt6-base", "qt6-declarative"],
    description = "A Qt6 library for Material 3 Expressive shapes")
chaotic("qt6ct-kde", "0.11-8.7", "707a36cc6d5aa61be66df612641349e49b9e85662c36039194da69958230a36d",
    needs = ["qqc2-desktop-style"],
    description = "Qt 6 Configuration Utility, patched to work correctly with KDE applications")
chaotic("qtalarm", "3.1.0-1.1", "dcabae38dfca6c14a3d29a7be90cab6cead5ceed14a072aa29e10ca45cd2b903",
    needs = ["qt6-base", "qt6-multimedia", "gst-plugins-base", "gst-plugins-good"],
    description = "Cross-platform Alarm Clock written with QT6")
chaotic("qtfm", "6.2.1-1.3", "e9b210a9d46b5bdb2b5e9bf46d7ee051bdd8f6eaa86b0982ef0d0fb6a07ce986",
    needs = ["qt5-base", "desktop-file-utils", "hicolor-icon-theme"],
    description = "A lightweight file manager")
chaotic("qtile-extras-git", "0.37.1.r1.gc23659d-1", "3d3709e682bf4716474b41656c1a30ffb0883302a4cd6d37c17ed22e902025bc", arch = "any",
    needs = ["python", "qtile"],
    description = "Unofficial mods for qtile that are unlikely to be maintained in the main repo.")
chaotic("qtile-git", "0.37.1.r90.g9abe4c5-1", "a8f0a85180f811c55005530b7dc09373bf1fe56157c7481a9b7fc55121ec5b96",
    needs = ["gdk-pixbuf2", "libnotify", "librsvg", "pango", "python", "python-cairocffi", "python-cffi", "python-gobject", "python-isort", "python-xcffib"],
    description = "A full-featured, pure-Python tiling window manager")
chaotic("qtscrcpy", "4.2.1-1.4", "1763b05fba544d616ae11b8541faa6effebd0d61b614031c398c2b7bdf6e241f",
    needs = ["android-tools", "qt6-multimedia"],
    description = "Android real-time screencast control tool")
chaotic("quake3e-git", "r2695.1d1d3b76-1", "058588147d9df129aaebef8a386f389329a2487983d567d2821d4e26b5716cde",
    needs = ["sdl2-compat"],
    description = "Improved Quake III Arena Engine")
chaotic("quarrel-git", "r1026.c1d0713-1", "c4495138bc80f8815b915c31dd07fb6feb9333aae60ded8281ed6e25741ccfe5",
    needs = ["glib2", "glibc"],
    description = "Lib for command line argument parsing.")
chaotic("quarto-cli-bin", "1.11.9-1", "c6c856c98d7e5ebc39fd7c87bbf4fd99bc1fd0650d4c4aca1343e9b7392539c4",
    needs = ["bash"],
    description = "An open-source scientific and technical publishing system built on Pandoc (binary from official repo)")
chaotic("quaternion", "0.0.97.1-2.3", "09ad6376cf235a31cb745d7dd4c0333699f86f531ba2197458c2930bceeb44b3",
    needs = ["libolm", "qt6-declarative", "qt6-multimedia", "qtkeychain-qt6", "libquotient", "hicolor-icon-theme"],
    description = "Qt-based IM client for the Matrix protocol")
chaotic("quaternion-git", "0.0.97.1.r30.g5297ce9-1.3", "57952844a7515275aa8b7e79c0ebbdcb2ac924873be9ec1f683cc35b2049ff51",
    needs = ["libolm", "qt6-declarative", "qt6-multimedia", "qtkeychain-qt6", "hicolor-icon-theme"],
    description = "Qt-based IM client for the Matrix protocol")
chaotic("qucs-s", "26.1.1-1.3", "e5f431f9797c15156bf928fb0b199c478c0f629bdd64e7cfcacdadd49255a078",
    needs = ["qt6-svg", "qt6-charts", "ngspice"],
    description = "A spin-off of Qucs that supports other free SPICE circuit simulators like ngspice with the same Qucs GUI")
chaotic("qucsator-git", "0.0.20.r12.ge995f9a-1", "60da959f22c02705fe56f2bd393be9cc7a0f0cf8ed0d0ced831fa71ac1c3472e",
    needs = ["gcc-libs", "adms-git"],
    description = "An integrated circuit simulator")
chaotic("quick-lookup", "2.1.2-2", "ad70cec5c9595478a072c4f7be76be1520c2a8cffddaff706898a63dc3b0bdc8", arch = "any",
    needs = ["gjs", "gtk4", "libadwaita", "webkitgtk-6.0"],
    description = "Simple GTK dictionary application powered by Wiktionary")
chaotic("quickemu-git", "4.9.10.r151.g9a91cfd-1", "ce7769104e366bc02508aae86773296ef8f81e907fba2ada8a5b93284f00bda0", arch = "any",
    needs = ["bash", "cdrtools", "coreutils", "curl", "edk2-ovmf", "gawk", "grep", "jq", "mesa-utils", "pciutils", "procps-ng", "python", "qemu-desktop", "sed", "socat", "spice-gtk", "swtpm", "unzip", "usbutils", "util-linux", "xdg-user-dirs", "xorg-xrandr", "zsync"],
    description = "Quickly create and run optimised Windows, macOS and Linux desktop virtual machines")
chaotic("quickgui", "1.2.10-1", "2e2eb30596e5992505a0e507510b8ea0e019f4866074581a691d97e3223b9c51",
    needs = ["quickemu-git", "zenity"],
    description = "A Flutter frontend for quickget and quickemu")
chaotic("qutebrowser-git", "3.7.0.r58.ga2a9c9dd8-1", "8825a904d70438a1e6805f19141a9a5cdc3ae0cd60890e0945f26be333b9e210", arch = "any",
    needs = ["python-jinja", "python-pyqt6", "python-yaml", "python-pyqt6-webengine"],
    description = "A keyboard-driven, vim-like browser based on PyQt")
chaotic("qview", "7.1-2.3", "fe0f835d655707f3fc9ee369de8f670f0ab65a40c31fe3653963b9560ea8982b",
    needs = ["qt6-base", "hicolor-icon-theme"],
    description = "qView is a Qt image viewer designed with minimalism and usability in mind.")
chaotic("qwertone-git", "0.5.0.r2.d1e86de-1", "4706d72b7b6a9f037d96a247af6432de5b25770567a001f5c55f2aac18c9f986",
    needs = ["gtk3", "alsa-lib"],
    description = "Turns your PC into musical instrument")
chaotic("r-quick-share", "0.11.5-7", "d23518768002aa3e1b5d96a6e15a508309750a308997d9b2ab71420293b8f2f8",
    needs = ["gtk3", "libayatana-appindicator", "libsoup3", "webkit2gtk-4.1"],
    description = "Rust implementation of NearbyShare/QuickShare from Android for Linux.")
chaotic("r8125-dkms", "9.018.00-1", "1ec64cf5c506cb7fcb36dda5bca8f05598384ad4f3cd12a5abdc5bdabb4afcfc", arch = "any",
    needs = ["dkms"],
    description = "Kernel module for RTL8125")
chaotic("r8168-dkms", "8.057.00-2", "5063143963b81030c8f6c4a46569dced7f4b9fde8838b9d70b3cf97c569bd9c9",
    needs = ["dkms", "linux-firmware-realtek"],
    description = "A kernel module for Realtek 8168 network cards (DKMS version)")
chaotic("radare2-git", "6.2.6.r1703.g29ab712-1", "77c2380feeddf56422ba0f1f6858730628ea3227a25dd48eeec0ebe210132bc7",
    needs = ["capstone", "file", "libuv", "libzip", "lz4", "bash", "xxhash", "zlib"],
    description = "Open-source tools to disasm, debug, analyze and manipulate binary files")
chaotic("radarr", "7.0.3.10918-4", "8f1d73e53b8069f30bbfe5fd30d64bd3d3d55aa1dd1faee15adb72e1fe42ba4a",
    needs = ["aspnet-runtime-10.0", "gcc-libs", "glibc", "sqlite"],
    description = "Movie organizer/manager for usenet and torrent users")
chaotic("rapidraw", "1.7.4-1", "3761f2649c613d35485b404e9cfa2a0e7d55e12f7cd601a046efb28df2cc9f45",
    needs = ["gtk3", "webkit2gtk-4.1"],
    description = "GPU-accelerated RAW image editor")
chaotic("rapidraw-git", "1.7.4.r7.g34b851d-1", "f4e6f403c4a47755357198b41a4443b3c68a9c28691b96858676d211e084081e",
    needs = ["gtk3", "webkit2gtk-4.1"],
    description = "GPU-accelerated RAW image editor")
chaotic("rapidyaml", "0.11.1-2", "d856a97c0ddd3da4a71d6190e67cfcf13c2a142456495db72703a69ad119eb4e",
    needs = ["libgcc", "libstdc++", "glibc"],
    description = "A fast YAML parser and emitter for C++")
chaotic("rare", "1.12.0-1", "274632071b109d5067bab522fb8d87e7c23da80f3cf292174d167b4636f54de5", arch = "any",
    needs = ["pyside6", "python-requests", "python-qtawesome", "python-orjson", "python-vdf", "legendary-rare"],
    description = "Open source alternative for Epic Games Launcher, using Legendary")
chaotic("rare-git", "1.12.0.237.r1.g7123739-1", "bbc1bf6b90dca0dc531b434704406d27529576da054334941faef9e59f207503", arch = "any",
    needs = ["legendary-rare", "pyside6", "python-importlib-metadata", "python-orjson", "python-pypresence", "python-qtawesome", "python-requests", "python-vdf", "shiboken6"],
    description = "GUI for legendary. An Epic Games Launcher open source alternative.")
chaotic("raze", "1.11.0-1.3", "98cefe089179ffe9c4b26d2d972e0e39effcefc65a50b4e2217611c034888578",
    needs = ["gtk3", "hicolor-icon-theme", "libvpx", "openal", "sdl2-compat", "zmusic"],
    description = "Build engine port backed by GZDoom tech")
chaotic("rbw-enhanced", "1.15.0.r64.gdd890cb-2", "ac14747bab1b4019b8dbcf7e52d6933bad64698f5dcd0121fce246672c668865",
    needs = ["glibc", "libgcc", "pinentry"],
    description = "Unofficial Bitwarden client: TUI, full editing, face/fingerprint/PIN unlock, persistent login (rbw fork)")
chaotic("rclone-browser-qt6", "1.9.0-4.2", "7fb4daee204fa0ab95cc87df33d74521f7878c17ca45559500ab8a406907ef37",
    needs = ["qt6-base", "rclone"],
    description = "Simple cross-platform GUI for rclone")
chaotic("rclone-shuttle", "0.1.10-1", "0cb917a34eaf37145f02564958096a5d65840fd63f0a49cc85e01c7220007538",
    needs = ["gtk4", "libadwaita", "rclone"],
    description = "Upload your files to anywhere - GTK4 GUI for Rclone")
chaotic("realmd-git", "0.16.3.r115.ga2f93f2-1", "c7af0c9f8a19a2b5957070da7cdcaba1e37fb1fd9412a817b25c5931cd28be2c",
    needs = ["adcli-git", "dbus", "krb5", "openldap", "packagekit", "polkit"],
    description = "DBus service for joining hosts to Active Directory and FreeIPA realms (Git)")
chaotic("realvnc-vnc-server", "7.18.0-1", "e0ca858b4fc4f32f0d41dbfa7a07fac356e2c8d9ee4888ec9129c5dbbd31f979",
    needs = ["libsm", "libxtst", "xorg-xauth"],
    description = "VNC remote desktop server software by RealVNC")
chaotic("realvnc-vnc-viewer", "8.7.0-1", "e3bdd30cf172d4bc084bfec270f1e6d6a55c245c668e654a01e0a525455ee53a",
    needs = ["at-spi2-core", "cairo", "dbus", "fontconfig", "glib2", "gtk3", "libepoxy", "libx11", "libxext", "pango"],
    description = "RealVNC Connect Viewer remote desktop client")
chaotic("reaver-wps-fork-t6x-git", "1.6.6.r30.0b1f654-1", "23eafd2d4b0d39256f16a88ddd32b6862ac9f177f3a906572577108a02cd8890",
    needs = ["libpcap", "pixiewps", "aircrack-ng"],
    description = "reaver-wps-fork-t6x is a community forked version of reaver, which has included various bug fixes and additional attack method (the offline Pixie Dust attack).")
chaotic("reboot-arch-btw", "1.3.0-1", "7220bfa88bc56169bc853bd96ed58d23276975dc6ca011206b06855e293a01e4",
    needs = ["dbus", "pacman"],
    description = "Check if you need to reboot due to an updated kernel")
chaotic("recaf2-git", "2.21.14.r1.g1d16a27-1", "52d0c90264d96ff9a7bf5714dee406711b778e4968bc2a45b827c06a8d2a90a9", arch = "any",
    needs = ["jdk-openjdk", "gnu-free-fonts"],
    description = "A modern Java bytecode editor")
chaotic("redlib", "0.36.0-1", "4816e4ca8fe1fb5966707801d2d25e1c71245af5c11db69d51af06dd6f652c62",
    description = "Private front-end for Reddit")
chaotic("redshift-minimal", "1.12-5.1", "2823974b59ccc185318aca47d93e69720828f9bb4f5c58c90ddceb93e04f617e",
    needs = ["glibc", "libxcb"],
    description = "Adjusts the color temperature of your screen according to your surroundings, with minimal dependencies.")
chaotic("refind-btrfs", "0.6.5-1.1", "13be0f2c330b6a5a10b6fb4c1cd0451031830592676f5b654cf9d3c234b97ce8", arch = "any",
    needs = ["btrfs-progs", "python-antlr4", "python-injector", "python-more-itertools", "python-pid", "python-semantic-version", "python-systemd", "python-tomlkit", "python-transitions", "python-typeguard", "python-watchdog", "refind"],
    description = "Generate rEFInd manual boot stanzas from Btrfs snapshots")
chaotic("reflector-simple", "3.3-1.1", "8913d967ddac7db3e08c1d4c971c881ea838533a077a611d83044ba2b65375e9", arch = "any",
    needs = ["bash", "yad", "reflector", "whois", "geoip", "bind"],
    description = "Simple GUI wrapper for 'reflector'.")
chaotic("remmina-plugin-anydesk-git", "20200414-1.3", "3a4ca55b20d4df9b16f666eaefeca3b028e7e49c86ee462d51244d6f2ec85e4c",
    needs = ["gtk3", "remmina", "anydesk-bin"],
    description = "A protocol plugin for Remmina to launch an Anydesk connection.")
chaotic("remmina-plugin-folder", "1.3.0.0-6", "859667b580997f68229c0667a69096b3de2098c7027dc661ac5a25635803643b",
    needs = ["gtk3", "remmina"],
    description = "A protocol plugin for Remmina to open a folder")
chaotic("remmina-plugin-rustdesk", "1.0.0.0-3", "b1efcd566990c03c0f9858d768654c2d3d76f5e873b8cefd152a899334210a9c",
    needs = ["gtk3", "remmina", "rustdesk"],
    description = "A protocol plugin for Remmina to launch a Rustdesk connection")
chaotic("remoteplaywhatever", "0.2.14-1", "5047d9032783e35ed1bdb2c51c973255670787882a964c5bf507564b7c2bf820",
    needs = ["libtiff", "wxwidgets-common", "wxwidgets-gtk3"],
    description = "Tiny application that lets you force remote play together any game you have in your steam library including non-steam ones.")
chaotic("repoctl", "0.22.2-1.1", "f06b274cb1d7c0f842ee19d3a0be9ad9859184fa29aae707c4827d09fbfac918",
    needs = ["pacman"],
    description = "An AUR helper that also simplifies managing local Pacman repositories")
chaotic("rescrobbled-git", "0.10.1.r0.g2c5d69c-1", "bec678d76873a1d685323e6a96392be54e65d063734556d0c0aa9a53bc8a01b1",
    needs = ["dbus"],
    description = "Music scrobbler daemon using the MPRIS D-Bus interface.")
chaotic("reshade-shaders-git", "r177.dccbc24-1", "ce5a9a1e320e42d6f455a6a77b70b4fc06d7e93e4d3b7206a7f5ceb358013c6b", arch = "any",
    description = "A collection of post-processing shaders written in the ReShade FX shader language, to be used by vkBasalt")
chaotic("responsively", "1.18.0-1", "93938d999a3db422b3a0dfbb9077201cbefd741dcb3a7a3cc5a5f326c1dd035b",
    needs = ["zlib"],
    description = "A modified browser built using Electron that helps in responsive web development")
chaotic("restic-git", "0.20.0.r67.g57c046da8-1", "c74f0de51d0cafe3af537feff2559bf91e4c14487fde3c4725a2acefe3cee104",
    needs = ["glibc"],
    description = "restic is a program that does backups right.")
chaotic("retroarch-autoconfig-udev-git", "1.22.0.r122.ge1efd36-1", "9b50a9431444dd89f259c4f01616d20d11b2d6df1b8fc9a5e2be2be64d484395", arch = "any",
    needs = ["retroarch"],
    description = "udev joypad autoconfig for RetroArch")
chaotic("retrolink-git", "r22.628f147-1.7", "12660badb3b44b9784bd6e64dd1c84a0060ea08cd580534721c47c2b7f46aaac", arch = "any",
    needs = ["python", "python-setuptools", "python-pyqt5", "python-evdev", "xterm"],
    description = "Seamless integration of frontend and emulators through gamepad hotkeys")
chaotic("retroshare", "0.6.7.3-2", "4c63283ce2385cc04ea0195d943ae06022c06eea586327b76238a666b22eb3c3",
    needs = ["botan", "json-c", "libxss", "miniupnpc", "openssl-3", "qt6-5compat", "qt6-base", "qt6-multimedia", "sqlcipher", "bzip2", "zlib"],
    description = "Serverless encrypted instant messenger with filesharing, chatgroups, e-mail")
chaotic("retroshare-git", "0.6.7.3.r1201.g08f21dca1-1", "2b4257171edd57a6bede10f6e8f803350af686082287ffb54c95510130daabf7",
    needs = ["botan", "json-c", "libxss", "miniupnpc", "openssl-3", "qt6-5compat", "qt6-base", "qt6-multimedia", "sqlcipher", "bzip2", "zlib"],
    description = "Serverless encrypted instant messenger with filesharing, chatgroups, e-mail")
chaotic("revelation", "0.5.6-1.1", "03717e671ced478e41d7c9d682c23cf5608afff3e71f694b2ac0562c780bbf5a",
    needs = ["gtk3", "libpwquality", "python-defusedxml", "python-gobject", "python-pycryptodomex"],
    description = "Password manager for the GNOME desktop")
chaotic("rewaita", "1.1.8-3", "007ecf4956b8622e02d95bbb06260d0c0bef892f578a7c2f1c1a7db77be76c53", arch = "any",
    needs = ["dconf", "gtk4", "gtksourceview5", "libadwaita", "libportal", "libportal-gtk4", "python-fortune-python", "python-gobject", "python-numpy", "python-pillow", "xdg-desktop-portal-gtk"],
    description = "A tool for recoloring GTK4/LibAdwaita apps to popular color schemes.")
chaotic("rgx", "0.1.0-1", "bf29ac49b98d2b95ce99bf1e4e9b0659b9175958710c08a0bfb64cf65a191739",
    needs = ["glibc", "libgcc"],
    description = "command line regexp tester")
chaotic("riff-client", "26.10-1", "70faf3b92a5647dfd571374af4212b3190fbd76606cd5395c75d51a58ec1bac0",
    needs = ["gtk4", "libadwaita", "alsa-lib", "libpulse"],
    description = "Native Spotify client for the GNOME desktop")
chaotic("ripcord", "0.4.29-1.5", "4266bcf3fc8e32893e792c9772500bb309444ff4a7f6e8793818f789f9c8ed7a",
    needs = ["expat", "freetype2", "gcc-libs", "glib2", "glibc", "harfbuzz", "libdrm", "libglvnd", "libx11", "libxcb", "zlib"],
    description = "Qt-based Discord and Slack client")
chaotic("ripdrag", "0.4.14-1", "f96cfc3646c100489a5dd3b29033475349570539522fa142542ae613faaabb14",
    needs = ["glibc", "glib2", "gdk-pixbuf2", "gtk4", "pango"],
    description = "Drag and drop files to and from the terminal")
chaotic("riseup-vpn", "0.25.8-2", "84cbdcd343344b039e768212f9cd269cccad10685a58b4c8799dce54c0bf6d1c",
    needs = ["gcc-libs", "hicolor-icon-theme", "libglvnd", "lxsession", "openvpn", "python", "qt6-base", "qt6-declarative", "qt6-svg", "qt6-tools"],
    description = "Easy, fast, and secure VPN service from riseup.net")
chaotic("river-classic-git", "0.3.17.r2.gb1af960-1", "6fc8f91e34771d8a6abe2db04ff626e3a5be4f915db6001c00871ffdd6dfe494",
    needs = ["libevdev", "libinput", "libxkbcommon", "mesa", "pixman", "bash", "wayland", "wlroots0.20", "xorg-xwayland"],
    description = "A dynamic tiling wayland compositor")
chaotic("river-git", "0.5.r3.g65a9084-1", "253575295a0ab4402e2ed9b06b22ff4225a92feac1835722ef93ce4752b32c40",
    needs = ["libevdev", "libinput", "libxkbcommon", "pixman", "wayland", "wlroots0.20", "xorg-xwayland"],
    description = "A dynamic tiling wayland compositor")
chaotic("rkvm", "0.7.1-1", "8200074efc162dc19bf64e72eea6b66351f300a35b56bb1363b3dce4ffa18752",
    needs = ["libevdev"],
    description = "Virtual KVM switch for Linux machines")
chaotic("rmg", "0.9.1-1", "39de297e69724e987e5da49f33046ae65a9e16828b260d3811f098179daaf9dc",
    needs = ["libusb", "hidapi", "libsamplerate", "speexdsp", "minizip", "sdl3", "sdl3_net", "zlib", "zstd", "freetype2", "qt6-base", "qt6-svg", "qt6-websockets"],
    description = "Rosalie's Mupen GUI")
chaotic("rmpc-git", "0.12.0.r23.g48c1a6b-1", "e4a4dd31b87b9cdfada790c960470c7e44a84dec213599d31f22ff074c7a56f6",
    needs = ["gcc-libs", "glibc"],
    description = "A beautiful and configurable TUI client for MPD")
chaotic("rockchip-mpp", "1:1.1.0-1.1", "d439b99de4f246d1de5489237c3dcad803553bf2ad4b1b03fbbe67bf68b5527e",
    needs = ["glibc", "libstdc++"],
    description = "Rockchip Media Process Platform (MPP)")
chaotic("rocketlauncher2-git", "0.1.0.2.r11.gbdb48cd-1.7", "883f5f2089180366313af2aae507a1c594f80e984ec6e949142b203e6ef85148",
    needs = ["qt5-base"],
    description = "Rocket Launcher 2.0 is a cross platform front end for all DOOM source ports.")
chaotic("rofi-greenclip", "4.2-3", "8b8f7fcc396f1f5b306acee7cc34853f5fbae360317047b335bfaff36db5e400",
    description = "Clipboard manager to use with rofi - Image support and blacklist")
chaotic("rox-player", "1.36.5-1", "7511bffe16057c888dce15b490dd6bf37990b2646694c2e7f636de24e19441fc",
    needs = ["alsa-lib", "glibc", "gcc-libs", "sqlite", "libxcb", "libxkbcommon", "libxkbcommon-x11", "vulkan-icd-loader"],
    description = "Fast, composable music player written in rust (foobar2000 for the current year)")
chaotic("rpcs3-git", "0.0.44.r99.gc2eb645-1", "36f0c8f502065af9e38be76bf2a45165304f3d8f9be7acaaa3d58267764f3f60",
    needs = ["glew", "ffmpeg", "openal", "pugixml", "qt6-multimedia", "qt6-svg", "sdl3", "vulkan-icd-loader"],
    description = "PlayStation 3 emulator")
chaotic("rqlite", "10.10.2-1", "e0e090a2fe49fb98d58cf95d8199f84acce8548b265ea38a5ae118f50cb6ead4",
    needs = ["glibc"],
    description = "A lightweight, distributed relational database, which uses SQLite as its storage engine")
chaotic("rsgain", "3.8-1", "fd8606d3317fc23db763b3910ef5945399afb7ae4fd50f74b4be5e581dec4854",
    needs = ["libebur128", "ffmpeg", "fmt", "libinih", "taglib"],
    description = "ReplayGain 2.0 loudness normalizer")
chaotic("rstudio-desktop", "2026.11.1.204-1", "4d1b00567612cc6d2185261d831c2f59ef8b81e92fbe318c8d7dccf4215b6195",
    needs = ["dbus", "hicolor-icon-theme", "hunspell-en_us", "boost-libs", "libcups", "yaml-cpp", "mathjax", "nspr", "nss", "pandoc-bin", "r"],
    description = "A powerful and productive integrated development environment (IDE) for R programming language")
chaotic("rsyslog", "8.2612.1-1", "d8994ed080c5628553b9f7eff5f021ffafd5ad5ff896d3215c50d4dfcf761083",
    needs = ["libestr", "liblogging", "librelp", "libfastjson", "protobuf-c", "snappy", "libyaml"],
    description = "An enhanced multi-threaded syslogd with a focus on security and reliability")
chaotic("rtl-sdr-git", "2.0.3.r0.g797f814-1", "2caea2a350918389fb750c597e6327666e7786d97cf253001413c72814bfd81c",
    needs = ["glibc", "libusb"],
    description = "Driver for Realtek RTL2832U, allowing general purpose software defined radio (SDR)")
chaotic("rtl8821cu-morrownr-dkms-git", "5.12.0.4.212.bda65aa-1", "012867d0c6bca85e45b41f15d9e8333fd6b923b401ac8a05a1ff9f99a46727e2",
    needs = ["dkms"],
    description = "rtl8821cu chipset driver (morrownr fork)")
chaotic("ruby-fusuma", "3.10.0-1", "d67a26e46be1255e96b0cc0d726dab04b0ed6aefd0b736680e44670a37d5f299", arch = "any",
    needs = ["ruby", "libinput-tools"],
    description = "Fusuma is multitouch gesture recognizer.")
chaotic("ruby-fusuma-plugin-appmatcher", "0.8.0-1", "0bdb790e65c0549a2eafd34be027b0c7f8737d62f5b74aaa1d9eea9ef420d7d2", arch = "any",
    needs = ["ruby", "ruby-fusuma", "ruby-dbus", "ruby-rexml"],
    description = "Fusuma plugin configure app-specific gestures")
chaotic("ruby-fusuma-plugin-keypress", "0.11.0-1", "6fb1e56a6e8b93a1fd415eaf9882e4b369b6d3fb9bd0560fec01675eb934b906", arch = "any",
    needs = ["ruby", "ruby-fusuma"],
    description = "Keypress combination plugin for Fusuma")
chaotic("ruby-fusuma-plugin-remap", "0.9.0-1", "1bcd9a8f40aa42a2e48a311e11d145c37274b82e72e4b1551ddf9b23f36cfa15", arch = "any",
    needs = ["ruby", "ruby-fusuma", "ruby-msgpack", "ruby-ruinput"],
    description = "A Fusuma plugin for remapping keyboard events into virtual input devices.")
chaotic("ruby-fusuma-plugin-sendkey", "0.14.0-1", "931c53ff396e735623b04fe0eee511cecb1d9e808799c7cb682ecbb522ad64a5", arch = "any",
    needs = ["ruby", "ruby-fusuma", "ruby-revdev"],
    description = "Fusuma plugin that sending virtual keyboard events.")
chaotic("ruby-fusuma-plugin-tap", "0.4.2-1", "2cedc77baa7ced1c8ade264e230f0935c3333e962004a4f40c74b3f41f14f7e0", arch = "any",
    needs = ["ruby", "ruby-fusuma"],
    description = "Tap and Hold gestures plugin for Fusuma")
chaotic("ruby-fusuma-plugin-thumbsense", "0.9.0-1", "17a91b204e62235c747cafe8b1af22e4f57d113e16999e51cebd647040a4a81d", arch = "any",
    needs = ["ruby", "ruby-fusuma", "ruby-fusuma-plugin-remap", "ruby-fusuma-plugin-keypress"],
    description = "Remapper from key to click only while tapping the touchpad.")
chaotic("ruby-fusuma-plugin-wmctrl", "1.4.2-1", "5420ede7d3bb4a875a3355f0d2b12c2e3c78cf87690a5628855b2f95f9e188f0", arch = "any",
    needs = ["ruby", "ruby-fusuma", "wmctrl"],
    description = "Window Manager plugin for Fusuma")
chaotic("ruby-mdless", "2.1.64-1", "6aacd570ac523d1a55bbf336c46d0fca6cb23407b08933902703376fd7e6d219", arch = "any",
    needs = ["ruby", "ruby-redcarpet", "ruby-rouge", "ruby-tty-screen", "ruby-tty-spinner", "ruby-tty-which"],
    description = "A pager like less, but for Markdown files")
chaotic("ruby-revdev", "0.2.1-2", "ae9f010479cda9f14d0e792931bb520b2c17b143f1987a126ee216213594197f", arch = "any",
    needs = ["ruby", "ruby-bundler"],
    description = "revdev is a ruby binding to handling event devices.")
chaotic("ruby-ruinput", "0.1.1-1", "fb0e8bd966c57c3ca47f91653b50ac8243eb32839174ae8aa35d0f97eb150276", arch = "any",
    needs = ["ruby"],
    description = "a ruby binding for uinput.h")
chaotic("ruby-tty-cursor", "0.7.1-1", "f3de146879c448d29cfcc5bb938a080118d08adc3ab509c7b216f6581fba551b", arch = "any",
    needs = ["ruby"],
    description = "Terminal cursor movement and manipulation")
chaotic("ruby-tty-screen", "0.8.2-2", "3f44a9414283a486dc884cc5b7a4932767a27f905e256ed45aa4db5a0c17ebe7", arch = "any",
    needs = ["ruby"],
    description = "Terminal screen detection")
chaotic("ruby-tty-spinner", "0.9.3-1", "6352c832b99af4ae39f8c47c71c57a16ee29f67fb16ec236e3fdeb00d7b11175", arch = "any",
    needs = ["ruby", "ruby-tty-cursor"],
    description = "A terminal spinner for tasks that have non-deterministic time frame.")
chaotic("ruby-tty-which", "0.5.0-1", "926a4d7fa7657937a5800ea50b8f1ceea00d042df919eac9bbcf4dab883cf9bd", arch = "any",
    needs = ["ruby"],
    description = "Cross-platform implementation of Unix 'which' command")
chaotic("ruffle-git", "0.8.0.r425.g2fb9285-1", "1db6dad120d420a3ab039e90c3a65988f76f77db2d7b5ffda59e90a75929b4d5",
    needs = ["alsa-lib", "gtk3"],
    description = "A Flash Player emulator written in Rust")
chaotic("ruqola", "2.7.0-1.2", "ed1d22841524e5e59168f8259276d21a0c34a15780706d20889a0f2a2487b962",
    needs = ["hicolor-icon-theme", "kcodecs", "kidletime", "knotifyconfig", "kstatusnotifieritem", "ktextaddons", "ktextwidgets", "networkmanager-qt", "prison", "qt6-networkauth", "qt6-websockets", "qtkeychain-qt6", "purpose"],
    description = "Rocket.Chat client for the KDE desktop")
chaotic("rusnapshot", "0.10.1-1", "62d1a9f47d1f2e6be8ff8d29a0fb4fd4a3cffe8c39b462c92969e0e40c3b0a66",
    needs = ["sqlite", "btrfs-progs"],
    description = "Simple and handy definitions-based snapshoting tool for BTRFS")
chaotic("rusnapshot-git", "112.337d4b6-1", "04f7c66c004808ae9c81ed5d10a209d3c4848d9f1c6b2b4aa66d6d4d36d7970b",
    needs = ["sqlite", "btrfs-progs"],
    description = "Simple and handy definitions-based snapshoting tool for BTRFS (git version)")
chaotic("rustc-demangle", "0.1.24-4", "22911ad159ee7790bad1c640b1529f012054dd589750088d471c01414d62c597",
    needs = ["gcc-libs", "glibc"],
    description = "Demangling for Rust symbols, C API")
chaotic("rustconn", "0.28.1-1", "190722c7b9f85ba30a410bda381e9608980bfd386a89133dc19233a183a0d245",
    needs = ["alsa-lib", "dbus", "gtk4", "libadwaita", "openssh", "openssl", "vte4", "webkitgtk-6.0", "which", "zstd"],
    description = "Modern connection manager for SSH, RDP, VNC, SPICE and more")
chaotic("rustdesk-server-bin", "1.1.16-1", "8120a9b6fb83bc68f08606b7b154eca74fb534f5652c090c98a78970c4bf75f5",
    description = "RustDesk Server Program")
chaotic("rustow-git", "1.0.r2.g29457cc-1.1", "0c7c264c0990a57211d78169c8bfa692690207ee3829bbc5f0583ff0e62ea404", arch = "any",
    needs = ["glibc", "gcc-libs"],
    description = "Rustow is a replacement of GNU Stow written in Rust. It support most of the features of Stow with some extensions.")
chaotic("rustup-git", "1.29.0.r729.g411bf22d-1", "ff9f4396b489cbfadbc292ee8639c442a5a91ee77d16dcde21768ae1414561bb",
    needs = ["gcc-libs", "glibc", "xz", "zstd"],
    description = "The Rust toolchain installer")
chaotic("rusty-psn-git", "0.7.1.r0.g0029946-1", "01324f6d1a42fc35b96b8dbfe6fd49602fffc810ff90f8bbf6742dadda5bc9ac",
    needs = ["openssl", "libxcb", "libxkbcommon"],
    description = "A GUI/CLI tool for downloading PS3 and PS4 game updates")
chaotic("ryujinx", "1.4.0-1", "a09885b3d3cbd6d4566d8f3d3d77d000c9a75c321034663e371d2c0347eaad57",
    needs = ["alsa-lib", "fontconfig", "hicolor-icon-theme", "jack2", "libpulse", "libx11", "wayland"],
    description = "Experimental Nintendo Switch Emulator written in C#")
chaotic("ryujinx-canary", "1.4.13-1", "388f262ebba4b617b0f989987721dc0ce388b640e8117335ab6ddae7f4c46dc0",
    needs = ["alsa-lib", "fontconfig", "hicolor-icon-theme", "jack2", "libpulse", "libx11", "wayland"],
    description = "Experimental Nintendo Switch Emulator written in C#")
chaotic("ryzen_smu-dkms-git", "191.d298366-1", "f9b7e0c8d8adff681ad751b802c16b64537eb47d7cc479e1198c6003974bae33",
    needs = ["dkms"],
    description = "A Linux kernel driver that exposes access to the SMU (System Management Unit) for certain AMD Ryzen Processors")
chaotic("ryzenadj-git", "0.19.0.r2.g44438e1-1", "aa6a3e8c870e28f55e32b88837675aab65d71ca379eb004854c8a4c870a0b32b",
    needs = ["pciutils"],
    description = "RyzenAdj tool for adjusting Ryzen Mobile power states")
chaotic("sabnzbd", "5.2.0-1", "9c8579529c8c74605f7cd462328f88619ec7135ceefe98d33b16b4709ca06b45", arch = "any",
    needs = ["curl", "par2cmdline", "python", "sqlite", "unrar", "unzip", "apprise", "python-sabctools", "python-cheetah3", "python-cffi", "python-pycparser", "python-feedparser", "python-configobj", "python-six", "python-more-itertools", "python-dateutil", "python-feedparser-sgmllib", "python-sgmllib3k", "python-pysocks", "python-puremagic", "python-rarfile", "python-guessit", "python-babelfish", "python-rebulk", "python-hachoir", "python-starlette", "python-itsdangerous", "python-anyio", "python-typing_extensions", "python-sniffio", "uvicorn", "python-click", "python-h11", "python-python-multipart", "python-httptools", "python-notify2", "python-cryptography"],
    description = "A web-interface based binary newsgrabber with NZB file support")
chaotic("sac-core", "10.9.6885-1", "211c2660780438db30fc5c10b2159ed93d2c77907a74b3ed842456b92a094846",
    needs = ["ccid", "openssl", "pcsclite"],
    description = "Thales/Gemalto SafeNet Authentication Client for eToken 5110/5300 & IDPrime (core PKCS#11 modules)")
chaotic("sac-gui", "10.9.6885-1", "546630da5d7dff82170f4edc562f56c6e926bf50f83fab250a9a891d566bc6ce",
    needs = ["gtk3", "sac-core"],
    description = "Thales/Gemalto SafeNet Authentication Client for eToken 5110/5300 & IDPrime (GUI tools)")
chaotic("safeeyes", "3.7.0-1", "bfea6dbd61dc52f1e64d9f8c991f114ed18b5edf0a1361623e6101fc6139eb21", arch = "any",
    needs = ["libnotify", "gtk4", "python-babel", "python-gobject", "python-packaging", "python-psutil", "python-xlib"],
    description = "A Free and Open Source tool for Linux users to reduce and prevent repetitive strain injury (RSI).")
chaotic("safeeyes-git", "3.7.0.r0.g1c29bf47-1", "2a8dec2fdbbaf39637789ca38d166c4c0977f26a5f8f79a7e087fb4cf8d39d83", arch = "any",
    needs = ["libnotify", "gtk4", "python-babel", "python-gobject", "python-packaging", "python-psutil", "python-xlib"],
    description = "A Free and Open Source tool for Linux users to reduce and prevent repetitive strain injury (RSI). Latest version from the git repository")
chaotic("safesignidentityclient", "4.5.0.0-1", "48184c4f234e4a245250f81f5f7d42b07ebf867460941bd86a8fd076af5db7bd",
    needs = ["gcc-libs", "glib2", "glibc", "hicolor-icon-theme", "pcsclite", "libsm", "libx11", "cairo", "pango", "gdk-pixbuf2", "at-spi2-core", "gtk3", "libxxf86vm", "openssl", "gdbm"],
    description = "Smart card PKCS#11 provider and token manager")
chaotic("sameboy", "1.0.5-1", "e28ee10474f482337f20d43f4846a1eb998dbd29d05782e86418ca6904e61283",
    needs = ["sdl2-compat", "hicolor-icon-theme", "gdk-pixbuf2"],
    description = "An accuracy-focused Game Boy/Game Boy Color emulator")
chaotic("sane-git", "1.4.0.r537.gcc4baa3-1", "136e8671ce65e07bdf2e1df62e9e0671e99bda8f92d1fd989c6d51028543c8fa",
    needs = ["bash", "cairo", "libpng", "libieee1284", "net-snmp", "v4l-utils", "avahi", "curl", "glib2", "libgphoto2", "libjpeg-turbo", "libtiff", "libusb", "libxml2", "poppler-glib", "systemd-libs"],
    description = "Scanner Access Now Easy")
chaotic("sardi-icons", "25.10-1", "23f4f506b99fcb034d64aa7de393e72093d2523aa0b03a43cfae6789f138d7ab", arch = "any",
    description = "Sardi is an icon collection for any linux distro with 6 different circular icons and 10 different kind of folders.")
chaotic("satdump", "1.2.2-5", "fc74c21b6d0895e3119431260c9f6bd4cb57dda2f4e28768e35ce8df33df3b05",
    needs = ["airspy", "fftw", "glfw", "hackrf", "jemalloc", "libad9361", "libpng", "libvolk", "nng", "ocl-icd", "portaudio", "rtl-sdr", "zenity", "zstd"],
    description = "A generic satellite processing software")
chaotic("satisfactory-mod-manager", "3.1.0-4", "8bd1327fa922357173f8dcba8204de3cbbb9774c83b54c52b5200f7bfe77f88e",
    needs = ["webkit2gtk-4.1", "gst-plugins-good"],
    description = "A mod manager for easy installation of mods and modloader for Satisfactory")
chaotic("sayonara-player", "1.12.0_stable1-1.3", "d287143396977f0d7f4c7fad2bf497c7bac59da644ae65ce5ad87673c31a5d3e",
    needs = ["glib2", "glibc", "gst-plugins-base", "gst-plugins-base-libs", "gstreamer", "hicolor-icon-theme", "libgcc", "libstdc++", "python", "python-dbus", "qt5-base", "qt5-svg", "taglib", "zlib"],
    description = "Small, clear and fast audio player for Linux written in C++, supported by the Qt framework. It uses Gstreamer as audio backend.")
chaotic("sayonara-player-git", "1.12.0.stable1.r0.gf9cd12c22-1.3", "31e891780866e905a2e23e884b701549e00adf5766c6359dfe5d4481af5f61a7",
    needs = ["glib2", "glibc", "gst-plugins-base", "gst-plugins-base-libs", "gstreamer", "hicolor-icon-theme", "libgcc", "libstdc++", "python", "python-dbus", "qt5-base", "qt5-svg", "taglib", "zlib"],
    description = "Small, clear and fast audio player for Linux written in C++, supported by the Qt framework. It uses Gstreamer as audio backend.")
chaotic("scala", "2.13.16-1.1", "6dbff4047d2fd88f267930efa7f30a1f245ffb07ce5a87b0a5952b895edfbfc7", arch = "any",
    needs = ["jdk-openjdk"],
    description = "A Java-interoperable language with object-oriented and functional features")
chaotic("scala-docs", "2.13.16-1.1", "a3e9022598a8002659bb159797797bfbc573959e56f2e4299b76713db084ccf9", arch = "any",
    description = "Scala documentation")
chaotic("scala-sources", "2.13.16-1.1", "768d131ff527d7596b4e895c7f154fbbfcaa2562e4393ce7a2a62dfbb2f1f3b4", arch = "any",
    description = "Scala sources")
chaotic("scarlett2-firmware", "1:1.1-1", "92c76d908ace21ce3c6603c037034539e7482a6275b0a16a6fd8781ec2ab510d", arch = "any",
    description = "Firmware for Focusrite Scarlett 2nd/3rd/4th Gen, Clarett USB/+, and Vocaster")
chaotic("scc", "4.1.0-2", "13faffe4f88dd73dba9596c500b1fc625b3400250a8bd9371274416d4085fbaf",
    needs = ["glibc"],
    description = "Sloc, Cloc and Code: a very fast accurate code counter with complexity calculations and COCOMO estimates written in pure Go")
chaotic("schedtoold", "0.3-11.1", "60d28422e358979e1960c497400c074e95c20b85fb87a2011c24b71c56dfad33",
    needs = ["bash", "schedtool"],
    description = "Simple daemon to renice/nice and change priorities of processes while running them.")
chaotic("scid", "5.2.202603-1", "41ce5687c1c64bbd3cae622210f964283c9ffdfa3c0a4cbab360750fb2dbeb51",
    needs = ["python", "tk", "desktop-file-utils"],
    description = "A Free Chess Database Application")
chaotic("scilab-bin", "2026.0.0-1", "f584bb5e302fc0421c6682ed7e9171b83553e08e2ee0c9d178526453a64494ee",
    needs = ["ncurses5-compat-libs", "hicolor-icon-theme", "freetype2", "zlib", "ruby", "alsa-lib", "cairo", "pango", "dbus", "libxrandr", "libx11", "libxi", "libxext", "nss", "libdrm", "jdk-openjdk", "python", "libxtst", "nspr", "libxkbcommon", "libxxf86vm", "libcups", "glib2", "libxdamage", "libxcursor", "libxrender", "libxcb", "libxcomposite", "expat", "mesa", "perl", "libxfixes", "at-spi2-core"],
    description = "a powerful computing environment for engineering and scientific applications.")
chaotic("scribus-svn", "28069-1", "4e9af71bf1474bd5c57c2a268dcdb2101a93d8fdd75d377b3048476cc7f01f16",
    needs = ["cairo", "fontconfig", "freetype2", "glibc", "graphicsmagick", "harfbuzz", "harfbuzz-icu", "hicolor-icon-theme", "hunspell", "icu", "lcms2", "libcdr", "libcups", "libfreehand", "libgcc", "libjpeg-turbo", "libjxl", "libmspub", "libpagemaker", "libpng", "librevenge", "libstdc++", "libtiff", "libvisio", "libqxp", "libxml2", "libzmf", "openscenegraph", "podofo", "poppler", "python", "qt-advanced-docking-system", "qt6-5compat", "qt6-base", "qt6-svg", "zlib"],
    description = "A desktop publishing program - Version from SVN")
chaotic("scribus-unstable", "1.7.4-1.4", "50fb6915317d2e3931f14db07c0ac1c92f3aad959ac498045fb09576ffb513b9",
    needs = ["cairo", "fontconfig", "freetype2", "graphicsmagick", "harfbuzz", "harfbuzz-icu", "hicolor-icon-theme", "hunspell", "icu", "lcms2", "libcdr", "libcups", "libfreehand", "libglvnd", "libjpeg-turbo", "libjxl", "libmspub", "libpagemaker", "libpng", "librevenge", "libtiff", "libvisio", "libqxp", "libxcb", "libxml2", "libzmf", "openscenegraph", "podofo", "poppler", "python", "qt-advanced-docking-system", "qt6-5compat", "qt6-base", "qt6-svg", "zlib"],
    description = "A desktop publishing program - Unstable branch 1.7.x")
chaotic("scripthaus-git", "0.5.1.r0.g03c4760-1.1", "51b708a3d07d34a8827308134d2580ed8a481f0c90002722ef4095a09a071570", arch = "any",
    description = "ScriptHaus lets you run bash, Python, and JS snippets from your Markdown files directly from the command-line.")
chaotic("sct", "1.0.0-1.1", "fc03d19c487eb1bfd0ce6ec1c2e8ead39ff2807ebf866e7d07ba0585b782a970",
    description = "Set color temperature")
chaotic("scummvm-git", "2.9.1.r6172.g12f5a32-1", "ba28b5cb81e36955118a99bcf8b43c920a546f51fba66bf2a5088e98d3066fd0",
    needs = ["libpng", "libtheora", "sdl2-compat", "sdl2_net", "fluidsynth", "flac", "faad2", "libvorbis", "libmad", "freetype2", "libglvnd", "glu", "libjpeg-turbo", "libmpeg2", "curl", "a52dec"],
    description = "A 'virtual machine' for several classic graphical point-and-click adventure games")
chaotic("scylla-bin", "6.2.3-1", "d1231375e22c9b8ca24828ca69a07cee37cc4f5b66a97fcdd614bcf1c3a43a8a",
    needs = ["python-distro", "python-traceback-with-variables", "python-yaml"],
    description = "The real-time big data database that is API-compatible with Apache Cassandra and Amazon DynamoDB")
chaotic("sddm-astronaut-theme", "75.c10bd95-1", "3ee5d58e95f14bcf09e79d9e70c99de74e95fbc62746c69d24d86f31f94b537d", arch = "any",
    needs = ["sddm", "qt6-5compat", "qt6-declarative", "qt6-multimedia-ffmpeg", "qt6-svg", "qt6-virtualkeyboard"],
    description = "Modern looking sddm qt6 theme.")
chaotic("sddm-git", "0.21.0.62.gd0937bc9-1", "db94f1d12ba7f61ec4a84f1d6c9a2ea90284cbe31cc23c9f9d5f540a6880b625",
    needs = ["bash", "gcc-libs", "glibc", "libxau", "libxcb", "pam", "qt6-base", "qt6-declarative", "systemd-libs", "gnu-free-fonts", "xorg-server", "xorg-xauth"],
    description = "The Simple Desktop Display Manager")
chaotic("sddm-theme-sweet-git", "r2.a283203-2", "17c68f2d92ed21310fea305579504233c8636ba7afaf6c6adbd8060f14cecb5a", arch = "any",
    needs = ["kvantum", "candy-icons-git", "qt6-5compat", "plasma5support", "libplasma"],
    description = "Sweet Qt6/plasma6 SDDM theme")
chaotic("sdrpp-git", "1.0.4.r912.cd06c7d1-1", "184b02e2bcf2e77a1890fc49328d02ffee9b56646fdd42c1be00a47cb5e0ff13",
    needs = ["fftw", "glew", "glfw", "libvolk"],
    description = "The bloat-free SDR receiver")
chaotic("sdx", "20110317-1.1", "5ffd7409221376b3a6aed681afa3c9b0489ad4731259ad1c52cd4d572f65f0db", arch = "any",
    needs = ["tclkit"],
    description = "A utility for making and unpacking starkits.")
chaotic("seadrive-daemon", "3.0.28-1", "c33f57273201d2edacba1f0d632926edcede46e9f3a58c28c5661d51955b44c9",
    needs = ["libsearpc", "sqlite", "curl", "fuse2", "libevent", "openssl", "argon2", "glib2", "zlib", "util-linux-libs", "jansson", "glibc", "libwebsockets"],
    description = "SeaDrive daemon with FUSE interface")
chaotic("seadrive-gui", "3.0.28-1", "0de373dfb4844b308fb350448844f8d05c203fd6739a549da11b503367e690ff",
    needs = ["qt6-webengine", "qt6-tools", "qt6-5compat", "seadrive-daemon", "libsearpc"],
    description = "GUI part of seadrive")
chaotic("seafile", "9.0.22-1", "587cc1b8988d53ad04496464954b45cd83c054b9cffced038f5f063f202151cc",
    needs = ["argon2", "libsearpc", "libevent", "libwebsockets", "fuse2", "sqlite"],
    description = "An online file storage and collaboration tool")
chaotic("seafile-client", "9.0.22-1", "4538e66039c91f0c50f5809b69bf8f4e8ab6b48a87ce0fe32effbdc0607ddf06",
    needs = ["seafile", "qt6-base", "qt6-webengine", "qt6-5compat"],
    description = "GUI client for synchronizing your local files with seafile server")
chaotic("searxng-git", "r9953.d32e8c0-1", "8511d73ba4f4fd64f61307d7d6de07cf8a9b8105dd94359aa78c97242b8f5f4c", arch = "any",
    needs = ["valkey", "python-yaml"],
    description = "A privacy-respecting, hackable metasearch engine")
chaotic("sedutil", "1.49.13-1", "d83e8bf6860d1e47230f512cf397a68df4cceaae171e30bd220a399302b190d0",
    needs = ["libnvme"],
    description = "TCG OPAL 2.00 SED Management Program")
chaotic("seer-gdb", "2.7-1.1", "962ac3592c278f483e28546fa5dca1e89d64d9e822d7f1bf3bf70c7890cdfc83",
    needs = ["libstdc++", "libgcc", "gdb", "glibc", "hicolor-icon-theme", "qt6-base", "qt6-charts"],
    description = "A gui frontend to gdb")
chaotic("seerr", "3.5.2-1", "a122883b6f08467b4226af2033869be56da2abc0e9f75a90ff75b175b9a1ece0",
    needs = ["nodejs"],
    description = "Request management and media discovery tool for the Plex ecosystem")
chaotic("sejda-console", "3.2.85-9.1", "0cc84a7f853f1b5f46ca34b1105f04a7fc0ed0b98b2852bb36eac7c7515d7f7b",
    needs = ["jdk-openjdk"],
    description = "Shell interface for performing pdf manipulations")
chaotic("seqan", "2.4.0-1.1", "bbae861f6d7d2a624658e230bead705567f0670b77c486c844e0fcb99d3f9038", arch = "any",
    description = "SeqAn is an open source C++ library of efficient algorithms and data structures for the analysis of sequences with the focus on biological data")
chaotic("serpro-signer", "4.5.0-2", "f3f006569eee8f43167aae776add699f33577c0e332c9d603d14c01cbef40f23",
    needs = ["libappindicator-gtk3", "libcanberra", "libnewt", "xorg-xhost"],
    description = "Assinador Digital SERPRO : Aplicativo para geração e validação de assinaturas no padrão ICP-BRASIL")
chaotic("serproid", "2.1.6-1", "fc6d049096261ebb01a9432bd1320b1ac765a7a28db760e13103b854870370dc",
    needs = ["jdk-openjdk", "java-openjfx", "openssl", "gcc-libs", "bash"],
    description = "PKCS#11 driver for cloud-based digital certificates issued by Serpro")
chaotic("setzer-git", "66.r11.g1684fef-1.1", "0b016b190929ad49704f065e5f45191381b24ce31a6cf60cd718bee1f8b39e0f", arch = "any",
    needs = ["gspell", "gtk4", "gtksourceview5", "poppler-glib", "python-cairo", "python-gobject", "python-pdfminer", "python-pyxdg", "texlive-basic", "webkitgtk-6.0", "xdg-utils", "libhandy", "python-bibtexparser", "pango", "python", "gobject-introspection-runtime", "graphene", "gdk-pixbuf2"],
    description = "LaTeX editor written in Python with Gtk")
chaotic("sgdboop-bin", "1.4.4-1", "cac62e1b1743bef92fc2f1bd544d866616dac49ce23e51ae9c4a0a3d974634bd",
    needs = ["curl", "glib2", "gtk3"],
    description = "automatically applies assets from SteamGridDB directly to your Steam library")
chaotic("shadowsocks-gtk-rs", "0.4.1-1.1", "62f04c3a23f511394d288893fd1b0e0be4deb261179a9d6dfa054dcddd310c96",
    needs = ["gtk3", "hicolor-icon-theme", "libappindicator-gtk3"],
    description = "A desktop GUI frontend for shadowsocks-rust client implemented with gtk-rs.")
chaotic("shadps4", "0.21.0-1", "5a0aff07e79a755588cef0288c17ea1373cfb5fe6468f78e57acbe2fc0d8cd24",
    needs = ["ffmpeg", "openssl-3", "fmt", "freetype2", "miniupnpc", "libpng", "libudev", "util-linux-libs", "xxhash", "zlib", "miniz", "pugixml", "sdl3"],
    description = "Sony PlayStation 4 emulator")
chaotic("shadps4-git", "0.21.0.r133.gee3d2d2-1", "928a0fac7022ebf10f11d08257ea98b98802c2b81c1909de153040c91aa5ad88",
    needs = ["ffmpeg", "openssl", "fmt", "freetype2", "miniupnpc", "libpng", "libudev", "util-linux-libs", "xxhash", "zlib", "miniz", "pugixml", "sdl3"],
    description = "Sony PlayStation 4 emulator")
chaotic("shadps4-qtlauncher-git", "r437.75461db-1", "6681f7550a4a828346b9cf7f4107cda8f31e0e2cf7c1063995841d63fbf3e675",
    needs = ["hicolor-icon-theme", "fmt", "zarchive", "qt6-base", "qt6-multimedia", "sdl3"],
    description = "Qt-based launcher for shadps4 emulator")
chaotic("shell-color-scripts-git", "r113.576735c-1.1", "c4a2ea3024cc93d7bd9bbecaebad4d518dc5703e2debb349ef11e2c5850ba0ff",
    description = "Collection of terminal color scripts")
chaotic("shelly", "3.4.3-1", "e9fef2bdc3ab4e929c97f66fa6448d908f574c70504d9f1c7a22b7f796ab1763",
    needs = ["pacman", "gtk4", "glib2", "sudo", "tar", "bash", "git", "hicolor-icon-theme", "dbus", "glibc", "libarchive", "curl", "sqlite", "dconf", "polkit", "gnupg", "zstd"],
    description = "Shelly: A Modern Arch Package Manager")
chaotic("shelly-flatpak-backend", "3.4.3-1", "e4500aaaa30a8e6fb7232059981b4b9048ab3c25f787c0da415e55267e1bc080",
    needs = ["shelly", "flatpak"],
    description = "Optional native Flatpak backend for Shelly")
chaotic("shim-signed", "16.1+fedora+7-1", "e6207972fd4fdbfcef5c4c2cf2f0fb39d4f55c283f3656e2ddd57a6770f97822", arch = "any",
    description = "Initial UEFI bootloader that handles chaining to a trusted full bootloader under secure boot environments (prebuilt x64 and AA64 binaries from Fedora)")
chaotic("shntool", "3.0.10-8", "f13de5dd6d99041cb50dde5311ffc45d80c360a7bf3c62298a9f05d11de9270f",
    needs = ["glibc"],
    description = "A multi-purpose WAVE data processing and reporting utility")
chaotic("shutter-encoder-bin", "20.6-1", "2cfbbfe16d491e43cad6865b8f2afa244b179ba51f86e0b6ec80ec681166ed78",
    needs = ["libxml2", "freetype2", "libjpeg-turbo", "libxi", "libxrender", "libx11", "libxext", "perl", "util-linux-libs", "lcms2", "libbsd", "alsa-lib", "vulkan-icd-loader", "libxtst", "ffmpeg", "7zip", "yt-dlp", "mediainfo", "dvdauthor", "dcraw"],
    description = "Converter for all formats video|audio|image professionnals codecs and standards - swiss knife tool for Linux.")
chaotic("sigil-git", "2.8.7.r4.g6c28be7-1", "df2d05077c10f91905eaef555de8c7e39775b5d188cc6b316b4c223d4d5ae6bc",
    needs = ["hicolor-icon-theme", "hunspell", "mathjax", "minizip", "python", "python-css-parser", "python-dulwich", "python-lxml", "qt6-svg", "qt6-webengine"],
    description = "multi-platform EPUB2/EPUB3 ebook editor")
chaotic("signal-desktop-beta", "8.39.0beta1-1", "2cc932b338df844e38ff19a01e4df9a359253d36e6e3b06a7e687b4847c15331",
    needs = ["gcc-libs", "glibc", "gtk3", "hicolor-icon-theme", "alsa-lib", "at-spi2-core", "cairo", "libcups", "dbus", "libdrm", "expat", "glib2", "pango", "libpulse", "libx11", "libxcb", "libxcomposite", "libxdamage", "libxext", "libxfixes", "libxkbcommon", "libxrandr", "mesa", "nspr", "nss"],
    description = "Signal Private Messenger for Linux - Beta version.")
chaotic("signal-in-tray", "1.0.1-1", "ee2a6323ae703fb237c2d4752010f2cf54fd514a1add12b5c3ebac317e1c640f", arch = "any",
    needs = ["bash", "signal-desktop"],
    description = "Start signal in background, in tray mode")
chaotic("signalbackup-tools-git", "20261102.1.r0.gf849d22-1", "57faa4f694843c8e7d3f7021f3ef2bbeee2fd769169ba28d89e5caffd43ece2a",
    needs = ["openssl", "sqlite", "dbus"],
    description = "Tool to work with Signal Backup files")
chaotic("sigrok-cli-git", "0.7.2.r108.gf44dd91-1", "ddcd74f7c72eeffd21d2e53f2cd570c0cd6c9bca8e1d78672b7602b45a4f31fb",
    needs = ["libsigrok-git", "libsigrokdecode-git"],
    description = "Client software that supports various hardware logic analyzers, CLI client (git version)")
chaotic("simp", "3.11.0-1", "c6eef4cced480d6cd3b0fe21858d3fc3b054a94041378f72d33e7b25b9a5e988",
    needs = ["dav1d", "libheif"],
    description = "A simple and fast image manipulation program")
chaotic("simple-mtpfs", "0.4.0-1.2", "cd62a31dcd58755f51145c1dc8c67ca91fbfade8ba49da27ec83c306def27da1",
    needs = ["libmtp", "fuse2", "gcc-libs"],
    description = "A FUSE filesystem that supports reading/writing from MTP devices")
chaotic("simple64", "2024.12.1-4", "b65570870e5d8a0e4ceb4413160fcc0340f0792cf3c12c49f822d26805a2df4a",
    needs = ["glibc", "hicolor-icon-theme", "hidapi", "libgcc", "libpng", "libstdc++", "qt6-base", "qt6-websockets", "sdl2-compat", "sdl2_net", "vulkan-icd-loader", "zlib"],
    description = "Nintendo64 emulator based on Mupen64Plus")
chaotic("simplenote-electron-bin", "2.27.2-1", "e574971220902aaf7c6cc88ce3f19f4dd05db4b28227c668ee47a2cb4bbd3da9",
    needs = ["nss", "gtk3", "libxss"],
    description = "The simplest way to keep notes")
chaotic("simplescreenrecorder-git", "0.4.4.r79.ge73e076-1.3", "aaf228a4a672959076d2f3df46b35256d0b71ff427c535c36542ee005046ac99",
    needs = ["alsa-lib", "ffmpeg", "glu", "jack2", "libglvnd", "libpipewire", "libpulse", "libx11", "libxext", "libxfixes", "libxi", "libxinerama", "qt6-base", "v4l-utils"],
    description = "A feature-rich screen recorder that supports X11 and OpenGL")
chaotic("siomon", "0.2.3-1", "a038210e05d80b76c2275ca212ec8b5bfd0b54f0ab3c47178744781b5b8ffea0",
    needs = ["glibc", "libgcc"],
    description = "Hardware information and real-time sensor monitoring tool")
chaotic("sioyek-git", "2.0.0.r1177.g1d5534ac-1", "0176e358015491a31bcfc2af3c2e5607e44fa42fa84af124f3f9c0585ea05a27",
    needs = ["libmupdf", "qt6-speech", "qt6-declarative", "qt6-svg"],
    description = "PDF viewer for research papers and technical books.")
chaotic("sip4", "4.19.25-7.2", "234123bd066c4ce28e7506cbdc467da8e8b363f0bcfacc21b833755edb5b8ff9",
    needs = ["glibc"],
    description = "A tool that makes it easy to create Python bindings for C and C++ libraries")
chaotic("siril-git", "1.4.6.r1000.gc87cdd2-1", "8218bd695d9472cd3f19fd2823b1e9c868c097240bec5727bd44992c8630bc5a",
    needs = ["cfitsio", "curl", "exiv2", "ffmpeg", "ffms2", "fftw", "gsl", "gtk4", "gtksourceview5", "libgit2", "libheif", "libraw", "libxisf", "opencv", "python", "python-numpy", "python-onnxruntime-cpu", "python-packaging", "python-platformdirs", "python-requests", "wcslib"],
    description = "Astronomical image processing software for Linux (IRIS clone)")
chaotic("sirula-git", "r145.ab18fb3-1", "b2b4487e376a5e570ddceb5b9d226a6b895912d5dcf54501d6684b8ada0cc024",
    needs = ["gtk-layer-shell"],
    description = "An app launcher for wayland")
chaotic("skia-sharp-atl-git", "r67245.ced64f6f90-3.1", "af5f3e83ba365ebf2700a360a91edba1fe776c00a361c01745b022a67b2db523",
    needs = ["expat", "fontconfig", "gcc-libs", "glibc", "harfbuzz", "freetype2", "libjpeg-turbo", "libpng", "libwebp", "zlib"],
    description = "A complete 2D graphic library for drawing Text, Geometries, and Images (Mis012 fork)")
chaotic("skia-static", "148-1", "bd2c616e8c111dd9e282b7963e023d0ef9af26933bab74f420c049847e5b0778",
    needs = ["zlib", "libglvnd", "freetype2", "expat", "libpng", "libjpeg-turbo", "fontconfig", "harfbuzz", "gcc-libs", "libwebp", "glibc"],
    description = "A complete 2D graphic library for drawing Text, Geometries, and Images; Static build.")
chaotic("skippy-xd-git", "2026.11.14.r12.g717d43f-1", "de518e1298860a57ce9e0389438b8c770facdcd559f6d83ca71714ea7f91b188",
    needs = ["giflib", "libjpeg-turbo", "libxcomposite", "libxdamage", "libxext", "libxft", "libxinerama", "libxi", "libxrandr"],
    description = "A full-screen task switcher for X11, similar to Overview and Exposé")
chaotic("skyemu-git", "5.r34.ge339dc7-1", "8b04926d20cb65d7a242fc6f36b4e580448271949f85291d3203387b3ec2cfa9",
    needs = ["alsa-lib", "hicolor-icon-theme", "libglvnd", "libxcursor", "libxi", "sdl2-compat"],
    description = "An emulator for GB, GBC, GBA, and DS")
chaotic("slack-desktop", "4.53.304-1", "04dc80275ca4ec1ef9389e8e6648136860da2a6d28b835421e5e2a1f513d6590",
    needs = ["gtk3", "libsecret", "libxss", "nss", "xdg-utils"],
    description = "Slack Desktop (Beta) for Linux")
chaotic("slack-electron", "4.52.182-1", "d597afef67cd022140f327e1a02a22a2b6bfd54e965a881f1c3c08a26bea2059",
    needs = ["electron44", "glibc", "libstdc++", "libx11", "libxkbfile"],
    description = "Slack Desktop (Beta) for Linux, using the system Electron package")
chaotic("slack-term", "0.5.0-4.1", "7aa8eb7b501b77d377bd8b9e63bf0bec620db0483ec63ee1f1cf6dbb734d41a4",
    needs = ["glibc"],
    description = "Slack client for your terminal")
chaotic("slade", "3.2.12-1.1", "22941e1641651f832fdfd248a4b33fee167d925d0f39183d0c2b4e7d77a28ac1",
    needs = ["bzip2", "fluidsynth", "libwebp", "ftgl", "glu", "gtk3", "libglvnd", "lua", "mpg123", "sfml", "wxwidgets-common", "webkit2gtk-4.1", "wxwidgets-gtk3", "zlib", "sdl2-compat", "pcre2", "curl", "expat", "libsecret", "gspell", "xz"],
    description = "SLADE3 Doom editor")
chaotic("smartgit", "26.1.057-1", "ed14c5108ddcb19ee5b2fe07f070bfdf9f36a6ff66eae39ae169f43f51debe2c",
    needs = ["desktop-file-utils", "git", "gtk3", "which"],
    description = "Git client with Hg and SVN support.")
chaotic("smenu", "1.6.0-1", "72911c3d80d83c21d17c5970c7f903948205d0ebeefb2e2cef9e3c1b3f69f75f",
    needs = ["ncurses"],
    description = "A powerful and versatile selection tool for interactive or scripting use")
chaotic("smooth", "0.9.10-4", "a4091b18732f90cca064f1ee1872aeb3851f0cc7c9431c92193e2603c2a95535",
    needs = ["bzip2", "curl", "fribidi", "gtk3", "libcpuid", "libiconv", "libjpeg-turbo", "libpng", "libwebp", "libxml2", "zlib"],
    description = "An object oriented C++ class library")
chaotic("snapcast", "0.35.0-1", "844f4dda46bd51d22388e005a28bc4f049f97d3282ce2f1025643532991a89dc",
    needs = ["alsa-lib", "avahi", "libvorbis", "flac", "opus", "expat", "libsoxr", "libpulse", "libpipewire", "openssl"],
    description = "Synchronous multi-room audio player")
chaotic("snapper-gui-git", "0.1.r8.g1915750-1.2", "90d5c685891450d5a67e20709934403374aa2f9f28fb78c543f36f0f368a0fe7", arch = "any",
    needs = ["python", "gtk3", "python-dbus", "python-gobject", "python-setuptools", "gtksourceview3", "snapper"],
    description = "Gui for snapper, a tool of managing snapshots of Btrfs subvolumes and LVM volumes")
chaotic("snapper-support", "1.1.2-3.1", "9756d38b4ce930447c86e846a120f5fd0619fe3b72f73c6821b13d196d95a038", arch = "any",
    needs = ["snapper", "snap-pac", "grub-btrfs"],
    description = "Support package for enabling Snapper with snap-pac and grub-btrfs support")
chaotic("snapper-tools", "1.3.2-1.2", "458ebb9c8175e8b00f2fbb8eb721465dbbefaf0f3c4d7ec8eecc718b4e07eb22",
    needs = ["qt6-base", "qt6-svg", "polkit"],
    description = "A highly opinionated Snapper GUI and CLI")
chaotic("snapper-tools-git", "r41.8eb3099-1", "abc1f2093045a062a6b1ed03ca0d604531e6aba890b49f64d8dff10996b91e96",
    needs = ["qt6-base", "qt6-svg", "polkit"],
    description = "A highly opinionated Snapper GUI and CLI")
chaotic("snkrx-drmfree-git", "r118.6b93a64-1.3", "c4a01ec6b0f0bb9e2e059c5c14af4213d7586425f3ad8cc7fda35a327b0c2af2", arch = "any",
    needs = ["love"],
    description = "A replayable arcade shooter where you control a snake of heroes, automatically patched to run without Steam.")
chaotic("snowflake-pt-client-git", "1684.2a60d8d-1", "aaf0c98a6977f0b63064d45dec4dea4702aa9378c97f00663de71e9d0144c16e",
    needs = ["libx11"],
    description = "Snowflake is a pluggable transport that proxies traffic through temporary proxies using WebRTC")
chaotic("soapysdr-git", "3:0.8.1.r113.gc7113ac-1", "46dcbb52e9dae6fc0061a3d61ce07c298ea2cc012c8a67f2903673a828c04d9c",
    needs = ["python"],
    description = "Vendor and platform neutral SDR support library")
chaotic("soapysdrplay3-git", "r94.f8cbb81-1", "81a86bfd0f5794737a3dbaf58b7501dbda0880e2718e3ccea7e0eeae6c29d4f9",
    needs = ["soapysdr", "libsdrplay"],
    description = "Soapy SDR module for SDRPlay")
chaotic("soar-bin", "0.13.4-1", "a466a73dfe0972c0a29260f153bf9b6fb5d393fdc6496f841c369b51536e798d",
    description = "A fast, modern package manager for Static Binaries, Portable Formats (AppImage|AppBundle|FlatImage|Runimage) & More.(Prebuilt version)")
chaotic("softplan-websigner", "2.15.0.1-3", "dc523e18b0fedf80fbe19361d3630d3a35a482ec7ed9a7132cf697175c938bde",
    needs = ["desktop-file-utils", "glib2", "gtk3", "hicolor-icon-theme", "xdg-utils"],
    description = "The Web Signer native application.. An easy solution for using digital certificates in Web applications.")
chaotic("solvespace", "3.3-1", "261627f2c62ee2da1453292d889738ec628143578f3f3f9d269210bc411d4be4",
    needs = ["json-c", "glew", "gtkmm3", "libspnav"],
    description = "A parametric 3d CAD program")
chaotic("sonobus", "1.7.2-1.1", "35ab469f0a89b2819bad786b45038f1b040b6b6135b751af7befc998558a632b",
    needs = ["alsa-lib", "freetype2", "gcc-libs", "glibc", "opus"],
    description = "An easy to use application for streaming high-quality, low-latency peer-to-peer audio")
chaotic("sonora", "0.55.0-1", "d909961417b79f29d5d5ece0f80da84bb6808cb9db407980bd7dfc7c75538791",
    needs = ["glibc", "alsa-lib", "dbus", "fontconfig", "hicolor-icon-theme", "libxcb", "libxkbcommon", "libxkbcommon-x11", "sqlite", "vulkan-icd-loader", "wayland"],
    description = "A native, familiar music streaming client")
chaotic("sonyheadphonesclient", "1.3.2-1.1", "0b63923613aed2cb78b588539af68b77787408bb2e0250d757e74f3988281d0e",
    needs = ["bluez-libs", "dbus", "glew", "glfw", "libglvnd"],
    description = "Desktop client recreating the functionality of the Sony Headphones app (XM3/XM4)")
chaotic("sonyheadphonesclient-bluetooth", "1.4.4-1", "11aecc48aea6579f6a320e68f3723d8f5b55ed76febb46469bc4abf145f540f5",
    needs = ["bluez-libs", "dbus", "libglvnd"],
    description = "Desktop client recreating the functionality of the Sony Headphones app (Bluetooth/TWS/XM5+)")
chaotic("sound-theme-smooth", "1.2-2", "8b48afd9e9c62902a8b82773d114f26703aa5c5afb51fb34cd02d895f3880d14", arch = "any",
    description = "Complete system sound theme with 58 event sounds")
chaotic("soundcloud-dl-git", "3.0.13.r0.g72b4261-1", "a5918394ccd05173034a97fbe59079a3db226846718a26a9ba0f05d3d933298f", arch = "any",
    needs = ["python", "python-docopt", "python-filelock", "python-mutagen", "python-requests", "python-termcolor", "python-tqdm", "python-typing_extensions", "python-pathvalidate", "python-soundcloud-v2"],
    description = "Souncloud music downloader")
chaotic("soundcraft", "0.21.0-1", "734dff66fc3e07002f06b90cfd23d7a6ca17b5e5bd05d010dfe60cce1e0d9e7d",
    needs = ["alsa-lib", "glibc", "hicolor-icon-theme", "libgcc"],
    description = "vibe coded clean-room reimplementation of Avid Pro Tools")
chaotic("soundwire", "3.0.0-4.2", "7a0341609c3b27c4a9e67102d84d0eeb548150b1a187af39c26657041c91157b",
    needs = ["portaudio", "qt5-base", "curl"],
    description = "Wirelessly transmit any audio from your PC to your Android phone or other PCs")
chaotic("sourcegit", "2026.25-1", "5e59d20fc766451d2f3cc1a523eaab0369b4c150768cf06159fdc3a1a9c49316",
    needs = ["dotnet-runtime-10.0", "git", "xdg-utils"],
    description = "GUI client for GIT users")
chaotic("sourcetrail", "2026.10-1", "d2c9c883f37d529e869ec2aac28573bf387fdb1af9cc9231ab1311a0048265d6",
    needs = ["clang21", "llvm21-libs", "hicolor-icon-theme", "boost-libs", "sqlite", "qt6-base", "qt6-svg", "tinyxml"],
    description = "Interactive source explorer for C/C++ and Java")
chaotic("spdx-license-list-data", "3.29.0-1", "471b7cda438402bde5d2fb6e40435579f5d70b7d24d0f9a2d582e971c97bb72a", arch = "any",
    description = "Various data formats for the SPDX License List including RDFa, HTML, Text, and JSON")
chaotic("speedtest++", "1.15.r72.b743996-2.4", "b84b4240f445ee89b5bf4b9715d0061dfcda7be2a58ee5ab408f24c78b7b9508", arch = "any",
    needs = ["curl", "openssl", "libxml2"],
    description = "Unofficial speedtest.net cli using raw TCP for better accuracy. Written in C++.")
chaotic("spice-guest-tools-windows", "0.141-1.1", "433c64f945e658ca43f794a76ed9b0e1328a3e43add85068c1b1b6ea430f32c9", arch = "any",
    description = "Windows XP-10/2003-2016 guest drivers and agent for SPICE-enabled QEMU VMs")
chaotic("spicetify-cli", "2.46.7-2", "5725f0f22dc995d73a092176ec9e19015c26b1ad08a230b80aa4f9a78bf8bf67",
    needs = ["glibc", "bash"],
    description = "Command-line tool to customize Spotify client")
chaotic("spicetify-cli-git", "2.46.7.r20.g1246195f-1", "10fb9bc0773738d4fec02ac0dbcffbfcd401d9f400fbd0fc4232088e3c89bdc6",
    description = "Command-line tool to customize Spotify client - Git master branch")
chaotic("spicetify-marketplace-bin", "1.0.12-1", "722c4c8adc20546ede47c629a23b2d85b0049913691d581a760654dc847be243", arch = "any",
    needs = ["spicetify-cli"],
    description = "Spicetify app that integrates a marketplace for extensions, themes and snippets")
chaotic("spirv-headers-git", "1.4.370.0.r10.gce4f29c-1", "26dec42a72f09bc148c5dd2b54e65d9c110582658921e28de5d221a1833f231f", arch = "any",
    description = "SPIR-V header files Git version")
chaotic("split2flac", "20200508-1.2", "6d35f994d5a655a683108402a5896a7b3e391768a405ce6ff377084439fdb527", arch = "any",
    needs = ["cuetools", "shntool", "flac"],
    description = "Split flac/ape/wv/wav + cue sheet into separate tracks.")
chaotic("splix", "2.0.2-4", "8251eaac3e5a9227a5aaaad2b2e2465d9af49bc2dde1313acb1b3440f01bff46",
    needs = ["libcups", "cups", "gcc-libs", "ghostscript", "jbigkit"],
    description = "CUPS drivers for SPL (Samsung Printer Language) printers")
chaotic("spotify", "1:1.3.12.2781-1", "1a3b50ab7ec3e61ebf14b685e679e724d0b4c6ed328ecc4d109f3ad177744812",
    needs = ["alsa-lib", "gtk3", "libxss", "desktop-file-utils", "openssl", "nss", "at-spi2-core", "libcurl-gnutls", "libsm", "libayatana-appindicator", "libayatana-indicator"],
    description = "A proprietary music streaming service")
chaotic("spotify-adblock-git", "1:1.1.1.r4.g0f18736-1", "a43351c0cd5e4ab6008601870599f34efe5bc1f7e1633b8257bccdded99d10ef",
    needs = ["spotify"],
    description = "Adblocker for Spotify")
chaotic("spotify-qt", "4.0.4-1.2", "f29fdf07805aeb39faa279efa1fd6134e9ccd04ca821fa7c857a0185afff19c7",
    needs = ["glibc", "gcc-libs", "qt6-base", "qt6-svg", "hicolor-icon-theme"],
    description = "Lightweight Spotify client using Qt")
chaotic("spotify-tray-git", "1.3.2.r15.g6965ff0-1.4", "40c58b2a3c349984260ee22af6232d617c0564c6bd5de4b00214ee9f2b8190dc",
    needs = ["spotify", "gtk3"],
    description = "Tray icon for the Spotify Linux client application")
chaotic("spotube-bin", "6.2.0-1", "91251555174f1df20bea9e0a058382c25c574aef1d2a07e340cf9440e5c49008",
    needs = ["libvlc", "vlc-plugins-base", "vlc-plugin-ffmpeg", "vlc-plugin-gnutls", "vlc-plugin-pulse", "webkit2gtk-4.1", "gtk3", "glib2", "dbus", "alsa-lib", "libglvnd", "fontconfig", "freetype2", "libx11", "libxext", "libxi", "libxrender", "libxtst", "zlib"],
    description = "Open source, plugin powered music streaming client")
chaotic("spread-sheet-widget", "0.10-2.2", "7f2c953c0564f17b287e95d31c768eba28b5d293a690e6b7fdba430a6356d107",
    needs = ["gtk3"],
    description = "Library for Gtk+ which provides a widget for viewing and manipulating 2 dimensional tabular data")
chaotic("squiid", "1.3.0-1", "850374143d9777efd05e15ed15f2574fbadef81fc1ef372594c85c3a8bf591aa", arch = "any",
    description = "Advanced calculator written in Rust, featuring a terminal user interface supporting both RPN and algebraic input.")
chaotic("srb2", "2.2.15-1.3", "0f64fa44d17a011fe5f87597edee27892d474e4331e2c3ff0ecd86dcbd4050dd",
    needs = ["miniupnpc", "sdl2_mixer", "libpng", "libgme", "srb2-data", "libopenmpt", "sdl2-compat"],
    description = "A 3D Sonic fan game based off of Doom Legacy (aka \"Sonic Robo Blast 2\")")
chaotic("srb2-data", "2.2.15-1", "bcd7f87e3995eda26b5938a6b86122d34185dd4203aa9b8ab7738c1c22379912", arch = "any",
    description = "Data files for Sonic Robo Blast 2")
chaotic("srb2kart", "1.6-2", "26696d17147d72801b1309a2c6e1c91db5e063e8517bde3fe7af9b7e30ae8f7b",
    needs = ["sdl2-compat", "sdl2_mixer", "libpng", "libgme", "srb2kart-data", "curl", "discord-rpc"],
    description = "Source code modification of Sonic Robo Blast 2 with kart racing elements")
chaotic("srb2kart-data", "1.6-2.1", "e9af49b2c089ca43036e55e911b3b7d70f968f4426225f5ae753f076b213e342", arch = "any",
    description = "Data files for Sonic Robo Blast 2 Kart")
chaotic("srecord", "1.65.0-2.3", "2d2fec14751feea807d46981a23d8e70134c80649e731c5bd0b210ccca0fe26d",
    description = "The SRecord package is a collection of powerful tools for manipulating EPROM load files.")
chaotic("ss14.launcher", "0.41.1-1", "0f2f6ad43d0ea8afd8b0bb0a6f9fb70102cd5e3d83ec27a4715d9742fd915cd5",
    needs = ["dotnet-runtime-10.0", "gtk3", "openal"],
    description = "Space Station 14 launcher")
chaotic("ssacli", "4.21.7.0-1.2", "c1314c443b40bf1c28c211b2f3154b0bbe510130cf1fc165e141c8f9e7c3a198",
    needs = ["bash"],
    description = "The HPE Smart Storage Administrator CLI is a commandline-based disk configuration program that helps you configure, manage, diagnose, and monitor HPE ProLiant Smart Array Controllers")
chaotic("st", "0.9.3-1", "dba1e89c2834b40ac2dbec15363737ae65a38bc7fa405410aa94792fa599ed39",
    needs = ["libxft"],
    description = "A simple virtual terminal emulator for X.")
chaotic("standardnotes-bin", "3.203.0-1", "b62a21a9f59566772fbf109e433579e6b42fccfb955d1420396f6b33186d1781",
    needs = ["hicolor-icon-theme"],
    description = "Free, open-source encrypted notes app.")
chaotic("stavekontrolden", "2.9.172-1", "e2b8cf91615a9016ee204b4ee3be64312b4cb46f70c2e203707c116b126645e6", arch = "any",
    description = "Danish dictionaries; for use with multiple programs")
chaotic("steam-boilr-gui", "1.11.0-1", "f45dcc629edac2e71ae64d3b7988af296310df6aa84232d7c8dc91569a2fdb48",
    needs = ["fontconfig", "gcc-libs", "hicolor-icon-theme"],
    description = "Synchronize games from other platforms into your Steam library")
chaotic("steam-metadata-editor-git", "1.0.2.r81.5c6ec34-1.3", "309fa4cc5bae18a4556c8220b89e88aadc79bd5806a47811f52a445e21b1e11c", arch = "any",
    needs = ["tk", "python"],
    description = "A metadata editor for Steam")
chaotic("steam-rom-manager-git", "2.5.44.r12.gf68289a-1", "336babb74091bb4aa5c5dc3eb9c66b70507de25ba3153c97874e82260e4c5510",
    needs = ["nss", "at-spi2-core", "gtk3", "alsa-lib"],
    description = "An app for managing ROMs in Steam (Git version).")
chaotic("steamcmd", "2018.01.05-7", "692492c15d342cbe850be74d4a7c9f1e6b4d266b488ce49626b07eb8b34c78aa",
    needs = ["bash", "lib32-glibc", "lib32-gcc-libs", "glibc"],
    description = "Steam Command Line Tools")
chaotic("steamdepotdownloader", "3.4.0-3", "d123001406f149ee606d6d1ce8ce8d1a98a69933a5bf2da61eb589e52564ca47",
    needs = ["glibc", "libgcc", "libstdc++", "zlib", "dotnet-runtime"],
    description = "Steam depot downloader utilizing the SteamKit2 library.")
chaotic("steamtinkerlaunch", "12.12-1.3", "23ba2c93dd9a27b0e343a8f8289466cea31ab41ad4e253be36006fbab4a5a110", arch = "any",
    needs = ["bash", "git", "procps-ng", "unzip", "gvim", "wget", "xdotool", "xorg-xprop", "xorg-xrandr", "xorg-xwininfo", "yad"],
    description = "Wrapper script for Steam custom launch options")
chaotic("steghide", "0.5.1-14", "57f99d650f5d19ea996389a4375cf26a698a777eeca388d9f9185ccc1097140d",
    needs = ["libmcrypt", "mhash", "libjpeg-turbo", "zlib"],
    description = "Embeds a message in a file by replacing some of the least significant bits")
chaotic("stoat-desktop-git", "1.7.0.r0.ge1724ed-1", "c83429f73e33e759dc852020cb6a9efbf18d9fb5306ac416ecd2bff4dc6a5478",
    needs = ["electron44", "libpipewire"],
    description = "Stoat for Desktop.")
chaotic("stockfish", "19-1", "afc3a8ee46ff49b7d3cf08f920a140394a4e78896bdac0d67d47f2bda7d078f8",
    needs = ["gcc-libs"],
    description = "A strong UCI chess engine")
chaotic("stockfish-git", "19.r204.ga7af0dc-1", "efdaecea999706deb4f301c053b430becf5dc6790dfa02496b070a8ae9792d03",
    needs = ["gcc-libs"],
    description = "A strong UCI chess engine")
chaotic("storcli", "007.3811.0000-1", "5c12f17623b5694dd9816288c291fae65865158bda48ae9ebea5d845a8068b78",
    description = "CLI program for LSI MegaRAID cards")
chaotic("strain", "0.1.2-1", "f72703154664c1dc34bdb1685899ed698e4bc3e8a36afe11723e6229f87fd41f",
    needs = ["gcc-libs", "gmp", "lib32-gmp", "mpfr", "libmpc"],
    description = "A CPU stressing utility written in Rust")
chaotic("strata-daemon", "0.11.0-1", "ff591f716159a20ded7a8662fffc074dbc1171ddd3e0a6a8a6dda42518667d7f",
    needs = ["dbus", "wayland"],
    description = "Strata clipboard manager backend daemon")
chaotic("strawberry-git", "1.2.31.r1066.g9d9d23b-1", "97aeff89b202ae879f413d3338dfefec07062578e2ba1c5ba297a395579cd09d",
    needs = ["alsa-lib", "chromaprint", "dbus", "fftw", "gdk-pixbuf2", "glib2", "glibc", "gst-plugins-base", "gst-plugins-base-libs", "gst-plugins-good", "gstreamer", "hicolor-icon-theme", "icu", "kdsingleapplication", "libcdio", "libebur128", "libgcc", "libgpod", "libimobiledevice", "libmtp", "libplist", "libpulse", "libsecret", "libstdc++", "libusbmuxd", "libx11", "qt6-base", "sqlite", "taglib", "uchardet", "udisks2", "layer-shell-qt", "qt6-xcb-private-headers"],
    description = "A music player aimed at audio enthusiasts and music collectors")
chaotic("streamcontroller", "1.5.0beta15-1", "8cacef2866fcc74de70c8e9a3f59e4e1834a08c59e7f966a6e54a2d98cc2b915", arch = "any",
    needs = ["python", "xdg-desktop-portal", "xdg-desktop-portal-gtk", "libportal", "libportal-gtk4", "libadwaita", "gobject-introspection"],
    description = "An elegant Linux app for the Elgato Stream Deck with support for plugins")
chaotic("streamdeck-ui-git", "4.1.5.r3.g7a4a0f4-1", "7f2775b806a1cd4c40c6c091dbf6a59cf44314e8947d56ff0724f4e354f3fe5b", arch = "any",
    needs = ["pyside6", "python", "python-cairosvg", "python-elgato-streamdeck", "python-evdev", "python-filetype", "python-pillow"],
    description = "Frontend for the Elgato Stream Deck")
chaotic("streamlink-twitch-gui-bin", "2.5.3-1.1", "6eb328e9de7a8b5d42e0cc3e970d4f6f0ade685956daa2a7ed87df6851526d3d",
    needs = ["alsa-lib", "gtk3", "libxss", "nss", "streamlink"],
    description = "A multi platform Twitch.tv browser for Streamlink")
chaotic("stumpwm-contrib-git", "r627.42bf51a-1", "9f9b81bffcfc02219a3335c050e2ab53cab4c0dffd0a4c78fcca483577fa9172", arch = "any",
    needs = ["bash", "stumpwm"],
    description = "Collection of StumpWM modules")
chaotic("stylepak-git", "18.0c4b0c1-1.4", "1acd6916b79a8aa88eaffc7ef11a909ba2433789b211d92a3e559bfae87a750d", arch = "any",
    needs = ["ostree", "appstream-glib", "git"],
    description = "Automatically install your host GTK+ theme as a Flatpak. Git version.")
chaotic("sublime-text-4", "4.4215-1", "6bafdb8e21e626ccfa9b611276818f84b3825b0fb0113eab1690d19a94bfa1dc",
    needs = ["libpng", "gtk3"],
    description = "Sophisticated text editor for code, html and prose - stable build")
chaotic("subliminal-git", "2.8.0.r9.g1a562d21-1.1", "14932e7e24ac274ae468c43b7ada2733b734cc6d2a1814ff91c3a154aaad5c08", arch = "any",
    needs = ["python-guessit", "python-babelfish", "python-knowit", "python-platformdirs", "python-beautifulsoup4", "python-defusedxml", "python-pysubs2", "python-requests", "python-click", "python-click-option-group", "python-dogpile.cache", "python-stevedore", "python-chardet", "python-srt", "python-tomlkit", "python-rarfile", "python-aiofiles", "python-aiohttp"],
    description = "Python library and CLI tool for searching and downloading subtitles.")
chaotic("subnetcalc", "2.6.4-1", "59e06a65cb40e3c9cbfa66c9a3725e8b00e7089fd54069093e1a298753ad213c",
    needs = ["geoip"],
    description = "Subnet Calculator for IPv4/IPv6")
chaotic("subtitleedit", "5.5.0-1", "faac4351ab33d64966b30f052f0926420ef21d0f4813a221ad391d5cee3c1132",
    description = "An advanced subtitle editor and converter")
chaotic("sudo-git", "1.9.18.r13459.g6318b0fee-1", "ca0b9bc98626ba9daf4a052d417695cbb1814bbe099a3dabdc938eac68629add",
    needs = ["glibc", "libgcrypt", "pam", "libldap", "zlib"],
    description = "Give certain users the ability to run some commands as root - git version")
chaotic("suil-optgui", "0.10.26-1.3", "96c069f83214d7e4f4cc11d4439287d4e3db5b580f1f803564f67fa5765e3a70",
    needs = ["lv2"],
    description = "A lightweight C library for loading and wrapping LV2 plugin UIs")
chaotic("supergfxctl", "5.2.7-2", "4776426c2aff7ca26de1314e224f6df45f80122c1278094a7ebaa713218862ca",
    needs = ["gcc-libs", "systemd-compat", "lsof"],
    description = "A utility for Linux graphics switching on Intel/AMD iGPU + nVidia dGPU laptops")
chaotic("superslicer-profiles-git", "r62.ca25c7e-1.1", "46ea0b552a4b40029e6763ef27c0a9b88babad054527c4fbe555e5d9d09d8eb2", arch = "any",
    description = "predefined printer profiles for SuperSlicer")
chaotic("supersonic-desktop", "0.22.1-1", "7242dea4a1804a92cbbe02474ea99166b792eedf12618516097457648a123feb",
    needs = ["glibc", "libglvnd", "libx11", "mpv", "libxinerama", "libxi"],
    description = "A lightweight cross-platform desktop client for Subsonic music servers")
chaotic("supertuxkart-assets-svn", "r18627-1", "30c299e8c6f26b2958c44e6b09de7c6ea942c459f2d4119e34b574d2855f1e80", arch = "any",
    description = "A kart racing game featuring Tux and his friends - assets")
chaotic("supertuxkart-git", "1.5.r190.gd9801c6-1", "571a491c910b39a82f8c41a91f3d7605dc6e31da4a59c479d5c9cac2e020b56b",
    needs = ["bluez-libs", "freetype2", "harfbuzz", "hicolor-icon-theme", "libglvnd", "libjpeg-turbo", "libopenglrecorder", "libpng", "libvorbis", "openal", "sdl2-compat", "shaderc", "supertuxkart-assets-svn"],
    description = "A kart racing game featuring Tux and his friends")
chaotic("surfer-waveform-git", "0.7.0.r131.g55124fa-1", "8ec47822f7f41e7f422b2320eab22158b376709c605c14340d31057a63f72fc0",
    needs = ["openssl", "python"],
    description = "A waveform viewer with a focus on a snappy usable interface, and extensibility.")
chaotic("surfn-icons-git", "1:26.11.06.r3.g44754e4c-1", "772cf4ed771b32904cc64d29cd4fe72a66cbbca56188104b089d14940099bef9", arch = "any",
    description = "Surfn, a colourful base icon theme")
chaotic("swapspace", "1.18-1.1", "542ca77db5cacdbee6ba5b61095a3e6096880adb32d5cde8add61ae4ebf373c1",
    description = "A dynamic swap manager")
chaotic("sway-audio-idle-inhibit-git", "0.2.0.r8.g1da8bdc-1", "1e9cf9f73560af45837e5fe0a1680ce876cd2b71a1fa6de721afe49c06ec3557",
    needs = ["systemd-libs", "libpulse"],
    description = "Prevents swayidle from sleeping while any application is outputting or receiving audio")
chaotic("sway-git", "1.12.r32.g5bc72de-1", "0e5f9834cdd55d1bc0160fa97f88742372f125cbef77dca794859c5b3843719e",
    needs = ["cairo", "gdk-pixbuf2", "libevdev", "libinput", "json-c", "pixman", "libudev", "wayland", "libxcb", "libxkbcommon", "pango", "pcre2", "gnu-free-fonts", "xcb-util-wm", "glslang", "lcms2", "libdisplay-info", "libdrm", "libglvnd", "libliftoff", "mesa", "seatd", "systemd-libs", "vulkan-icd-loader", "xcb-util-errors", "xcb-util-renderutil"],
    description = "Tiling Wayland compositor and replacement for the i3 window manager")
chaotic("sway-launcher-desktop", "1.7.0-1.1", "c6134abb27bbfcefc5dce2ee9532e08ea2a2624e76a44519dc059cb615881d11", arch = "any",
    needs = ["fzf"],
    description = "TUI Application launcher with Desktop Entry support.")
chaotic("sway-scroll", "1.12.22-1", "64a84a57597dc7c6b93fe7ea079e0b549a91ee80e12db6601a003b3008920ff0",
    needs = ["cairo", "gdk-pixbuf2", "json-c", "libdrm", "libevdev", "libinput", "libxcb", "libxkbcommon", "pango", "pcre2", "pixman", "wayland", "xcb-util-wm", "lua", "glibc", "readline", "libliftoff", "libglvnd", "lcms2", "systemd-libs", "mesa", "xcb-util-errors", "xcb-util-renderutil", "seatd", "glslang", "vulkan-icd-loader", "libdisplay-info"],
    description = "Fork of the sway Wayland compositor with a scrolling layout like PaperWM or niri")
chaotic("swaybg-git", "1.2.2.r0.ga59ea3d-1", "e3d1e662e3bdcc294da10d11bd0aefadeaee4b14102a1a5324a2fc0434cfaaa2",
    needs = ["cairo", "gdk-pixbuf2", "glib2", "glibc", "wayland"],
    description = "Wallpaper tool for Wayland compositors (git development version)")
chaotic("swayfx", "0.6.1-2", "a890c1055f65bc681acb6c633fcff9ebc9c36e42a313b19728cfe0fc81841628",
    needs = ["cairo", "gdk-pixbuf2", "libevdev", "libinput", "json-c", "libudev", "wayland", "libxcb", "libxkbcommon", "pango", "pcre2", "gnu-free-fonts", "wlroots0.20"],
    description = "SwayFX: Sway, but with eye candy!")
chaotic("swayhide", "0.2.1-1.2", "7a5217adcb9cfba2cac0e62c36cc8ac97e31e5aa224e47e88a9254bed77a12be",
    needs = ["sway"],
    description = "Window swallower for sway")
chaotic("swayidle-git", "1.9.1.r0.g160ce90-1", "d820399d73545941e5df1d6f77fd4c9816938dfdde99e8acb08c2ce140cc6d0f",
    needs = ["wayland", "systemd-libs", "glibc"],
    description = "Idle management daemon for Wayland (git development version)")
chaotic("swaylock-effects", "1.7.0.0-4.4", "0adc55261afbbbb4b6d1e4c149636cb860da1d1fb90257c793bf4060af7922dc",
    needs = ["libxkbcommon", "cairo", "gdk-pixbuf2", "pam"],
    description = "A fancier screen locker for Wayland.")
chaotic("swaylock-fprintd-git", "r336.536d9df-1", "2c5b675aa380a14dc862ace9fdb2bd1fbccf289082660f15dd8104d0fa5aa2ae",
    needs = ["cairo", "dbus", "fprintd", "gdk-pixbuf2", "libxkbcommon", "pam", "wayland"],
    description = "Screen locker for Wayland with integrated fingerprint support via fprintd")
chaotic("swaylock-git", "1.8.6.r3.g701a352-1", "0b1aff1e87e08e008c0cd5a3fe87acfe8eea0b44e3d5330ff6bd1c2f0015250d",
    needs = ["cairo", "gdk-pixbuf2", "glib2", "glibc", "pam", "wayland", "libxkbcommon"],
    description = "Screen locker for Wayland (git development version)")
chaotic("swayosd-git", "0.3.2.r0.g42f4a31-1", "4739fdc894df865377395d399bc1cbd509369c973d4cd180f50655badf832671",
    needs = ["gtk4", "gtk4-layer-shell", "pulse-native-provider", "libinput"],
    description = "A GTK based on screen display for keyboard shortcuts like caps-lock and volume")
chaotic("swayr", "0.28.2-1", "452fe3f42dbf5230cce5757493917ac01a34f3924b9939af0d94a34d4a06b73b",
    description = "Swayr is a window switcher (and more) for sway")
chaotic("swaystatus-git", "0.18.2.r0.4662375-1", "12259a8438fb20978db52ae04fab8fd15a1601efda034637f3e246993e9d7295", arch = "any",
    needs = ["python"],
    description = "Generate a status line for swaybar")
chaotic("swc-git", "r710.e4ce167-1", "3883e783c471def4b96abc1f9cdaca6f4ac788750bea212841cf91f7911ae11d",
    needs = ["wld-git", "wayland-protocols", "wayland", "pixman", "libdrm", "libinput", "libxcb", "libxkbcommon", "xcb-util-wm", "systemd-libs", "glibc"],
    description = "A library for making a simple Wayland compositor")
chaotic("sweet-cursors-git", "r445.1d92ac7-1", "dd86d80e76a6884f261401bc5d3df9f393e57195190f42be3db7d8bbbd82f6ab", arch = "any",
    description = "Sweet cursors KDE theme")
chaotic("sweet-folders-git", "r37.23a572f-1", "97a86a687c3e94dc59d96225c7bd929bca64e98bfd5e609bdd5a151c012eee9f", arch = "any",
    description = "Folder icons from the Sweet GTK Theme for Linux desktop environments")
chaotic("sweet-folders-icons-git", "r29.40a5d36-1", "4fb580919b8b940005bf209d9fa3c2da9da9a00d944580e22b46a817e14dca59", arch = "any",
    description = "Folder icons from the Sweet GTK Theme for Linux desktop environments")
chaotic("sweet-gtk-theme", "6.0-1", "c3eeed1dc6613acfbe845404ad2d43b5b58aeb96cc12ff1f03bf97480b579ac9", arch = "any",
    description = "Light and dark colorful Gtk3.20+ theme")
chaotic("sweet-gtk-theme-dark", "6.0-1", "b771a385135a537f6f30c93d409a0dde918f0e0044ab2cf5e286ad687f7a56e4", arch = "any",
    description = "Light and dark colorful Gtk3.20+ theme")
chaotic("sweet-gtk-theme-git", "r822.78cf722-1", "8f6dc60b88245a5e0ea0e6e7b268c39bdb0803020bd0c6d73ca5d4dd9ccab812", arch = "any",
    description = "A dark, colorful theme for GTK 3, GTK 4 and GNOME Shell")
chaotic("sweet-kde-theme-git", "r50.0feee61-1", "6918104f911d3a4ecb66dfc01dea29a4aeca43c52a77bd29334361570e36d75a", arch = "any",
    needs = ["candy-icons-git"],
    description = "Sweet KDE Plasma theme")
chaotic("sweet-konsole-git", "r50.0feee61-1", "b27fd0b913f0a3f58d27d84708965d0d16cb78b7cacd4fd7482cd5cf0abe1f54", arch = "any",
    needs = ["konsole"],
    description = "Sweet KDE color scheme for Konsole")
chaotic("sweet-kvantum-git", "r4.35261d4-1", "0bf40ca9003554b7f2f530346cb97b3b02c2d2ce9ea97cf2b557c806d0f42e90", arch = "any",
    needs = ["kvantum"],
    description = "Sweet Kvantum theme for Qt applications")
chaotic("swift-bin", "6.4.4-1", "670c0975f86dc273e379f7f891427ec8ab02b761127238e9fc17c6577ba70a5b",
    needs = ["util-linux-libs", "libxml2-legacy", "ncurses"],
    description = "Binary builds of the Swift programming language")
chaotic("sxwm", "1.8-1", "c16179588ebcad3a3512c1f87aee8009b89d0d00dc5c9610eeb7a7ce31a9460c",
    needs = ["libx11", "libxinerama", "libxcursor"],
    description = "Tiling window managers don't have to be difficult")
chaotic("symbiyosys-git", "r858.b21f778-1", "993d8db9b98bb0e82a141f38f625869dda2a0ba291eb9e2ff52489671f78153c", arch = "any",
    needs = ["python", "python-click", "yosys"],
    description = "A front-end driver program for Yosys-based formal hardware verification flows")
chaotic("symfpu-cvc5", "r20230627.e6ac3af-3", "b117d2499532efde7fd3595f1eb9a623e2c13a6c61fe0b02d94856817e5a8976",
    description = "A fork of SymFPU, a (concrete or symbolic) implementation of IEEE-754 / SMT-LIB flating-point for cvc5")
chaotic("syncthing-gtk", "0.10.0-1", "cb21358e13ff71846222afeec6b8f97a89d3d677701ab2eb91a51c2c14ec07c3", arch = "any",
    needs = ["syncthing", "gtk3", "libnotify", "python-bcrypt", "python-cairo", "python-dateutil", "python-gobject", "psmisc"],
    description = "GTK3 based GUI and notification area icon for Syncthing.")
chaotic("synology-drive", "4.2.1_20062-1", "f08320af2335a9f6afbe6ad14356d6a073e52a043b32881e4d65277912e40880",
    needs = ["glib2", "glibc", "qt5-base", "qt5-wayland", "curl", "libarchive", "libxkbcommon", "libice", "libsm", "hicolor-icon-theme"],
    description = "Desktop utility of the DSM add-on package, Synology Drive Server")
chaotic("sysbox-ce", "0.7.2-2", "f5d2d89b17e85341b26b51777023d7d8185ebe73efcb80dcb309b4b62726937e",
    needs = ["rsync", "fuse3"],
    description = "Container runtime with VM-like isolation (run Systemd, Docker, K8s in containers)")
chaotic("sysd-manager", "2.28.2-1", "b9cb8d6866e25ac02efe8585742c67aa240439f60504855696ae3d71b5236074",
    needs = ["glib2", "gtk4", "libadwaita", "systemd-libs", "gtksourceview5", "gettext"],
    description = "A systemd GUI to manage service, timer, socket and other units.")
chaotic("sysd-manager-git", "2.28.1.r1.g96a7993-1", "4c51f42d391e4157a5175e0b7a535d6f6df67b711277eaf1a8f9c6002d2e05bf",
    needs = ["gtk4", "gtksourceview5", "libadwaita", "systemd-libs", "glib2", "pango"],
    description = "A systemd GUI to manage service, timer, socket and other units")
chaotic("system-monitoring-center", "3.5.0-1", "9d2b72859846587cd7abfda4301bc75e8f02fcb0f61cb67a76cde4de409ab17a", arch = "any",
    needs = ["dmidecode", "gtk4", "hwdata", "iproute2", "libadwaita", "polkit", "procps-ng", "python-cairo", "python-gobject", "python-pillow", "python-sv-ttk", "util-linux"],
    description = "Multi-featured system monitor")
chaotic("system76-power", "1.2.8-1", "dbd2defc478e66a3d1f13730a3523fef4f6e284678bfe1a6b34ddb8b7522a963",
    needs = ["dbus", "libusb", "polkit"],
    description = "System76 Power Management")
chaotic("sysz", "1.4.3-1", "9f42d1ec8fa456f23f5cc6791999bc67861da7b2ed7ca35934884a56901ea906", arch = "any",
    needs = ["bash", "fzf"],
    description = "fzf terminal UI for systemctl")
chaotic("tabby-bin", "1.0.238-1", "1fee6805f4cd6407c7bc7497165a113e7d3fdffa2bdc94d09a25eb24f763a820",
    needs = ["bash", "nodejs", "python", "dbus", "pango", "alsa-lib", "nss", "nspr", "systemd-libs", "libxext", "expat", "libxcomposite", "libxrandr", "libxfixes", "libxdamage", "libsecret", "cairo", "gtk3", "fontconfig", "glib2", "libxcb", "libcups"],
    description = "Tabby (formerly Terminus) is a highly configurable terminal emulator, SSH and serial client for Windows, macOS and Linux")
chaotic("tagutil", "3.1-2.2", "a1a663a6daf14fb0e7eeec750205104d1cdabf6b016f4cfdac907992d75926bb",
    needs = ["libyaml", "taglib", "flac", "libvorbis", "jansson"],
    description = "scriptable music files tags tool and editor")
chaotic("targetcli-fb", "3.0.2-1", "641f88d84921c5c317d28e1ad6c33a82f5525f79ddb59b76487bdfd56b104c30", arch = "any",
    needs = ["python", "python-rtslib-fb", "python-configshell-fb", "python-gobject"],
    description = "free branch of the targetcli LIO administration shell (iSCSI + Co)")
chaotic("tartube", "2.5.253-1", "0991414e21370df8ba8a96757f4a7a2929c3b97c31b60c456f129afa992490bd", arch = "any",
    needs = ["gdk-pixbuf2", "glib2", "gtk3", "libnotify", "pango", "python", "python-gobject", "python-requests", "yt-dlp"],
    description = "A GUI front-end for youtube-dl, yt-dlp and other compatible video downloaders")
chaotic("tautulli", "2.19.2-1", "b291169ae0a109084adcba8b6d54a70e5b6e7cf71b4b0f46b54a46023eb403bc", arch = "any",
    description = "A Python based monitoring and tracking tool for Plex Media Server.")
chaotic("tblock", "2.7.5-1.1", "540512ce74cd5300c93b9f7cd39af932cc291445b64a254694b32948dc949ef2", arch = "any",
    needs = ["python-urllib3", "python-requests", "python-colorama"],
    description = "An anti-capitalist ad-blocker that uses the hosts file")
chaotic("tblock-gui", "1.3.6-1.1", "1da399feb633794e45ee40c169897496b48f993ae0a3c6a784592e7fae169a8f", arch = "any",
    needs = ["gtk3", "glib2", "python-gobject", "hicolor-icon-theme", "coreutils", "tblock", "polkit"],
    description = "Official graphical user interface for the TBlock content blocker")
chaotic("tclkit", "8.6.14-1.2", "18603541584202c22d3ba79fe5fdcff46c6fdced9d0e5b72171ff218faed096f",
    description = "single-file executable that provides a complete Tcl and Tk runtime")
chaotic("tcllib", "2.0-1", "cb90bb520d9e1fa571e52c0a5cba085014cd964450c16a242cf3e3416def94ed", arch = "any",
    needs = ["bash", "tcl"],
    description = "Set of pure-Tcl extensions")
chaotic("tdrop", "0.5.0-1.1", "29ff56b789e27754fc70baf8dc4c64816e42994322e2c36f9caef55407832fd3", arch = "any",
    needs = ["coreutils", "gawk", "grep", "procps-ng", "xdotool", "xorg-xprop", "xorg-xwininfo"],
    description = "Glorified WM-independent dropdown creator")
chaotic("tealdeer-git", "1.9.1.r7.g05ffe10-1", "3c6ecdc8f3e4cf39f2f5e6324eabf6d9b961aacc48cf2436ee2361a14470f1fc",
    needs = ["openssl", "gcc-libs"],
    description = "A fast tldr client in Rust.")
chaotic("teams-for-linux", "2.35.0-1", "8cdbc635215f5be22bf7bc79c0f1dafbcdaffb0ac78efa02c23bd2b62ece35d5",
    needs = ["gtk3", "libxss", "nss"],
    description = "Unofficial Microsoft Teams client for Linux using Electron.")
chaotic("tela-icon-theme", "2026.07.07-1", "8111f1f9e486b2e8ff92da558541b7d35b02241d40961ba4cc7fa220cf2a1c5c", arch = "any",
    needs = ["gtk-update-icon-cache", "hicolor-icon-theme"],
    description = "A flat colorful design icon theme.")
chaotic("telegraf", "1.41.0-1", "36c39e2a92f2ee6b9ff0ba73917f833b5f89d65bf507c79e4871c5b09532c25c",
    needs = ["glibc"],
    description = "Plugin-driven server agent for reporting metrics into InfluxDB")
chaotic("telegraph", "0.1.8-2.1", "f3ffbb81136c5b58a547213bfa11fb80fcff0d3e798973fad5d39b0c8f1d8494",
    needs = ["libadwaita"],
    description = "Write and decode morse")
chaotic("terasology", "1:5.4.0alpha24-1.1", "462d73958a1303ab0c55d805d9315474ee0a91a8b6695cc244300f765b7c982f",
    needs = ["zlib", "jdk-openjdk"],
    description = "Yet another high resolution game with blocks like Minecraft!")
chaotic("termcolor", "2.1.0-1.1", "f5520b9a8acb56000cdafe311dda7451e23b476e3d956e0a24e787b9713b5bf0",
    description = "A header-only C++ library for printing colored messages to the terminal")
chaotic("termv-git", "1.4.r13.g2b97d3e-1", "41b76c5311bf71ee8db254838c4f034ac9ea4e84cc03e2d2ef01f8d7b380f1b6", arch = "any",
    needs = ["bash", "curl", "fzf", "gawk", "jq", "mpv", "xdo"],
    description = "A terminal iptv player written in bash")
chaotic("texmacs", "2.1.5-2", "02d8c164b63ca922831882cfc61dabe643c2579c994a98e67dd6413b2b3606c0",
    needs = ["freetype2", "guile1.8", "perl", "python", "qt6-base", "qt6-5compat", "qt6-svg", "texlive-basic", "hicolor-icon-theme", "python-lxml", "python-sympy"],
    description = "Free scientific text editor, inspired by TeX and GNU Emacs")
chaotic("texpresso-git", "r471.e8df770-1.6", "19f25b3f41383a9a2065bc22d9aa5f97ec3d2ff1d2377f9dca4032fa27e53ec0",
    needs = ["fontconfig", "freetype2", "gcc-libs", "glibc", "graphite", "gumbo-parser", "harfbuzz", "icu", "jbig2dec", "libjpeg-turbo", "libmupdf", "libpng", "openjpeg2", "openssl", "sdl2-compat", "zlib"],
    description = "Live rendering and error reporting for LaTeX")
chaotic("text-engine", "0.1.1-4.10", "1809bc52f4a3cbae7bb0a6be6bc24cc305639894df13e1ac473834885fa20547",
    needs = ["glib2", "glibc", "gtk4", "json-glib", "libadwaita", "libxml2", "pango"],
    description = "A lightweight rich-text framework for GTK")
chaotic("theclicker", "0.4.0-1", "1e4d7a2ea7cbb03c1007bce95d347883fa5ebf0deaf7c5049774ece322ea9f4e",
    needs = ["glibc", "gcc-libs"],
    description = "Autoclicker coded in Rust for Wayland and X11")
chaotic("themix-export-spotify-git", "1.2.9.r5.g4484e29-1", "a17052ccd6318afebddd06e285b3253821fa97674c832abb92ef7736e613fad8",
    needs = ["grep", "bc", "unzip", "zip", "polkit"],
    description = "Export plugin for Themix GUI designer to apply color palettes to Spotify desktop player")
chaotic("themix-full-git", "1.15.1-1", "373c875122fce8b085ae52f48763ce7b250c08fa8501b3a7601cc21821bc575c",
    needs = ["themix-gui-git", "themix-import-images-git", "themix-export-spotify-git", "themix-plugin-base16-git", "themix-theme-oomox-git", "themix-icons-archdroid-git", "themix-icons-gnome-colors-git", "themix-icons-numix-git", "themix-icons-papirus-git", "themix-icons-suru-plus-git", "themix-icons-suru-plus-aspromauros-git"],
    description = "Themix: GUI for generating different color variations of Oomox theme (GTK2 + HiDPI hack, GTK3, Cinnamon, GNOME, MATE, Openbox, Xfwm), icons (ArchDroid, Gnome-Colors, Numix, Papirus, Suru++), Base16 plugin (Alacritty, Emacs, GTK4, KDE, VIM and MANY more)")
chaotic("themix-gui-git", "1.15.1.r320.ge733949a-1", "a539685231ca1d7a6d6fea1903e3f1ddbde23d36cbbda8aaa011942c1f3e9ae8",
    needs = ["gtk3", "python-gobject", "python-cairo"],
    description = "Plugin-based theme designer GUI for environments (like GTK2, GTK3, Cinnamon, GNOME, MATE, Openbox, Xfwm), icons and terminal palettes.")
chaotic("themix-icons-archdroid-git", "1.0.3.r0.gb90779de4-1.1", "52ec92b27adebc8d1a58a075c8f100851f23a68454a6454ca9384d74cf778189",
    needs = ["sed", "findutils"],
    description = "Archdroid icons plugin for Themix GUI designer")
chaotic("themix-icons-gnome-colors-git", "5.5.6.r0.gd2cb7eb-2.5", "f76085b5f454ea114e781b3246987feb360f586d9b16dcf8023b79d9985f899e",
    needs = ["librsvg", "sed", "findutils", "grep", "bc", "imagemagick"],
    description = "Gnome-Colors icons plugin for Themix GUI designer")
chaotic("themix-icons-numix-git", "25.12.15.r1.gc876b6332.23.11.11.r2.gc0cdc42a6-1", "dcc345dbca5ca534f2946532112264f59a40f60a34402394d5a853259376fa36",
    needs = ["sed", "findutils", "bc"],
    description = "Numix icons plugin for Themix GUI designer")
chaotic("themix-icons-papirus-git", "20260801.r2.gbf539287ef-1", "3a0db439f0fbe22dab653e5ab35dfa5045a16023d0b102e4ce9a8528f93ff1e0",
    needs = ["sed", "findutils"],
    description = "Papirus icons plugin for Themix GUI designer")
chaotic("themix-icons-suru-plus-aspromauros-git", "3.0.r0.gc92fa86d-1", "a5fe3858abe23775f6da049f0548b7a1ff58229641cbbd2785ee8b1ee6906ce8",
    needs = ["sed", "findutils"],
    description = "Suru++ Aspromauros icons plugin for Themix GUI designer")
chaotic("themix-icons-suru-plus-git", "30.0.r2.g09336add7-1", "929f1a5f020e10e491df5c58516a97628824966d8731bbcd053261a6ca0f111e",
    needs = ["sed", "findutils"],
    description = "Suru++ icons plugin for Themix GUI designer")
chaotic("themix-import-images-git", "1.15.1.r320.ge733949a-1", "ed5cdde753e29b6c4d4007fd11495d760fa274e51d50f09f42d20d6d9fd131f0",
    needs = ["themix-gui-git", "python-pillow"],
    description = "Import plugin for Themix GUI designer to get color palettes from the images")
chaotic("themix-plugin-base16-git", "1.6.2.r20.ga39104d-1", "5532721e61d7c94b94f1c0580ddda077021f986126f4213edf6a872d0e427095",
    needs = ["themix-gui-git", "python-pystache", "python-yaml"],
    description = "Import and export plugin for Themix GUI designer to use color palettes from Base16 project (Alacritty, Emacs, GTK4, KDE, Qt5ct, Qt6ct, VIM and many more.)")
chaotic("themix-theme-oomox-git", "1.12.8.r15.ga7bcc6d4-1", "82ba42f3c2d0e2fa67c362bb59fb4288296ec589d3978ebcf589b1bc981f6a31",
    needs = ["gtk3", "glib2", "gdk-pixbuf2", "sassc", "librsvg", "sed", "findutils", "grep", "bc"],
    description = "Oomox theme plugin (GTK2, GTK3, Cinnamon, Metacity, Openbox, Unity, Xfwm) for Themix GUI designer. Have a hack for HiDPI in GTK2.")
chaotic("thinkfan", "2.0.0-3.1", "8a3faa2b4a128217f9035d91c587ff196504d74b00eebe66cc3f56b67caca147",
    needs = ["gcc-libs", "glibc", "libatasmart", "lm_sensors", "yaml-cpp"],
    description = "A minimalist fan control program. Supports the sysfs hwmon interface and thinkpad_acpi")
chaotic("thinkfan-ui", "1.0.2-1", "20ea6f48ce1d76b083bba35e940416e8fa493c163fe5d76ca9d42e7a6e7a55c7",
    needs = ["python", "python-pyqt6", "qt6-svg", "lm_sensors"],
    description = "A small gui app for Linux to control the fan speed and monitor temps on a ThinkPad")
chaotic("thonny", "5.0.1-1", "7a7ec2d3bc72296c75fed518b5c3bf666fe890d686fbbb03183f8058dd5bf1b8", arch = "any",
    needs = ["basedpyright", "esptool", "hicolor-icon-theme", "mypy", "python-asttokens", "python-docutils", "python-minny", "python-pip", "python-pylint", "python-pillow", "python-pyserial", "python-send2trash", "python-setuptools", "tk"],
    description = "Python IDE for beginners")
chaotic("thorium-reader", "3.5.1-1", "746c42246963ff0753efc4d20ccb9dd27367bd629b325f21b7f52062ef9cdc31", arch = "any",
    needs = ["electron41"],
    description = "Cross-platform desktop reading app based on the Readium Desktop toolkit")
chaotic("thorium-reader-git", "3.5.1.r395.ge87f369-1", "80450f4ac65786527a8249abb183239e1acede2e75afb57f9dde49f0a674d9b9", arch = "any",
    needs = ["electron44"],
    description = "Cross-platform desktop reading app based on the Readium Desktop toolkit.")
chaotic("threema-web", "2.6.5-1", "17808b1a5c7eab3285b4b0e91db4191843cbee4bba3832c7d41f6687631533d1", arch = "any",
    needs = ["python"],
    description = "The Threema Web client, packaged to run locally on port 4242")
chaotic("throne", "1.4.7-1", "cbf5003c967f75e1baa12d02e417c6372f1214f8bb95cbcbd575b8774bc28030",
    needs = ["glibc", "qt6-base"],
    description = "Cross-platform GUI proxy utility (Empowered by sing-box)")
chaotic("thunarx-python", "1:0.5.2-2.8", "9aad1faa41a1b857e32bfdf29013085b67032d9140de3f28d0894eebc5bd5239",
    needs = ["thunar", "python-gobject"],
    description = "Thunarx Python Bindings")
chaotic("thunderbird-beta", "160.0b5-1", "d12176452d5f043c113e11092c9c295b71971518bd27187ef24f78c75b7f32ff",
    needs = ["dbus", "ffmpeg", "gtk3", "libxss", "libxt", "mailcap", "gnu-free-fonts", "icu", "libffi", "libjpeg-turbo", "libpipewire", "pixman", "libvpx", "libwebp", "zlib", "nspr", "nss"],
    description = "Standalone mail and news reader from mozilla.org")
chaotic("thunderbird-beta-i18n-af", "163.0b4-1", "fa782a8d25ccda038946c6f98f3e18fbd00cc307bb5c390a0423d07095ddab9f", arch = "any",
    needs = ["thunderbird"],
    description = "Afrikaans language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-ar", "163.0b4-1", "3dd14a46799c06df1d4e847fb2d0c07fb3069815dae32a12d150ea94066e9374", arch = "any",
    needs = ["thunderbird"],
    description = "Arabic language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-ast", "163.0b4-1", "a4b4f45f0cde1c64dc2974a1c34992615f2e83176608ee5b12d09307d5a4360a", arch = "any",
    needs = ["thunderbird"],
    description = "Asturian language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-be", "163.0b4-1", "a15e8afd6f7c950e23fec1394b46a5dd8c1afeaa4cd4cf2431bb9b3805b58cbf", arch = "any",
    needs = ["thunderbird"],
    description = "Belarusian language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-bg", "163.0b4-1", "f864ac1f73a626f3a134247fb7d7e5e84a767bb7f6228fa912c128b7f65c85ed", arch = "any",
    needs = ["thunderbird"],
    description = "Bulgarian language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-br", "163.0b4-1", "b383d223430f9582b9eb5dabda1a836db1429eb328b1575bc2094cd971a03e17", arch = "any",
    needs = ["thunderbird"],
    description = "Breton language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-ca", "163.0b4-1", "9e43d1511f12b3a19668d6c88dd8438c3b4d52afc6e84694f666c805de09e201", arch = "any",
    needs = ["thunderbird"],
    description = "Catalan language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-cak", "163.0b4-1", "1abdd93c1a52453577ece3b551014a6716169ea30e11dc33f3d151c859ee28ae", arch = "any",
    needs = ["thunderbird"],
    description = "Kaqchikel language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-cs", "163.0b4-1", "c96a8a472049603f27a2889de7a0d669b815b71290d289ad2416277ba166c6a6", arch = "any",
    needs = ["thunderbird"],
    description = "Czech language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-cy", "163.0b4-1", "6c5765e8dc183216b92e714da4ed3fe352cdbcc30ad83c299477a1f3a367c1e3", arch = "any",
    needs = ["thunderbird"],
    description = "Welsh language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-da", "163.0b4-1", "80e0def5206d3a39e164685fb5cea248118ae1660849400129b57e9880262983", arch = "any",
    needs = ["thunderbird"],
    description = "Danish language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-de", "163.0b4-1", "9b6e443fe5338fd4921a0c6c5d1f371d0cd94e0533a61f1dbfd53f7667966b5f", arch = "any",
    needs = ["thunderbird"],
    description = "German language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-dsb", "163.0b4-1", "ba9679a00b3959e9d878240f6b821a0bc6282276818ff891c5201584ceff433c", arch = "any",
    needs = ["thunderbird"],
    description = "Sorbian, Lower language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-el", "163.0b4-1", "cf03aa45fe92fd13134cc0eb334adebe447631af370c43cac0cbfeb257296f51", arch = "any",
    needs = ["thunderbird"],
    description = "Greek language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-en-ca", "163.0b4-1", "cd1f4df4815922decd36170a16b5a1dc4259167503c32f27ae8c46373260cc76", arch = "any",
    needs = ["thunderbird"],
    description = "English (Canada) language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-en-gb", "163.0b4-1", "e344cf2ef4bf69589b62a76806a99c7b3ae118c32be535d69a20f9b3a988c330", arch = "any",
    needs = ["thunderbird"],
    description = "English (Great Britain) language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-en-us", "163.0b4-1", "2b14b00ee2db9b25ab2dc0975b1d28f1443f4eb587db646f1c8d47fcc338fbb2", arch = "any",
    needs = ["thunderbird"],
    description = "English language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-es-ar", "163.0b4-1", "fa9cf7cb1e8cad2ecd37aee8d0ac4b45ef8b1197c9421243282d1e3dbb699468", arch = "any",
    needs = ["thunderbird"],
    description = "Spanish (Argentina) language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-es-es", "163.0b4-1", "1056a5f089adfef0848980d9c3920636c53223c7d0dd25be184baf35a77cf432", arch = "any",
    needs = ["thunderbird"],
    description = "Spanish (Spain) language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-es-mx", "163.0b4-1", "23d538c3db89a3395127dab380e7b6bcbd3017de68b18403ccd4530bbc672cda", arch = "any",
    needs = ["thunderbird"],
    description = "Spanish (Mexico) language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-et", "163.0b4-1", "f3a9545012cba949f5db0eeb1c35aead2182aa8a5384b16365dbdb7dc753b53a", arch = "any",
    needs = ["thunderbird"],
    description = "Estonian language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-eu", "163.0b4-1", "5bbdc1617ecf750fc03a83c2f87e4b18e66444f041706f44502506702ee9a880", arch = "any",
    needs = ["thunderbird"],
    description = "Basque language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-fi", "163.0b4-1", "075f8e666592bed026da3315aa99a7d76ee61c363bd70e01434fdc7ca7d576c0", arch = "any",
    needs = ["thunderbird"],
    description = "Finnish language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-fr", "163.0b4-1", "a828e87916fbedc08563c698a85386b870c1b816b1ff1ab1e21d66efc1a2bbba", arch = "any",
    needs = ["thunderbird"],
    description = "French language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-fy-nl", "163.0b4-1", "8a989bea46354c0512cca65af8130c538af99003eb816173b882aef89b906c75", arch = "any",
    needs = ["thunderbird"],
    description = "Frisian language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-ga-ie", "163.0b4-1", "8e523a90c569b9eaefe86c7cbdaea12a3d9fcb710a84b4ec632487479462adf3", arch = "any",
    needs = ["thunderbird"],
    description = "Irish language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-gd", "163.0b4-1", "937868a9f1c1bc874dfb4ead3771015cb310f95595e8140b7056cb6a849444b8", arch = "any",
    needs = ["thunderbird"],
    description = "Gaelic, Scottish language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-gl", "163.0b4-1", "e13f5be9cd4e4277a3b67b988d93a0ea73c2b232d578409540c851631bc95887", arch = "any",
    needs = ["thunderbird"],
    description = "Galician language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-he", "163.0b4-1", "99025ead3f0c60d7c0b6ba2beebba96c9b5df8665eea07af68b2f1ab93f6ab38", arch = "any",
    needs = ["thunderbird"],
    description = "Hebrew language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-hr", "163.0b4-1", "6cc25255b7eebbbad70d726e9b1b8d0ae207a9670cbe1c02900a27b0cedb32ee", arch = "any",
    needs = ["thunderbird"],
    description = "Croatian language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-hsb", "163.0b4-1", "97cb49ce27c2a0a37a544bb8b364b0d9e5fd2849e61e3f037f9531dbee925ab6", arch = "any",
    needs = ["thunderbird"],
    description = "Sorbian, Upper language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-hu", "163.0b4-1", "ed76123345eb8ee30408092edaa4c31322a9f08278ca555ac3ced914301d993b", arch = "any",
    needs = ["thunderbird"],
    description = "Hungarian language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-hy-am", "163.0b4-1", "6f4c759389aa0d755b26bfed9744e665f1da32a13968f89d5b565eeb6c33f638", arch = "any",
    needs = ["thunderbird"],
    description = "Armenian language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-id", "163.0b4-1", "da5e27886ab1374d4cf85ef35cdaf036a330375d1ba34477bf00b2b67d86fbf1", arch = "any",
    needs = ["thunderbird"],
    description = "Indonesian language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-is", "163.0b4-1", "c89d701c7e607a0cd20928d74b2da8855d76a5eb35a371d83551ac38ece061d2", arch = "any",
    needs = ["thunderbird"],
    description = "Icelandic language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-it", "163.0b4-1", "ac8f7eb0c5b7b4294583d579313f0cbaf186c337dd1633f777e501f899ebb106", arch = "any",
    needs = ["thunderbird"],
    description = "Italian language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-ja", "163.0b4-1", "b6feac9444ba1d9bd87c2015c4e787d402954ec0c05ecd01ebd24089cd11c5a4", arch = "any",
    needs = ["thunderbird"],
    description = "Japanese language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-ka", "163.0b4-1", "ba5cfcb7829e3ee2b0e493d1819b7e8b25af08a8aea046ec786885759ffdbacf", arch = "any",
    needs = ["thunderbird"],
    description = "Georgian language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-kab", "163.0b4-1", "a73789a17fc823cf08d98c1d1e942e64819d623b6d7b99afb91cb69220339d02", arch = "any",
    needs = ["thunderbird"],
    description = "Kabyle language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-kk", "163.0b4-1", "1c2c42eae0e3a86aa288aac2401ae2c8768bed9c7175f7744d5d35f270e0af63", arch = "any",
    needs = ["thunderbird"],
    description = "Kazakh language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-ko", "163.0b4-1", "8a012392b7a492d481db4cb2020dbcbd7607413def76adfc6af1ab0451de89e7", arch = "any",
    needs = ["thunderbird"],
    description = "Korean language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-lt", "163.0b4-1", "b06ef22fa3752aa439dde1536469194b98f8dd5b01c9be0f05e53b7d528cb13f", arch = "any",
    needs = ["thunderbird"],
    description = "Lithuanian language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-lv", "163.0b4-1", "541d7f56d140e46c71162348be313dab3c64b86b32332a3c76e02360086d820a", arch = "any",
    needs = ["thunderbird"],
    description = "Latvian language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-ms", "163.0b4-1", "f772a054a62edbfdea045815359734611234998c5db7dd9961344b78eddfd222", arch = "any",
    needs = ["thunderbird"],
    description = "Malay language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-nb-no", "163.0b4-1", "f25db147d56f69836b1e93132135a1ce9c50fa805655db839840baf984cba620", arch = "any",
    needs = ["thunderbird"],
    description = "Norwegian Bokmål language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-nl", "163.0b4-1", "16ae9be48ead9236df668f05fbfdaa5457f6f11239a551ea3363cd11247af25a", arch = "any",
    needs = ["thunderbird"],
    description = "Dutch language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-nn-no", "163.0b4-1", "cb6dec13d361acb95970e429c85e97de34537312d8d372e8a34cd1b8a483b095", arch = "any",
    needs = ["thunderbird"],
    description = "Norwegian Nynorsk language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-pa-in", "163.0b4-1", "179b356e9cba8e9cf149ab76e41618d4a10942d35e9ab167c6f082025fd154cc", arch = "any",
    needs = ["thunderbird"],
    description = "Punjabi language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-pl", "163.0b4-1", "39e1a8a4fda934c2e7ed2e0d6312061fb70d6f3e165d8b40ca533acb00d84136", arch = "any",
    needs = ["thunderbird"],
    description = "Polish language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-pt-br", "163.0b4-1", "af99b475a93d51845d587cd97191c3bb92aeffc077f7b7a8466c54d75472eca0", arch = "any",
    needs = ["thunderbird"],
    description = "Portuguese (Brazil) language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-pt-pt", "163.0b4-1", "437c9b4fd0e0d0348f68e43e55490b87c5acc2b60cf01f7233eb1b3ac6ef2c6f", arch = "any",
    needs = ["thunderbird"],
    description = "Portuguese (Portugal) language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-rm", "163.0b4-1", "9312c3d673cfc52ed89934bffd149229b6b4429edc31f62586506df5ac5992ff", arch = "any",
    needs = ["thunderbird"],
    description = "Romansh language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-ro", "163.0b4-1", "88759e537f825c4bab912833f699968062cf9ab84bace7a233cadb041e830bac", arch = "any",
    needs = ["thunderbird"],
    description = "Romanian language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-ru", "163.0b4-1", "1d98fc8271743e2f520f4f41e478115eab549b7861ca164193a04154a77ef91b", arch = "any",
    needs = ["thunderbird"],
    description = "Russian language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-sk", "163.0b4-1", "703964f75ba93ba3cc1baa59231a6da8d26e79370e9873c9aea28f01ef6259b3", arch = "any",
    needs = ["thunderbird"],
    description = "Slovak language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-sl", "163.0b4-1", "03572f0c756bbe812181f2ac2ca611406675282977b72bc2ed7fd9fc377e697d", arch = "any",
    needs = ["thunderbird"],
    description = "Slovenian language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-sq", "163.0b4-1", "dbdb05aab44aa23e7ac8f00e8000c7fe5fe241b50494d4156bce6a4b2f2f85e5", arch = "any",
    needs = ["thunderbird"],
    description = "Albanian language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-sr", "163.0b4-1", "e7d245a4b7c4ddc02da6bb4915be9c5e838548e30498ffe6bb9933b0d9c8ca54", arch = "any",
    needs = ["thunderbird"],
    description = "Serbian language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-sv-se", "163.0b4-1", "963de64872d5c9e9a96fd194f242121560f27246926662fc9bdffa9dca3ecbcb", arch = "any",
    needs = ["thunderbird"],
    description = "Swedish language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-th", "163.0b4-1", "b4175265bdf75018f268b5100051b7a3370c190ec08da2769c481be3d158d08d", arch = "any",
    needs = ["thunderbird"],
    description = "Thai language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-tr", "163.0b4-1", "28e7486aed37f76b982428fa7c2007af6d275bcc51ec47a9c80350b15686e260", arch = "any",
    needs = ["thunderbird"],
    description = "Turkish language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-uk", "163.0b4-1", "c35a7886dfceb6803f44b638a53c2772946abe5391d5ee08152dfb5a87e0deff", arch = "any",
    needs = ["thunderbird"],
    description = "Ukrainian language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-uz", "163.0b4-1", "8a77c6361f37581e97707480da362615243a17b336a2055d6d6e4fa1b748146f", arch = "any",
    needs = ["thunderbird"],
    description = "Uzbek language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-vi", "163.0b4-1", "38e671f649e1cb73e6709f6c71b8f9a3e44413728c3722207ef66af7978adfd3", arch = "any",
    needs = ["thunderbird"],
    description = "Vietnamese language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-zh-cn", "163.0b4-1", "e2254c50a3e6f849074b8cf97dfaef320cbdab4272293445323a24449eed3bd7", arch = "any",
    needs = ["thunderbird"],
    description = "Chinese (China) language pack for Thunderbird Beta")
chaotic("thunderbird-beta-i18n-zh-tw", "163.0b4-1", "894385d2c096e5a451d3638018ac8efdd35980e0596d4f9fe42a08caca1a52a3", arch = "any",
    needs = ["thunderbird"],
    description = "Chinese (Taiwan) language pack for Thunderbird Beta")
chaotic("tilix-git", "1.9.6.r72.g46b6a7c-3", "cbc50bc22057fd30d0a2caa206323b50af03cfdfdad18bd1ab3dde70a89e522c",
    needs = ["dconf", "gsettings-desktop-schemas", "gtkd", "liblphobos", "libx11", "vte3"],
    description = "A tiling terminal emulator for Linux using GTK+ 3")
chaotic("timelineproject-hg", "2.10.0.r7971-1.1", "64de2700ed59581de06e5af3479cc185b6c0048a1d24c7eeb6f1ddb1cd8f420d", arch = "any",
    needs = ["python-humblewx", "python-wxpython", "python"],
    description = "Aims to create a free, cross-platform application for displaying and navigating events on a timeline.")
chaotic("timeshift-autosnap", "0.10.0-1", "5d255d38782479c0831a12687c8b7a96e41a1c951279e25647d716f95bf65262", arch = "any",
    needs = ["timeshift"],
    description = "Timeshift auto-snapshot script which runs before package upgrade using Pacman hook.")
chaotic("timetrack", "2.2.1-1.2", "72d8cef4be1602b43076898f036e3f2968d8ad6ef5ad0fe5922eff060de3110b", arch = "any",
    needs = ["gtk4", "libadwaita", "python-gobject", "python-timeago"],
    description = "Simple time-tracking app for GNOME")
chaotic("timg", "1.6.3-3", "d6bf0f8a82630fab328e3ba64d5487a732208cfdfd5cfc87a0ae3652e65c8264",
    needs = ["libwebp", "libjpeg-turbo", "libexif", "graphicsmagick", "ffmpeg", "openslide", "libsixel", "libdeflate", "librsvg", "poppler-glib"],
    description = "Terminal Image and Video Viewer")
chaotic("tinyobjloader", "2.0.0rc13-1.2", "5fd437e80fe92bbdddae07b76d8b5dceeb853d744698c48ab6658f8af9532a0a",
    needs = ["gcc-libs"],
    description = "Tiny but powerful single file wavefront obj loader")
chaotic("tio", "3.9-1.1", "aa5a78d73da1de4fc004abd6a6250a3a971f1b898f36f1daf4f529a2db1792c3",
    needs = ["glibc", "lua", "glib2"],
    description = "The simple TTY terminal I/O application")
chaotic("tixati", "3.44-1", "00b186296b45e5c188afecb49d8313f05a078cc0ead9cb577d04941063f6ac43",
    needs = ["gtk3", "hicolor-icon-theme", "dbus-glib", "traceroute"],
    description = "Tixati is a peer-to-peer file sharing program that uses the popular BitTorrent protocol")
chaotic("tk-itk", "4.2.3-1", "fc138ef5c4da1187c7f4ad08fa5e10dc2727ab56e868c1bb30c9e9b75ddd30bd",
    needs = ["tcl", "tk"],
    description = "OOP extension for Tk")
chaotic("tk-itk3", "3.4.2-3.1", "d4b24c09928bb6cb04c5ab81a29aab0e6580aecd88d0e12a8f75e688940ba8e7",
    needs = ["itcl3", "tk"],
    description = "OOP extension for Tk, version 3.4")
chaotic("tkimg", "2.1.2-2", "082577e559c49f640c22ef8cdb79e41c2997b70f6d8a3922809276fc995a8ee7",
    needs = ["zlib", "libjpeg-turbo", "libpng", "libtiff", "tcl", "tk", "tcllib"],
    description = "Provides the handling of several image formats beyond the standard formats in Tk")
chaotic("tlp-git", "1.11.0.b2.r30.7f9127f-1", "8194bdfc97107868f8ec6b23d5c20fb295975f5cae707305719932f8d89cf67b", arch = "any",
    needs = ["bash", "hdparm", "iw", "pciutils", "perl", "util-linux", "usbutils"],
    description = "Optimize laptop battery life")
chaotic("tlp-pd-git", "1.11.0.b2.r30.7f9127f-1", "7cb015a9a2483e9c9bb788dde0620bd4431abd88ce240bcc19618b0f7f3005fb", arch = "any",
    needs = ["glib2", "polkit", "python", "python-gobject", "tlp"],
    description = "Switch power profiles from the desktop")
chaotic("tlp-rdw-git", "1.11.0.b2.r30.7f9127f-1", "890e425931100d896b5c4794cef1632984edff103796ae00929b7dd23fcdb587", arch = "any",
    needs = ["bash", "networkmanager", "tlp"],
    description = "Switch wifi and bluetooth on/off automatically")
chaotic("toilet-fonts", "1.1-2", "5cd2f80db6285e58c7de4407d0a8b5e3f6ec36eb557343cee505c4c25978b494", arch = "any",
    needs = ["toilet"],
    description = "Additional asciiart fonts for toilet")
chaotic("tokyonight-gtk-theme-git", "r96.6c340e05-1", "fc7b5a4a95211d7f380830022a2004b3dd2d3d47b6acadc40f4133d4d60dd28f", arch = "any",
    needs = ["gnome-themes-extra"],
    description = "A GTK theme based on the Tokyo Night colour palette.")
chaotic("tomb-cloak-git", "2.13.r24.g525c5b0-1", "2e648f880a71ed89dc3e065d897526108d7dbec2a5b56d63eacff8d50167fae3", arch = "any",
    needs = ["python"],
    description = "Crypto Undertaker extension for steganography")
chaotic("tomb-git", "2.13.r24.g525c5b0-1", "42278435a9729c561fb01de796f35c4a6289cc12482be2ac35b60b286c90d019", arch = "any",
    needs = ["cryptsetup", "gnupg", "inetutils", "sudo", "zsh", "e2fsprogs"],
    description = "simple tool to manage encrypted storage")
chaotic("tomb-kdf-git", "2.13.r24.g525c5b0-1", "75fb4bb9c66810f59a076c358c16f8f93b41480141228abbcd2c9a220faeb20f",
    needs = ["libgcrypt"],
    description = "Crypto Undertaker extensions to improve password security")
chaotic("tone-bin", "0.2.5-1", "e038a23501a9ddd11202a8bcf8de0b12a35f231fb1c5d65082762f08a1e044ef",
    needs = ["gcc-libs", "zlib"],
    description = "A cross platform utility to dump and modify audio metadata for a wide variety of formats.")
chaotic("topgrade", "18.0.0-1", "5873ae960fcc6aa5d548a78620c13b680f833713b4cbd05c855ae5db15915d21",
    needs = ["libgcc"],
    description = "Upgrade all the things")
chaotic("tor-browser-bin", "16.0.3-1", "53843e3f92461d98c7ef1bc9121d78f0f686433bf72fb09cdf3f422b0c3c572e",
    needs = ["libxt", "startup-notification", "mailcap", "dbus-glib", "alsa-lib", "desktop-file-utils", "hicolor-icon-theme", "libvpx", "icu", "libevent", "nss", "hunspell", "sqlite"],
    description = "Tor Browser Bundle: anonymous browsing using Firefox and Tor")
chaotic("tor-router", "1.5.3-1.2", "3fac88b1688cdb9a2e2aacd5e8b0d6727ff1e34b4241dc7300118ab59564b246", arch = "any",
    needs = ["tor", "systemd-compat"],
    description = "A tool that allow you to make TOR your default gateway and send all internet connections under TOR (as transparent proxy) for increase privacy/anonymity without extra unnecessary code.")
chaotic("torrent-file-editor", "1.0.3-1.3", "933dc568c4df36c83aae91c2f6575c0d82861d41bfe7f854ab4ab86be61bb889",
    needs = ["glibc", "hicolor-icon-theme", "libgcc", "libstdc++", "qt6-base", "qt6-5compat", "qt6-svg"],
    description = "Qt based GUI tool designed to create and edit .torrent files")
chaotic("touche", "2.0.15-1", "2c7037584b6ca909f2b391f82bb05d317e99e06b27515c02459d34c2aa8516e3",
    needs = ["gjs", "libadwaita", "touchegg"],
    description = "The desktop application to configure Touchégg")
chaotic("trackma-git", "0.11.1.r3.gb1f073a-1", "ad85f6ad7d6809b97c3d0ca3eef0f2366e36cb2ca83e53fb2e239668f18c3619", arch = "any",
    needs = ["python", "python-pyinotify"],
    description = "A lightweight and simple program for updating and using lists on several media tracking websites.")
chaotic("tractor", "5.2.0-1", "82a728c3c3935538c4cf2948808c961f096e729f00592f5386a3ab449ef483b8", arch = "any",
    needs = ["python", "python-gobject", "python-fire", "python-pysocks", "python-stem", "glib2", "tor", "dconf"],
    description = "Setup an onion routing proxy")
chaotic("tracy-profiler-git", "0.15.1.r0.g460c346-1", "cc75290932c9338363dbdd03add85069bf6bf3afba353b896636148184afcc9a",
    needs = ["capstone", "dbus", "freetype2", "glfw", "libglvnd", "libxkbcommon", "pugixml", "wayland"],
    description = "Real-time, nanosecond resolution frame profiler")
chaotic("tradingview", "3.5.1-1", "da06558b0b295e919eb094fb797704f08ffb3b68df265f706210412527f92e57",
    needs = ["libsecret", "electron45-bin"],
    description = "Charting platform for traders and investors")
chaotic("transgender", "1.5.7-1", "78c7ca278189f6def11d362b8a67213aaecf539e0b1eb40ff4e4e1906c3e5439",
    needs = ["glibc", "gcc-libs"],
    description = "Minimalistic terminal file explorer")
chaotic("transset-df", "6-9.1", "b9c660ced38faa4f9c44f61e961cce13ff9b56059d805cb51677b6d0f8db47bb",
    needs = ["libxcomposite", "libxdamage", "libxrender"],
    description = "A patched version of X.Org's transset with added functionality.")
chaotic("trayscale", "0.21.0-1", "183f8aabe63095b51b2ac2bf2791f01b04fdc50dfe63292a217a4bb678e5ef89",
    needs = ["gtk4", "libadwaita"],
    description = "An unofficial GUI wrapper for the Tailscale CLI client.")
chaotic("tree-sitter-git", "0.27.3.r364.gdd909459a-1", "fb4a7d71d7bfbb5681fa18b48c625b861e4ad0279d3ed7abb53c83770108b750",
    needs = ["glibc"],
    description = "An incremental parsing system for programming tools")
chaotic("trello-cli", "2.0.0-1", "fe6bd79a11cb5b6e64a2a0ad48434c257f21ea309c7abd2649161036b0f7243b",
    needs = ["nodejs", "npm"],
    description = "Trello CLI tool")
chaotic("trilium-next", "0.108.1-1", "c01ae31b64631d3b79bba3104e344edd911c29ff5f81d7bf1cdaf41be02dacf7",
    needs = ["electron45-bin"],
    description = "A hierarchical note taking application")
chaotic("trilium-next-git", "0.108.1.r1552.gdf60937-1", "27a033e0df912eadadbbe5fa3c2ee714a28cfacd832f486a84c0923f52f99749",
    needs = ["electron45-bin"],
    description = "A hierarchical note taking application")
chaotic("trimage-git", "1.0.6.r16.gad74684-1.7", "b0020b15feaa6738a4c9fc586e7e1e1cc73b07b4d6645102b9543aa705c3b584", arch = "any",
    needs = ["advancecomp", "hicolor-icon-theme", "jpegoptim", "optipng", "pngcrush", "python-pyqt5"],
    description = "Tool for optimizing PNG and JPG files")
chaotic("tropy-bin", "1.17.3-1", "7e49aac3d99973fc2e1b9392c9c9ee861ce04b43aacd148b2b49f18eece84de0",
    needs = ["electron39", "gcc-libs", "glib2", "glibc", "hicolor-icon-theme", "libvips", "bash", "xdg-utils"],
    description = "Explore your research photos")
chaotic("trousers", "0.3.15-4.4", "728d2ad46320b1e8caca40f59adf7d09e4ad8dd30c915020de5339b18620dcf3",
    needs = ["openssl"],
    description = "Open-source TCG Software Stack implementation for use with a TPM")
chaotic("trustedqsl", "2.8.8-1", "f7cd5647642caee70c0d5291559cf6b064b7f0c3a951709db5b5825152fbdb07",
    needs = ["wxwidgets-gtk3"],
    description = "QSO log signing data for the ARRL Logbook of The World (LoTW)")
chaotic("ttf-aller", "1.0-9.1", "0b55fca46b1b2a2da9effc998c9af02cf4c95cf4a80b7e8667988b4e71132a17", arch = "any",
    description = "An excellent sans serif font for screen legibility")
chaotic("ttf-b612", "1.008-5", "cf4d9915c7e21b1c0ad97adfef1ab4503773e669a3264171da6e8fe45d142a16", arch = "any",
    description = "A highly legible sans-serif font family designed for aircraft cockpit screens")
chaotic("ttf-bangers", "2.100-1.1", "a4533e04954b11ef7b9289251135243878ff9b48c95e0cec0179cbae51da5b1a", arch = "any",
    description = "Comic books font with capital letters")
chaotic("ttf-borg-sans-mono", "0.2.0-1.1", "bde428adbec0ed49c4ff15bc525bf5359a468d563db7c9eaf35961daa9280325", arch = "any",
    description = "Modification of Droid Sans Mono with Hasklig-style ligatures")
chaotic("ttf-comic-mono-git", "r31.13eb162-1", "251ecaac73e03f065b756b9ac54950eff4d1cd3f5396d534a1e6f41d3208023a", arch = "any",
    description = "like the famous font but monospace and with adjusted metric")
chaotic("ttf-comic-neue", "2.51-1.1", "a00d74aa3ee18ac96dd857d549f00e3240dab03a57dc467fd11e1443022dd864", arch = "any",
    description = "Casual font that fixes the shortcomings of Comic Sans")
chaotic("ttf-commissioner", "1.012-1", "f5361720fb652315c14e7e57ad0639939a9e1bf86caf53039cd76ce3b36a26a0", arch = "any",
    description = "Sans typeface by Kostas Bartsokas (54 static cuts)")
chaotic("ttf-commissioner-variable", "1.012-1", "8c4e9bc48abdc9ed1a8efea74c9ed0150d49151664bab414ddcad23c73d8d739", arch = "any",
    description = "Sans typeface by Kostas Bartsokas (variable version)")
chaotic("ttf-courier-prime", "1.203-5.1", "9933c116d4f20774cd9d44276b4fe8edfec94b65388a44b34c5ea88e4b873d89", arch = "any",
    description = "Monospace Courier font alternative. It’s Courier, just better")
chaotic("ttf-djb-zora-prints", "1.0-1.1", "e7032b5a7107fd51d5742561e7c09c984dcd1e857b7a71df7663ecdbca81bf91", arch = "any",
    description = "TrueType Font: DJB Zora Prints")
chaotic("ttf-font-awesome-4", "4.7.0-7.1", "2394dcb31801b372f4bc857fc5db3a35d0e4e8d2123a49bb29db5939e29d4818", arch = "any",
    description = "Iconic font designed for Bootstrap (version 4.x)")
chaotic("ttf-freebanglafont", "20130212-5.1", "16fd43382c37c7d09b32ae73ba920c5202ce1b0c8f9cbe17d0c1b1574feb45c0", arch = "any",
    description = "Bengali fonts")
chaotic("ttf-gelasio", "1.008-2", "4354eaf9e41116e25c926805beddf4ff3b88c8bb0394f43e88cb94d76178b979", arch = "any",
    description = "A serif font family metric-compatible with Georgia font family")
chaotic("ttf-gelasio-variable", "1.008-2", "6f0f433c372988145a3f7f4be4c39c04c4f08104f27c0fb8842c0fc3d0dbfe1d", arch = "any",
    description = "A serif font family metric-compatible with Georgia font family")
chaotic("ttf-geosans-light", "1.0-4.1", "d2dfc644c1891d9c91bac7916c8c022e6f46bf561cc5f6e7703c7bfabc6b18c6", arch = "any",
    description = "Asian style font, clean and beautiful")
chaotic("ttf-google-fonts-git", "1:r16644.ba5b6e57f-1", "7bf87e991e188cac03898cebacd3a8215134585ac9d2ca55e2c4c4ff6aeac110", arch = "any",
    needs = ["adobe-source-code-pro-fonts", "adobe-source-sans-fonts", "adobe-source-serif-fonts", "cantarell-fonts", "noto-fonts", "noto-fonts-extra", "ttf-anonymous-pro", "ttf-caladea", "ttf-croscore", "ttf-fira-sans", "ttf-fira-mono", "ttf-inconsolata", "ttf-lato", "ttf-merriweather", "ttf-merriweather-sans", "ttf-opensans", "ttf-oswald", "ttf-quintessential", "ttf-roboto", "ttf-roboto-mono", "ttf-signika", "ttf-ubuntu-font-family"],
    description = "TrueType fonts from the Google Fonts project (git version)")
chaotic("ttf-hanazono", "20170904-5", "12add6263afbed5ac5a58e2b9739f17ef3563950dabfb415de3c65f2f5281012", arch = "any",
    description = "A free Japanese kanji font, which contains about 78,685 characters (and 2 SPACEs) defined in ISO/IEC 10646 standard / the Unicode standard.")
chaotic("ttf-heuristica", "1.0.2-5.1", "2eece6f7b92e6be07bc40bfb69064afcced508f4f96753bcf8ce73855be865bf", arch = "any",
    description = "A serif latin & cyrillic font, derived from the \"Adobe Utopia\" font by Apanov")
chaotic("ttf-icomoon-feather", "1.0-2.1", "82fff75bbe3617d067120e7fc80c2c9763083413889d7655afc93cbc394fd5cb", arch = "any",
    description = "Icomoon feather font")
chaotic("ttf-impallari-cantora", "1.002-2.1", "f2f6258d5724d669424bd650cf966a25e52d3e3277527c8aa72babd5c8acf342", arch = "any",
    description = "Cantora ('Singer' in Spanish) is a friendly semi-formal, semi-condensed, semi-sans-serif font, from Pablo Impallari")
chaotic("ttf-literata-git", "3.103.r0.g0c2761b7-2.1", "9a337238f0bea6df66e383bd3d15423d5f945c4f68af0e89566ca3272d5ff9d6", arch = "any",
    description = "Contemporary serif typeface family for long-form reading")
chaotic("ttf-literata-meta", "1-1", "ddd3b0160f9a4e9a0ff87b00678939c880bdc6fe396bdd1424a0c16fb37786c0", arch = "any",
    needs = ["ttf-literata-git"],
    description = "metapackage - to remove some problem font packages")
chaotic("ttf-literata-opticals-git", "3.103.r0.g0c2761b7-2.1", "11bfac68da4dd21fe184768ab583d0cfcf1cbcde70bcc7aca3b709b46a5291b6", arch = "any",
    needs = ["ttf-literata-git"],
    description = "Contemporary serif typeface family for long-form reading")
chaotic("ttf-literata-variable-git", "3.103.r0.g0c2761b7-2.1", "f3a1b9606e0296265be48c4f872c4df90144a1c2734fa4feeacafd356b71fd0d", arch = "any",
    description = "Contemporary serif typeface family for long-form reading")
chaotic("ttf-luxi", "1.0.4-1.1", "177304c64e712a5bc84f09342c177b17bfee1957f19f95699c8c410aa1011520", arch = "any",
    description = "Luxi Truetype fonts")
chaotic("ttf-mac-fonts", "20100901.134-1.1", "1a306b371caada76b85a5d0b48f11065ee675e9b2fac6c6f12eb82812554ae06", arch = "any",
    description = "Mac fonts including Lucida Grande, Apple Garamond and other fonts from Apple")
chaotic("ttf-material-design-iconic-font", "2.2.0-1", "70238d71ee58397d125f6818e68e7675141dab843a9d6b8ac27bb17785d8c8d4", arch = "any",
    description = "Material Design Iconic Font is a full suite of material design icons (created and maintained by Google) with additional community-designed and brands icons for easy scalable vector graphics on websites or desktop.")
chaotic("ttf-material-design-icons-extended", "7.4.47-1", "fd2bad65cb2479e32a883ead4528c759ea1c6f53ed77604f5db52965b8e211d2", arch = "any",
    description = "A Material Design icons font by the guys over at materialdesignicons.com")
chaotic("ttf-material-icons-git", "4.0.0.r167.g50f06031-1", "2ee34ef7e85dbaa66ad9d4ebb121547142ca0ea0c342477ed1a45b667d1a2d58", arch = "any",
    description = "Material Design icons by Google - classic fonts")
chaotic("ttf-material-symbols-variable-git", "4.0.0.r167.g50f06031-1", "a1865c52b1fab7b241ea08d2ac93e2b019b7a126f29f70da6656479d7d9c199c", arch = "any",
    description = "Material Design icons by Google - variable fonts")
chaotic("ttf-merriweather", "1:2.100-1.1", "905d1e70c8396525b03d809e005302c3ac0ee20fc6d92ecbdba483c6615e6033", arch = "any",
    description = "A typeface that is pleasant to read on screens by Sorkin Type Co")
chaotic("ttf-merriweather-sans", "2.001-1", "911e597e1632ba4144eee3b800dedfc4cd63721e7b82ac0e60740e2fa1643145", arch = "any",
    description = "A sans-serif typeface that is pleasant to read on screens by Sorkin Type Co")
chaotic("ttf-merriweather-sans-variable", "2.001-1", "24629ffd32a01f8c942902fb57a304b4e6cb64bda131d8b269f62bc454e21854", arch = "any",
    description = "A sans-serif typeface that is pleasant to read on screens by Sorkin Type Co")
chaotic("ttf-meslo-nerd-font-powerlevel10k", "2.3.3-1.1", "f4b6ecfa0f0594501630cb8fae40b8056ce0718c3005671b90eafbff2de7574a", arch = "any",
    description = "Meslo Nerd Font patched for Powerlevel10k")
chaotic("ttf-ms-fonts", "2.0-12.1", "4dba17e2bd75d12bc566d4571b800ea9a9c4d2e332317a5733f565d3affa3a4f", arch = "any",
    description = "Core TTF Fonts from Microsoft")
chaotic("ttf-oswald", "4.101-3.1", "6bcfef34626d18977f4fbb2059dbd7cb7c9d3f5183fdffd7ba7b9d0b9b6cb065", arch = "any",
    description = "Sans-serif typeface from Google by Vernon Adams")
chaotic("ttf-quintessential", "1.001-6.1", "293e2fe13d4c4b092c702ae1a3a769ca06f1e7d053d34404aaf77f280a7fc842", arch = "any",
    description = "Calligraphic typeface from Google by Brian J. Bonislawsky")
chaotic("ttf-readex-pro", "1.204-2.1", "3f204cec8d039bb949555255c59170b065458eed6bc36102f1b21bb9cc44a322", arch = "any",
    description = "World-script expansion of Lexend font family")
chaotic("ttf-readex-pro-variable", "1.204-2.1", "51c4e7b6b6eeea1869f16191307624e95dc2f2ab5ff08eaa4bbadea54f35b4d4", arch = "any",
    description = "World-script expansion of Lexend font family")
chaotic("ttf-roboto-slab", "2.002-2", "07dd106015641a865be4719725b695ea955dcc47b3d84b02a4dabcb74caf9811", arch = "any",
    description = "A slab‑serif companion to the Roboto font family")
chaotic("ttf-rubik-vf", "2.3.0-3", "f7c8c210f591ad0326ef5e7a3c47b0bf72a328dbb3c91a41cb2aa70c9f66d2c2", arch = "any",
    description = "A sans serif font family with slightly rounded corners: variable font version")
chaotic("ttf-signika", "2.003-3", "f8213dfca7161ec5eb81a75852a9fa7a9529d96d5b14362c240836ba9f9845a3", arch = "any",
    description = "Sans-serif typeface from Google by Anna Giedryś")
chaotic("ttf-sora", "1.002-1.1", "b989ae6383abb32b0731997adaac70fe58810e53a0ea19370cb1d51f8dff8a19", arch = "any",
    description = "Font for SORA (TrueType)")
chaotic("ttf-sora-variable", "1.002-1.1", "2feeb44142030b5a1c8eb5f41c61d529eac8b8bfad898a1c5b8de3106d2772fb", arch = "any",
    description = "Font for SORA (Variable)")
chaotic("ttf-stix-variable", "2.13.b171-2", "1499f4e15a93b4fdd71e5e95d300808373b37b883b1ceab3774192a12f8adc94", arch = "any",
    description = "OpenType Unicode fonts for Scientific, Technical, and Mathematical texts")
chaotic("ttf-symbola", "14.00-2.7", "3410a16934f3666eddf15cf3ef047ee36415d0d2f4673ef06a2c031746a81656", arch = "any",
    description = "Font for symbol blocks of the Unicode Standard (TTF)")
chaotic("ttf-twemoji", "17.0.2-3", "f4f80a00d905a2bdd9128b19bc706c2e23bc635d50a1fb17c245c263bd6cfa71", arch = "any",
    description = "Truetype builds of Twemoji; Twitter Color Emoji for everyone.")
chaotic("ttf-twemoji-git", "17.0.3.r0.gb6b55fe-1", "2df416692d33f8e1dead1a6f4b8b3f724282308534afca69ca29a56bbe449564", arch = "any",
    description = "Unicode emoji color OpenType-SVG font")
chaotic("ttf-ubuntu-sans-mono", "1.100-1", "6f71f4ebd8c9b296ab3e0c15e9a673b8584baf343f9e59fd73559829336dfddc", arch = "any",
    description = "Ubuntu Sans Mono Font Family")
chaotic("ttf-wps-fonts", "2.0-1.1", "73c36d3c02028891f1393c2347bdca1040304e5db197ec4e3af4ba8bcfe67593", arch = "any",
    description = "Symbol fonts required by wps-office.")
chaotic("tty-clock", "2.3-2", "4eec789b28f6a8222fbc34783bc397510f4806def44a7e3a38b77fab4f5955be",
    needs = ["glibc", "ncurses"],
    description = "Digital clock in ncurses")
chaotic("tuc", "1.3.0-2", "c5baa98c146bfca30fcd11573a68649ae8d19dfba49f8a79dd8ac1e88f9ab1e9",
    needs = ["libgcc"],
    description = "A more powerful alternative to cut")
chaotic("tutanota-desktop", "377.261215.0-1", "e9f1b9bad74a35379a3d45ffc2500b7d1ed3cb10f9101663634ef389d016aa64",
    needs = ["alsa-lib", "gtk3", "libsecret", "nss"],
    description = "The desktop client for Tutanota, the secure e-mail service.")
chaotic("tuwunel", "2.1.1-1", "d3b6da968e77b54aa6dba5b094769f5d060075f19eed079be25ef8bf57ff13ca",
    needs = ["gcc-libs", "glibc", "liburing"],
    description = "Featureful Matrix homeserver")
chaotic("tuxedo-control-center-bin", "3.1.4-1", "572f8e9edf6a7d81c4a8bea86e3bc711d22d185fbd5e047bb73302da1301020b",
    needs = ["tuxedo-drivers-dkms", "libxss", "nss", "gtk3", "upower"],
    description = "A tool to help you control performance, energy, fan and comfort settings on TUXEDO laptops.")
chaotic("tuxedo-drivers-dkms", "4.25.2-1", "f087e85583fdab0a2ce6bf0232d371391fe6df8cade508595bd5a354def9b4f6",
    needs = ["dkms"],
    description = "TUXEDO Computers kernel module drivers for keyboard, keyboard backlight & general hardware I/O using the SysFS interface")
chaotic("tuxguitar", "2.1.1-1", "389c7d09ff3e451e12834e3e9cb8322362a68c5fa912b1de32b14556e3442892",
    needs = ["jdk-openjdk", "gtk3", "alsa-lib"],
    description = "A multitrack guitar tablature editor and player")
chaotic("tzsp2pcap-git", "r23.4fb8147-1.1", "2d24cbdf802786e47dc74ac789d09e98472938b4cd33f36a0d786ed5d81041f2",
    needs = ["libpcap"],
    description = "Simple live TaZmen Sniffer Protocol (TZSP) to pcap converter")
chaotic("uavs3d", "1.2-1", "d57a41164fa7aaed6044346325d0f07044a9f68dd5cca571991f51ed4e00fcdf",
    needs = ["glibc"],
    description = "An AVS3 decoder supporting AVS3-P2 baseline profile")
chaotic("ucl", "1.03-9.1", "d369c5622ced83d62e28798d6b579f1b3f5f89635ddd7a5c6621787eec158b97",
    needs = ["glibc"],
    description = "Portable lossless data compression library written in ANSI C")
chaotic("ucon64", "2.2.2-1.1", "9934a89acf05314c39fd11d0fffbb261ee77e3030c5ded381335f6e9d25b919d",
    needs = ["zlib", "libusb-compat"],
    description = "A ROM backup tool and emulator's Swiss Army knife program.")
chaotic("udev-joystick-blacklist-git", "r139.1c5c9cc-1", "511738935124398e6c2e2c5e85ec53d68ebf05e2cda7d0dedec04bc6fe3a19c7", arch = "any",
    description = "Fix for keyboards/mice/tablets being detected as game devices in Linux")
chaotic("udis86-git", "1.7.2.r186.g5336633-1", "3eda14432667d5858fe4c8c5a307ebbc3610bfd7d5a67ebc2570ad8c501989df",
    needs = ["glibc"],
    description = "Minimalistic disassembler library")
chaotic("uefitool-ng-git", "r1174.36313ea-1", "3f92e3353bf2e75cc5b47d1e9c512bfd24bf931778cc31cc5bd63bee644268b7",
    needs = ["qt6-base", "hicolor-icon-theme", "glibc"],
    description = "UEFI firmware image viewer and editor and utilities (new engine)")
chaotic("ugit", "5.9-1", "667a333fd39af56a6c32f4dfba16a483d2e0cb517c7200830bc15ead539a37fd", arch = "any",
    needs = ["bash", "gawk", "grep", "ncurses", "fzf"],
    description = "ugit helps you undo your last git command with grace. Your damage control git buddy. Undo from 20+ git scenarios.")
chaotic("uhubctl", "2.6.0-1", "b69e4d20051e2df6aa0a72ff2ff31b16ac2cc72079d00fccfbb5ee120b7f101e",
    needs = ["glibc", "libusb"],
    description = "control USB per-port power switching on PPPS smart USB hubs")
chaotic("ulauncher", "5.16.3-1", "ac184e3801fcd442610013c944164ce28009d0d1d102d88c192f642f42328041", arch = "any",
    needs = ["gobject-introspection-runtime", "libkeybinder3", "gtk3", "webkit2gtk-4.1", "libnotify", "gdk-pixbuf2", "wmctrl", "python-dbus", "python-levenshtein", "python-pyinotify", "python-websocket-client", "python-pyxdg", "python-gobject", "python-cairo"],
    description = "Application launcher for Linux")
chaotic("ultimate-doom-builder-git", "3.0.0.4353.7e627cb-1", "b6b166120c155b989bbb105562a38846ef8e49a626240fc9c8a99335e82c5193",
    needs = ["libxfixes", "mono"],
    description = "A level editor for Doom-engine games")
chaotic("umbriel-git", "1:1.1.0.r2019.920f4fb-1", "f399114732ead8a9b90d3a9dca314c49c50232f9a9a3fd88ffe9bbd6c52aec69",
    needs = ["cairo", "gcc-libs", "glibc", "jemalloc", "lcms2", "libdrm", "libdisplay-info", "libei", "libglvnd", "libinput", "libpng", "libudev", "libxcb", "libxkbcommon", "mesa", "pango", "pixman", "tomlplusplus", "wayland", "xcb-util-wm", "xorg-xwayland", "xdg-desktop-portal-umbriel-git", "wlroots0.20"],
    description = "A Wayland compositor designed for daily use, with scrolling, dwindle, and master layouts, per-output workspaces, window rules, blur, shadows, and fluid animations")
chaotic("ums", "15.10.0-1", "1ce8782d6a761a28c545474f25837a2473db31f40e240c86a833b1a4e5f556bb",
    needs = ["mplayer", "mencoder", "libmediainfo"],
    description = "Universal Media Server: a DLNA-compliant UPnP Media Server.")
chaotic("unflac", "1.4-1", "a7d61ae97a7aeb5ecdfd4f38def11f14bbe7fdc722d98fc4f6a81a26ddd0c470",
    needs = ["ffmpeg"],
    description = "A command line tool for fast frame accurate audio image + cue sheet splitting.")
chaotic("ungoogled-chromium-bin", "159.0.8154.58-1", "3debaae9893027deaa18c1b333fa6fd87a300ad56e460b19fee2fc8a1d422b8d",
    needs = ["alsa-lib", "at-spi2-core", "cairo", "dbus", "expat", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "libcups", "libffi", "libgcc", "libgcrypt", "libpulse", "libstdc++", "libva", "libx11", "libxcb", "libxcomposite", "libxdamage", "libxext", "libxfixes", "libxkbcommon", "libxrandr", "libxss", "mesa", "nspr", "nss", "pango", "pciutils", "systemd-compat", "systemd-libs", "ttf-liberation", "xdg-utils", "zlib", "fontconfig", "brotli", "libjpeg-turbo", "openh264", "simdutf", "highway", "dav1d", "flac", "libdrm", "double-conversion", "libxml2", "zstd", "libwebp", "minizip", "opus", "libxslt", "harfbuzz", "freetype2"],
    description = "A lightweight approach to removing Google web service dependency")
chaotic("unifetch", "1.3.3-2", "38d387d24b79389336b100d9e002fb5343132a95d015cd57bf20f7d3336714d7", arch = "any",
    needs = ["bash"],
    description = "An unofficial inheritor of neofetch.")
chaotic("unionfs-fuse", "3.7-1.2", "aa8127cc0a6d91ac831292ec6709e3c842d03c7363b1b7918bf6a3e49fd0f709",
    needs = ["fuse3"],
    description = "A user space unionfs implementation")
chaotic("units", "2.27-1", "d71e9bdd2aacb4854af3fd2f615ac8e3b864efbfdf40f124c6fa6f26cf76718c",
    needs = ["readline"],
    description = "converts between different units")
chaotic("unityhub", "4.0.3-1", "b8a6f49e8cd8683681bd2688d162fb7a6f27748cd65962f7d929dd7d719df791",
    needs = ["cpio", "fontconfig", "glibc", "hicolor-icon-theme", "libgcc", "libxcb", "libxkbcommon", "libxkbcommon-x11", "vulkan-icd-loader", "xdg-utils"],
    description = "The Unity Hub is a standalone application that streamlines the way you find, download, and manage your Unity Projects and installations.")
chaotic("universal-android-debloater-bin", "1.3.1-1", "db6371ae86f1ff003584a77078423d36686f393590194ebb7b9676b7461a0b81",
    needs = ["android-tools", "libgcc"],
    description = "Cross-platform GUI written in Rust using ADB to debloat non-rooted Android devices.")
chaotic("universe", "0.0.20-1", "9c9505b71b0e8b7ad7c43ba09df6352abbb922a5f7b8cf8e16d3e5b55f9430f0",
    needs = ["libgcc", "glibc", "hicolor-icon-theme", "python", "pyside6", "python-qrcode", "python-xkbcommon", "qt6-5compat", "qt6-declarative", "qt6-imageformats", "qt6-multimedia", "qt6-svg", "qt6-wayland", "sdl3", "systemd-compat"],
    description = "Gamepad-first game launcher: a Rust core, a PySide6 UI, games inside gamescope")
chaotic("universe-desktop", "0.0.20-1", "31c12b7a7143bd2d8f567675424b2226c20e5e634b206e4be11a966f0b9dac26",
    needs = ["libgcc", "glibc", "gst-plugins-base", "gst-plugins-good", "gtk4", "hicolor-icon-theme", "libadwaita", "universe"],
    description = "The Universe game library for mouse and keyboard: a GTK 4 and libadwaita app")
chaotic("upd72020x-fw", "1:1.1.0-2", "790492c5b08ed748e37aa6c6b9ec8626d4f09f1fef8b8b9444535a4fe572e0a5", arch = "any",
    description = "Renesas uPD720201 / uPD720202 USB 3.0 chipsets firmware")
chaotic("update-grub", "0.0.1-8.1", "f45ff4a68ac5afe1aa4debd4b7e9194b05a7d0d5cf305f5e41c5e29ad2677960", arch = "any",
    needs = ["grub"],
    description = "Simple wrapper around grub-mkconfig")
chaotic("upscayl-desktop-git", "2.15.1.r49.ga00d55f-1", "10774ad441ecc815b11e14ca98a2c0dee38e7c83911f9b768d7bb46836e00edb",
    needs = ["electron39", "upscayl-models-desktop", "upscayl-ncnn"],
    description = "AI image upscaler, desktop app")
chaotic("upscayl-models", "20220424-2", "34348a4a4025721d011d21abbca628ef02f51646a25a9f8ae031cea6a2b1a1fc",
    description = "Image upscaling models for Upscayl")
chaotic("upscayl-models-desktop", "2.15.1-2", "72a7ce2b23458643cbbd5242c6f236ba20e7d1180b3c2e120783b49352b2a788",
    description = "Image upscaling models for Upscayl Desktop")
chaotic("upscayl-ncnn", "20251207.174704-1", "5a034dd6696b355967556c8139dd86b296dd529d6fb41d1b025e4ed59c925fdc",
    needs = ["openmp", "vulkan-icd-loader"],
    description = "AI image upscaler, command-line based on Real-ESRGAN NCNN")
chaotic("uresourced", "0.5.4-1.3", "8c3221b0352114e02e12270e01d1215d64d2a5157dcdc2b7800ffa6da96a617f",
    needs = ["glib2", "systemd-libs"],
    description = "Dynamically allocate resources to the active user")
chaotic("usbaudio-git", "r4.6f46c43-1.5", "d774a28f13c49a18d48879ec61a56cc73909762f0beaf82cca99a9dc6f1e678c",
    needs = ["vlc"],
    description = "Forward audio from Android devices")
chaotic("usbimager", "1.0.10-2", "702b3b2e0765a62f430c0a5983b0feb767426a76b2b472ea4c3249a3f072a3fd",
    needs = ["gtk3", "udisks2", "glib2", "glibc", "hicolor-icon-theme"],
    description = "Minimal GUI application to write compressed disk images to USB drives (GTK+ Frontend)")
chaotic("usbmuxd-git", "1.1.1.r89.g78a75a3-1", "d242790bf12de9bc0cea58a51e2bfc806eef464c7d6a62a7a3a5805d820e2e41",
    needs = ["libimobiledevice-git", "libusb", "libplist-git", "libimobiledevice-glue-git"],
    description = "A socket daemon to multiplex connections from and to iOS devices")
chaotic("uuid", "1.6.2-20.8", "17536548caee2bd75f01e72d9f8d442b96d9e13b378a3f3706a890ff9555c985",
    needs = ["bash"],
    description = "OSSP Universally Unique Identifier")
chaotic("uxplay", "1.73.7-2", "565b88156b2aa7f6c2db63dfa8da0308051e6f40d5b456153b78f63fd7ebcd78",
    needs = ["glibc", "gcc-libs", "glib2", "openssl", "libplist", "avahi", "libx11", "dbus", "gstreamer", "gst-plugins-base", "gst-plugins-base-libs", "gst-plugins-good", "gst-plugins-bad", "gst-libav"],
    description = "AirPlay Unix mirroring server")
chaotic("v2rayn", "7.25.6-1", "c4c6876e0db2c47e281b2f6efc03c6b7a4f233958f9475c25b32f00c96a710a9",
    needs = ["bash", "dotnet-runtime", "fontconfig", "glibc", "libgcc", "libstdc++", "xray"],
    description = "A GUI client for Windows, Linux and macOS, support Xray and sing-box and others")
chaotic("v4l2loopback-dc-dkms", "1:2.2.0-1", "ef953c8a0d2cfb3c8ee05701d3ab5e7661f53ade50513ae77ed8a643d332457f", arch = "any",
    needs = ["dkms"],
    description = "v4l2-loopback kernel module - DroidCam version")
chaotic("vala-panel", "24.05-4.3", "0b8bc715e3e2321d0eeb5dbd8be3fa7fa77688884638cc6cbe74b2cb4e446f69",
    needs = ["gtk-layer-shell", "gtk3", "libwnck3"],
    description = "Panel for compositing window managers")
chaotic("vala-panel-appmenu", "25.04-1.1", "e2765358691c9fec32f5e6da3e29354330fa796749eed89e999d9d586cefc60a", arch = "any",
    needs = ["vala-panel-appmenu-registrar", "appmenu-glib-translator", "vala-panel-appmenu-mate", "vala-panel-appmenu-xfce", "vala-panel-appmenu-valapanel", "vala-panel-appmenu-locale"],
    description = "metapackage - vala panel appmenu collection")
chaotic("vala-panel-appmenu-common-git", "26.11.1.r32.gc83582e-1", "20bccb10fde8159e6f990ce639e7d648f62753bde239d503c3e3af86db2b639f", arch = "any",
    description = "Translations and common files for Global Menu")
chaotic("vala-panel-appmenu-jayatana-git", "26.11.1.r165.g6f06de7-1", "6ab890bde723c2bc9acc27f731ad4f486523828c4bad9208aa5ae5b0191830ee",
    needs = ["glib2", "libdbusmenu-glib", "libxkbcommon", "jdk-openjdk"],
    description = "AppMenu module for Java Applications. Contains Bugs!")
chaotic("vala-panel-appmenu-locale", "25.04-1.1", "98d3390ac12c3a945c05a9c09cf1bca2790149c686683f6713b7031007006aa0", arch = "any",
    description = "Translations for vala-panel-appmenu")
chaotic("vala-panel-appmenu-mate", "25.04-1.1", "2e7d6c76f343125c2fc2032a94eb408cbc8ead65c6be29806356aebb81a88a85",
    needs = ["appmenu-glib-translator", "mate-panel"],
    description = "Global Menu plugin for mate-panel")
chaotic("vala-panel-appmenu-mate-git", "26.11.1.r32.gc83582e-1", "820f87b1efd006545176b9349069c008bb173f702618808741a0d6cc8996ce93",
    needs = ["gtk3", "json-glib", "mate-panel", "libwnck3", "vala-panel-appmenu-common-git", "appmenu-glib-translator"],
    description = "AppMenu (Global Menu) plugin for mate-panel")
chaotic("vala-panel-appmenu-registrar", "25.04-1.1", "0435c61fd2c0b36f7e307165734b3497bfd2563a0cbdddaab28c9c1bfc55a6a1",
    needs = ["glib2"],
    description = "Small utility to hold DBusMenu menus")
chaotic("vala-panel-appmenu-registrar-git", "26.11.1.r165.g6f06de7-1", "20b426a7850680a47ced4bf65f0177c007e4fe51b42fe98becbbfba661a6c45e",
    needs = ["glib2"],
    description = "Small utility to hold DBusMenu menus")
chaotic("vala-panel-appmenu-valapanel", "25.04-1.1", "00f20c26599f6359099df6b0216e43b0a2994b027eb5f7063511b8fc6c9f6f17",
    needs = ["appmenu-glib-translator", "vala-panel"],
    description = "Global Menu plugin for vala-panel")
chaotic("vala-panel-appmenu-valapanel-git", "26.11.1.r32.gc83582e-1", "d96dcd35bb738f59bf7168f387003cada7d6959467cce8f7f939953b4e5ba90d",
    needs = ["gtk3", "json-glib", "vala-panel", "libwnck3", "vala-panel-appmenu-common-git", "appmenu-glib-translator"],
    description = "AppMenu (Global Menu) plugin for vala-panel")
chaotic("vala-panel-appmenu-xfce", "25.04-1.1", "82ae8f6a98ba5ecca004e373590e96a153729ae45fd216f2a4110c69753d6a34",
    needs = ["appmenu-glib-translator", "xfce4-panel", "xfconf"],
    description = "Global Menu plugin for xfce4-panel")
chaotic("vala-panel-appmenu-xfce-git", "26.11.1.r32.gc83582e-1", "91ccf165474247f893093819efc6c02758d561c95895644ff343d469ea1f2439",
    needs = ["gtk3", "json-glib", "xfce4-panel", "xfconf", "libwnck3", "vala-panel-appmenu-common-git", "appmenu-glib-translator"],
    description = "AppMenu (Global Menu) plugin for xfce4-panel")
chaotic("vala-panel-git", "24.05.r9.gf192946-1", "aa269498f061d640a44d2acfa9001ab1006a753b07f5e95b47ca2437ad0d6508",
    needs = ["gtk3", "libwnck3", "gtk-layer-shell", "appmenu-glib-translator"],
    description = "Gtk3 panel for compositing window managers")
chaotic("valent-git", "1.0.0.alpha.49.r51.gdf82168-1.3", "5bb76ee89822d9ab17163c2462ef5d8281fafcc77a4c2cd8b71a681989117ff6",
    needs = ["evolution-data-server", "glycin", "gnutls", "gstreamer", "gtk4", "json-glib", "libadwaita", "libdex", "libei", "libpeas-2", "libpipewire", "libportal", "libportal-gtk4", "libpulse", "python-dbus", "python-gobject", "tinysparql"],
    description = "Connect, control and sync devices")
chaotic("varia", "2026.11.16-1", "f0a9dc42c976add8b1d275cc95405f85da2df08e56fa3d67b5a67c37d45bd996", arch = "any",
    needs = ["7zip", "aria2-next", "aria2p", "bash", "dconf", "ffmpeg", "glib2", "gtk4", "hicolor-icon-theme", "libadwaita", "libayatana-appindicator", "libtorrent-rasterbar", "pango", "python", "python-dbus-next", "python-emoji-country-flag", "python-gobject", "python-pillow", "python-pystray", "python-requests", "quickjs-ng", "yt-dlp"],
    description = "Download manager based on aria2")
chaotic("vazirmatn-fonts", "33.003-2", "364f66aee5e7f3b764db524a6f52d60000f2013bf19fbfb58778729a3b2028a8", arch = "any",
    description = "A beautiful Persian font based on DejaVu font.")
chaotic("vcmi", "1.7.5-1.3", "07cbac4569adccbbbc99a5d51b0f08a5593b2b7493e4913f995ce7210189e049",
    needs = ["boost-libs", "ffmpeg", "sdl2_image", "sdl2_mixer", "sdl2_ttf", "qt6-base", "hicolor-icon-theme", "onetbb", "libsquish", "minizip", "qt6-svg"],
    description = "Open-source engine for Heroes of Might and Magic III")
chaotic("vcmi-git", "1.7.5.r3356.g5f7a0bc-1", "c6b297a39480af2eb8f7ef71250705ebe096e3756e32ae856eef2388f74588eb",
    needs = ["ffmpeg", "boost-libs", "fmt", "xz", "libsquish", "zlib", "lua54", "minizip", "onetbb", "onnxruntime-cpu", "qt6-base", "qt6-svg", "sdl2-compat", "sdl2_image", "sdl2_mixer", "sdl2_ttf"],
    description = "Open-source game engine for Heroes of Might and Magic III")
chaotic("vectorcraft", "0.26.0-1", "b268240a8ee7d02394647736272b265ff39c4064ce9579b58cf9372f345503fc",
    needs = ["glibc", "hicolor-icon-theme", "libgcc"],
    description = "vibe coded clean-room reimplementation of Adobe Illustrator")
chaotic("velocity-xbox360-git", "0.1.0.0.r1326.cf0b84c-1.2", "a88e84a324ba51b26c424104546afd1249954ccb50ade768f3e21520b796350f",
    needs = ["gcc-libs", "glibc", "qt6-base", "botan"],
    description = "An Xbox 360 file browser and editor")
chaotic("velox-git", "0.0.3.r257.g40b3f9c-2", "c48d5f1705562ed51e4070fbf6d804a64518705915e0d046517625a61222a587",
    needs = ["swc-git", "wld-git", "libxkbcommon", "wayland", "libinput"],
    description = "Simple xcb window manager inspired by awesome, xmonad, and dwm")
chaotic("ventoy-bin", "1.1.19-2", "eaadb7bf360a21079ddf390662261ec9d803b5576173b2c53e7c427e601ca610",
    needs = ["bash", "dosfstools", "util-linux", "which", "xz"],
    description = "A new bootable USB solution")
chaotic("vesktop", "1.7.2-1", "2764373a70af5ec721074dcaed4324bff235c28e45f6c2caf6d29aca8a46161e",
    needs = ["alsa-lib", "gtk3", "nss"],
    description = "A standalone Electron-based Discord app with Vencord & improved Linux support")
chaotic("vesktop-git", "1.7.2.r5.gd2358aa-1", "0e91edc3c9f299a5c86ac265b816713950cf559a95cad90351cc0033846902ea",
    needs = ["alsa-lib", "gtk3", "nss"],
    description = "A standalone Electron-based Discord app with Vencord & improved Linux support")
chaotic("vibrant-cli", "1.1.1-1.1", "fecb579ca29aaef56161332799e80adfd8fd2bdea428a087b3d5416bbb002509",
    needs = ["libvibrant"],
    description = "A simple library to adjust color saturation of X11 outputs.")
chaotic("vibrantlinux", "2.2.0-1.6", "215a1ca532dbf1f290f6b5371bc7c0c1cf52dd90e4e9cbd7f7accf5879dbfb5f",
    needs = ["qt6-base", "libvibrant"],
    description = "A tool to automate managing your screen's saturation depending on what programs are running")
chaotic("vicinae", "0.31.2-1", "3a22dc925d75c17a4f5bbec0204007f9fe0b780dfcb2d6a2e8791f1d02e82df0",
    needs = ["cmark-gfm", "hicolor-icon-theme", "layer-shell-qt", "openssl", "libqalculate", "wayland", "nodejs", "qt6-base", "qt6-declarative", "qt6-multimedia", "qt6-svg", "qtkeychain-qt6", "syntax-highlighting"],
    description = "A focused launcher for your desktop")
chaotic("viddy", "1.3.1-1", "ac88b54bf7c1a16be317c280521c0000e65b77e0f8e4a58524f53ec6d6938cef",
    description = "A modern watch command")
chaotic("vim-coc-clangd-git", "r752.b74294d-1", "c17d172c89c8460e10c2ad6c6a8ace50a003a08d107bd76b3f61350227a6343e", arch = "any",
    needs = ["vim-coc-git", "clang"],
    description = "C/C++/ObjC support for coc.nvim (powered by clangd)")
chaotic("vim-coc-css-git", "2.2.4.r0.gb5be702-1", "8108bfe52d00a0e4b1db9efcf780388ce8aa5f5d7166584c842f078c4473fbe3", arch = "any",
    needs = ["vim-coc-git"],
    description = "Css language server extension for coc.nvim")
chaotic("vim-coc-deno-git", "r394.c48eb75-1", "81fbd612dc23c8063a0d267f162a3e84462b65e50bc07f25eb392dea67bee78c", arch = "any",
    needs = ["vim-coc-git", "deno"],
    description = "Deno extension for coc.nvim")
chaotic("vim-coc-diagnostic-git", "r194.1515cae-1", "947444dbcfed8a0e2a2835dc78d503feb0a626bbac7851099c87930d30deff7a", arch = "any",
    needs = ["vim-coc-git"],
    description = "diagnostic-languageserver extension for coc.nvim")
chaotic("vim-coc-dictionary-git", "1.2.5.r38.g4e4975e-1", "0412720d368ec9df94bf47e2e67e9d79919b4c41c17e63e483327c9a84056ea5", arch = "any",
    needs = ["vim-coc-git", "words"],
    description = "dictionary source for coc.nvim")
chaotic("vim-coc-emoji-git", "1.2.5.r38.g4e4975e-1", "cae9b7dbe77ed212420b312d6c1ec90f6529728080082af3caf008893f7db6c7", arch = "any",
    needs = ["vim-coc-git", "words"],
    description = "emoji source for coc.nvim")
chaotic("vim-coc-eslint-git", "3.1.4.r0.g6522e39-1", "2d3e1153f155691ae4467050f7b6b69688efd9a630e27b43af282ada301e0bd7", arch = "any",
    needs = ["vim-coc-git"],
    description = "Eslint extension for coc.nvim")
chaotic("vim-coc-explorer-git", "0.27.3.r3.g62b941c-1", "a92bf765c79b4db48b58151ef16541ed785367ddd701500048afed736b4d8d31", arch = "any",
    needs = ["vim-coc-git"],
    description = "Explorer for coc.nvim")
chaotic("vim-coc-flutter-git", "1.9.3.r19.g883c269-1.3", "573f55b843a03519af6135868fb7403da835f2599e370d563cd9f06c007bbc1e", arch = "any",
    needs = ["vim-coc-git", "dart"],
    description = "flutter support for (Neo)vim")
chaotic("vim-coc-git", "0.0.82.r393.g5f73f170e-1", "d14fa9ffdd20e33635df18cf4d5c5c84aafd580cfb6007edf4c407eb9d87c1e9", arch = "any",
    needs = ["vim", "nodejs"],
    description = "Intellisense engine for Vim8 & Neovim, full language server protocol support as VSCode")
chaotic("vim-coc-git-git", "2.7.15.r0.gd0c812f-1", "fb929492c543427ab08c911a724de205afe4b330c53d35a09d9efc1c3825f348", arch = "any",
    needs = ["vim-coc-git", "git"],
    description = "Git integration of coc.nvim")
chaotic("vim-coc-go-git", "1.3.35.r0.g20c30ff-1.1", "fb9d437342386214fbba193aae39e79b4be33130b86ae23b4ad4b1d9d19c6aed", arch = "any",
    needs = ["vim-coc-git", "gopls"],
    description = "Go language server extension using gopls for coc.nvim")
chaotic("vim-coc-highlight-git", "2.0.5.r0.g2bc7d8c-1", "0b0930a0b30d5010a41dafb9289ba2a80a31f28de45e0b59f082b2388d26fb76", arch = "any",
    needs = ["vim-coc-git"],
    description = "Document highlight and document colors LSP support for coc.nvim")
chaotic("vim-coc-html-git", "1.9.2.r0.g79a02ac-1", "18f7f5d17dc9102521ab70d24780308c9b1a0f473ee00e1759143dbb64371c01", arch = "any",
    needs = ["vim-coc-git"],
    description = "Html language server extension for coc.nvim")
chaotic("vim-coc-htmlhint-git", "0.6.1.r0.g99b4977-1.4", "662820a202bf4dbc43700db59c5b6ca0364b5535230ea51844c7164ab5da3632", arch = "any",
    needs = ["vim-coc-git"],
    description = "Integrates the HTMLHint static analysis tool into coc.nvim")
chaotic("vim-coc-java-git", "1.56.0.r9.g79549b0-1", "4008058e35e468d5a203cf63208d5b4f76ddcf642e8a51a810bad793a1173afb", arch = "any",
    needs = ["vim-coc-git", "jdk-openjdk"],
    description = "Java extension for coc.nvim")
chaotic("vim-coc-json-git", "1.9.19.r0.geec468e-1", "31692d46b31987c11ea501f5b6388d34154cb0e42953c5a65db1a24fccac3aff", arch = "any",
    needs = ["vim-coc-git"],
    description = "Json language extension for coc.nvim")
chaotic("vim-coc-lists-git", "1.5.9.r0.ge75f88b-1", "c487b47c49d5f6253f2cb03e365c0307bf5a947e4b51341eb451785f3728ca2d", arch = "any",
    needs = ["vim-coc-git"],
    description = "Common lists for coc.nvim")
chaotic("vim-coc-marketplace-git", "1.4.0.r167.g1cc5d94-1", "3ea60d2faa155263579857daeb64912b9aed84c259175f47b8a39b420c5270b5", arch = "any",
    needs = ["vim-coc-git"],
    description = "coc.nvim extensions marketplace")
chaotic("vim-coc-pairs-git", "1.5.6.r0.gdb77d41-1", "619b56d46827845e8c1d664dc76ba831cfd1e383c03a235798c49c7ab50c26ae", arch = "any",
    needs = ["vim-coc-git"],
    description = "Auto pairs extension for coc.nvim")
chaotic("vim-coc-pyright-git", "r1546.9209d32-1", "57eae3fef959907da8ca82df227d8e6d20c2ab46dc4b48157f3efe5ba749dab9", arch = "any",
    needs = ["vim-coc-git", "python"],
    description = "Pyright extension for coc.nvim")
chaotic("vim-coc-rust-analyzer-git", "r1706.2763eea-1", "65b37c33bfd7bfe38489dd13fe4d3db31ad4375a6fb6a2fc06858ccbf5052e88", arch = "any",
    needs = ["vim-coc-git", "rust-analyzer"],
    description = "rust-analyzer extension for coc.nvim")
chaotic("vim-coc-sh-git", "1.2.4.r1.g7839442-1", "8c36c117fcd57a4b2b10bc73a287bdd2f7a25d6a2ec254bb6c93fa27f655aa5a", arch = "any",
    needs = ["vim-coc-git"],
    description = "SH language server extension using bash-language-server for coc.nvim.")
chaotic("vim-coc-snippets-git", "3.4.10.r0.gfb026e2-1", "16a3786231bdd7dc7adaa2b83cbf19b898f601b46cdda156e4c80f61a6e04d25", arch = "any",
    needs = ["vim-coc-git"],
    description = "Snippets solution for coc.nvim")
chaotic("vim-coc-syntax-git", "1.2.5.r38.g4e4975e-1", "b3aec8f9033ddfdafbb879408461de9920381ff52ae4607b4b754830eb5f4360", arch = "any",
    needs = ["vim-coc-git"],
    description = "Syntax words completion source for coc.nvim")
chaotic("vim-coc-tabnine-git", "1.3.7.r3.ga3e0de3-1", "934d4a0df57209f053caab62b46761ca91fe807bf5641b55e03a2665554cce9c", arch = "any",
    needs = ["vim-coc-git"],
    description = "Tabnine integration of coc.nvim")
chaotic("vim-coc-tag-git", "1.2.5.r38.g4e4975e-1", "1dd8925c1ad150c7fe03736df7ce64377080346b3ce8665000d227ffd6fc06e9", arch = "any",
    needs = ["vim-coc-git"],
    description = "tag source for coc.nvim")
chaotic("vim-coc-tsserver-git", "2.4.1.r11.g81f4617-1", "ce643df077e51c337af5d62cf963f7fb4e0537a40a2d331673976004ed58e458", arch = "any",
    needs = ["vim-coc-git"],
    description = "JavaScript & TypeScript support for coc.nvim")
chaotic("vim-coc-vetur-git", "1.2.4.r6.ge65c2a9-1", "353f0f16cc1a608e668120ee3d4a1fc658043db01cf4e2cc5f4cf918890eaebc", arch = "any",
    needs = ["vim-coc-git"],
    description = "Vue language server extension for coc.nvim")
chaotic("vim-coc-vimlsp-git", "0.8.0.r50.g9e88f05-1.1", "7983e0e154735a3fadf8cf250ea09e40354ba81271a4af7509ae401f270bad3e", arch = "any",
    needs = ["vim-coc-git"],
    description = "VimL support for coc.nvim")
chaotic("vim-coc-word-git", "1.2.5.r38.g4e4975e-1", "26ec22798a0caa97877e08b96eda2701207f998ba5e121664271c057086efbb2", arch = "any",
    needs = ["vim-coc-git"],
    description = "word source for coc.nvim")
chaotic("vim-coc-yaml-git", "1.9.3.r2.g7bba16f-1", "b99078ac1e511c4609aa2bd035786648519dad398197c53bc288a29e39bb3654", arch = "any",
    needs = ["vim-coc-git"],
    description = "Yaml language server extension for coc.nvim")
chaotic("vim-coc-zsh-git", "r3.ef6b0ca-1.4", "ad3e5d54204ef49c42759b72303ba974a57acb86d5ffcdc73c9917b3f75bc505", arch = "any",
    needs = ["vim-coc-git", "zsh"],
    description = "coc.nvim source for Zsh completions")
chaotic("vim-colorschemes", "r215.fd8f122-1.4", "47722f574b2a869c55539ff61170ba393edf39faf9079b290211f00cbf8cc689", arch = "any",
    needs = ["vim"],
    description = "A very large collection of color schemes from vim.org")
chaotic("vim-language-server", "2.3.1-1.1", "3cbce44f0fcd44d1bcb0a9d5a1166f4625b93e763dff5da9b07719e5eeb83750", arch = "any",
    needs = ["nodejs"],
    description = "VimScript language server, LSP for vim script")
chaotic("vim-slime-git", "r680.375999b-1", "d1a5feadba17c9c8b30470a3739f519e49a86436166804526d72517a28f37cba",
    needs = ["vim"],
    description = "A vim plugin for REPL.")
chaotic("vim-vimwiki", "2024.01.24-1", "4ebd3eb65d2db2bf59653a492e558cd02f581cfd9431e432e47b8b355257ffb9", arch = "any",
    needs = ["vim"],
    description = "A personal wiki for Vim")
chaotic("vimix-gtk-themes", "2025.06.20-1", "1faf83095ccd39c594c59f3de0d64575ad04a16e7b4ad0b5aa1f198187093435", arch = "any",
    description = "A flat Material Design theme for GTK 3, GTK 2, GNOME Shell, etc.")
chaotic("vimix-gtk-themes-git", "2025.06.20.r1.gc11aca8-1", "cd57407e0731924f792b49de03a95d04ac526dbd5145da25a9f1801c7a9163e2", arch = "any",
    description = "A flat Material Design theme for GTK 3, GTK 2, GNOME Shell, etc.")
chaotic("vimix-icon-theme", "2025.08.26-1", "5f662d973b77d38590d4d6e993ee1ca78b9547f10d76ed4d50e56aa4949bc68a", arch = "any",
    needs = ["gtk-update-icon-cache", "hicolor-icon-theme"],
    description = "A Material Design icon theme based on Paper Icon Theme")
chaotic("vimix-icon-theme-git", "2025.08.26.r6.g8c877b9-1", "538b9aebd46d50577354e254e6b893bcb0978e4ff37b923894c7a6d76cfe3568", arch = "any",
    needs = ["gtk-update-icon-cache", "hicolor-icon-theme"],
    description = "A Material Design icon theme based on Paper Icon Theme")
chaotic("vinegar", "1.9.4-1", "221ec4d88aa9aeea3e96c89423befa3760c1d99862998538725a8b77f6c5644c",
    needs = ["glibc", "hicolor-icon-theme", "libglvnd", "libxcursor", "libxfixes", "libxkbcommon", "libxkbcommon-x11", "libx11", "wayland", "libadwaita", "gtk4", "xdg-utils"],
    description = "Fast and robust bootstrapper for Roblox that has many ease-of-use features.")
chaotic("vinegar-git", "1.9.4.r35.g617dc5f-1", "6fb5befa313be9e08fbaa83db9ef70175957552897df4e3569690cc17ba5d2e9",
    needs = ["glibc", "hicolor-icon-theme", "libglvnd", "libxcursor", "libxfixes", "libxkbcommon", "libxkbcommon-x11", "libx11", "wayland", "libadwaita", "gtk4", "xdg-utils"],
    description = "Fast and robust bootstrapper for Roblox that has many ease-of-use features.")
chaotic("vinyl-git", "6.5.3.r16.g40d8312-1", "d155c95c709bf09ea9d0dd1299166974314a6d0726648268fa0b33c7692e3790",
    needs = ["frameworkintegration", "kcmutils", "kcolorscheme", "kconfig", "kcoreaddons", "kdecoration", "kdoctools", "kguiaddons", "kiconthemes", "kirigami", "kwindowsystem", "libplasma", "qt6-declarative"],
    description = "Vinyl Theme for KDE Plasma 6")
chaotic("virtualbox-ext-oracle", "7.2.24-1", "76ef677d3953c0a15cd126a284ae866e5a71e292e3d5ab62fc4cdf85d55234ee",
    needs = ["virtualbox"],
    description = "Oracle VM VirtualBox Extension Pack")
chaotic("virtualbox-kvm", "20261021-1", "77ae5bb017172d4dbdea73ac9115c0d4507c9319262ed2a4c2de3b2f3ef3ff98",
    needs = ["curl", "gcc-libs", "glibc", "liblzf", "libpng", "libtpms", "libvpx", "libx11", "libxcursor", "libxext", "libxinerama", "libxml2", "libxmu", "libxt", "openssl", "procps-ng", "python", "qt6-base", "qt6-scxml", "qt6-tools", "sdl12-compat", "shared-mime-info", "zlib"],
    description = "Powerful x86 virtualization for enterprise as well as home use (KVM backend)")
chaotic("visual-studio-code-bin", "1.151.1-1", "999569af47e0884352a50a8c69e141c2b427d07997e8008cb639f6d5d7a46313",
    needs = ["libxkbfile", "gnupg", "gtk3", "libsecret", "nss", "gcc-libs", "libnotify", "libxss", "glibc", "lsof", "shared-mime-info", "xdg-utils", "alsa-lib"],
    description = "Visual Studio Code (vscode): Editor for building and debugging modern web and cloud applications (official binary version)")
chaotic("visual-studio-code-cli-bin", "1.151.1-1", "600d6657efb69a5c2ef8c8f8a4c2cfc57afbd5b337a594efe219f3b3164d0abd",
    description = "The Visual Studio Code Server is a service you can run on a remote development machine, like your desktop PC or a virtual machine (VM).")
chaotic("vita3k-git", "r4696.e2d52ccf8-1", "2b97d776e579bca8c96013e50c15e22cfc7c1b85feb4e14ecf554ea09cfbcf21",
    needs = ["openssl", "curl", "zlib", "qt6-base", "qt6-multimedia", "qt6-svg"],
    description = "Experimental PlayStation Vita emulator")
chaotic("vkbasalt", "0.3.2.10-1.1", "07c5b7354961b5a0fdfce9fa3a3fd82dbcdc3c49249b908fb1378786a1412451",
    needs = ["gcc-libs", "glslang", "libx11"],
    description = "A Vulkan post-processing layer. Some of the effects are CAS, FXAA, SMAA, deband.")
chaotic("vkbasalt-cli", "3.1.1-3.2", "9b059527809098519007ed6add58ce79779238abae77b9a1d4b3fc456277a0e2", arch = "any",
    needs = ["python"],
    description = "Command-line utility for vkBasalt")
chaotic("vkd3d-proton-mingw-git", "3.2.r4.gf5210c14-1", "6092a57f5808ad31ded324402d81ceac3341a47363c3064ae5662a1554fbb85f",
    needs = ["vulkan-icd-loader", "lib32-vulkan-icd-loader", "wine", "bash"],
    description = "Fork of VKD3D. Development branches for Protons Direct3D 12 implementation")
chaotic("vlc-git", "4.0.0.r40561.g7f7ecee-1", "58aa595165fa27cbddcf85536640be09d4222ca8650acd152bdf84ba70f4a532",
    needs = ["aribb24", "chromaprint", "faad2", "ffmpeg", "fontconfig", "freetype2", "fribidi", "gnutls", "harfbuzz", "libarchive", "libdvbpsi", "libebur128", "libidn", "libmad", "libmatroska", "libmpcdec", "libplacebo", "libsecret", "libupnp", "libxinerama", "libxml2", "libxpm", "qt6-base", "qt6-declarative", "qt6-svg", "rnnoise", "taglib", "xcb-util-keysyms", "libvpx", "x264"],
    description = "Multi-platform MPEG, VCD/DVD, and DivX player (monolithic)")
chaotic("vlc-plugin-lua-git", "4.0.0.r40561.g7f7ecee-1", "dcf1ba282b1941e28abf22912a0d89c4d8daee0f64da6a280bd3e6a45b34cee4",
    needs = ["libvlc", "lua"],
    description = "Multi-platform MPEG, VCD/DVD, and DivX player - Lua scripting plugins")
chaotic("vlc-plugin-luajit", "3.0.24-1", "d9105859b062bc0eb4f7da7e9c53d333f7d6c49edb74d3e60de1b35b60e64c42",
    needs = ["libvlc", "luajit"],
    description = "Multi-platform MPEG, VCD/DVD, and DivX player - Lua scripting plugins (LuaJIT)")
chaotic("vo-amrwbenc", "0.1.3-2.1", "b89840854a19cdf9ea036a48c1690c77cc9d3a34905530cd94793e90c9cd3aa2",
    needs = ["glibc"],
    description = "Library for the VisualOn Adaptive Multi Rate Wideband (AMR-WB) audio encoder")
chaotic("voacapl", "0.7.6-1.1", "ed15832729ac0afb142d385cddabbb165c121047fa8eff19d6d4e06f88d30515",
    needs = ["bash", "libgfortran"],
    description = "HF Propagation Prediction and Ionospheric Communications Analysis")
chaotic("volantes-cursors", "20220828.0-3.1", "cb373f0abc49b17e3a5ad03db8bb1060cde0bcc918443ee1e8cf26c0bf7ba9d7", arch = "any",
    description = "Cursors theme")
chaotic("volctl", "1.0.1-1", "db7302d14099a1fbe957effef7d5b7f7ed848daa0d05c08374f02267ef2972ee",
    needs = ["gtk4", "gtk4-layer-shell", "glib2", "cairo", "libpulse"],
    description = "Per-application volume control for GNU/Linux desktops")
chaotic("volta", "2.0.2-1", "fb8d4715545543f9975834a625c41627049599a0274337aa96d8339b9de16f7b",
    needs = ["gcc-libs", "glibc"],
    description = "The Hassle-Free JavaScript Tool Manager")
chaotic("vopono", "1.0.2-1", "f622790b4239ff4ce073ce25b2d22a2d2c0366f5e7f8d8baf29a937620fb31d5", arch = "any",
    description = "Run applications through VPN connections in network namespaces")
chaotic("vpaint-git", "1.7.r30.g58593fe-1.5", "d347b5fc8d3ffe49dbc4973c41070fff30ad8b4aaef824b46991e3cf1309e53d",
    needs = ["glu", "qt5-base", "libxkbcommon-x11"],
    description = "VPaint is an experimental vector graphics editor based on the Vector Animation Complex technology. (git version)")
chaotic("vr-video-player", "r137.0410062-1.1", "afb47d34bc0178e22bb290db42f21a96a7d6507da00056a1f750aa306a52009b",
    needs = ["glm", "glew", "sdl2-compat", "openvr", "libx11", "libxcomposite", "libxfixes", "mpv", "xdotool"],
    description = "A virtual reality video player for Linux")
chaotic("vrcx-git", "2026.11.14.r74.gd3a4de5-1", "1d89a1e254f6cc680e2cea551e934a62fdf3b721a63a8d721a6828243cabbf81",
    needs = ["dotnet-runtime", "gtk3", "nss", "libxss", "libxrandr", "alsa-lib"],
    description = "Friendship management tool for VRChat")
chaotic("vscodium", "1.143.17232-1", "af0ee7cfb3e8ea7a80289a858825c9a2a713e987ec65b1caddab9c61c08a1204",
    needs = ["fontconfig", "libxtst", "gtk3", "cairo", "alsa-lib", "nss", "libnotify", "libxss", "glibc", "libxkbfile"],
    description = "Free/Libre Open Source Software Binaries of VSCode (git build from latest release).")
chaotic("vscodium-electron", "1.143.17232-1", "ee1bdb3390314039ed0fa55b2a65b0ba014a8d77e330d72908046b173682575a",
    needs = ["electron42", "libsecret", "libx11", "libxkbfile", "ripgrep", "nodejs", "python-fonttools", "python", "perl", "webkit2gtk-4.1", "util-linux-libs", "glibc", "dbus", "gtk3", "curl", "libsoup3", "openssl", "glib2", "libgcc", "libstdc++", "bash"],
    description = "VS Code without MS branding/telemetry/licensing. - System-wide Electron edition")
chaotic("vscodium-marketplace", "1.116.02821-1", "3ee23479cf6a8ce46bc064d7970a52c414f217d93b0fca5d35ee57ddfea1ff37", arch = "any",
    needs = ["vscodium", "python"],
    description = "Enable vscode marketplace in vscodium")
chaotic("vt-cli", "1:1.3.1-1", "cde31c9518080e6c167bb5134369b778649cdc98c62d55f64dfa71004c9eb77e",
    needs = ["glibc"],
    description = "VirusTotal Command Line Interface")
chaotic("vulkan-low-latency-layer-git", "0.2.0.r1.g3138b14-1", "7f8f92fb6b37df6c4397045c1457162b3a6b497fba7285497675cbca90857a54",
    needs = ["glibc", "libstdc++", "libgcc"],
    description = "Vulkan layer for hardware agnostic input latency reduction")
chaotic("vulkan-memory-allocator", "3.5.0-1", "6996ef101abe3848f4aa4ff8dd919b241999125c59a7a50503e6af5952f6b455", arch = "any",
    needs = ["vulkan-headers"],
    description = "Easy to integrate Vulkan memory allocation library")
chaotic("vulkan-nouveau-git", "26.3.2.r5828.g2cb8e8d-1", "f77ae2e24132dd82215230334c6b8d525b9cf78a8b1620eed3b271f025a4637e",
    needs = ["libdisplay-info", "libdrm", "libelf", "libxcb", "libxshmfence", "libx11", "spirv-tools", "systemd-libs", "vulkan-icd-loader", "wayland", "zlib", "zstd"],
    description = "Nouveau Vulkan (NVK) Mesa driver with some additions (Git version)")
chaotic("vundle-git", "0.10.2.r77.g5548a1a-1.1", "ce33e14e27add8d0fa134677eed9c9d7aa9bdc61ceba225bf947695d8f04b4e0", arch = "any",
    needs = ["vim"],
    description = "Plug-in manager for Vim")
chaotic("vvenc", "1.14.0-1.1", "fa36fbb5a0fdcad02b3b2eca44f833b2af43888c4b07f00b5096242a9d5a5aab",
    needs = ["gcc-libs", "glibc"],
    description = "A H.266/VVC (Versatile Video Coding) encoder")
chaotic("wails", "3.1.0-1", "47ac03935a2107378ecc4416fbc7507455f3b57baec67cbd7ea7652b20a20242",
    needs = ["glibc", "npm", "gtk4", "webkitgtk-6.0"],
    description = "Create desktop apps using Go and Web Technologies")
chaotic("walk", "1.13.0-1", "9105dec2cfef3067c1b3a050d773151e3078c52e150c9efaf50faada720c1f18",
    needs = ["glibc"],
    description = "Terminal file manager")
chaotic("wallust-git", "3.5.2.r142.ga09480b-1", "a10f804bdf8c99e7756b9ca767fb2ed8d5f751d8a073c24f1e5f72187d3098cf",
    needs = ["libgcc"],
    description = "Generate colors from an image")
chaotic("wanpipe", "7.0.39-1.7", "d3a7b4638a9bcad3bbb10b8b84b1275ab25b6eaf7cbfc46a87b5dae5da49ff03",
    needs = ["dahdi-linux-git", "glibc", "linux", "ncurses", "net-tools"],
    description = "Sangoma WANPIPE drivers and utilities for DAHDI")
chaotic("wasi-compiler-rt21", "21.1.6-1", "d57845b147a5d1320cdaef2884414593917c3e93dcb2f478f84cd54bffaa0947", arch = "any",
    needs = ["wasi-libc"],
    description = "WASI LLVM compiler runtime (LLVM 21)")
chaotic("waterfox", "6.7.10-1", "b8fcfdd280f86fffee46c80e73e6ea546c907314b70a3dcc57144319c3d058cf",
    needs = ["dbus", "ffmpeg", "gtk3", "libxss", "libxt", "mailcap", "gnu-free-fonts", "libffi", "libjpeg-turbo", "libpipewire", "pixman", "libvpx", "libwebp", "zlib", "nspr", "nss"],
    description = "A customizable, privacy‑focused web browser")
chaotic("waveterm", "0.14.5-1", "59e82346bfacab29c3f92ed7486b4f055422b64d11062668122e23296ddff334",
    needs = ["electron41"],
    description = "An open-source, cross-platform terminal for seamless workflows.(Use system-wide electron)")
chaotic("wayback-x11-git", "0.3.r24.gefc08e9-1", "e79bed83f4309c3056d2d1ec6424e4c8b30dfcb94d8da133caafcc333d3f346b",
    needs = ["wlroots0.20", "libxkbcommon", "xorg-xwayland"],
    description = "An experimental X compatibility layer for Wayland")
chaotic("waybar-git", "0.16.0.r36.g5be86bc-1", "7395a4ca7bf7ff7f4b9e277adebb858f060bd0a336b24b3d1feee22ab7db02e3",
    needs = ["fmt", "gtk-layer-shell", "gtkmm3", "jack2", "jsoncpp", "libdbusmenu-gtk3", "libevdev", "libinput", "libmm-glib", "libmpdclient", "libnl", "libpulse", "libsigc++", "libwireplumber", "libxkbcommon", "playerctl", "sndio", "spdlog", "upower", "wayland", "libcava", "gpsd", "atkmm", "cairomm", "gtk3", "libpipewire", "libudev"],
    description = "Highly customizable Wayland bar for Sway and Wlroots based compositors")
chaotic("waybar-module-pacman-updates-git", "0.2.15.r1.gafd5613-1", "fb8e98f9b496f2c9bd860922a45ecbf0f59c8898434a1d0e88eed33a7c27f9b5",
    needs = ["waybar", "pacman", "pacman-contrib", "curl", "openssl"],
    description = "Waybar module for Arch to show system updates available")
chaotic("waydroid-alt", "1.6.3-2.2", "d371404a2ffc3a3198be44a930ab87a8784d93c58f5a0e5515e74269c59ee58e", arch = "any",
    needs = ["python-dbus", "dnsmasq", "gtk3", "lxc", "nftables", "pulse-native-provider", "python", "python-gbinder", "python-gobject"],
    description = "A container-based Android system - with desktop menu creation disabled")
chaotic("waydroid-git", "1.6.3.r11.gc75abd0-1", "298c6756fb39ce8fe430f9490200a42fbb26a78c6a727ed43244edea4119d7b5", arch = "any",
    needs = ["lxc", "python-gbinder", "python-gobject", "nftables", "dnsmasq", "gtk3", "python-dbus", "python"],
    description = "A container-based Android system")
chaotic("waydroid-helper", "0.3.3-1", "697bcdfb5ede3230fdbe6bde55001fbf6d770a0506562330e5dd7f6f18abd315",
    needs = ["android-tools", "fakeroot", "polkit", "unzip", "waydroid", "python", "python-aiofiles", "python-cairo", "python-dbus", "python-gobject", "python-httpx", "python-pywayland", "python-yaml", "gtk4", "libadwaita", "librsvg", "libshumate", "vte4", "cairo", "glib2", "glibc", "graphene", "hidapi", "libdrm", "libevdev", "libgcc", "libgudev", "libx11", "libxkbcommon", "libxkbcommon-x11", "pixman", "wayland", "wlroots0.20"],
    description = "GUI for Waydroid configuration, extensions, embedded windows and gamepad mapping")
chaotic("waydroid-image", "20.0.20261022-1", "584e7f614cb82be23d3f8db795208a658bc746930eef9c262c1945ca56aba180",
    description = "LineageOS-based Android images for Waydroid")
chaotic("waydroid-image-gapps", "20.0_20260927-1", "051b50d60be69a7e4e8f177c7008a72f3313537aaf3c370e7dbaef13e9bd077d",
    description = "LineageOS-based Android images for Waydroid - with GAPPS")
chaotic("waydroid-script-git", "r191.4a50dab-1", "b8f59b007a381d46a0d1b248f0a602b9ba5e3284f7a6914f51deb17ba972d599", arch = "any",
    needs = ["python-requests", "python-tqdm", "python-inquirerpy", "python-dbus", "lzip", "sqlite", "waydroid", "python"],
    description = "Python Script to add OpenGapps, Magisk, libhoudini translation library and libndk translation library to waydroid")
chaotic("wayfire-git", "0.11.0.r60.gc23387e-1", "f15d1651ee9887b99e939f688eee00b55e5c68f23bba5d8a3240cf742df0c25b",
    needs = ["cairo", "pango", "libdrm", "libevdev", "libglvnd", "libjpeg-turbo", "libpng", "libxkbcommon", "pixman", "polkit", "seatd", "xorg-xwayland", "wayland", "yyjson", "libinput", "glib2", "systemd-libs", "libxcb", "glm", "pkgconf", "xcb-util-errors", "xcb-util-renderutil", "xcb-util-wm", "wayland-protocols", "libdisplay-info", "wlroots0.20"],
    description = "3D wayland compositor")
chaotic("wayfreeze-git", "0.2.1.r0.g59ac913-1", "0d3c46922572630065ad5f5ba0730edacdf0514c53fbe7fe73e644cfd1a1ff5d",
    needs = ["wayland", "libxkbcommon"],
    description = "Tool to freeze the screen of a Wayland compositor")
chaotic("wayland-chromium", "1.26.0-1.2", "e10d8f11d81f40991ebef3e4ca8a0f83da23e4d3364fd27c63d4a4b3a0cd4ccd",
    needs = ["glibc", "libffi", "expat", "libxml2", "default-cursors"],
    description = "A computer display server protocol (with Chromium patches)")
chaotic("wayland-git", "1.26.0.r16.gf2ecaa6-1", "d68ac558a415b97d5ab1edb4f795ed402bf65bd134294d87b14fc7c6e2d4fe2a",
    needs = ["default-cursors", "expat", "glibc", "libffi", "libxml2"],
    description = "A computer display server protocol")
chaotic("wayland-protocols-git", "1.50.r2.g18c75ca-1", "157ba6b807cae485dfc6fd4d9d0dbcc3eca98d93f8e6b7a97c9c68cceee5f7d1", arch = "any",
    description = "Wayland protocols that add functionalities not available in the core protocol")
chaotic("waynergy-git", "r330.ad49be7-1", "25815938bd870c2947c0c42c73819e781f613391b26ee0ed62a32aceeee1fdd8",
    needs = ["wayland", "libxkbcommon", "libretls"],
    description = "Synergy client for wayland compositors")
chaotic("waypaper-git", "2.9.r7.gc2f07eb-1", "54aecefc641921117d94c5eec4f65fa17a6b1b9963ae23e6d94c7c320a0f6f7b", arch = "any",
    needs = ["gtk3", "gdk-pixbuf2", "python-gobject", "python-imageio", "python-imageio-ffmpeg", "python-pillow", "python-platformdirs", "python-screeninfo"],
    description = "GUI wallpaper setter for Wayland and Xorg window managers. It works as a frontend for popular wallpaper backends like swaybg, swww, wallutils, hyprpaper and feh.")
chaotic("waypipe-git", "0.11.3.r17.g243ac16-1", "cb9c822cceb63f6b9fc8a4502c13bc7e3cc8a5edbeb2541b941e19667f9e150f",
    needs = ["lz4", "zstd", "vulkan-icd-loader", "mesa", "ffmpeg"],
    description = "A proxy for Wayland protocol applications; like ssh -X")
chaotic("wayshot", "1.6.0-1", "9afbdd4212a3d426b46ccad4bea51feecf02070c6eb40c877c2050dedd3273e9",
    needs = ["gcc-libs", "glibc", "cairo", "pango", "glib2", "libdrm", "mesa", "wayland"],
    description = "Screenshot tool for wlroots compositors")
chaotic("waysip", "0.7.0-1", "94fc9fd27155c9c3b0d0e3b0f245cb7b328a7470efb7c47bdb6c734bbdee4e5b",
    needs = ["wayland", "pango", "cairo", "glib2"],
    description = "A wayland-native, blazing-fast area selection tool")
chaotic("wayvr-git", "26.12.0.r16.b94c254-1", "a5c0cf5b5e0661e193ecc993f8d76ff76a4edab4f9eca1fa269da5f0ff750288",
    needs = ["glibc", "libxkbcommon", "libxkbcommon-x11", "hicolor-icon-theme", "libx11", "libstdc++", "libxcb", "libinput", "libxrandr", "libgcc", "dbus", "libpipewire", "alsa-lib", "openxr", "openvr", "dav1d", "systemd-libs", "libxext", "vulkan-icd-loader", "xwayland-satellite"],
    description = "Your way to enjoy VR on Linux! Access your Wayland/X11 desktop from SteamVR/Monado (OpenVR+OpenXR support)")
chaotic("waywallen", "0.7.1-1", "05ca6a8af5a0fc6244c925ed2a982dbf22f242e5fb366785b48a4a772e771795",
    needs = ["libgcc", "libstdc++", "glibc", "ffmpeg", "mesa", "sqlite", "vulkan-icd-loader", "wayland", "libx11", "libxcb", "libxext", "libxkbcommon", "libxrandr", "libxrender", "fontconfig", "harfbuzz", "freetype2", "expat", "icu", "openssl", "glslang", "zstd", "lua", "hicolor-icon-theme"],
    description = "Wallpaper Manager for Linux.")
chaotic("waywallen-display", "0.4.10-1", "97917bf439a58f09d89726f323d5df3b53a65dfe2becf117430a545568b0bd74",
    needs = ["libgcc", "libstdc++", "glibc"],
    description = "Desktop integration for the waywallen wallpaper daemon.")
chaotic("wcc", "0.0.11-1.1", "668a8c52c8e2047405af2436f193191addc2055be68825e6f23e8d8db6d3a91f",
    needs = ["capstone", "glibc", "binutils", "zlib", "libelf", "lua53"],
    description = "The Witchcraft Compiler Collection")
chaotic("wd719x-firmware", "1-9", "0f1f08e7ece3e0fcd40176acb6207dd4b4d10e89b6eb65013728615dae36490c", arch = "any",
    description = "Firmware for Western Digital WD7193, WD7197, and WD7296 SCSI cards")
chaotic("wdisplays-git", "1.1.r118.g4879651-1", "223e3f1ccf4273bf7cefb35598d90812deff5985ceeabd4d0f2634b4030af586",
    needs = ["gtk3"],
    description = "GUI display configurator for wlroots compositors")
chaotic("web-ext", "10.10.0-2", "2c6a7d2ad232314dba23ffc2f2dffcd15beb981a597da6a3c88134b2751f245d", arch = "any",
    needs = ["nodejs"],
    description = "A command line tool to help build, run, and test web extensions")
chaotic("webapp-manager-git", "1.4.10.r0.g7af47dd-1", "34bdaffe15592652a4303a085d59f048ab422c5d7ec44c6ceefe46b792251c07", arch = "any",
    needs = ["dconf", "gtk3", "python-beautifulsoup4", "python-configobj", "python-gobject", "python-pillow", "python-setproctitle", "python-tldextract", "xapp", "xapp-symbolic-icons"],
    description = "Run websites as if they were apps.")
chaotic("webcamoid", "10.0.0-2", "acfe55b0a1bb16c9c3eaee34796e2591fe617acd359dca121475cb4ead33d028",
    needs = ["qt6-declarative", "qt6-svg"],
    description = "Webcamoid is a full featured webcam capture application.")
chaotic("webcord", "4.14.0-1", "9f8ea0ab50bb1cb38e295a342219c7b283b7ef25fc280bfa33fa01a62450d395", arch = "any",
    needs = ["electron43"],
    description = "A Discord client implemented directly without Discord API")
chaotic("webmin", "2.670-1", "2d49cf1c244c24c1f387ea686956e05dda9b05931fd8da1dca8337593fe4607e", arch = "any",
    needs = ["perl", "perl-net-ssleay", "perl-authen-pam", "perl-encode-detect", "openssl"],
    description = "A web-based administration interface for Unix systems")
chaotic("wezterm-git", "20240203.110809.r1020.ge832d45-1", "931b6476867e91078f9b1b98db9ca1a0a0aec920cf34fc990d18ce8f3ea36b99",
    needs = ["fontconfig", "glib2", "libgit2", "libssh2", "libx11", "libxcb", "libxkbcommon", "libxkbcommon-x11", "openssl", "ttf-jetbrains-mono", "ttf-roboto", "wayland", "xcb-util", "xcb-util-image", "zlib"],
    description = "A GPU-accelerated cross-platform terminal emulator and multiplexer")
chaotic("wf-osk-git", "r14.c305f8d-1.1", "3b6966d53d54eac54f9e8cc9e1d6466f7e07fabebdd00eeca0155891a645ed9b", arch = "any",
    needs = ["wayland-protocols", "gtkmm3", "gtk-layer-shell"],
    description = "A very, very basic on-screen keyboard for wayland using gtkmm, virtual-keyboard-v1 and layer-shell protocols")
chaotic("wget2", "2.3.0-1", "4d070f0ab4f39a4aed11dbad9f6ddc167698067702b3e3bb86e7af77519a2ed1",
    needs = ["glibc", "pcre2", "libidn2", "zstd", "brotli", "xz", "zlib", "gpgme", "bzip2", "libnghttp2", "libpsl", "lzlib", "gnutls", "ca-certificates"],
    description = "GNU Wget2 is the successor of GNU Wget, a file and recursive website downloader(without docs)")
chaotic("whalebird", "6.3.1-1", "065ce09b039f47874e6b721b6dcfbd224054e189d2b2066dd8524ddbc700868c",
    needs = ["electron44"],
    description = "Single-column Fediverse client for desktop")
chaotic("whisparr-nightly-bin", "2.3.0.develop.453-1", "13842657474b74e086d4e9e7f48c03052f0415eda7eb7d0dcf826c911b51fa26",
    needs = ["gcc-libs", "glibc", "sqlite", "zlib"],
    description = "Adult movie organizer/manager for usenet and torrent users (nightly builds)")
chaotic("whisper-cpp-git", "1.9.6.r305.gc331e9c-1", "e33a671b598d8240dc35018ca56b13c7e26f9b390b99e56b721ba8a575a4827f",
    needs = ["ffmpeg", "ggml"],
    description = "Port of OpenAI's Whisper model in C/C++")
chaotic("whoogle", "1.2.4-2", "c1774346970db41ebc605ea0f3bcebd4497463f9f60ed23a190d504525321a2b",
    needs = ["python"],
    description = "A self-hosted, ad-free, privacy-respecting metasearch engine")
chaotic("whoogle-git", "1.2.4.r9.g0543f86-1", "b80875c4e90ca32124acc42d98084b8c6203a6daad7827e293f3ab17fa971d7f",
    needs = ["python"],
    description = "A self-hosted, ad-free, privacy-respecting metasearch engine")
chaotic("wideriver", "1.4.0-1", "15c7754f00de3ff9383235c2d2652d2a18e4d22459f09d23a927cca2bac7c469",
    needs = ["wayland", "river-classic", "libinput"],
    description = "tiling window manager for the river-classic wayland compositor")
chaotic("winboat", "0.9.2-1", "11c602418f488c8cb36a48923b6e08f56e609027cbb00702a7f72a3f3d277170",
    needs = ["alsa-lib", "freerdp", "gtk3", "nss"],
    description = "Run Windows apps on Linux with seamless integration")
chaotic("winbox", "4.5-1", "862ccfc8771e1049315401007e42a6286bddcab6e75acf0635f8937ee13e7e11",
    needs = ["fontconfig", "freetype2", "glibc", "libglvnd", "libxcb", "libxkbcommon", "libxkbcommon-x11", "xcb-util-image", "xcb-util-keysyms", "xcb-util-renderutil", "xcb-util-wm", "zlib"],
    description = "Mikrotik RouterOS GUI Configurator")
chaotic("wine-git", "11.23.r298.gc8cb728-1", "1855765e49ba4e48d49188538b4b90fc15bddc946a2fe1076d28968373495bc7",
    needs = ["alsa-lib", "fontconfig", "freetype2", "gettext", "gnutls", "gst-plugins-base-libs", "libpcap", "libpulse", "libxcomposite", "libxcursor", "libxi", "libxinerama", "libxkbcommon", "libxrandr", "ocl-icd", "pcsclite", "sdl2-compat", "unixodbc", "v4l-utils", "wayland", "desktop-file-utils", "libgphoto2"],
    description = "A compatibility layer for running Windows programs")
chaotic("wine-installer", "5.0.3-2.5", "cda835e342d68fceb98602a863500b808823fa8a40a189ff0e8af99b6bd390bd",
    needs = ["wine", "winetricks"],
    description = "A metapackage that provides desktop files and menus to WINE")
chaotic("wine-staging-git", "11.23.r298.gc8cb728-1", "8deff235cdb9e8fd3a7804adac710c0931ead2d83d227c2e84851a5a185f60cb",
    needs = ["alsa-lib", "fontconfig", "freetype2", "gettext", "gnutls", "gst-plugins-base-libs", "libpcap", "libpulse", "libxcomposite", "libxcursor", "libxi", "libxinerama", "libxkbcommon", "libxrandr", "ocl-icd", "pcsclite", "sdl2-compat", "unixodbc", "v4l-utils", "wayland", "desktop-file-utils", "libgphoto2"],
    description = "A compatibility layer for running Windows programs")
chaotic("wineasio", "1.3.0-2.2", "83f5d58d402c7bcf0c99d999f5bc07ff8eab67f65e21a62a2fde87f086815649",
    needs = ["jack2", "python-pyqt6", "realtime-privileges", "wine"],
    description = "ASIO driver implementation for Wine")
chaotic("winegui", "4.5.1-1", "f4d59fb6d0a2e527854bbad9a896d921e32cbeb5884a642213da37ee424b6953",
    needs = ["cabextract", "gtkmm-4.0", "7zip", "unzip", "util-linux", "wget", "wine", "zenity", "tar", "xz", "python"],
    description = "A user-friendly WINE graphical interface (build from source)")
chaotic("winetricks-git", "20260125.r44.gf3890f67-1", "89c3eba3144eb689a8e5dde9bcd0fc60733256ba654d4879c3de0404590c75a5", arch = "any",
    needs = ["wine", "cabextract", "unzip"],
    description = "Script to install various redistributable runtime libraries in Wine.")
chaotic("wired", "0.10.7-1", "9b0add559cd5be3204b94a321f005634eea404b9e1d812961691b46b457e217d",
    needs = ["dbus", "cairo", "pango", "glib2", "libx11", "libxss"],
    description = "Lightweight notification daemon with highly customizable layout blocks, written in Rust.")
chaotic("wivrn-dashboard", "26.11-1", "f4c7495d8ac92f6246612128e55a3669969f6d684f0f89e5a5b886c99e192842",
    needs = ["boost-libs", "glibc", "hicolor-icon-theme", "kcoreaddons", "ki18n", "kiconthemes", "kirigami", "kirigami-addons", "libgcc", "libstdc++", "polkit", "qcoro", "qqc2-desktop-style", "qt6-base", "qt6-declarative", "wivrn-server"],
    description = "A wireless Monado-based OpenXR runtime for standalone headsets.")
chaotic("wivrn-server", "26.11-1", "1dc0770d4f4151bc7a1b263407d06e69e1984dedd539fb60f86552f47a764b8a",
    needs = ["avahi", "boost-libs", "cairo", "ffmpeg", "glib2", "glibc", "libarchive", "libbsd", "libgcc", "libglvnd", "libnotify", "libpipewire", "libpng", "librsvg", "libstdc++", "libx11", "libxcb", "openssl", "systemd-libs", "vulkan-icd-loader", "x264"],
    description = "A wireless Monado-based OpenXR runtime for standalone headsets.")
chaotic("wl-clipboard-rs", "0.9.3-1", "1043f2688fb3d432f9ef947d18b3694238898f35a4092da3710718b73a15876b",
    needs = ["gcc-libs"],
    description = "A safe Rust reimplementation of the Wayland command-line copy/paste utilities")
chaotic("wl-clipboard-x11", "5-1.1", "2557c459cd619e25c743143d357be782e19dc9c6b35677141095310db3cf46a8", arch = "any",
    needs = ["wl-clipboard"],
    description = "A wrapper to use wl-clipboard as a drop-in replacement to X11 clipboard tools")
chaotic("wl-screenrec", "0.3.3-2", "ea94065b3a6e712d99822db9da35e40f0110b69df32e220b2bc03ed8a9b49a88",
    needs = ["ffmpeg", "mesa", "gcc-libs", "glibc"],
    description = "High performance hardware accelerated wlroots screen recorder")
chaotic("wl-vapi-gen", "1.1.0-3", "3331a8b204af95344600f32ff71235689100c0f64e80259b1d8649a96a449aa6", arch = "any",
    needs = ["python"],
    description = "Generate vala bindings for wayland protocols")
chaotic("wld-git", "r176.beceef2-1", "be23153011bef90956c97a37142063c4e3381b83fab2c2fdcc50357e40b6f3b7",
    needs = ["wayland", "libdrm", "fontconfig", "freetype2", "pixman", "glibc"],
    description = "A primitive drawing library targeted at Wayland")
chaotic("wlr-randr-git", "0.4.1+11+g3eac217-1", "9c650e117dca11c69c51e5c4ccdc301ee772c95d72ceb553e12ee44b809c1893",
    needs = ["wayland"],
    description = "Utility to manage outputs of a Wayland compositor (latest git version)")
chaotic("wlrobs-hg", "r76.dfb08ebd2365-1", "5ab3203e0366dbb5db2774733bbac3d9732b5f8af4c1d1b6d16e24deb5c59818",
    needs = ["obs-studio"],
    description = "An obs-studio plugin that allows you to screen capture on wlroots based wayland compositors")
chaotic("wluma", "5.0.4-1", "03787b83fffb7ccf4eaba00881ec82b1317e4aaf31b8dd2b319a3e9423826106",
    needs = ["dbus", "vulkan-icd-loader", "systemd-libs", "glibc", "libgcc", "v4l-utils", "libpipewire"],
    description = "Automatic brightness adjustment based on screen contents and ALS")
chaotic("woeusb", "5.2.4-1.1", "ac6f9da79b383e10c197d0b08d34cf763735387e30710c1f2239230bb7d63b87", arch = "any",
    needs = ["dosfstools", "grub", "ntfs-3g", "parted", "wget", "wimlib"],
    description = "A Linux program to create Windows USB stick installer from a Windows DVD or an image")
chaotic("woeusb-ng", "0.2.12-4", "1f81d56cb53d2bd96cf53d82c4ea3e5188e273c5f2b74776dd04e38153da3590", arch = "any",
    needs = ["parted", "dosfstools", "ntfsprogs", "grub", "7zip", "python", "python-pip", "python-wxpython", "xdg-utils", "python-termcolor"],
    description = "Simple tool that enable you to create your own usb stick with Windows installer.")
chaotic("woff2-material-symbols-variable-git", "4.0.0.r167.g50f06031-1", "1ad3c82d3b01f66ba48602c133717324026bcad8e4c5bb0c085109d2a77f79c2", arch = "any",
    description = "Material Design icons by Google - variable fonts")
chaotic("wolfssl-jni", "5.9.6-1", "23c03d4ad16779e492ec21ee6920c5aab2abce3a872c9f862e112a980bc395e2",
    needs = ["bash", "glibc"],
    description = "Lightweight, portable, C-language-based SSL/TLS library (with jni support)")
chaotic("woof-doom", "16.0.0-1", "f2e8635fb8a8837d034308191224586764ae3a5cdec196d93179f59fda182309",
    needs = ["sdl3", "openal", "alsa-lib", "libebur128", "libsndfile", "libspng", "miniz", "yyjson", "fluidsynth", "libxmp"],
    description = "Woof! is a continuation of Lee Killough's Doom source port MBF targeted at modern systems")
chaotic("woof-doom-git", "16.0.0.r183.g9976a3d-1", "241ef6c01e99a05cb3c4e9086c0dcd544bf0669efa1bcdb6bc78604bbf49ff49",
    needs = ["alsa-lib", "hicolor-icon-theme", "libebur128", "libsndfile", "openal", "sdl3", "sdl3_net"],
    description = "Doom port remaining faithful to Lee Killough's MBF on DOS")
chaotic("wordcraft", "0.21.0-1", "fe0e7b07b8979c96d1519775e60bb63fbffd7d5b8f89d98e56bec6332f4cc111",
    needs = ["glibc", "harfbuzz", "hicolor-icon-theme", "libgcc"],
    description = "vibe coded clean-room reimplementation of Microsoft Word")
chaotic("wowup-cf-beta-bin", "2.24.1beta5-1", "d7f1dea9789daaa635d7fb6250f38345fab4048b5006b52678b9dd24988216f8",
    needs = ["alsa-lib", "gtk3", "hicolor-icon-theme", "mesa", "nss", "systemd-libs", "xdg-utils"],
    description = "WowUp the World of Warcraft addon updater (with CurseForge support) - Beta version")
chaotic("wowup-cf-bin", "1:2.25.5-1", "6a18121a6574411c454c6df650a2b27aeec760d4335ee3786d7ce7ecc7f162da",
    needs = ["alsa-lib", "gtk3", "hicolor-icon-theme", "mesa", "nss", "systemd-libs", "xdg-utils"],
    description = "WowUp the World of Warcraft addon updater (with CurseForge support)")
chaotic("wps-office", "12.1.2.29183-1.2", "d041dddbf115841b8bf8f6a2027d99b7bacf7f315d05e02fb212bfa205202950",
    needs = ["fontconfig", "xorg-mkfontscale", "libxrender", "desktop-file-utils", "shared-mime-info", "xdg-utils", "glu", "sdl2-compat", "hicolor-icon-theme", "libxss", "sqlite", "libtool", "libxslt", "libjpeg-turbo"],
    description = "Kingsoft Office (WPS Office) - an office productivity suite")
chaotic("wps-office-all-dicts-win-languages", "11.1.0.11704-0.1", "498f9e5641f4a992e6349a70cabe83386e736520f76c7c4c5997fab1d6b49633", arch = "any",
    needs = ["wps-office"],
    description = "All Spelling Languages of Windows Version WPS Office Multilingual User Interface (MUI) for use on Linux")
chaotic("wps-office-cn", "12.1.2.30327-3", "d5e5c91d2ad38be83ad96c87c7dba0e420aaa94a1e563f61866bc6ca330e0f71",
    needs = ["fontconfig", "xorg-mkfontscale", "libxrender", "desktop-file-utils", "shared-mime-info", "xdg-utils", "glu", "sdl2-compat", "libpulse", "hicolor-icon-theme", "libxss", "sqlite", "libtool", "libxslt", "libjpeg-turbo"],
    description = "Kingsoft Office (WPS Office) CN version - an office productivity suite")
chaotic("wps-office-fonts", "1.0-2.1", "369e6916255a6e260a9a9e769c2ee1040c783fe7acacb1fb96afa5907cc46e8e", arch = "any",
    needs = ["fontconfig", "xorg-mkfontscale"],
    description = "The wps-office-fonts package contains Founder Chinese fonts")
chaotic("wps-office-mime", "12.1.2.29183-1.2", "97fb0af51f36e3f888d3f5e2a6e05e60e3c729c886cf48412e2c762d1c32c426", arch = "any",
    needs = ["shared-mime-info"],
    description = "Mime files provided by Kingsoft Office (WPS Office)")
chaotic("wps-office-mime-cn", "12.1.2.30327-3", "b5074e1ba5d3082345543536b8917aa7da8c6e8da05db349f48062d33595d943", arch = "any",
    needs = ["shared-mime-info"],
    description = "Mime files provided by Kingsoft Office (WPS Office) cn version")
chaotic("wps-office-mui-zh-cn", "12.1.2.30327-3", "167db93ae3fdf97afcfbb343528bfafc84c7e03c369669cea2023fefb5f38541", arch = "any",
    description = "Chinese (Simplified) mui package for WPS Office")
chaotic("write_stylus", "jul.2025-2", "d80ee802908755c51fdda72746b1288dea955be9d6cf1aef84d07302922ef957",
    needs = ["sdl2-compat", "pugixml", "libxi"],
    description = "Write(orignal name) - A word processor for handwriting")
chaotic("wrk", "4.2.0-3.1", "54fd06f6941c0a73546f7f6f878f50070e52097a305dac8b7ff8f75bc7118a4c",
    needs = ["openssl", "luajit"],
    description = "Modern HTTP benchmarking tool")
chaotic("wsdd-native", "1.28-1", "b68f65bcef1252cd28d31b63aa066e82b5cdd54ba89bea0fceaa7148a97e24dc",
    needs = ["glibc", "libstdc++", "libgcc"],
    description = "WS-Discovery Host Daemon. Makes your machine visible in the Network view of Windows Explorer")
chaotic("wsjtx-improved-al-qt6", "3.2.1+261010-1", "966b92c0f3fe55f4b54444a5ea9e046a0353573f9083e6daa195308c1f9b32cc",
    needs = ["fftw", "hamlib", "boost-libs", "libusb", "qt6-base", "qt6-multimedia", "qt6-serialport", "qt6-websockets"],
    description = "Software for Amateur Radio Weak-Signal Communication (JT9 and JT65) - WSJT-X Improved by DG2YCB, Alternative")
chaotic("wsjtx-improved-qt6", "3.2.1+261010-1", "510908ff2af710e43ee1342716822c6d012fb8a86c63eff58cc52d3ce9c685bc",
    needs = ["fftw", "hamlib", "boost-libs", "libusb", "qt6-base", "qt6-multimedia", "qt6-serialport", "qt6-websockets"],
    description = "Software for Amateur Radio Weak-Signal Communication (JT9 and JT65) - WSJT-X Improved by DG2YCB, Standard")
chaotic("wsjtx-improved-widescreen-qt6", "3.2.1+261010-1", "39e39fdaeb77a02996fe4758c165e0dc25a32d43f93f811294f21c468b96bb51",
    needs = ["fftw", "hamlib", "boost-libs", "libusb", "qt6-base", "qt6-multimedia", "qt6-serialport", "qt6-websockets"],
    description = "Software for Amateur Radio Weak-Signal Communication (JT9 and JT65) - WSJT-X Improved by DG2YCB, Widescreen")
chaotic("wstunnel", "11.1.0-1", "c55cc804787e19c8d240ffa8305e40d7753ea1682de4609f4a2bcb80f9b3b278",
    needs = ["glibc", "gcc-libs"],
    description = "tunnel all your traffic over Websocket or HTTP2")
chaotic("wuffs-static-git", "0.3.3.r599.g9d8285b-1", "1b82c9082810fabc4f27de564a49eb854b03153a2dcd802d937f678fb96f7611",
    description = "Wrangling Untrusted File Formats Safely")
chaotic("wvkbd", "0.21-1", "72e30f86e3d9504c03cd8d66b3756d00dc9923d17d4bb2895fb5d323f6038623",
    needs = ["wayland", "pango", "cairo", "glibc"],
    description = "On-screen keyboard for wlroots")
chaotic("wxformbuilder", "4.2.1-1.2", "6ca0bdaffb9260547b243309aec013f83b32eacff77e2c5f703711873d656176",
    needs = ["wxwidgets-gtk3", "boost"],
    description = "RAD tool for wxWidgets GUI design")
chaotic("wxmaxima", "26.12.1-1", "5a440ef3d702804234158c9c1ee3470cdc8bc933aab2c3841303c868003b6fc1",
    needs = ["maxima", "webkit2gtk-4.1", "wxwidgets-gtk3"],
    description = "A document based interface for the computer algebra system Maxima")
chaotic("wxwidgets-static", "3.4.0-1", "d0e3468b5ba7ce8a14a03c6c669aa3afc352e5b6933506a249c8e8b4edc65a97",
    description = "wxWidgets suite, static libs")
chaotic("x2goclient", "4.1.2.3-1.5", "3b3b7e9af852ac145f4e607a316601018c6f0d69b2f2e0fd5abd030b7480f5ef",
    needs = ["qt5-x11extras", "qt5-svg", "libldap", "libcups", "nxproxy", "libssh", "libxpm", "hicolor-icon-theme"],
    description = "a graphical client (Qt5) for the X2Go system")
chaotic("x2goserver", "4.1.0.6-1.7", "5ca3b9110b35429d196e0868fa26ec62dd99a860d3fda05ecb58219b8df30fb2",
    needs = ["openssh", "nxagent", "bash", "bc", "iproute2", "lsof", "psmisc", "pwgen", "sshfs", "sudo", "which", "xorg-xinit", "inetutils", "xorg-fonts-misc", "xorg-xauth", "xkeyboard-config", "xorg-xwininfo", "xorg-setxkbmap", "shadow", "desktop-file-utils", "shared-mime-info", "xdg-utils", "perl-dbd-sqlite", "perl-capture-tiny", "perl-config-simple", "perl-file-basedir", "perl-file-which", "perl-switch", "perl-try-tiny", "dbus"],
    description = "Open source graphical Remote Desktop and terminal server based on NX technology")
chaotic("xampp", "8.2.12-1.1", "63ea0174e83131520b695ad80ce9917f97b987617a20aa951211e02be439c143",
    needs = ["inetutils", "net-tools", "libxcrypt-compat"],
    description = "A stand-alone LAMPP distribution")
chaotic("xavs", "0.1.55-1.1", "8c57128c5cddf2f5c1adc452f32351decf9bb2ced60b73f75ebe4085972e775f",
    description = "XAVS is to implement high quality encoder and decoder of the Audio Video Standard of China (AVS).")
chaotic("xavs2", "1.4-2.1", "e2471cb578b5486fec3a4fd3f4b76b04d3aacb23ddff01e39071fcfec00c948f",
    needs = ["glibc", "l-smash"],
    description = "Open-Source encoder of AVS2-P2/IEEE1857.4 video coding standard")
chaotic("xbanish", "1.8-1.1", "c076b9a4449fb510fe7c9bb980cec6c87105bc4a25ca146c14ba938519927762",
    needs = ["libxfixes", "libxi"],
    description = "Hide the mouse cursor when typing")
chaotic("xboxdrv", "0.8.15-1", "0b3e655c872d2a2cdde39650b5793959043297405ae0d2faca5214bee509ce61",
    needs = ["python", "dbus-glib", "python-dbus", "libusb", "libx11"],
    description = "Userspace Xbox gamepad driver and input remapper")
chaotic("xcp", "0.24.9-1", "a0fa18b3123ee5ecb99bfe886b1360241368d16967b38cd1b6f4e766c8778cf3",
    needs = ["glibc", "libgcc"],
    description = "An extended 'cp'")
chaotic("xcursor-arch-cursor-complete", "06.10.2018-1.1", "7ec940eec2cb03485ea46266defc018b07fefd598a090698a9a373ffbe8914e2", arch = "any",
    description = "Expansion of Arch Cursor Simple theme that keeps the best and modifies the rest.")
chaotic("xcursor-hackneyed-dark", "0.9.3-1", "f5bfd61f937d620712e59cdc763e0888e1a9b252a0822a8dcd6fe45a79078d9c", arch = "any",
    description = "Cursor theme inspired by Windows 3.x with high-contrast and sensible use of colors (dark variant)")
chaotic("xcursor-hackneyed-light", "0.9.3-1", "1130919bd0b6ea24161ef65c2eb52383707b750510e681663fb7c7bcd43c60b5", arch = "any",
    description = "Cursor theme inspired by Windows 3.x with high-contrast and sensible use of colors")
chaotic("xcursor-mayaserie-black", "2016.11.13-1.1", "a58845a31dd80df63b654d9fb8fe418be7db17ec7a51bae4d321150140628f32", arch = "any",
    description = "Maya Serie Black cursor theme")
chaotic("xcursor-mayaserie-blue", "2016.11.10-1.1", "6ca0a152955ce89f0ef793b28eb118fcfd7198ca3d6415988398157faf94965d", arch = "any",
    description = "Maya Serie Blue cursor theme")
chaotic("xcursor-mayaserie-green", "2016.11.13-1", "db29ac795a569f37dfbcf1834d8e0023f8f43e659161ddfd57a5a5f8fc72e1e8", arch = "any",
    description = "Maya Serie Green cursor theme")
chaotic("xcursor-mayaserie-orange", "2016.11.13-2.1", "3966b1f9f854d911475388534cb83390f82f2018aec7a52cf7945b2a42fff9c2", arch = "any",
    description = "Maya Serie Orange cursor theme")
chaotic("xcursor-mayaserie-red", "2016.11.10-1", "50dce77743882a1ed0eb21637ca7ad4fada39f01829b0c00a2da93e245d7c633", arch = "any",
    description = "Maya Serie Red cursor theme")
chaotic("xcursor-mayaserie-white", "2016.11.13-1.1", "6395bffc11b395dce662202251d25c7653ce06f5c0ce2b1a9f58669ad2948d65", arch = "any",
    description = "Maya Serie White cursor theme")
chaotic("xdg-autostart", "1.3.1-1.2", "64f84f2a34b00a1f622134e2a581a02a5f4b4264d98d91c81759e35b096ed696",
    description = "Autostart programs according to the XDG specification")
chaotic("xdg-desktop-portal-cosmic-git", "1.12.0.r3.g23c4aac-1", "03a60fdf7b059063f343a8ae0161780595484cfb0aba5bd6ab33519b94ef9ca9",
    needs = ["cosmic-icons-git", "libpipewire", "libxkbcommon", "mesa", "wayland", "xdg-desktop-portal", "xdg-desktop-portal-gtk"],
    description = "A backend implementation for xdg-desktop-portal for the COSMIC desktop environment")
chaotic("xdg-desktop-portal-hyprland-git", "1.5.0.r53.gfc19a22-1", "e3117f9d886f450bdb1c9911a1cc9aa3c05c1a5d95420824bf6508a2ec328a8f",
    needs = ["hyprlang-git", "hyprtoolkit-git", "hyprutils-git", "libdrm", "libinih", "libpipewire", "mesa", "sdbus-cpp", "wayland", "xdg-desktop-portal"],
    description = "xdg-desktop-portal backend for Hyprland")
chaotic("xdg-desktop-portal-luminous", "0.1.22-1", "5c0bf4f099c57c2fc5fb310c236ff1d32ca3dabf3c483f28a7d2a06d9813408f",
    needs = ["xdg-desktop-portal", "libxkbcommon"],
    description = "xdg-desktop-portal backend for wlroots based compositors, providing screenshot and screencast")
chaotic("xdg-desktop-portal-umbriel-git", "1.1.0.r114.32e9f22-1", "de72f7ad589dd248f29b6b40ae94b40e831ab857fa7fa76a0e522e2084313ad7",
    needs = ["cairo", "fontconfig", "freetype2", "gcc-libs", "glib2", "glibc", "harfbuzz", "libdrm", "libglvnd", "libpipewire", "libxkbcommon", "mesa", "pango", "sdbus-cpp", "tomlplusplus", "wayland", "xdg-desktop-portal"],
    description = "xdg-desktop-portal backend for the Umbriel compositor")
chaotic("xdg-desktop-portal-wlr-git", "0.9.0.r5.g670b588-1", "b66b77b3ca1832cfe5621357383cfec6f43990fc21236891d62b594579d1dde4",
    needs = ["xdg-desktop-portal", "pipewire", "mesa", "libinih"],
    description = "xdg-desktop-portal backend for wlroots")
chaotic("xdg-terminal-exec-git", "0.14.4.r0.g80d6ea7-1", "1f18c0a6190ae445ea0523cbe11a3f664a4126325cc883f93fd39f385fad0769", arch = "any",
    description = "Proposed standard to launching desktop apps with Terminal=true")
chaotic("xdman-bin", "9.0.12-1", "41f8502cce031b7974969ccdc58ca74163bcc6a1adb3cd8cc3b293963e2a8cd9",
    needs = ["fontconfig", "freetype2", "gtk3", "libx11", "libxext", "libxi", "libxrender", "libxtst"],
    description = "Xtreme Download Manager Download accelerator and video downloader")
chaotic("xdvdfs", "0.8.3-1", "9d409de34e3927595d4ce4a182de810ce7b912e82515e78130fe75d71cda72ba",
    needs = ["gcc-libs", "glibc"],
    description = "A collection of tools for interacting with XDVDFS/XISO images.")
chaotic("xemu-git", "0.8.141.r2.gfdffc50-1", "6d0fa409cf89e42451272b6438d8145606691ff92cfbcf50c112ce7fa1727824",
    needs = ["glibc", "glslang", "hicolor-icon-theme", "sdl3", "libatomic", "curl", "libepoxy", "libgcc", "glib2", "libpcap", "libsamplerate", "libslirp", "libstdc++", "tomlplusplus", "libusb", "xxhash", "zlib"],
    description = "Original Xbox emulator")
chaotic("xenia-canary-git", "r9184.1abdb0b-1", "d0959d98fa782202b423ebe4573cb62b388db88194d615ed8dd6a3cf5ad88ae3",
    needs = ["alsa-lib", "gtk3", "hicolor-icon-theme", "sdl2-compat"],
    description = "An experimental emulator for the Xbox 360")
chaotic("xenia-edge-git", "r11937.815c02b-1", "7cb5fb52427f4a0ea07374b8f16db8ccfefcd7946dd26aade6227ea0d2f9e8f7",
    needs = ["gtk3", "hicolor-icon-theme", "sdl3"],
    description = "An experimental emulator for the Xbox 360")
chaotic("xevd", "0.8.0-1", "2173552a1aaf0cea9e1890d720a618ac4bbc71ef31847312a8010d17cc682c74",
    needs = ["glibc"],
    description = "MPEG-5 EVC (Essential Video Coding) decoder")
chaotic("xeve", "0.7.1-1", "8aa168d0e1c6770225b09117fe4b2f19f24190de7e26257c684e9369ced3804b",
    needs = ["glibc"],
    description = "MPEG-5 EVC (Essential Video Coding) encoder")
chaotic("xfce4-dockbarx-plugin", "1:0.7.3-1", "6c0111bcb803d478865276bfa8ae9f7099425747c167253b7e8e70ad939b7a2e",
    needs = ["dockbarx", "xfce4-panel"],
    description = "Embed DockbarX in the xfce4-panel")
chaotic("xfce4-hotcorner-plugin-git", "0.0.4.r8.gfea4b50-1.3", "c77a7c3847ff7e870d7c94387e608d5fc4a2657bfece83828d71042281e80aa9",
    needs = ["xfce4-panel", "libwnck3"],
    description = "Provides an easy way to set up hot corners in the Xfce desktop environment")
chaotic("xfce4-panel-compiz", "4.20.7-1", "18518f3f9d7645b3bad3ce2f5e75c9159b79ef2da0600a505796be18a8c162e8",
    needs = ["exo", "garcon", "libxfce4ui", "xfconf", "libwnck3", "libdbusmenu-gtk3", "hicolor-icon-theme", "desktop-file-utils", "libxfce4windowing"],
    description = "Panel for the Xfce desktop environment with fixes for Compiz")
chaotic("xfce4-windowck-plugin-xfwm4-theme-support", "1:0.4.5+139+g23d3432-1.4", "82b72630d709304d59f572a5069894d577534d4d16abd1084a04871679b67080",
    needs = ["xfce4-panel", "libwnck3"],
    description = "Xfce panel plugin for displaying window title and buttons (xfwm4 theme support reenabled)")
chaotic("xfe", "2.2.0-1", "103a72f6f13e95dc4b55b0a9d3fe238d820a18d804250a2ac33e8f24cdaee741",
    needs = ["fox", "freetype2", "xcb-util", "libxft"],
    description = "X File Explorer (Xfe) is an MS-Explorer like file manager for X")
chaotic("xfs_undelete-git", "15.0.r0.g7e19828-1.1", "15b4893126cb5fb0d16fdca4d7d67fe83513b0b38a1cc5f8ab476faa55da32e7", arch = "any",
    needs = ["tcl", "tcllib"],
    description = "Undelete tool for the XFS filesystem")
chaotic("xiaomitool-v2", "20.7.28-2.4", "c7b30c7be8d883a87fde737eebe20b5f98ee27453f38b4400dfb8bb1559340de", arch = "any",
    description = "Modding of Xiaomi devices made easy for everyone")
chaotic("xivlauncher-rb", "2:1.4.0.13-2", "4db4dde3fc0fdb58c662845896e9abd89eb7f74193b52adc04d99a95b33b65f3",
    needs = ["aria2", "sdl3", "libsecret", "attr", "fontconfig", "lcms2", "libxml2", "libxcursor", "libxrandr", "libxdamage", "libxi", "gettext", "freetype2", "glu", "libsm", "gcc-libs", "libpcap", "desktop-file-utils"],
    description = "Custom launcher for Final Fantasy XIV Online with RB Patches!")
chaotic("xmap-git", "2.0.6.r0.g5981c18-1", "611771921b311a0692463f96bc0bc2b2a36a111fc392ea4da08c03107fbc4122",
    needs = ["gmp", "libpcap", "json-c", "libunistring"],
    description = "Fast Internet-wide IPv6 & IPv4 network scanner")
chaotic("xml-security-c", "3.0.0-2.1", "d44b247c28bf9a8cdef46d182234a296b3c0556cd820a94106e383ee1d5b6ee5",
    needs = ["xerces-c"],
    description = "Shibboleth Project's C++ implementation of W3C security standards for XML")
chaotic("xmm7360-pci-spat-dkms-git", "1:0.r261.g27c1b26-1.1", "ee9ce53ad8b3de43e47baa06106f783292d1ba2a08b458f143d6c863d6765dfb",
    needs = ["dkms"],
    description = "Driver for the Fibocom L850-GL / Intel XMM7360 LTE modem – Kernel Module")
chaotic("xmm7360-pci-spat-utils-git", "1:0.r261.g27c1b26-1.1", "08bbc1342b21aeccab7bac19592e8f3152410558ea2c949f9c7c00b1331c47f9",
    needs = ["xmm7360-pci-spat-dkms-git", "python-dbus", "python-pyroute2", "python-configargparse"],
    description = "Driver for the Fibocom L850-GL / Intel XMM7360 LTE modem – utilities only")
chaotic("xmrig-donateless", "6.27.0-1", "ae0732cbb9d511df407ec6e6cafc19c1e4d657a7e291af4ba528fc97e61c2d59",
    needs = ["glibc", "hwloc", "openssl", "libuv"],
    description = "RandomX, KawPow, CryptoNight, AstroBWT and GhostRider unified CPU/GPU miner and RandomX benchmark - No Donate Version")
chaotic("xone-dkms-git", "0.5.8.r87.g19b4087-1", "fe004ac89f95518b312dba7058d09fcd154c0739bb70212970d74a3fa2381df2", arch = "any",
    needs = ["dkms", "xone-dongle-firmware"],
    description = "Modern Linux driver for Xbox One and Xbox Series X|S controllers")
chaotic("xone-dongle-firmware", "2.0.0-1", "d20e20e7420b131f77f15c74148c4b86ed8e5dc6ba9da03f760575315dbf3d0f", arch = "any",
    description = "Xbox Wireless Controller Adapter firmware")
chaotic("xorg-server-common-git", "server.26.1.branchpoint.r222.g272891a39-1", "34ab2948f7c6b0b97275fc9a62b0f3908099b0b84edb3b00d2ffe847dbf16561",
    needs = ["xkeyboard-config", "xorg-xkbcomp", "xorg-setxkbmap"],
    description = "Xorg server common files (git version)")
chaotic("xorg-server-devel-git", "server.26.1.branchpoint.r222.g272891a39-1", "50cddd3866048ca16e70670c5ac2d4bad118697bb6281aa24767d578c1080b64",
    needs = ["xorgproto-git", "mesa", "libpciaccess", "xorg-util-macros"],
    description = "Development files for the X.Org X server (git version)")
chaotic("xorg-server-git", "server.26.1.branchpoint.r222.g272891a39-1", "e716f17601036af595b7a8549198877471dfcafcdcfde97e2c673911918db896",
    needs = ["libepoxy", "libxfont2", "pixman", "xorg-server-common-git", "libunwind", "dbus", "libglvnd", "xf86-input-libinput", "nettle", "libpciaccess", "libdrm", "libxshmfence", "libxcvt"],
    description = "Xorg X server (git version)")
chaotic("xorg-server-xephyr-git", "server.26.1.branchpoint.r222.g272891a39-1", "dcf5938a38a6680efa2a0529f9583d439ddf7eaa81a665d0b51e1cede95df716",
    needs = ["libxfont2", "libglvnd", "libepoxy", "libunwind", "systemd-libs", "libxv", "pixman", "xorg-server-common-git", "xcb-util-image", "xcb-util-renderutil", "xcb-util-wm", "xcb-util-keysyms", "nettle", "libtirpc"],
    description = "A nested X server that runs as an X application (git version)")
chaotic("xorg-server-xnest-git", "server.26.1.branchpoint.r222.g272891a39-1", "878a529817c7e1e7abd811ab5d5f6ad7070cad5e8d70fbee251b52cbec1445f5",
    needs = ["libxfont2", "libunwind", "libxext", "pixman", "xorg-server-common-git", "nettle", "libtirpc", "systemd-libs"],
    description = "A nested X server that runs as an X application (git version)")
chaotic("xorg-server-xvfb-git", "server.26.1.branchpoint.r222.g272891a39-1", "8f3e102dba7cdddc29bf73cd965cb11253db4891cf9b6ca6149d415c45e835d6",
    needs = ["libxfont2", "libunwind", "pixman", "xorg-server-common-git", "xorg-xauth", "libglvnd", "nettle", "libtirpc", "systemd-libs"],
    description = "Virtual framebuffer X server (git version)")
chaotic("xorgproto-git", "2026.1.7.r2803.gcf372ed-1", "013e50d3573563cbedbadbcfb19e262afbfe94592dc4030b0aa86222ebefdd43", arch = "any",
    description = "combined X.Org X11 Protocol headers (git version)")
chaotic("xorgxrdp", "0.10.5-1", "4a84ffd72307d8144635039d535f0c7d4f14e88f72a5ce4a8e4d77434f6621af",
    needs = ["glibc", "xorg-server"],
    description = "Xorg drivers for xrdp")
chaotic("xorgxrdp-glamor", "0.10.5-1", "6f77181dcdc325c2322ddf05e8f88e4e38601e22e1112464bb7e50ccda100a6b",
    needs = ["xorg-server"],
    description = "Xorg drivers for xrdp, with glamor enabled. Only works on Intel and AMD GPUs.")
chaotic("xp-pen-tablet", "4.0.21-1", "1b4098df970400de02512fc63bd04ef9849e8fbeca90c5c3aa0feaafbe3bbbe3",
    needs = ["bash", "coreutils", "dbus", "fontconfig", "freetype2", "glib2", "glibc", "libgcc", "libglvnd", "libice", "libsm", "libstdc++", "libusb", "libx11", "libxcb", "libxext", "libxi", "libxrandr", "libxrender", "libxtst", "sed", "systemd-compat", "zlib"],
    description = "Official XP-Pen graphics tablet driver and configuration utility")
chaotic("xpadneo-dkms", "0.10.5-1", "9bf2ed3d0ca1a7a31f28e239a746988ec70d15cc06574991a81fbe6e5b7c59fd", arch = "any",
    needs = ["dkms", "bluez", "bluez-utils"],
    description = "Advanced Linux Driver for Xbox One Wireless Gamepad")
chaotic("xpadneo-dkms-git", "0.11.pre.r126.g853c3b8-1", "5cff53ba1b7e20a9fd6ffae4f2943122d38a08cff22c05643ea4bcfaedbcdf9e", arch = "any",
    needs = ["dkms", "bluez", "bluez-utils"],
    description = "Advanced Linux Driver for Xbox One Wireless Gamepad")
chaotic("xpipe", "1:25.4-1", "fe3d8efa526d0fc2b7f7ca42fa18e66c52a53194f9856a5d8a3d217ff5c76f3c",
    needs = ["cairo", "freetype2", "gdk-pixbuf2", "glib2", "gtk3", "libglvnd", "libx11", "libxtst", "pango", "util-linux", "hicolor-icon-theme"],
    description = "Your entire server infrastructure at your fingertips")
chaotic("xplane-sdk-devel", "4.4.0r2-1", "122eee744ccf6fa4d181db25adb6654be0c14503205de67e5869f47d60bf3996", arch = "any",
    description = "X-Plane SDK")
chaotic("xpra-html5-git", "22.1.r25.g5bdb2cc-1", "62b0706c07b5ec83044ba791ced732b44d74f8fe523310f875991f509d0c2392",
    description = "HTML5 client for Xpra")
chaotic("xr-hardware", "1.1.2-1", "88dd7a68e1878a6069e953e653a3a80280ff6e789aed6677d7c65082e1cf2d0d", arch = "any",
    description = "Udev rules for accessing XR (VR and AR) hardware devices")
chaotic("xray", "26.11.9-1", "41604bd6b9290f3fed14f4dff357bf6ebc5912a1415a168157445c10a0c72db0",
    needs = ["glibc"],
    description = "Proxy platform with XTLS support")
chaotic("xrdp", "0.10.7-1", "960686da355da8e936697cb9497ebcfbd6d4bb3519043ed392e868607fd3e61c",
    needs = ["libxrandr", "libfdk-aac", "ffmpeg", "imlib2", "fuse3", "x264"],
    description = "An open source remote desktop protocol (RDP) server")
chaotic("xrectsel", "0.3.2-1.1", "9cf57fed8b8d98ead4956ac6ebb0da5661c3cdb4dcb9351d626db35602c21b5e",
    needs = ["libx11"],
    description = "print the geometry of a rectangular screen region")
chaotic("xrizer", "0.6-1", "2e54ea78403299bd833c54e691ea1d21363a43c2af502ec281031c7025f056a8",
    needs = ["xrizer-common", "glibc", "libgcc", "libstdc++"],
    description = "Reimplementation of OpenVR, translating calls to OpenXR")
chaotic("xrizer-common", "0.6-1", "2a5547a93065e27ac34dd41ca97b9033d5fa2876cc31a8170e6140b9253500d8",
    description = "Reimplementation of OpenVR, translating calls to OpenXR (common files)")
chaotic("xrizer-common-git", "0.6.r10.gd01051e-1", "07f56136761c24b3b9ad77617d48862244ab7b432c61f523abc2828749f62a6c",
    description = "Reimplementation of OpenVR, translating calls to OpenXR (common files)")
chaotic("xrizer-git", "0.6.r10.gd01051e-1", "f9d755d3fa0129ba5221da2e6896e8b8921c00151421d7af1457f24b23cb6a98",
    needs = ["xrizer-common-git", "glibc", "libgcc", "libstdc++"],
    description = "Reimplementation of OpenVR, translating calls to OpenXR")
chaotic("xschem-git", "3.4.7.r669.gf1fa3b1-1", "7bb28d37599a859cfdf07c503c66d58c5bf6a6d6833d980e02954c2c38f278ed",
    needs = ["glibc", "libx11", "libxrender", "libxcb", "cairo", "tcl", "tk", "libxpm", "gawk", "libjpeg-turbo"],
    description = "Schematic editor VLSI/ASIC/analog custom designs")
chaotic("xvkbd", "4.1-1.2", "829af1fa140a115fe8e0d1dd5b632f076246445cba366bc5b8b7aeda1c2c37ea",
    needs = ["libxmu", "xaw3d", "glibc", "libxt", "libxtst", "libxp", "libxpm"],
    description = "virtual (graphical) keyboard program for X Window System")
chaotic("xwayland-run-git", "0.0.6.r0.g9cc35f5-1", "be3c7ad21891a40ca7981635c494c74c3865cc02e068265e053984b7c7f6b5b3", arch = "any",
    needs = ["python"],
    description = "Utilities to run headless X/Wayland clients")
chaotic("xwayland-satellite-git", "0.8.3.r26.g024fb12-1", "f58d9a81d7fea8568d55481180a4530b7c3e61448c936dd7c185b6d0dc5702ae",
    needs = ["gcc-libs", "glibc", "libxcb", "xcb-util-cursor", "xorg-xwayland"],
    description = "Xwayland outside your Wayland - git version")
chaotic("xylib", "1.6-3", "201e45f23250e67ce543d073fadc969467bd90500efaaea6a06f69d1ba5f080b",
    needs = ["wxwidgets-gtk3"],
    description = "Portable C++ library for reading files that contain x-y data from powder diffraction, spectroscopy or other experimental methods.")
chaotic("yacreader", "10.5.1-1.2", "2e28d35922b78487638b3bc56e7484f1647cd7177c4cad2f31e278278ff84c05",
    needs = ["qt6-base", "qt6-multimedia", "qt6-declarative", "qt6-svg", "qt6-imageformats", "qt6-speech", "qt6-5compat", "hicolor-icon-theme", "libpdfium-nojs"],
    description = "Comic reader for cross-platform reading and managing your digital comic collection.")
chaotic("yacreaderlibraryserver", "10.5.1-1.2", "b1e20ca745972b40098f489e552e315c9d68ef507aacfa37cf8ddb94392351cb",
    needs = ["qt6-base", "qt6-multimedia", "qt6-declarative", "qt6-svg", "qt6-imageformats", "qt6-speech", "qt6-5compat", "hicolor-icon-theme", "libpdfium-nojs"],
    description = "Headless YACReaderLibrary server for use with YACReader for iOS.")
chaotic("yacy-git", "1.92.r1975.g953b1c813-1", "dd46a0ff30062253ccd1da78216c7ff62bd3d0d737ac2a1496be204be2bc8386", arch = "any",
    needs = ["jdk-openjdk"],
    description = "Peer to peer search engine")
chaotic("yarn-berry", "4.18.0-1", "fb3e5c03ad772ab23865c0ec627ea15fa8cf96c61baf89fef862c76fbeb7301f", arch = "any",
    needs = ["nodejs"],
    description = "Fast, reliable, and secure dependency management - Active development trunk")
chaotic("yaru-gnome-shell-theme", "26.04.5.1ubuntu-1", "53cdf044a001aad4f0d85dcb028dfe024fb8e47f156b77dfbb9f4d437897e79c", arch = "any",
    needs = ["gnome-shell"],
    description = "Yaru default ubuntu gnome shell theme")
chaotic("yaru-gtk-theme", "26.04.5.1ubuntu-1", "88b0b1912687e65032499fa8bb61f6c2ba2e2e761589fd33f67e145a3dd23b70", arch = "any",
    needs = ["gtk3", "gdk-pixbuf2", "gtk-engine-murrine", "gnome-themes-extra"],
    description = "Yaru default ubuntu gtk theme")
chaotic("yaru-gtksourceview-theme", "26.04.5.1ubuntu-1", "2ef084468f8fef92908a2a8cd9e736b5782023de99f8c9b171b52cf9a4bd1448", arch = "any",
    description = "Yaru default ubuntu gtksourceview theme")
chaotic("yaru-icon-theme", "26.04.5.1ubuntu-1", "cc64372b3bb4573f901ee5bce80f563a42881e0812c384e31a513abd16c1644a", arch = "any",
    needs = ["hicolor-icon-theme", "gtk-update-icon-cache", "librsvg"],
    description = "Yaru default ubuntu icon theme")
chaotic("yaru-metacity-theme", "26.04.5.1ubuntu-1", "3764a9c2126fe2d537f47a9f642b62ef33cb5b8e3deafde39b501194280e10e7", arch = "any",
    needs = ["metacity"],
    description = "Yaru default ubuntu metacity theme")
chaotic("yaru-session", "26.04.5.1ubuntu-1", "d1b50d05a3e29b40647e602a274c42e6433b1359371c41f53a2096117e4776ca", arch = "any",
    needs = ["gnome-shell", "yaru-gnome-shell-theme"],
    description = "Yaru session")
chaotic("yaru-sound-theme", "26.04.5.1ubuntu-1", "e43a6144fa1cae35aaa09d31a58315fb12b6a25e1d2f6297d85941d3b4725b1e", arch = "any",
    description = "Yaru default ubuntu sound theme")
chaotic("yaru-unity-theme", "26.04.5.1ubuntu-1", "e65fc8fa1a04b5610f4367aa777d15ed328bcdbf49bcc521663d249bd01cf285", arch = "any",
    description = "Yaru default ubuntu unity theme")
chaotic("yaru-xfwm4-theme", "26.04.5.1ubuntu-1", "31bc2dfbc32c2131ad8e045403cc60f60fe95947cb39d9c6a4d93689fc7617fe", arch = "any",
    description = "Yaru default ubuntu xfwm4 theme")
chaotic("yay", "13.1.0-1", "d8fe4a948c42095958d10177faeb82c1449593fa247d73932904bdcb0a36d8cc",
    needs = ["pacman", "git"],
    description = "Yet another yogurt. Pacman wrapper and AUR helper written in go.")
chaotic("yay-git", "13.1.0.r13.g99b95e64-1", "5e2c0f1cd19dd985f19a1d23984171d7b137516d5b597706ba7c805e6d72729f",
    needs = ["pacman", "git"],
    description = "Yet another yogurt. Pacman wrapper and AUR helper written in go. (development version)")
chaotic("yazi-git", "26.9.1.r72.ge4885b4-1", "e08010e16ec6e8462e0cb4f35259a47c27e23f1e4d6d8b63f3064ed24d1618e2",
    needs = ["hicolor-icon-theme", "lua", "oniguruma", "ttf-nerd-fonts-symbols"],
    description = "Blazing fast terminal file manager written in Rust, based on async I/O")
chaotic("yin-yang-git", "4.0.1.r14.g8569de0-1", "423b45b972d8bfba385fd5d108a649a96c81d938e12f73fb33149d249b185be6", arch = "any",
    needs = ["python", "pyside6", "python-dateutil", "python-psutil", "python-requests", "python-suntime", "python-systemd", "qt6-positioning"],
    description = "Auto Nightmode for KDE, Gnome, Budgie, VSCode, Atom and more")
chaotic("ymir-emu-git", "0.4.3.r3.g89f6dfb-1", "aeca18308bda6815458b22bf39f6a46d5ebbf76b347d6d37de48333912c528e3",
    needs = ["hicolor-icon-theme", "curl", "fmt", "lz4", "rtmidi", "zstd", "miniz", "sdl3", "vulkan-icd-loader"],
    description = "Sega Saturn emulator")
chaotic("yosys-git", "0.72.r34.gf91aaca-1", "0c9ad458189f497c1fdf492a3382e6a064ddf04f563ca9dadfbdce166bcbda84",
    needs = ["gtkwave", "tcl", "python", "python-click"],
    description = "A framework for RTL synthesis")
chaotic("youplay", "0.46-2", "5f6667bbf11c19332c0d87d394ad101794c96df0da069005e9fe565cf7ac96be", arch = "any",
    needs = ["ffmpeg", "mpv", "python", "python-mpv", "yt-dlp", "pyside6"],
    description = "Search, download and play music from YouTube")
chaotic("youtube-dl-git", "2021.12.17.r490.g41b8560-1", "5989e51b1a91b4f6f425d87e543d96833d9e7a9a5eeddedc5da9c47d55b5d0fa", arch = "any",
    needs = ["python"],
    description = "A command-line program to download videos from YouTube.com and a few more sites")
chaotic("youtube-search-python", "1.6.6-2.6", "1accd50e5b9d7e43f6cfa60b85ff0334182943bb324b838d8b19e413b1c59d68", arch = "any",
    needs = ["python", "python-httpx"],
    description = "Search for YouTube videos, channels & playlists & get video information using link WITHOUT YouTube Data API v3")
chaotic("yp-tools", "4.2.3-6", "ab9c6fb9dad2807da799cfe9b2591acbb53b6054465b9f539e2a1fade9be5760",
    needs = ["libnss_nis", "libxcrypt"],
    description = "Linux NIS Tools")
chaotic("yt-dlg-git", "1.2.0.r399.g264699b-1.3", "912bb548c840305d74c8f14cdfcdad311b8cecdee75d16c4514bfe16b8fb4b10", arch = "any",
    needs = ["python-pypubsub", "python-wxpython", "xdg-utils"],
    description = "A cross platform front-end GUI of the popular youtube-dl written in wxPython (maintained fork of youtube-dl-gui)")
chaotic("yt-dlp-drop-in", "2026.10.21-1", "9cefe7a7c18fd266ff4253ecc99a97de280de7df3a661527f6f862736c30e62d", arch = "any",
    needs = ["python", "yt-dlp"],
    description = "Provide both youtube-dl command and python imports using yt-dlp")
chaotic("yt-dlp-git", "2026.12.12.r12.g5069ada-1", "c56060e0efc88f8003ff3aa0f8dbf1676ec8a69947e06b6bced79808a3b68d42", arch = "any",
    needs = ["python", "python-certifi", "python-requests", "python-urllib3", "yt-dlp-ejs"],
    description = "A youtube-dl fork with additional features and fixes (git)")
chaotic("ytmdesktop-git", "2.1.0.r14.g76c2f49-1", "f510d9d1087d9c11606841aecaecff6e6dbce7047acd4f44a17eadadca1a5861",
    needs = ["alsa-lib", "gtk3", "libnotify", "libsecret", "libxtst", "nss", "xdg-utils"],
    description = "A desktop app for YouTube Music")
chaotic("ytmdl", "2024.08.15.1-1.2", "2596f9c8953dedb08617e0308e70035bc385fd1e4a210b10bc166ec8c9a4827b", arch = "any",
    needs = ["python", "python-beautifulsoup4", "python-musicbrainzngs", "python-mutagen", "python-pyxdg", "python-rich", "python-unidecode", "python-ytmusicapi", "yt-dlp", "downloader-cli", "python-ffmpeg-python", "python-itunespy", "python-pydes", "python-simber", "python-spotipy", "youtube-search-python"],
    description = "Download songs from YouTube with metadata from iTunes, Spotify, LastFM, etc")
chaotic("ytmgo", "1.6.4-1", "10ed72e4d0450d67251c8abcb4afe816d8cb7c8151a7c0bcf5b2fb0685dbca20",
    needs = ["mpv", "yt-dlp", "ffmpeg", "cava"],
    description = "A terminal-based YouTube Music client — search, download, queue, and play music from the keyboard")
chaotic("yubico-authenticator-bin", "7.5.2-1", "d850518217e9421283b0e602483af782a89566061af8ba14e0e41d4193b0321a",
    needs = ["ccid"],
    description = "Cross-platform application for managing your YubiKey's second factor credentials (version 7)")
chaotic("zapfast", "0.22.1-1", "cd643af1001492a7c1f984564e9047e252015015103950d54e71370e16531bb4",
    needs = ["alsa-lib", "libpipewire", "libglvnd", "libxkbcommon", "libxkbcommon-x11", "wayland", "libx11", "libxcb", "libxcursor", "libxi", "libxrandr"],
    description = "Fast native WhatsApp client built with Rust and egui")
chaotic("zapret-git", "72.13.r6.g5fa754d-1", "4dea7d9053073cfc7300ee263a401e699798494cca7297fb4ad6fdaf296f43d4",
    needs = ["bind", "curl", "ipset", "iptables", "libnetfilter_queue", "nmap", "systemd-compat"],
    description = "Bypass deep packet inspection")
chaotic("zapzap", "7.5.1-1", "8f4c62c9fc282a01c146b4a64562b28fa8e83d12f1da3560fdbb08957ccea4b7",
    needs = ["python-pyqt6", "python-pyqt6-webengine", "python-dbus", "qt6-wayland", "python-jaraco.text", "python-inflect", "python-pydantic", "python-typing_extensions"],
    description = "WhatsApp desktop application written in Pyqt6 + PyQt6-WebEngine")
chaotic("zeit-git", "0.6.0.r14.gd00b415-1.4", "142702dfe486d02ba02a9eaa87577f1e9288bf646070b598aff11a04d6091190",
    needs = ["cronie", "hicolor-icon-theme", "kauth5"],
    description = "Qt frontend to crontab")
chaotic("zen-browser-bin", "1.27.1b-1", "e398a47f6c283e1885a956f52b9841921ea8b77ec84e63cd08cced5782a2fec3",
    needs = ["gtk3", "libxt", "mailcap", "dbus-glib", "nss", "gnu-free-fonts", "systemd-compat", "ffmpeg"],
    description = "A feature packed Firefox-based web browser")
chaotic("zenergy-dkms-git", "33.2a40d24-1", "63c2a29047ac44a975f9a3d7762c28a656e9f155a4ce4fc5a667bc4b2d50012c",
    needs = ["dkms"],
    description = "Linux kernel driver for reading RAPL registers for AMD Zen CPUs")
chaotic("zenmap-git", "7.993.r39.g049fc8a-1", "1dfba5c6dadae6405b7dc176430f44e2e1f941352a9131c00f0ae40ee6b51972", arch = "any",
    needs = ["gdk-pixbuf2", "glib2", "gtk3", "ndiff", "nmap", "pango", "python", "python-cairo", "python-gobject"],
    description = "Graphical Nmap frontend and results viewer")
chaotic("zenpower3-dkms", "0.2.0-10", "39fa4cc7033b5c5d02074ca2e9ccf1a93814634431c0f6dd959685e1c36125ee",
    needs = ["dkms"],
    description = "Linux kernel driver for reading sensors for AMD Zen family CPUs")
chaotic("zenpower5-dkms", "0.5.0-2", "d3e659b4b33901ad6cbd2fd65a5f37e9a665cf85041a0c5baf52291f87a6f402",
    needs = ["dkms"],
    description = "Linux kernel driver for AMD Zen CPU monitoring (Zen 1-5): temperature, voltage, current, and power via SVI2/RAPL. Multi-file architecture with Zen 5 (Strix Halo) support.")
chaotic("zenstates-git", "r6.0bc27f4-2.2", "6329df52b6660c39eb458a80327b5ca5754138eac597f85a6bee24637d0264b0", arch = "any",
    needs = ["python"],
    description = "Dynamically edit AMD Ryzen processor P-States")
chaotic("zerotier-gui-git", "1.4.0.r91.fec2c39-1.3", "b1484954f7db4c6d86e493b8ac1f5efa19549a4f49645dac1301cb4a8d8426e8", arch = "any",
    needs = ["tk", "python", "polkit"],
    description = "A Linux front-end for ZeroTier")
chaotic("zfs-dkms", "2.4.5-1", "3d3d1f8c4183ae8d13d4617a8ce58483b02bc68b3c0f57eb76ebb6a7750941b6", arch = "any",
    needs = ["zfs-utils", "dkms"],
    description = "Kernel modules for the Zettabyte File System.")
chaotic("zfs-dkms-git", "2.4.5.r1399.g8596f63-1", "6bb577a423e4923e8841b837a4bd74b5a866341de5cd5d4dea5609959e1ab5d0", arch = "any",
    needs = ["dkms", "zfs-utils-git"],
    description = "Kernel modules for the Zettabyte File System.")
chaotic("zfs-utils", "2.4.5-1", "f3074c57d0fc92f81c0d2667ba9045fbe905837ce5afdfc7877796ab2eee0ab7",
    description = "Userspace utilities for the Zettabyte File System.")
chaotic("zfs-utils-git", "2.4.5.r1399.g8596f63-1", "5b7357ddc12c03486d512314aee841e59f064dae06c01cfaec8d1dd9a3189eae",
    description = "Userspace utilities for the Zettabyte File System.")
chaotic("zig0.16-bin", "0.16.0-1", "7d59da4ec19cbbe110de7e92e8d498f74c45d7781eb28628c25d4b3189600fc9",
    description = "General-purpose programming language and toolchain for maintaining robust, optimal, and reusable software")
chaotic("zluda", "6-1", "b9b5322dae03cbbfddac11777e7a3e64f8c1a320ad5ea2f80aa6252ad5fd3940",
    needs = ["glibc", "hip-runtime-amd", "hipblaslt", "libgcc", "libstdc++", "miopen-hip", "rocblas", "rocm-smi-lib", "rocsparse"],
    description = "A drop-in replacement for CUDA on non-NVIDIA GPUs")
chaotic("zmij", "1.2-2", "356e2eacecfa9b6918fae9de3ee34c3a99adf5cf2262e70bd1f22fb88716ab7b",
    description = "Fast double-to-string conversion library")
chaotic("zmusic", "1.3.0-1", "c68cdb730a08c61ba9a7390c0f62f416fb2affe7429e5954f215e26c037f59da",
    needs = ["alsa-lib", "libsndfile", "mpg123"],
    description = "GZDoom's music system as a standalone library")
chaotic("zmx", "1.0.2-1", "5edcadf50e578931bfd2fcc7ecb71ccea976be00f878ba5e2236229056d70fb3",
    description = "Session persistence for terminal processes")
chaotic("zoltan", "3.901-1", "ce8c423d2278d4fa5f22e47e0a0e8d1b732f69298b334c294d5c6723545249d8",
    needs = ["scotch", "parmetis"],
    description = "Parallel Partitioning, Load Balancing and Data-Management Services")
chaotic("zoom", "7.2.5-1", "5f994f0d276916646d4ca57113647982157915e7ed0763e0b04976aa150a3935",
    needs = ["fontconfig", "glib2", "libpulse", "libsm", "gnu-free-fonts", "libx11", "libxtst", "libxcb", "libxcomposite", "libxfixes", "libxi", "libxcursor", "libxkbcommon-x11", "libxrandr", "libxrender", "libxshmfence", "libxslt", "mesa", "nss", "xcb-util-image", "xcb-util-keysyms", "xcb-util-cursor", "dbus", "libdrm", "gtk3", "xcb-util-wm"],
    description = "Video Conferencing and Web Conferencing Service")
chaotic("zramswap", "0.3.7-1", "56389755f407775166c2509931ed291962d7e815a6e0b8bb7a9c4a9b43ae5fec", arch = "any",
    description = "Set up swap in zram to compress memory (zram-tools)")
chaotic("zrepl-git", "0.7.0.r12.gd916c93-1", "e762cae7ddf79c0da355a2e84e443dba8d2ff7490995063fb29a932d697cd34f",
    needs = ["glibc"],
    description = "One-stop ZFS backup & replication solution")
chaotic("zrythm", "1.0.0-3.5", "7b91504cffa39249c0acd88b3d4d6c4b027cc291b759da6db7151e5811b48257",
    needs = ["dconf", "fftw", "fluidsynth", "graphene", "graphviz", "gtk4", "gtksourceview5", "libadwaita", "libbacktrace", "libcyaml", "libpanel", "libsoxr", "libxrandr", "rtaudio", "rtmidi", "rubberband", "sdl2-compat", "vamp-plugin-sdk", "xxhash", "yyjson", "zix", "carla", "lsp-dsp-lib"],
    description = "Highly automated and intuitive digital audio workstation")
chaotic("zsh-antidote", "2.4.0-1", "6b97dc34139cb21d8b2b71b7e08fc836bc2957ca101a12ed8af47e65d9e8b97c", arch = "any",
    needs = ["zsh", "git"],
    description = "the cure to slow zsh plugin management")
chaotic("zsh-theme-powerlevel10k-git", "r4344.00919c41-1", "163fd391b71912163bb5e7d633f6cdead30f720e86236e5840298258db36bd5c",
    needs = ["glibc", "zsh"],
    description = "Powerlevel10k is a theme for Zsh. It emphasizes speed, flexibility and out-of-the-box experience.")
chaotic("zsh-vi-mode", "0.13.0-1", "1385485e972adc9a0fd3fd89f7cd6a3391d84e501e31844819f73ffb71e3262d", arch = "any",
    needs = ["zsh"],
    description = "A better and friendly vi(vim) mode plugin for ZSH")
chaotic("zsync2", "2.0.0.alpha.1.20250926-1", "2a0d4a8383bbd152489023bc3902d1cc690b7255574280433b1a921326aa683e",
    needs = ["cpr", "curl", "libgcrypt"],
    description = "Rewrite of zsync-curl using modern C++")
chaotic("zulucrypt-qt6", "7.1.1-1", "a8e8af3d3a7546eb81b280554781cc20a9d85176a25928c005fbaa43fea531ab",
    needs = ["cryptsetup", "hicolor-icon-theme", "libpwquality", "libsecret", "qt6-base", "util-linux"],
    description = "A CLI and GUI frontend to cryptsetup")
chaotic("zvm-git", "0.9.7.r5.g8d184ab-1", "cf2c85f5c30149d6611f202b68c984e0fd3e721e680cd255a3537357d4f48638",
    needs = ["glibc"],
    description = "A version manager for Zig compilers")
