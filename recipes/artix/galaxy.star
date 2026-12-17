# Artix Linux's "galaxy" repository: 2146 packages, as prebuilt binaries.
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
        binary = "%s/galaxy/os/x86_64/%s" % (MIRROR, file),
        mirrors = ["%s/%s/%s/%s" % (ARCHIVE, name[0], name, file)],
        sha256 = sha256,
        needs = needs,
        build = pacman(extra = extra),
    )

artix("ack", "3.8.1-1", "d505842b837665e17ead5dbf2ab30de501ca7948b1272ab9fd6f455c0e1d901d", arch = "any",
    needs = ["perl-file-next"],
    description = "A Perl-based grep replacement, aimed at programmers with large trees of heterogeneous source code")
artix("acpilight", "1.2-3", "cf7cc252756817b89d60a9f77242af942d6c7ea8cb6ac404bb476193619fdc65", arch = "any",
    needs = ["python"],
    description = "a backward-compatible xbacklight replacement based on ACPI")
artix("adw-gtk-theme", "6.5-1", "3a2790ffeeb60b46f40172452ba7f8b4a31f6179db6c666818838845dee19323", arch = "any",
    description = "Unofficial GTK 3 port of the libadwaita theme")
artix("aerc", "0.22.0-2", "321c1364107d83d48246d749bbaa2ec37e67cb1cf1b609937e7b37c44bdaf35b",
    needs = ["gawk", "glibc", "notmuch-runtime"],
    description = "Email Client for your Terminal")
artix("aircrack-ng", "1.7-8", "8cc445edd698b67d7b10b5e63a1b2ff9dd86dec88bee8603c1242293556e9957",
    needs = ["glibc", "libgcc", "libstdc++", "openssl", "sqlite", "iw", "net-tools", "wireless_tools", "ethtool", "pcre", "libpcap", "python", "zlib", "libnl", "hwloc", "usbutils"],
    description = "Key cracker for the 802.11 WEP and WPA-PSK protocols")
artix("amdgpu_top", "0.11.5-1", "d5118864a0d576c950f7c2eb87870bc4bef3b15fe4a0473147bf4291ce0fa1e2",
    needs = ["glibc", "libgcc", "libdrm"],
    description = "Tool that shows AMD GPU utilization")
artix("amule", "1:3.2.0-1", "7261e62b59c2f26dafa73a5ef4f845c2873f9b285227261522cfc71a02d1ae34",
    needs = ["binutils", "crypto++", "curl", "gd", "glib2", "glibc", "gtk3", "libayatana-appindicator", "libgcc", "libmaxminddb", "libpng", "libstdc++", "libupnp", "readline", "wxwidgets-common", "wxwidgets-gtk3", "zlib", "zstd"],
    description = "An eMule-like client for ed2k p2p network")
artix("ananicy", "2.2.1.r2.g350b74b-1", "55a57b17ce5994db1786422c151784a5e5225d78c3ec842cc05f4f7da06a0519", arch = "any",
    needs = ["bash", "schedtool", "python"],
    description = "Ananicy - is Another auto nice daemon, with community rules support")
artix("ananicy-dinit", "20211108-1", "6d05021e797e1db4d6cb09d8e25d956384e885defccaac65f9c128d389ffeca3", arch = "any",
    needs = ["ananicy"],
    description = "dinit service scripts for ananicy")
artix("ananicy-openrc", "20210116-2", "663fa8dc092cdfe7c3971a1f00f5d9e45de375ebd888e58c9d71e85aa5069847", arch = "any",
    needs = ["ananicy"],
    description = "OpenRC script for ananicy")
artix("ananicy-runit", "20210116-2", "e52040c890a406a6258803acfcc1f98dfe390416efaa735e480b84945202ed3c", arch = "any",
    needs = ["ananicy"],
    description = "Runit script for runit")
artix("ananicy-s6", "20210116-1", "87437e01b34c2cb21815f0db8567306fc0065edd21f83b12186ac6398cb9788c", arch = "any",
    needs = ["ananicy"],
    description = "s6 init script for ananicy")
artix("anki", "26.11-2", "5540576ad0433848f7232786c8748991864a9550e08eb7f45c74869d20c1dea2",
    needs = ["glibc", "libgcc", "python", "python-beautifulsoup4", "python-decorator", "python-distro", "python-flask", "python-flask-cors", "python-jsonschema", "python-markdown", "python-protobuf", "python-pyqt6", "python-pyqt6-webengine", "python-pysocks", "python-requests", "python-send2trash", "python-waitress", "qt6-multimedia", "qt6-svg", "sqlite", "zstd"],
    description = "A smart spaced repetition flashcard program")
artix("anubis", "1.28.2-1", "9a9818942cc091aa7f4614c9b58c49fadd9afc8a834f597478aecf3580584f84",
    needs = ["glibc"],
    description = "Reverse proxy to protect against scraper bots")
artix("apcupsd", "3.14.14-9", "7912cde60cdf1a059af8b7387097be406ce7e93210f5eac9e1eb37f9885843f2",
    needs = ["libgcc", "libusb-compat"],
    description = "Power mangement and controlling most of APC's UPS models")
artix("apcupsd-dinit", "20211101-4", "6a8062dab88158d30c248eba5454a2e0630a400b98ebe3bbf7cf40c7c39bb283", arch = "any",
    needs = ["apcupsd"],
    description = "dinit service script for apcupsd")
artix("apcupsd-openrc", "20261208-1", "d3f310ebae8794cd7254a31c8b8c59eb60d8b1f9c8a9d6e18d65ec6710e6c8ce", arch = "any",
    needs = ["apcupsd"],
    description = "OpenRC apcupsd init script")
artix("apcupsd-runit", "20180314-6", "5038d797c0cf6565110813dbbebefa1b8d35b37b4d30a7ad8ba5bb6eb168ddc1", arch = "any",
    needs = ["apcupsd"],
    description = "Runit service script for apcupsd")
artix("apcupsd-s6", "20261202-1", "5030eca351c8477142deb82e9f458058165bf4dbc2ddabab62397afda2b35061", arch = "any",
    needs = ["apcupsd", "s6-base"],
    description = "s6-rc service scripts for apcupsd")
artix("appstream-generator", "1.0.0-1", "589834f024a1043e87d15a79c00243d81ebdce91a92c6950fc32855480812c78",
    needs = ["appstream", "curl", "glib2", "glibc", "libarchive", "libelf", "libfyaml", "libgcc", "libstdc++", "libxml2", "lmdb", "onetbb", "optipng"],
    description = "A fast AppStream metadata generator")
artix("apulse", "0.1.14-1", "db940cd8f46c90ba4b07a908759b41f0b8ebd93d18dac06f6591d87deb5e6d91",
    needs = ["alsa-lib", "glib2"],
    description = "PulseAudio emulation for ALSA")
artix("arc-gtk-theme", "20221218-2", "416a100c31ed0cfb1dd07ccf47e40ea7b1b038423d188c5fc7886f0134159b38", arch = "any",
    description = "A flat theme with transparent elements for GTK 2,3,4 and Gnome-Shell")
artix("arc-icon-theme", "20161122-4", "bca2834e5fe220428a7efbd93b9e82b54ff02f41949b144e51f4c21268d3813b", arch = "any",
    needs = ["gtk-update-icon-cache", "hicolor-icon-theme"],
    description = "Arc icon theme. Official releases only.")
artix("arc-solid-gtk-theme", "20221218-2", "5b14b2c94a8d99b188a19184f69fe5a971532ad09f082761df6a4b76bee122b7", arch = "any",
    description = "A flat theme for GTK 3, GTK 2 and Gnome-Shell (without transparency)")
artix("archlinux-keyring", "20261204-1", "2810be5c6fd59fd3cdbca16bbc26115cbf9c8042c09e2e885b8806e2b032f238", arch = "any",
    needs = ["pacman"],
    description = "Arch Linux PGP keyring")
artix("archlinux-mirrorlist", "20260610-1", "fa6a6df8ffdd2e8c37737cbc9541f940467a6c795feb41fe0375432014bdacdf", arch = "any",
    description = "Arch Linux mirror list for use by pacman")
artix("arduino-cli", "1.5.1-1", "f7f763815f0c76334a132f62f64384088c4e3bba546e8a9160adaa33eb8974fe",
    needs = ["glibc"],
    description = "Arduino command line interface")
artix("artix-archlinux-support", "4.2-2", "6ff6fbd8a430d5ef223280ed10608900b1d54ae471542599931ca1d72c5b4f94", arch = "any",
    needs = ["archlinux-keyring", "archlinux-mirrorlist", "etmpfiles", "esysusers", "libudev"],
    description = "Add Arch Linux repo support")
artix("artix-backgrounds-extra", "0.3-1", "120e967fb6d00ca6e93399c97028162b37660bf14e42b726a625a062dac2f0ce", arch = "any",
    description = "Artix extra backgrounds")
artix("artix-community-presets", "202609042-1", "e1053c97ed29ebd5a08c519fa232755f476f4e362c43e38631c31c6edb397e24", arch = "any",
    needs = ["artix-gtk-presets", "artix-qt-presets"],
    description = "Application settings and presets for the community ISOs")
artix("artix-dark-theme", "20260811-1", "3d50c519b6ea29b6916eab028cea6954303ee6defc68540221a548460d74cfb0", arch = "any",
    needs = ["artix-backgrounds", "artix-icons"],
    description = "Dark theme for the Artix Linux ISOs. Gtk2/3/4, Qt5/6, Plasma splash.")
artix("artix-desktop-presets", "20260403-1", "b2dc7abdda42a460b67705d1b7f3820156081bbdabab6f6f428a8fa3bb3f8b1b", arch = "any",
    needs = ["artix-dark-theme", "artix-backgrounds", "artix-icons"],
    description = "Artix common desktop presets")
artix("artix-grub-theme", "2026.05-1", "b6105c67e7969a7119f75f0b388fe308cfb62f7800def17f39cc72074f9ca218", arch = "any",
    needs = ["grub"],
    description = "Artix GRUB theme")
artix("artix-gtk-presets", "20260903-1", "f570d6ab103fd65cf98b4222caee9528d0976f4d1962e49a8a4bf391c047caf7", arch = "any",
    needs = ["artix-desktop-presets", "mate-icon-theme-faenza", "qt5-styleplugins"],
    description = "Artix GTK presets (MATE, LXDE, XFCE and Cinnamon)")
artix("artix-i3-presets", "20200906-2", "a110213cbecbcda4da8d7cb44c48b57fe4f1c84dbcc6e7c5323a243e585424ff", arch = "any",
    description = "Artix Linux i3 presets")
artix("artix-metro", "3.3.0-1", "c71d517d1b0e77efb810b82f92a0c18d27a661b1abdf8c4c33a65feccc106fb4", arch = "any",
    needs = ["nodejs", "artools-pkg", "artix-checkupdates"],
    description = "Artix package pushing automation tool")
artix("artix-mlg", "0.2.10-1", "96598682d28367cfd7265bb992c450cf2cfb0ef97be22beda7592dcb97a2308f", arch = "any",
    needs = ["nodejs"],
    description = "Artix mirrorlist generator")
artix("artix-plasma-splash", "2026.05-2", "5087c1b05504e839bd5a8d30b2d83d42f4e63b363c276c43238f486df663445f", arch = "any",
    needs = ["plasma-desktop", "artix-dark-theme"],
    description = "Artix Plasma desktop splash screen")
artix("artix-qt-presets", "20260903-1", "a5b71750497edf15fd6f963b3e6d8b255a9dce1bf7f4303fcc4ae5b1f8c89b53", arch = "any",
    needs = ["artix-desktop-presets", "qt5-styleplugins"],
    description = "Artix Qt presets (KDE Plasma and LXQt)")
artix("artix-sddm-theme", "2026.05-2", "22454d6a7d183003ed09def7e373a6f97a1ec0b840cbea2dcf9e97136531b6d7", arch = "any",
    needs = ["sddm", "qt5-declarative", "artix-backgrounds"],
    description = "Artix SDDM theme")
artix("artixforge", "9.5.1.0-1", "5790bd5488a10647ae43761a7a730bae44916ed2e0ba3cbe8efabcbda62f47ee", arch = "any",
    needs = ["bash", "gum", "git", "curl", "openssl", "rsync", "coreutils", "jq", "iso-profiles", "whois"],
    description = "Modular TUI installer framework for Artix Linux")
artix("artixnews", "0.2.0-5", "61837946d85b36fbb9050c21e6b3a3f38825acc176509147c956d32b21a187f7",
    needs = ["python", "python-setuptools", "python-importlib-metadata"],
    description = "Utility for displaying Artixlinux news feed in console")
artix("aspnet-runtime", "10.0.14.sdk114-2", "4d077665eb0003aae4e797fdf7b516017e1b43ae6c16c6a837149c24d7213671",
    needs = ["dotnet-runtime"],
    description = "The ASP.NET Core runtime")
artix("aspnet-runtime-10.0", "10.0.14.sdk114-2", "7e8776c90420988a528f89463580359195fcae53112d036191bfcc50d6bd7d22",
    needs = ["dotnet-runtime-10.0"],
    description = "The ASP.NET Core runtime")
artix("aspnet-runtime-8.0", "8.0.33.sdk133-2", "061ab3323627b5335fbc5ed7e9f6b79afb9d6d438ae6d89a4c52d16d80adea6d",
    needs = ["dotnet-runtime-8.0"],
    description = "The ASP.NET Core runtime")
artix("aspnet-targeting-pack", "10.0.14.sdk114-2", "041c4d9da9229b1f4b4361904754d0b3d9208dabe342f65e0175b1ba890b4c28",
    needs = ["dotnet-targeting-pack"],
    description = "The ASP.NET Core targeting pack")
artix("aspnet-targeting-pack-10.0", "10.0.14.sdk114-2", "01e63ba1c112cc30b07c307fadea6ea6a2dd04884bbe04d9ec9596c4788c7dad",
    needs = ["dotnet-targeting-pack-10.0"],
    description = "The ASP.NET Core targeting pack")
artix("aspnet-targeting-pack-8.0", "8.0.33.sdk133-2", "44c1655b2768c827c8e9d84a41a1b47946488a5c818733793ff2e2cab15ab095",
    needs = ["dotnet-targeting-pack-8.0"],
    description = "The ASP.NET Core targeting pack")
artix("at", "3.2.5-5", "160552c43d9d809b601d57f120b40207fa54f44d22cbb68dc79046e168b7a831",
    needs = ["pam", "flex"],
    description = "AT and batch delayed command scheduling utility and daemon")
artix("at-dinit", "20211101-3", "bc46947353282d04963801907543cfad3f268cd35f6196da2ae85816ae5ea150", arch = "any",
    needs = ["at"],
    description = "dinit service scripts for at")
artix("at-openrc", "20261208-1", "b46adc8cdcd51bca5403420175ebb5ea8eebe15a99a5f8df992bdab372bfbfdb", arch = "any",
    needs = ["at"],
    description = "OpenRC at init script")
artix("at-runit", "20260729-1", "58d8726a61c7754761b6e10680ce3437499ff28782e99d47ff12f4248c793263", arch = "any",
    needs = ["at"],
    description = "Runit service script for at")
artix("at-s6", "20261202-1", "91cee2886bb050688a5449dd9ed0c8e14ca4487fcf672aa100e60fcc59c066e3", arch = "any",
    needs = ["at", "s6-base"],
    description = "s6-rc service scripts for at")
artix("atftp", "0.8.1-1", "e4e1de9d97fdc7403ce0b9a1709e2d4960e6eaea34c096541cd3aa722d263566",
    needs = ["pcre2", "readline"],
    description = "Client/server implementation of the TFTP protocol that implements RFCs 1350, 2090, 2347, 2348, and 2349")
artix("atftp-dinit", "20211101-4", "4acc88e393b5cd5987f01d6235690da8c2926162fb6cb8d38c98d45af79c192f", arch = "any",
    needs = ["atftp"],
    description = "dinit service scripts for atftp")
artix("atftp-openrc", "20261208-1", "c22b7cbe6878295e3c427b6f649c06e5087d560c1f566de895c1eca724898cba", arch = "any",
    needs = ["atftp"],
    description = "OpenRC script for atftp")
artix("atftp-runit", "20200425-4", "1cacb4d287c64f54b8a72d96a2a1d2371b97db4a735c028245f26e9f65fc438b", arch = "any",
    needs = ["atftp"],
    description = "Runit service script for atftp")
artix("atftp-s6", "20261202-1", "a03081d6d06f94881042b8a5bbd1dc508e60ec5cfa90933e4343e2a8c5bb5576", arch = "any",
    needs = ["atftp", "s6-base"],
    description = "s6-rc service scripts for atftp")
artix("atool", "0.39.0-10", "a00643e73693db721b33ebecb310390fe321286a0a46a05194bb224295c7f756", arch = "any",
    needs = ["file", "perl"],
    description = "A script for managing file archives of various types")
artix("atril", "1.28.7-3", "90c9144f6c6b554c64ab8d6692751745158295bc35ad71bc43a1105896111821",
    needs = ["at-spi2-core", "cairo", "dconf", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "libarchive", "libgepub", "libice", "libsecret", "libsm", "libsynctex", "libtiff", "libxml2", "mate-desktop", "pango", "poppler-glib", "webkit2gtk-4.1"],
    description = "A document viewer for MATE")
artix("audacious", "4.6.2-1", "3ba5676a8b81ea4566fd5e05f0b4e4c8ca21c93ae727bb11cc33cb478d70fffe",
    needs = ["cairo", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "libgcc", "libstdc++", "pango", "qt6-base", "qt6-imageformats", "qt6-svg", "audacious-plugins"],
    description = "Lightweight, advanced audio player focused on audio quality")
artix("audacious-plugins", "4.6.2-2", "d512d3363c1259dff2aa42840261c60ab81540b6e21ee63c6a23f4ea4e8957b7",
    needs = ["alsa-lib", "cairo", "curl", "faad2", "ffmpeg", "flac", "fluidsynth", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "jack2", "json-glib", "lame", "libbs2b", "libcddb", "libcdio", "libcdio-paranoia", "libcue", "libgcc", "libglvnd", "libmms", "libmodplug", "libnotify", "libogg", "libopenmpt", "libpipewire", "libpulse", "libsamplerate", "libsidplayfp", "libsndfile", "libsoxr", "libstdc++", "libvorbis", "libx11", "libxcomposite", "libxml2", "libxrender", "lirc", "mpg123", "neon", "opusfile", "pango", "qt6-base", "sdl3", "sndio", "wavpack", "zlib"],
    description = "Plugins for Audacious")
artix("aurutils", "10b-1", "012e45214506fdc9e49370643bb2a2f2513767d4fc1dc48e1b41f0d7a40edf3a", arch = "any",
    needs = ["git", "jq", "pacutils", "curl"],
    description = "helper tools for the arch user repository")
artix("autofs", "5.1.9-5", "7c2bad04804babef2533c9c1e0a6608fffb1ee41287392c6dd030c92376927a0",
    needs = ["libxml2"],
    description = "A kernel-based automounter for Linux")
artix("autofs-dinit", "20250621-2", "6e7cd4cc5057990ce87c464cd7747b8f4adc05d426617c8dad9731f403b0f4ef", arch = "any",
    needs = ["autofs"],
    description = "dinit service script for autofs")
artix("autofs-openrc", "20210506-1", "546fd0074cc22ebd46d6fd354bbb98fef7816f2cb4acb91b72ae2917db66053e", arch = "any",
    needs = ["autofs"],
    description = "OpenRC autofs init script")
artix("autofs-s6", "20210514-1", "0cc7937b0d4c59d68a39cc1e188c156433026542cbba38873141afe72a3d277d", arch = "any",
    needs = ["autofs", "s6-base"],
    description = "s6-rc service scripts for autofs")
artix("autorandr", "1.15-2", "ecd15ddfe0e4eb1c7bedfc92d56f327ed3b71357de7fd136f89a53060bae27a0", arch = "any",
    needs = ["python", "xorg-xdpyinfo", "xorg-xrandr"],
    description = "Auto-detect connected display hardware and load appropiate X11 setup using xrandr")
artix("autotiling", "1.9.4-1", "832872008acc7382c53e49677b256133f16c923502bccaf055f76737ad564558", arch = "any",
    needs = ["python", "python-i3ipc"],
    description = "Script for sway and i3 to automatically switch the horizontal / vertical window split orientation")
artix("autotiling-rs", "0.2.1-1", "a041e6a1068e4d083ec1fdbcbba7f162e8a8e918dc7da31a689f6401826057dc",
    description = "Automatically alternates container layouts between horizontal and vertical")
artix("avidemux-cli", "2.8.1-14", "0489a3905be07f9409235364d3f420826d31710de0f31f914d0abffa17c92377",
    needs = ["fontconfig", "glibc", "libgcc", "libstdc++", "libva", "libvdpau", "libvpx", "sqlite", "zlib"],
    description = "Graphical tool to edit video (filter/re-encode/split)")
artix("avidemux-qt", "2.8.1-14", "eb3a96838217c2d1dbcf88ad50cfe327e74d1b5381f8dca2529bc4c488c65dee",
    needs = ["avidemux-cli", "glibc", "glu", "hicolor-icon-theme", "libgcc", "libglvnd", "libstdc++", "libx11", "libxext", "libxv", "qt5-base", "x264", "x265"],
    description = "Graphical tool to edit video (filter/re-encode/split) - Qt GUI")
artix("awesome", "4.3-7.1", "42673b9cf871b3d36c3cf71cb5dec5a01d1468fcb8e933606378d30de195af02",
    needs = ["bash", "cairo", "dbus", "gdk-pixbuf2", "glib2", "glibc", "libx11", "libxcb", "libxdg-basedir", "libxkbcommon", "libxkbcommon-x11", "lua53", "lua53-lgi", "pango", "startup-notification", "xcb-util", "xcb-util-cursor", "xcb-util-keysyms", "xcb-util-wm", "xcb-util-xrm"],
    description = "Highly configurable framework window manager")
artix("awww", "0.12.1-1", "e7a54a26fac9e7ca47e8381e5659d3555a459d09e8b6b30981181ee29ef2da41",
    needs = ["dav1d", "glibc", "libgcc", "lz4"],
    description = "An Answer to your Wayland Wallpaper Woes")
artix("b43-firmware", "6.30.163.46-1", "942393a19988500cb26c5d1cff91a7f8bcc8879194b7dd3d053810240e322e1e", arch = "any",
    needs = ["linux"],
    description = "Firmware for Broadcom B43 wireless networking chips - latest release")
artix("b43-firmware-classic", "5.100.138-1", "08640dacf952156bf8226d9cf21aeef1d27b97c01392017504082df8f1f62199", arch = "any",
    needs = ["linux"],
    description = "Firmware for Broadcom B43 wireless networking chips - trusted release")
artix("b43legacy-firmware", "3.130.20.0-1", "c4c63948d014d3b248da2531f50ad3bdac687f55d9d033c9e5dfbbfba3ae1c9d", arch = "any",
    needs = ["linux"],
    description = "Firmware for Broadcom B43 wireless networking chips using the b43legacy driver")
artix("basu", "0.2.1-1.1", "863a31c0918bfc4c5e6e7e08aaa17927fb04c0f98d58c8da3dce03ab0788917e",
    needs = ["glibc", "gcc-libs", "libcap"],
    description = "The sd-bus library, extracted from systemd.")
artix("bat", "0.27.0-1", "d17e1dafe2d4c39450b8ff36cfb8cf930a55506292f7d02d828a9a72d0f4db38",
    needs = ["libgcc", "glibc", "libgit2", "oniguruma", "zlib"],
    description = "Cat clone with syntax highlighting and git integration")
artix("batticonplus", "2.0.1-1", "95bbe392f874e1507a947344f91f14bddeef161f4d680516c732225030d51d01",
    needs = ["libnotify", "gtk3"],
    description = "Lightweight battery icon for the system tray and notifier (based on cbatticon)")
artix("batticonplus-ayatana", "2.0.1-1", "ef0f61fe88979ee0c984e1bb9bbf8c2059cff6da75a94df0af12b8cb043621fa",
    needs = ["libnotify", "gtk3", "libayatana-appindicator"],
    description = "Lightweight battery icon for the system tray, wayland version (fork of cbatticon)")
artix("biber", "1:2.24-1.1", "0fdf43a493c2d59583b3a1d611c67bf2bf260c9f64abc98248b8731e708432af", arch = "any",
    needs = ["perl-autovivification", "perl-business-isbn", "perl-business-ismn", "perl-business-issn", "perl-class-accessor", "perl-data-compare", "perl-data-dump", "perl-data-uniqid", "perl-datetime-calendar-julian", "perl-datetime-format-builder", "perl-file-slurper", "perl-io-string", "perl-ipc-run3", "perl-lingua-translit", "perl-list-allutils", "perl-log-log4perl", "perl-lwp-protocol-https", "perl-mozilla-ca", "perl-parse-recdescent", "perl-perlio-utf8-strict", "perl-regexp-common", "perl-sort-key", "perl", "perl-text-bibtex", "perl-text-csv", "perl-text-roman", "perl-unicode-linebreak", "perl-xml-libxml-simple", "perl-xml-libxslt", "perl-xml-writer"],
    description = "A Unicode-capable BibTeX replacement for biblatex users")
artix("binaryen", "1:130-1", "523e9750e39b3ef54e1d454f3072833c58a00195b3c28101ee676959155cf45e",
    needs = ["libstdc++", "libgcc", "glibc"],
    description = "Compiler infrastructure and toolchain library for WebAssembly, in C++")
artix("birdtray", "1.9.0-2", "c1362c843874a3a70a58d8ad6a4180b4ab50fa1ac06d3e0f6daa1027a5b10295",
    needs = ["qt5-svg", "qt5-x11extras"],
    description = "Run Thunderbird with a system tray icon.")
artix("bitlbee", "3.6-2", "7a2d227ac27d72b8712670f42a7d705497fc8ced78e0bfb87570881d8647d3ad",
    needs = ["glib2", "gnutls"],
    description = "Brings instant messaging (XMPP, MSN, Yahoo!, AIM, ICQ, Twitter) to IRC")
artix("bitlbee-openrc", "20210506-1", "ac6493daec9a11e003de602199df21c62d73d8361ae185d3a000d7bb26941270", arch = "any",
    needs = ["bitlbee"],
    description = "OpenRC bitlbee init script")
artix("bleachbit", "6.0.7-1", "8490a5686da061ed0fb1310cf1df71cf2ee9677d03b130c7654a2e8a6d56d5e7", arch = "any",
    needs = ["glib2", "gtk3", "pango", "python", "python-charset-normalizer", "python-gobject", "python-psutil", "python-requests", "python-urllib3"],
    description = "Deletes unneeded files to free disk space and maintain privacy")
artix("blender", "17:5.2.3-5", "8afcf20542cbfb550721fab91f0c41e589a4cd65269506089cf6ebfe32627ae7",
    needs = ["alembic", "bash", "boost-libs", "ceres-solver", "draco", "embree", "expat", "ffmpeg", "fftw", "fmt", "freetype2", "glew", "glibc", "gmp", "hicolor-icon-theme", "imath", "intel-oneapi-compiler-dpcpp-cpp-runtime-libs", "intel-oneapi-compiler-shared-runtime-libs", "jack2", "jemalloc", "level-zero-loader", "libepoxy", "libgcc", "libharu", "libjpeg-turbo", "libpng", "libsndfile", "libspnav", "libstdc++", "libtiff", "libwebp", "libx11", "libxfixes", "libxi", "libxkbcommon", "libxml2", "libxrender", "libxxf86vm", "llvm-libs", "manifold", "materialx", "onetbb", "openal", "opencolorio", "openexr", "openimagedenoise", "openimageio", "openjpeg2", "openpgl", "openshadinglanguage", "opensubdiv", "openvdb", "openxr", "potrace", "pugixml", "pystring", "python", "python-cattrs", "python-numpy", "python-requests", "sdl2-compat", "shared-mime-info", "usd", "xdg-utils", "yaml-cpp", "zlib", "zstd"],
    description = "A fully integrated 3D graphics creation suite")
artix("blueman", "2.4.6-2", "a272965ebe9973af4219fb2f3d34a35291a1ae6d3c22f65adb1d1bfbe14247d8",
    needs = ["bluez", "bluez-libs", "gtk3", "libnm", "python-cairo", "python-gobject"],
    description = "GTK+ Bluetooth Manager")
artix("boinc", "8.2.15-6", "95ccb5959e6078a245e03593a3f63a94ea6d3179cacd207fc19f23b836e671b8",
    needs = ["curl", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "libgcc", "libjpeg-turbo", "libnotify", "libstdc++", "libx11", "libxss", "openssl", "wxwidgets-common", "wxwidgets-gtk3", "zlib"],
    description = "Berkeley Open Infrastructure for Network Computing for desktop")
artix("boinc-dinit", "20211101-4", "82f55a3ff732237381a2e3f19c1737374a6d50f07dec1d5c2e5757cf47dd67b1", arch = "any",
    needs = ["boinc"],
    description = "dinit service scripts for boinc")
artix("boinc-nox", "8.2.15-6", "3e6daf42fc703b11309839ad3dd089ed0f569f50d479334a4f717f6c09c2fe02",
    needs = ["curl", "glibc", "libgcc", "libjpeg-turbo", "libstdc++", "openssl", "zlib"],
    description = "Berkeley Open Infrastructure for Network Computing for desktop without Xorg dependencies")
artix("boinc-openrc", "20261208-1", "ca2eb08ef8276702574307b455304436d08492ae93788ed58d7046de11b15be2", arch = "any",
    needs = ["boinc"],
    description = "OpenRC boinc init script")
artix("boinc-runit", "20220807-1", "2af7bbbfd6b28c58c83f511a3ae075dae4ce5b4d21a213b7b1d98f0a7355ad4a", arch = "any",
    needs = ["boinc"],
    description = "Runit service script for boinc")
artix("boinc-s6", "20261202-1", "8d9969b78a4f1a29a46849e02f317bdb7b699e129927fc03477069c978db57b6", arch = "any",
    needs = ["boinc", "s6-base"],
    description = "s6-rc service scripts for boinc")
artix("box2d", "3.2.0-1", "688db2a224058cf132c03fefc5ba873b31c90755f085b2312f630fad75b398a4",
    needs = ["glibc"],
    description = "2D rigid body simulation library for games")
artix("bsd-games", "3.3-3", "e44a700b7aefa9d3ad4e7193cc48b68c99caedfd97db4022a2fae8469196c4b8",
    needs = ["ncurses"],
    description = "Linux port of the collection of BSD command line games")
artix("btrfs-assistant", "3.1.0-1", "5b2ff119881d57253bf9c4c8d91c3121ae112cf623f008e1890ac959eaee4045",
    needs = ["btrfs-progs", "diffutils", "glibc", "hicolor-icon-theme", "libgcc", "libstdc++", "polkit", "qt6-base", "util-linux"],
    description = "An application for managing BTRFS subvolumes and Snapper snapshots")
artix("bumblebee", "3.2.1-22", "d17e4eea34e01d182fe179d6263d5acdca6ecf67d8425ffb79ab812224ec7c42",
    needs = ["glibc", "libx11", "virtualgl", "glib2", "mesa"],
    description = "NVIDIA Optimus support for Linux through VirtualGL")
artix("bumblebee-dinit", "20211101-4", "9be341b2a7e4a1eb4605a3e48cf3d10d3e9c574cf95d814b823e479c2db7c8b2", arch = "any",
    needs = ["bumblebee"],
    description = "dinit service scripts for bumblebee")
artix("bumblebee-openrc", "20261208-1", "d0aa214664a35a068dfa07e54d8a37da80405918f347813b6e3c8bfc0b494618", arch = "any",
    needs = ["bumblebee"],
    description = "OpenRC bumblebee init script")
artix("bumblebee-runit", "20180314-4", "1ecadc95e44f26f3da68bf145de94e87b71ffe710483b6f4ea1f3b028d1fba80", arch = "any",
    needs = ["bumblebee"],
    description = "Runit service script for bumblebee")
artix("bumblebee-s6", "20261202-1", "47719005bdb06a510f19f82d014e5b9a5af338657c798a44d56d1a887a977e41", arch = "any",
    needs = ["bumblebee", "s6-base"],
    description = "s6-rc service scripts for bumblebee")
artix("busted", "2.3.0-3.1", "2d66c50fb6fc9f421b90c81f1257572a9d211d0652f600f59ce81af3d6701e11", arch = "any",
    needs = ["lua", "lua-busted"],
    description = "Elegant Lua unit testing (CLI)")
artix("cairo-dock", "3.7.0-1", "52586690b82a0eae66bf18fed8d0c9bdfcc349e7aebfa61b2a78bf37d77b8ca7",
    needs = ["gtk3", "gdk-pixbuf2", "glib2", "cairo", "pango", "librsvg", "libarchive", "libxml2", "libxrender", "glu", "curl", "libx11", "libxtst", "libxcomposite", "libxrandr", "libxinerama", "libsecret", "wayland", "json-c", "gtk-layer-shell"],
    description = "Light eye-candy fully themable animated dock")
artix("cairo-dock-plug-ins", "3.7.0-1", "5087d71ad12202c2f7a6f6d8858a49e24f98ee51e2b6ad242769642dcec9626e",
    needs = ["cairo-dock", "python", "python-gobject", "ruby", "cairo", "pango", "librsvg", "libxml2", "glib2", "gtk3", "gdk-pixbuf2", "alsa-lib", "libetpan", "gnome-menus", "gvfs", "libxklavier", "libxrandr", "libx11", "libxxf86vm", "upower", "zeitgeist", "libexif", "vte3", "lm_sensors", "curl", "wget", "libdbusmenu-glib", "libdbusmenu-gtk3", "libayatana-indicator", "ayatana-ido", "libical", "libpulse", "fftw", "json-c"],
    description = "Plugins for Cairo-Dock")
artix("cairo-perl", "1.109-7.1", "2c9acee72c52a6f5f021b94c878b50b4e4ae93579cc63c4e911ecababf684dbc",
    needs = ["cairo", "perl"],
    description = "Perl wrappers for cairo")
artix("caja", "1.28.1-1", "1665dde20f00f53e6bdfd1828071ed40785fa6986b404d821873e40b3d0fca0b",
    needs = ["at-spi2-core", "cairo", "dconf", "exempi", "gdk-pixbuf2", "glib2", "glibc", "gtk-layer-shell", "gtk3", "gvfs", "hicolor-icon-theme", "libexif", "libgcc", "libice", "libnotify", "libsm", "libx11", "libxml2", "mate-desktop", "pango"],
    description = "File manager for the MATE desktop")
artix("caja-admin", "0.0.5-1", "3e63a980ea3ec72cc3cae63becfd272b9c70a5c0cf90546a7f00aed97f813315", arch = "any",
    needs = ["caja", "polkit"],
    description = "Extension for Caja to do administrative operations")
artix("caja-audio-video-properties", "1.28.0-5", "f700ad7f0badee85c3fffd577c4d73c4b30f003e7b11b934c51853f556b680c8",
    needs = ["caja", "caja-extensions-common", "glib2", "glibc", "gst-plugins-base", "gst-plugins-base-libs", "gstreamer", "gtk3"],
    description = "A Caja extension to see information about audio or video files")
artix("caja-extensions-common", "1.28.0-5", "a94f17e3abef1f6720f8ba1f0c3105bc4b96d03494a73720fadbe681a9a77119",
    description = "Caja extensions (common files)")
artix("caja-gtkhash", "1.5-4", "279e92c29f4788368c66eb57906f99cf881c28c3c106e225d1576a5ae81fc454",
    needs = ["caja", "dconf", "gtk3", "libb2", "libgcrypt", "nettle"],
    description = "A GTK+ utility for computing message digests or checksums (Gtkhash with Caja filemanager plugin)")
artix("caja-image-converter", "1.28.0-5", "06292d8c9005590999a746a43bd1b419dbc866ce246a0682e8395d064ab9bf0e",
    needs = ["caja", "caja-extensions-common", "glib2", "glibc", "gtk3", "imagemagick"],
    description = "A Caja extension for simple image conversions")
artix("caja-open-terminal", "1.28.0-5", "05701f3894d4a0f8484fec10bc35340d54b10e6b378c712d4f06362bfc30a307",
    needs = ["caja", "caja-extensions-common", "dconf", "glib2", "glibc", "gtk3", "mate-desktop"],
    description = "A Caja extension for opening terminals in arbitrary local paths")
artix("caja-seahorse", "1.18.5-1", "5ba39fb0579b0bb465c7f47a2c34ac6d719b34ac889819ec3399721c989269db",
    needs = ["caja", "dbus-glib", "gcr", "gnupg", "gpgme", "gtk3", "intltool", "libcryptui", "libnotify", "seahorse"],
    description = "An extension for caja which allows encryption and decryption of OpenPGP files using GnuPG")
artix("caja-sendto", "1.28.0-5", "9dc3892ea992c0e6b0f9b97eeb5f0980416a06414ab32fd8de09a60492d0b77f",
    needs = ["caja", "caja-extensions-common", "dbus-glib", "dconf", "gdk-pixbuf2", "glib2", "glibc", "gssdp", "gtk3", "gupnp", "libgcc"],
    description = "A Caja extension for sending files")
artix("caja-share", "1.28.0-5", "95a474741aa29c990ce3dbbc69699bf3ca87ddd257076219e893d7d06724c736",
    needs = ["caja", "caja-extensions-common", "glib2", "glibc", "gtk3", "samba"],
    description = "A Caja extension to quickly share a folder")
artix("caja-wallpaper", "1.28.0-5", "269bfc385aa4517615aa7c5a3c285726fb3056a05d95bb03f0482ee529d83f3f",
    needs = ["caja", "caja-extensions-common", "glib2", "glibc"],
    description = "A Caja extension to quickly set wallpaper")
artix("caja-xattr-tags", "1.28.0-5", "dafcadfde29bb9f9faefac1a186994c37d2ebf95c807d538744ab078ee76f471",
    needs = ["caja", "caja-extensions-common", "glib2", "glibc"],
    description = "A Caja extension to see tags stored on xattrs")
artix("calibre", "8.7.0-12", "0d6fa7ca340a7bdf340e4178a96fe73ef2c34e4fefead17dbb58f7d2f0cd68ce",
    needs = ["hunspell", "hyphen", "icu", "jxrlib", "libmtp", "libstemmer", "libusb", "libwmf", "mtdev", "optipng", "podofo", "python-apsw", "python-beautifulsoup4", "python-css-parser", "python-cssselect", "python-dateutil", "python-dnspython", "python-faust-cchardet", "python-feedparser", "python-html2text", "python-html5-parser", "python-jeepney", "python-lxml", "python-lxml-html-clean", "python-markdown", "python-mechanize", "python-msgpack", "python-netifaces", "python-pdftotext", "python-pillow", "python-psutil", "python-py7zr", "python-pychm", "python-pycryptodome", "python-pygments", "python-pykakasi", "python-pyqt6", "python-pyqt6-webengine", "python-regex", "python-unrardll", "python-xxhash", "python-zeroconf", "python-zstandard", "qt6-imageformats", "qt6-multimedia", "qt6-speech", "qt6-svg", "qt6-webengine", "ttf-liberation", "uchardet", "udisks2", "zstd"],
    description = "Ebook management application")
artix("cargo-nextest", "0.9.151-1", "583b0f0ebc7bf9cf5fff3f973c280262167fe6d6ef5efa05e42008a0b2f63eb9",
    needs = ["rust", "glibc", "libgcc", "zstd"],
    description = "A next-generation test runner for Rust.")
artix("cargo-tauri", "2.11.5-1", "ddddb8f17843c618c47eb2d6429f407db2246a65ad2290085f1cca150e5e7516",
    needs = ["appmenu-gtk-module", "base-devel", "bzip2", "rust", "curl", "file", "glibc", "libappindicator-gtk3", "libgcc", "librsvg", "openssl", "wget", "xdotool", "xz"],
    description = "Command line interface for building Tauri apps")
artix("catfish", "4.20.1-2", "229b3b47251803d3bbb13716d28cc24d6286359a614985da7f6d2f4fb0232d5c", arch = "any",
    needs = ["python-dbus", "gtk3", "python-cairo", "python-gobject", "python-pexpect", "xdg-utils", "xfconf", "which"],
    description = "Versatile file searching tool")
artix("cava", "1.0.0-2", "494b610d11d4d580d3f9e2179b692c6d37b75003911fa138f927c31836e87976",
    needs = ["fftw", "glibc", "iniparser", "alsa-lib", "jack2", "libpipewire", "libpulse", "portaudio", "sndio", "libglvnd", "ncurses", "sdl2-compat"],
    description = "Console-based Audio Visualizer with support for multiple backends")
artix("ccze", "0.2.1-13.1", "4e2cab3631a2ca7a045b5f3ae5b037a42e0febba64566e2614b1cafddebe4d8e",
    needs = ["ncurses", "pcre"],
    description = "Robust and modular log colorizer with many plugins")
artix("cdemu-client", "3.3.1-1", "9053752c20b6fa4e1605c9e905521c76af3ce482dea9f72a75d02269e79366b6", arch = "any",
    needs = ["cdemu-daemon", "glib2", "python", "python-gobject"],
    description = "Simple command-line client for controlling cdemu-daemon")
artix("cdemu-daemon", "3.3.1-1", "84530e1be853556f649f9f1b8d37de2e5a1a1eb7c3986123cb6642eaa70acc48",
    needs = ["linux-zen", "dbus", "glib2", "glibc", "libao", "libmirage"],
    description = "CD/DVD-ROM device emulator daemon")
artix("cef", "156.0.30-2", "d6df14366f7d582bdeaef62cf4689660ad56755a701ecb988f9777acfe8c5d33",
    needs = ["alsa-lib", "at-spi2-core", "dbus", "libdrm", "libffi", "libpulse", "libxcomposite", "libxdamage", "libxkbcommon", "libxrandr", "mesa", "nss", "pango", "libudev", "fontconfig", "brotli", "libjpeg-turbo", "openh264", "simdutf", "highway", "dav1d", "flac", "libxml2", "zstd", "libwebp", "minizip", "opus", "double-conversion", "libxslt", "harfbuzz", "freetype2"],
    description = "Chromium Embedded Framework (CEF), simple framework for embedding Chromium-based browsers in other applications")
artix("ceres-solver", "2.2.0-5", "f099d58f5f62f393886bb2785876e40ff358434cbca6dfe2ea67ce630b52c8ba",
    needs = ["google-glog", "suitesparse", "lapack", "libstdc++", "glibc", "libgcc"],
    description = "Solver for nonlinear least squares problems")
artix("certbot", "5.12.0-1", "7713ab8525571b8961bd1aebd0461ffb3f9649dccb46a9660e1c8a53c01eafa1", arch = "any",
    needs = ["ca-certificates", "python", "python-acme", "python-configargparse", "python-configobj", "python-cryptography", "python-distro", "python-josepy", "python-parsedatetime", "python-pyrfc3339"],
    description = "An ACME client")
artix("certbot-apache", "5.12.0-1", "12c262972aa9e87ac31889be974179592bb7e1bb3d5cfa4d2bc7a094bb59d38a", arch = "any",
    needs = ["certbot", "python-acme", "python-augeas"],
    description = "Apache plugin for Certbot")
artix("certbot-dns-cloudflare", "5.12.0-1", "8fc60c41325b1e8aee92bba9068382ff32e69aea7790cbf202277565c66c06bb", arch = "any",
    needs = ["certbot", "python-acme", "python-cloudflare"],
    description = "Cloudflare DNS Authenticator plugin for Certbot")
artix("certbot-dns-digitalocean", "5.12.0-1", "136da7c1c6d5692f754f09cc466acf535a88a5bd749df424c55e27fc52b455f9", arch = "any",
    needs = ["certbot", "python-acme", "python-digitalocean"],
    description = "DigitalOcean DNS Authenticator plugin for Certbot")
artix("certbot-dns-dnsimple", "5.12.0-1", "10ae0b436c324306827ffb444bdfbefdb9161e37a8c642cf0a6cdc7cc93956c8", arch = "any",
    needs = ["certbot", "python-acme", "dns-lexicon"],
    description = "DNSimple DNS Authenticator plugin for Certbot")
artix("certbot-dns-dnsmadeeasy", "5.12.0-1", "8be04a3749d1270327e6ce19e138b3b58bd31c9ffd1e64c420fafba5bb9bcc1a", arch = "any",
    needs = ["certbot", "python-acme", "dns-lexicon"],
    description = "DNS Made Easy DNS Authenticator plugin for Certbot")
artix("certbot-dns-gehirn", "5.12.0-1", "1f68703af31ed55b1568dc6eaa3b2fc3a57dd50e7259541db0136731fb28a4fc", arch = "any",
    needs = ["certbot", "python-acme", "dns-lexicon"],
    description = "Gehirn DNS Authenticator plugin for Certbot")
artix("certbot-dns-google", "5.12.0-1", "af793efc960cafd7b127f50ec38abea7a25548993e1ad30d30236947c2627d2a", arch = "any",
    needs = ["certbot", "python-acme", "python-google-api-python-client", "python-httplib2"],
    description = "Google Cloud DNS Authenticator plugin for Certbot")
artix("certbot-dns-linode", "5.12.0-1", "19fc3db286b3150a949c101004116859b728fe9f247cddbe4ca1c07fc806020b", arch = "any",
    needs = ["certbot", "python-acme", "dns-lexicon"],
    description = "Linode DNS Authenticator plugin for Certbot")
artix("certbot-dns-luadns", "5.12.0-1", "41cad162f3c464be7928db6d7a91cded0bad863f5d8a55ec616bed59defaf70b", arch = "any",
    needs = ["certbot", "python-acme", "dns-lexicon"],
    description = "LuaDNS DNS Authenticator plugin for Certbot")
artix("certbot-dns-nsone", "5.12.0-1", "ec999f515ee4639ed7b5af8221a805754a168002a103c2c10b391df99df06fa8", arch = "any",
    needs = ["certbot", "python-acme", "dns-lexicon"],
    description = "NS1 DNS Authenticator plugin for Certbot")
artix("certbot-dns-ovh", "5.12.0-1", "d93d9383103aa250d1ae6b05084d83374be0ee368db4f386038b5e4a485d62ba", arch = "any",
    needs = ["certbot", "python-acme", "dns-lexicon"],
    description = "OVH DNS Authenticator plugin for Certbot")
artix("certbot-dns-rfc2136", "5.12.0-1", "5d85a4aabc4e8115d43a557c283a6382502614b29ad4ac5b6b23718fbf941df0", arch = "any",
    needs = ["certbot", "python-acme", "python-dnspython"],
    description = "RFC2136 DNS Authenticator plugin for Certbot")
artix("certbot-dns-route53", "5.12.0-1", "c88d44038396e93b7ca5cbd85b8e1a704996e94be4a0e0f486a83c6d94d03622", arch = "any",
    needs = ["certbot", "python-acme", "python-boto3"],
    description = "Route53 DNS Authenticator plugin for Certbot")
artix("certbot-dns-sakuracloud", "5.12.0-1", "4ed290981b28a3dbc82a98b60fdbb7df528bec6424f7fc7f13cec8a364c9a68a", arch = "any",
    needs = ["certbot", "python-acme", "dns-lexicon"],
    description = "Sakura Cloud DNS Authenticator plugin for Certbot")
artix("certbot-nginx", "5.12.0-1", "6b64fc4018b7647c65aaab25b74860613a5456222be86458cc6bc82687d2c933", arch = "any",
    needs = ["certbot", "python-acme", "python-pyopenssl", "python-pyparsing"],
    description = "Nginx plugin for Certbot")
artix("chatblade", "0.7.0-3", "fa6eaab0e08e2075a5b0736ec61500e50252a1ed63f352ded5e3e606edfd6015", arch = "any",
    needs = ["python", "python-openai", "python-platformdirs", "python-pylatexenc", "python-rich", "python-tiktoken", "python-yaml"],
    description = "A CLI Swiss Army Knife for ChatGPT")
artix("chawan", "0.5.4-1", "92023ce835e2dd72baa625ead99423f8df5235ee0fe810f33598c6b4b2d7f5b1",
    needs = ["glibc", "brotli", "libssh2", "openssl", "bash"],
    description = "A text-mode web browser and pager for Unix-like systems")
artix("chcgs", "0.1-3", "3dc6b8cd24c60b87935d520c63aceba7163f6f91773cfb124264b0ed41c10723",
    needs = ["skalibs"],
    description = "Daemonless and painless management of Linux cgroups")
artix("chess-tui", "2.9.0-1", "550c3db81f1477eeda6a40ec1bac61a69d4621aa40f8be92155caab838288466",
    needs = ["alsa-lib", "glibc", "libgcc", "openssl"],
    description = "Play chess in your terminal")
artix("chromium-bsu", "0.9.16.1-4", "f10ec04d82dd225869c0178c779869fc38b483313ff6bb1e3807cfcaf8f5c445",
    needs = ["freealut", "ftgl", "fontconfig", "glu", "hicolor-icon-theme", "libglvnd", "openal", "sdl2-compat", "sdl2_image"],
    description = "A fast paced top scrolling shooter")
artix("cinnamon", "6.8.5-1", "1da054b374c1fc307b958b73187f7ddf4100deb803cf1ee144795dbc1cb7baf2",
    needs = ["accountsservice", "at-spi2-core", "bash", "cairo", "cinnamon-control-center", "cinnamon-desktop", "cinnamon-menus", "cinnamon-screensaver", "cinnamon-session", "cinnamon-settings-daemon", "cinnamon-translations", "cjs", "dconf", "evolution-data-server", "gcr", "gdk-pixbuf2", "glib2", "glibc", "gnome-backgrounds", "gnome-themes-extra", "gsound", "gstreamer", "gtk3", "gtk4", "gtk4-layer-shell", "hicolor-icon-theme", "libgcc", "libgirepository", "libglvnd", "libibus", "libical", "libkeybinder3", "libnm", "libnotify", "libsecret", "libx11", "libxcomposite", "libxext", "libxfixes", "muffin", "nemo", "network-manager-applet", "pam", "pango", "papirus-icon-theme", "polkit", "python", "python-cairo", "python-gobject", "python-pam", "python-pexpect", "python-pillow", "python-psutil", "python-requests", "python-setproctitle", "python-tinycss2", "python-xapp", "python-xkbcommon", "sound-theme-freedesktop", "timezonemap", "upower", "xapp", "xdg-desktop-portal-xapp", "xdotool"],
    description = "Desktop environment which provides advanced innovative features and a traditional user experience")
artix("cinnamon-control-center", "6.8.1-1", "8bbaed7ced8dc42da03e6d49d6968b2581a2386268ae7712134c545ae7d171e2",
    needs = ["at-spi2-core", "cairo", "cinnamon-desktop", "cinnamon-settings-daemon", "colord", "dconf", "gdk-pixbuf2", "glib2", "glibc", "gnome-color-manager", "gtk3", "hicolor-icon-theme", "libgcc", "libcolord", "libgudev", "libmm-glib", "libnm", "libnma", "libwacom", "libx11", "libxi", "nm-connection-editor", "pango", "polkit", "upower"],
    description = "A collection of configuration plugins used in cinnamon-settings")
artix("cinnamon-desktop", "6.8.2-1", "b043058f5e88ac2e7e3e139f89e6bf7fc7aa465f9dd999142610668c4f2294f3",
    needs = ["cairo", "dconf", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "libgcc", "libpulse", "libseccomp", "libx11", "libxkbfile", "libelogind"],
    description = "Library with common API for various Cinnamon modules")
artix("cinnamon-menus", "6.8.0-1", "bd69daaa8aa1be1f4128a0573d01f8e5b4214a267d97600e317ec2917bd0864a",
    needs = ["glib2", "glibc"],
    description = "Cinnamon menu specifications")
artix("cinnamon-screensaver", "6.8.2-1.1", "31734f439c9d8d0fb3cec75c07daeac6fed666e501b3dc0b408b162aea7437d3",
    needs = ["accountsservice", "bash", "cinnamon-desktop", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "libgcc", "libx11", "libxext", "libxinerama", "libxrandr", "pam", "pango", "python", "python-cairo", "python-gobject", "python-setproctitle", "python-xapp", "xdotool", "xorg-xprop"],
    description = "Screensaver designed to integrate well with the Cinnamon desktop")
artix("cinnamon-session", "6.8.0-1.1", "3783881ae24e900be5f24af2e4ce99aa5952ad8176e62ff66f6e1c003c525a52",
    needs = ["bash", "cinnamon-desktop", "dconf", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "libcanberra", "libgcc", "libglvnd", "libice", "libsm", "libx11", "libxcomposite", "python", "python-gobject", "python-setproctitle", "libelogind", "xapp"],
    description = "The Cinnamon session handler")
artix("cinnamon-settings-daemon", "6.8.3-1", "e227de27610a6a2a54250fa433add16dfda7a404901cc99347ca680a85dd4c9b",
    needs = ["cairo", "cinnamon-desktop", "dconf", "fontconfig", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "lcms2", "libcanberra", "libcolord", "libcups", "libgcc", "libgudev", "libnotify", "libwacom", "libx11", "libxext", "libxi", "nspr", "nss", "pango", "polkit", "pulse-native-provider", "artix-archlinux-support", "upower"],
    description = "Settings daemon for Cinnamon")
artix("cinnamon-translations", "6.8.2-1", "d8d618962104588c244c9bea6bea5afc5b9a0fd6f39f22c3cda79caaed91c1dd", arch = "any",
    description = "Translations for Cinnamon and Nemo")
artix("cjs", "140.3-1", "1583a3800f171e9d9453c24326d4e1d387b7fdd56e61d1080f6b9adf87edf4a2",
    needs = ["cairo", "glib2", "glibc", "gobject-introspection-runtime", "js140", "libffi", "libgcc", "libstdc++", "libx11", "readline"],
    description = "JavaScript bindings for Cinnamon")
artix("clagrange", "2.0.5-1", "6c40cf32be1bf7d918ff2bb75d147b93ff6d6d5dd6fe9e8d663aa792af093d67",
    needs = ["hicolor-icon-theme", "libunistring", "openssl", "pcre2", "zlib", "ncurses", "lagrange-common"],
    description = "Beautiful Gemini Client")
artix("claws-mail", "4.4.0-7", "159a63ec4af215028c3940ae4d57a872ee51e40f4894da801a4b33059b010150",
    needs = ["gtk3", "gnutls", "startup-notification", "enchant", "gpgme", "libetpan", "compface", "libsm", "librsvg", "libldap", "glib2", "pango", "libice", "gdk-pixbuf2", "cairo", "nettle", "glibc", "hicolor-icon-theme", "bash"],
    description = "A GTK based e-mail client")
artix("clawsker", "1.4.1-1", "bc9d5cadc85aa06adf3b7f96bcd76de308553c432e1fe4318387d4e761951975", arch = "any",
    needs = ["perl-gtk3", "perl-locale-gettext", "perl-file-which", "claws-mail"],
    description = "An applet to edit Claws Mail's hidden preferences.")
artix("cliphist", "1:0.7.0-2", "d3124d6078d9895578c80b95df12eb5febc015ef9e3d455fe131a115db07d53b",
    needs = ["glibc", "wl-clipboard"],
    description = "wayland clipboard manager")
artix("clipit", "1.4.5-1", "96457a242e5c03024c97391f9c3c809a4c01f4c4980c456907e9373d674fabb4",
    needs = ["gtk3", "libappindicator-gtk3", "libayatana-appindicator"],
    description = "Lightweight GTK+ clipboard manager (fork of Parcellite)")
artix("code", "1.138.0-2", "9cc7d07e3a32f1c7b28fb91e2f567978aab5ad5cf9019c508387443b3b620968",
    needs = ["electron42", "libsecret", "libx11", "libxkbfile", "ripgrep"],
    description = "The Open Source build of Visual Studio Code (vscode) editor")
artix("codelite", "17.0.0-0", "ddebae46384f59995c3c5f0299a8b5b5f7403e1d586c814845f10170e583873e",
    needs = ["wxwidgets-gtk3", "clang", "lldb", "libedit", "libssh", "mariadb-libs", "ncurses", "uchardet", "hunspell", "ctags"],
    description = "Cross platform IDE for C, C++, Rust, Python, PHP and Node.js written in C++")
artix("coin", "1:4.0.10-1", "55b9199cca595e6238c9822811adc77d181afae031899880ccab25f613a17df6",
    needs = ["bash", "libglvnd", "libx11", "libgcc", "libstdc++", "glibc", "expat"],
    description = "3D graphics library compatible with Open Inventor")
artix("compface", "1.5.2-13", "f51b354ba7e995770d201eb286bde79f32f0fc8c10cb0fe38d8696b75a789def",
    needs = ["glibc"],
    description = "Utils & libs to convert from/to X-Face format.")
artix("conan", "2.19.1-1.1", "146fdc4ed20686475d9cada122bfc022d825bbb613c57370ee252ea17163c143", arch = "any",
    needs = ["sqlite", "python-requests", "python-urllib3", "python-colorama", "python-yaml", "python-patch-ng", "python-fasteners", "python-distro", "python-jinja", "python-dateutil", "python-bottle", "python-pluginbase", "python-pyjwt"],
    description = "A distributed, open source, C/C++ package manager.")
artix("conky-manager2", "2.7-2", "5256783c6dc73fe4bd903d10319d6da6446c4419bc631bafcf3d7eb3d680a6ad",
    needs = ["7zip", "cairo", "conky", "glib2", "glibc", "gtk3", "imagemagick", "json-glib", "libgee", "libx11", "rsync"],
    description = "GUI for managing Conky config files with options to browse and edit themes")
artix("connman-gtk", "1.1.1-3", "2c2be0acdf5e2d382b00630c9989452cedac28d56cf57a75e0b7a6d7b443dfbd",
    needs = ["glib2", "gtk3"],
    description = "Tray menu and GUI for ConnMan")
artix("copyq", "17.0.0-3", "498f287da7bc7b29777d30d070cbfb53a26fc8556d5ca567b9363767058a6337",
    needs = ["hicolor-icon-theme", "qt6-svg", "knotifications", "kstatusnotifieritem", "kguiaddons", "libxtst", "qca-qt6", "qtkeychain-qt6", "miniaudio"],
    description = "Clipboard manager with searchable and editable history")
artix("cosign", "3.1.3-1", "e9d4908410cfb13ed022f667f1e34833cad03fdbe7bde349ef2cbede9afd122d",
    needs = ["glibc"],
    description = "Container Signing with support for ephemeral keys and Sigstore signing")
artix("cosmic-app-library", "1:1.12.0-1", "3fdfa603f062859be63a96f617bfd17f476e5a87c03526aa2513b27741499f7a",
    needs = ["cosmic-icon-theme", "libgcc", "glibc", "libxkbcommon"],
    description = "Cosmic App Library")
artix("cosmic-applets", "1:1.12.0-1", "8c1aa99a13207167dd79c6b0923f2447050f946833817317ea28131b4af5a66d",
    needs = ["cosmic-icon-theme", "dbus", "libgcc", "glibc", "libinput", "libpipewire", "libpulse", "libxkbcommon", "libelogind", "util-linux"],
    description = "Applets for COSMIC Panel")
artix("cosmic-bg", "1:1.12.0-1", "e12fb69b82765a66863ecbcd76841ded4666c30781eb441ea0efd7669f9fb584",
    needs = ["cosmic-icon-theme", "libgcc", "glibc", "libxkbcommon", "dav1d"],
    description = "COSMIC session service which applies backgrounds to displays")
artix("cosmic-comp", "1:1.12.0-1", "c34ae0d1be9e59c9afd0d9e3547828b2f32a7b662e3b1d3000229094b79367c1",
    needs = ["fontconfig", "libgcc", "glibc", "libdisplay-info", "seatd", "libinput", "libxcb", "libxkbcommon", "mesa", "pixman", "libelogind", "wayland"],
    description = "Compositor for the COSMIC desktop environment")
artix("cosmic-files", "1:1.12.0-1", "cb8af8a2065ae5010e764efa5d4cf9e32b49d4d22b704695722c0febd38dd4be",
    needs = ["cosmic-icon-theme", "libgcc", "glib2", "glibc", "gvfs", "libxkbcommon", "xdg-utils", "zstd"],
    description = "File manager for the COSMIC desktop environment")
artix("cosmic-greeter", "1:1.12.0-1", "08146e788bfbd1b493af3506146aa5b6fecc0f85daebf6790b5892999ed908f7",
    needs = ["cosmic-comp", "cosmic-icon-theme", "dav1d", "libgcc", "glibc", "greetd", "libxkbcommon", "pam", "wayland"],
    description = "COSMIC greeter for greetd")
artix("cosmic-icon-theme", "1:1.12.0-1", "5382a7979e90b524991940a14f29765fbc7b6a8d7d6f152a5cc9ac3b78228d6c", arch = "any",
    needs = ["pop-icon-theme"],
    description = "Cosmic icon theme")
artix("cosmic-idle", "1:1.12.0-1", "37f57d47d01195b863e24545d590edc0fbd94dca79142835191e674b7d068dde",
    needs = ["libgcc", "glibc", "libxkbcommon", "wayland"],
    description = "Cosmic idle daemon")
artix("cosmic-initial-setup", "1:1.12.0-1", "f0d556aec4ff04783eac59a6cb4810b993bdc1d39f91d262e975fecae7ac1218",
    needs = ["cosmic-icon-theme", "libinput", "libpulse", "libxkbcommon", "polkit", "libelogind"],
    description = "COSMIC Initial Setup")
artix("cosmic-launcher", "1:1.12.0-1", "3b0ca0e0c2ade9d3881f9ba06db234b5d7be48ed9f4ef36390a0031ac26fd2d2",
    needs = ["cosmic-icon-theme", "libgcc", "glibc", "libxkbcommon", "pop-launcher", "wayland"],
    description = "Layer Shell frontend for Pop Launcher")
artix("cosmic-monitor", "1:1.12.0-1", "c4e63ac1a8b49e52ecfd6e157ab4068dda957919c4668d8cb95d4c6293c4a1ad",
    needs = ["libxkbcommon"],
    description = "COSMIC System Monitor")
artix("cosmic-notifications", "1:1.12.0-1", "eed58ab4784fac5b0bd8d68da5ada341a2d8ddafc8818dab2fcc287401aabe90",
    needs = ["cosmic-icon-theme", "libgcc", "glibc", "libxkbcommon", "wayland"],
    description = "Layer Shell notifications daemon which integrates with COSMIC")
artix("cosmic-osd", "1:1.12.0-1", "1f603127e2f47ee737141efce4ebc89f27bfd5d1019c7ac44d5cc5f1e184a873",
    needs = ["libgcc", "glibc", "libinput", "libpipewire", "libpulse", "libxkbcommon", "sound-theme-freedesktop", "libelogind", "wayland"],
    description = "COSMIC On-Screen Display")
artix("cosmic-osk", "1.12.0-1", "9fdf2e43d25e07f00ba21aa06fdcc3bee8874e248c5399a2533e1c47ef654f56",
    needs = ["libgcc", "glibc", "libxkbcommon", "wayland"],
    description = "On-screen keyboard for the COSMIC desktop environment")
artix("cosmic-panel", "1:1.12.0-1", "d5f4a119eca583949fa04918b6e1b4a98142d6768b40158e72f0abfbac5b5e92",
    needs = ["libgcc", "glibc", "libxkbcommon", "wayland"],
    description = "XDG Shell Wrapper Panel for Cosmic")
artix("cosmic-player", "1:1.12.0-1", "808428172938471f5507a76dd0073962f657950e93521464a71ae6eb3df8a8b5",
    needs = ["libgcc", "glib2", "glibc", "gst-plugins-base", "gst-plugins-base-libs", "gst-plugins-good", "gstreamer", "libxkbcommon"],
    description = "WIP COSMIC media player")
artix("cosmic-randr", "1:1.12.0-1", "30cfc52dbf51c8f47426d7c9fc80347c298b921a95f74e5a8fd0c9ff753ef9cd",
    needs = ["libgcc", "glibc", "wayland"],
    description = "Library and utility for displaying and configuring Wayland outputs")
artix("cosmic-screenshot", "1:1.12.0-1", "ea08b5845499ba2a57f7ebf2c6b680bf743cbc1842ce8c26e7b73ab76de33a4b",
    needs = ["cosmic-icon-theme", "libgcc", "glibc", "xdg-desktop-portal-cosmic"],
    description = "Utility for capturing screenshots via XDG Desktop Portal")
artix("cosmic-session", "1:1.12.0-1", "eab36922878bd52bf9b9a941fbec8a9154f4c735e8867fde7b3256b1d1c9a139",
    needs = ["bash", "cosmic-applets", "cosmic-app-library", "cosmic-bg", "cosmic-comp", "cosmic-files", "cosmic-greeter", "cosmic-icon-theme", "cosmic-idle", "cosmic-launcher", "cosmic-notifications", "cosmic-osd", "cosmic-panel", "cosmic-randr", "cosmic-screenshot", "cosmic-settings-daemon", "cosmic-settings", "cosmic-workspaces", "libgcc", "glibc", "noto-fonts", "switcheroo-control", "ttf-opensans", "vulkan-intel", "xdg-desktop-portal-cosmic", "xorg-xwayland"],
    description = "Session manager for the COSMIC desktop environment")
artix("cosmic-settings", "1:1.12.0-2", "034f7380e764b2b2d5a28125b4d466f5826b0a322cd8e8c2833cf043d7f18aca",
    needs = ["accountsservice", "adw-gtk-theme", "cosmic-icon-theme", "cosmic-theme-bundles", "cosmic-randr", "fontconfig", "libgcc", "glibc", "iso-codes", "libinput", "libpipewire", "libpulse", "libxkbcommon", "networkmanager", "nm-connection-editor", "pipewire-pulse", "libelogind", "ttf-opensans", "wayland"],
    description = "The settings application for the COSMIC desktop environment")
artix("cosmic-settings-daemon", "1:1.12.0-1", "34376c08966fc3d1c5969db09f9f80489a84effbdcb7dedc3374bf2e816b0629",
    needs = ["acpid", "adw-gtk-theme", "alsa-utils", "breeze-icons", "libgcc", "geoclue", "glibc", "libinput", "libpulse", "libpipewire", "playerctl", "cosmic-sound-theme", "qt6ct", "libelogind", "wireplumber", "xdg-utils"],
    description = "Cosmic settings daemon")
artix("cosmic-sound-theme", "1.12.0-1", "046248ef51cef8fc75e8386a6d99723940a09c6df02df433ffca03ae092347e3", arch = "any",
    description = "Sound theme for the COSMIC desktop environment")
artix("cosmic-store", "1:1.12.0-1", "f3f648a22de27617ba8eb616e8ece74f59c32febd43a8abd2d6571390f0e0624",
    needs = ["artixlinux-appstream-data", "cosmic-icon-theme", "flatpak", "libgcc", "glib2", "glibc", "libxkbcommon", "openssl", "wayland"],
    description = "Cosmic App Store")
artix("cosmic-terminal", "1:1.12.0-1", "9bba69a0ef8073a9e8735a252cb7567c24ff38b2c1c520dea2fd5fbe3c518c5f",
    needs = ["libgcc", "glibc", "libxkbcommon", "wayland", "cosmic-icon-theme"],
    description = "Cosmic Terminal Emulator")
artix("cosmic-text-editor", "1:1.12.0-1", "177fd5ea3a2554f316370d8afc1119dd083ee9258ae985228b5c36edec9988fa",
    needs = ["cosmic-icon-theme", "glib2", "libgcc", "glibc", "libxkbcommon", "wayland", "oniguruma"],
    description = "Text editor for the COSMIC desktop")
artix("cosmic-theme-bundles", "0.r4.g792870f-1", "97ba1dbcba40e23198bad88765a79bff05ce8726dde21d02dcad74fee76b8797", arch = "any",
    needs = ["cosmic-icon-theme"],
    description = "Built-in theme bundles for the COSMIC desktop environment")
artix("cosmic-viewer", "1.12.0-1", "e2df71c57ec2011e63d4093557b8fafd9e03b106b787de0dceb389482db2ef13",
    needs = ["dav1d", "libgcc", "glibc", "hicolor-icon-theme", "libde265", "libjpeg-turbo", "libstdc++", "libxkbcommon"],
    description = "Image viewer for the COSMIC desktop environment")
artix("cosmic-wallpapers", "2:1.12.0-1", "4bf454902521b592535c6f4907a87ada17ad59aa85a46870020b13dc0f80c517", arch = "any",
    description = "Wallpapers for the COSMIC Desktop Environment")
artix("cosmic-workspaces", "2:1.12.0-1", "daa9cbd819e8674b0e94c582a548e4e331fd64bfe22158fedbd9b1a09d85972c",
    needs = ["cosmic-icon-theme", "libgcc", "glibc", "libinput", "libxkbcommon", "mesa", "wayland"],
    description = "Cosmic workspaces")
artix("coturn", "4.18.0-3", "cae4670cfb2fbd06b878870e4fbc0dc2f7c6480d6cc1da30896a94833c8102b4",
    needs = ["libevent", "postgresql-libs", "mariadb-libs", "hiredis", "sqlite"],
    description = "Open-source implementation of TURN and STUN server")
artix("coturn-dinit", "20211101-4", "247c10582094e4a7b1e761fb0b1325155d346daa2fcee8b2ad58fefceee2de11", arch = "any",
    needs = ["coturn"],
    description = "dinit service scripts for coturn")
artix("coturn-openrc", "20261208-1", "ea17372c036c4046ebaae24da318b28ec0a6a35a53c566155af12dcc1ddf2e7d", arch = "any",
    needs = ["coturn"],
    description = "coturn/ OpenRC init")
artix("coturn-runit", "20200820-3", "ec2df60bb4a91a05099a0858995750e2ca62965c6a1b1f3029d3ac9f68da19a3", arch = "any",
    needs = ["coturn"],
    description = "Runit service script for coturn")
artix("coturn-s6", "20261202-1", "2b120ba7864bf1d4a92c5730dd056257c20ee5b0c595f32ff98a952a7a0a4bad", arch = "any",
    needs = ["coturn", "s6-base"],
    description = "s6-rc service scripts for coturn")
artix("cowsay", "3.8.4-1", "309ee4b18b761ce21db1300616fb6364bdcfb587cedccb97536298f3c88d9dff", arch = "any",
    needs = ["perl"],
    description = "Configurable talking cow (and a bit more)")
artix("cpptrace", "1.0.4-2", "b0be37ca1eb6add297493b15336e3f16c4f3b2fe6977407305b9dbd594980889",
    needs = ["glibc", "libdwarf", "libgcc", "libunwind", "libstdc++", "zstd"],
    description = "Simple, portable, and self-contained stacktrace library for C++11 and newer")
artix("cudnn-frontend", "1.34.0-1", "04ba9ecfb5f7cf65521e31ea0da3c053ce8432f5eab4a5cd5f169197a5d46af2",
    needs = ["glibc", "libstdc++", "libgcc", "cuda", "cudnn"],
    description = "Modern, open-source entry point to the cuDNN library")
artix("cvs", "1.11.23-16", "36f75f302133ccb978af94f6c2ccd27dcdfb368414861f2c48c60e88b3f4cd4f",
    needs = ["krb5"],
    description = "Source control")
artix("cython2", "0.29.37-1", "f53bc4d2acf4f8934b24ef61783e126507e0c50143ebfda925eab6859f77b39a",
    needs = ["python2"],
    description = "C-Extensions for Python 2")
artix("darkhttpd", "1.17-1", "422542e79c8596ae019f7ecb3f8abcf5c7b9e6cd845a009a5d1035effaa98fa1",
    needs = ["glibc"],
    description = "A small and secure static webserver")
artix("darkhttpd-dinit", "20230907-2", "a126280ff76536e4eada35bad631ecf12aa4421f702476545e58823052c61bef", arch = "any",
    needs = ["darkhttpd"],
    description = "dinit service scripts for darkhttpd")
artix("darkhttpd-openrc", "20261208-1", "50a110e63aeaa68d9503bc491e23a9bf349c240be22081578ceeb3f077e3c7f1", arch = "any",
    needs = ["darkhttpd"],
    description = "OpenRC darkhttpd init script")
artix("darkhttpd-runit", "20200711-2", "255e0cffaef3fc55beff9873cc090dece6ad6d1f2c1ad425375d8fc62a1808f2", arch = "any",
    needs = ["darkhttpd"],
    description = "runit service scripts for darkhttpd")
artix("darkhttpd-s6", "20261202-1", "a96a6dab23c7af5875ce2d3fdf6286ab1c0bcc77d0d30bcf47e7c5494e6195b3", arch = "any",
    needs = ["darkhttpd", "s6-base"],
    description = "s6-rc service scripts for darkhttpd")
artix("dbeaver", "26.2.5.2-1", "630ec8929c2ca57a99689fb467a8ba86d7450408710004644401fdffa3e5973e",
    needs = ["jdk-openjdk", "gtk3", "gtk-update-icon-cache", "libsecret"],
    description = "Free universal SQL Client for developers and database administrators (community edition)")
artix("ddclient", "4.0.0-1.1", "2ca470a7bf073c17c8edd0894b7a6e421b307326d891c9bdf533fa14496aa566", arch = "any",
    needs = ["curl", "perl-digest-sha1", "net-tools"],
    description = "Update dynamic DNS entries for accounts on many dynamic DNS services")
artix("ddclient-dinit", "20211101-4", "ec3c99bf70be4f84ddd9fc35d767eabd8ce1dcf0e70561268a811264a87ed0ed", arch = "any",
    needs = ["ddclient"],
    description = "dinit service scripts for ddclient")
artix("ddclient-openrc", "20261208-1", "531d31ddaef44350e412468dba7d4cb13e83e9a8a63278cd44aacd0a71cb9e37", arch = "any",
    needs = ["ddclient"],
    description = "OpenRC ddclient init script")
artix("ddclient-runit", "20180314-4", "57f35056c4d19c38eabb7e9722b14414575d94cede174cf01692e7efc04d89c7", arch = "any",
    needs = ["ddclient"],
    description = "Runit service script for ddclient")
artix("ddclient-s6", "20261202-1", "7fb97d7847cedf22fa90b956d7cd7206d1d93d2139a72d597921cd5fbe8b8066", arch = "any",
    needs = ["ddclient", "s6-base"],
    description = "s6-rc service scripts for ddclient")
artix("debuginfod-openrc", "20250803-1", "c7711679cb3218fb3cc6338841f818d940354c197199b72a8dbe5b778a07664a", arch = "any",
    needs = ["debuginfod"],
    description = "OpenRC debuginfod init script")
artix("deltachat-desktop", "2.69.0-1", "b61add864afc9ddf4b4503f0f973e4affc75ce12025c832f58f207bf1c820bed", arch = "any",
    needs = ["electron42", "bash", "hicolor-icon-theme", "deltachat-rpc-server"],
    description = "Decentralized private messenger with chat-shared tools and games for Desktop")
artix("deltachat-rpc-server", "2.69.0-1", "5c5c441c4a31c020693a76e6f214ac8081e9fac2b81c865501b6320de9698b5e",
    needs = ["glibc", "libgcc", "openssl", "sqlcipher"],
    description = "A JSON-RPC 2.0 interface to DeltaChat over standard I/O")
artix("dillo", "3.3.0-2", "5c02d975700242f7cbaede172aa12e679b07b9d84a9fdb8973dec67c5775dcc1",
    needs = ["brotli", "fltk1.3", "glibc", "hicolor-icon-theme", "libjpeg-turbo", "libpng", "libstdc++", "libwebp", "libx11", "openssl", "perl", "zlib"],
    description = "A small, fast graphical web browser built on FLTK")
artix("dino", "0.5.1-3", "cec8bc4a1fd6b5b5f8cdf8260a47be4b278b03336f9142565b87ed1282f33e7e",
    needs = ["glib2", "glib-networking", "gtk4", "libadwaita", "gpgme", "libgee", "libgcrypt", "libomemo-c", "libsoup3", "sqlite", "qrencode", "libnice", "gstreamer", "gst-plugins-base", "gst-plugins-good", "libsrtp", "webrtc-audio-processing", "gdk-pixbuf2"],
    description = "Modern XMPP (Jabber) chat client written in Vala")
artix("distrobox", "1.8.2.6-1", "ce09df7266f79016b833991376e76bc3b916ca4ec344317e6765270bb8a9e613", arch = "any",
    needs = ["bash", "hicolor-icon-theme"],
    description = "Use any linux distribution inside your terminal.")
artix("dlpack", "1.4-1", "2288ca07d48d14611a24091eb6d58406484164a709d4e690e41f110ea77ba8d7", arch = "any",
    description = "Open in-memory tensor structure for sharing tensors among frameworks")
artix("dns-over-https", "2.4.0-1", "a3b6a23bf33e5e4b70a04d679e9ce7783e1cc559bc3767b7cca57e5fb87f5764",
    description = "Client and server software to query DNS over HTTPS, using Google DNS-over-HTTPS protocol")
artix("dns-over-https-dinit", "20211101-4", "42592f82fb024c1df5fc954952f5c8f35048fc4bd8476f433167c161475e97a8", arch = "any",
    needs = ["dns-over-https"],
    description = "dinit service scripts for dns-over-https")
artix("dns-over-https-openrc", "20261208-1", "1a60c7e99ce93a27959c17828d8dca114dae56e5ae8b249cb675d4ebbec463e7", arch = "any",
    needs = ["dns-over-https"],
    description = "dns-over-https OpenRC init")
artix("dns-over-https-runit", "20200425-3", "a88f1353a043067cbf99f2939b9c6b0b614db6104ff4dd86070b214018a2523e", arch = "any",
    needs = ["dns-over-https"],
    description = "runit service scripts for dns-over-https")
artix("dns-over-https-s6", "20261202-1", "92c0d5b0906b75828fa3a635b42e171bb556c754fbefd9f104cc52c68b594464", arch = "any",
    needs = ["dns-over-https", "s6-base"],
    description = "s6-rc service scripts for dns-over-https")
artix("dnscrypt-proxy", "2.1.21-1", "32bb5ca62336659dee78be1dcf757c46c311d6984af8bf6e1167bd95f1fa3885",
    needs = ["glibc"],
    description = "A flexible DNS proxy, with support for encrypted DNS protocols")
artix("dnscrypt-proxy-dinit", "20211025-4", "e2c604a6c4edd6673a2c07753eb1dc6f40df72c6f3f9660a619a7c773c2fed4a", arch = "any",
    needs = ["dnscrypt-proxy"],
    description = "dinit service scripts for dnscrypt-proxy")
artix("dnscrypt-proxy-openrc", "20261208-1", "8c464d8534afc270757f3e045dcb75fbb8d487ecd6cbc5bccd68890996078d30", arch = "any",
    needs = ["dnscrypt-proxy"],
    description = "OpenRC dnscrypt-proxy init script")
artix("dnscrypt-proxy-runit", "20210513-2", "f44baf21001f7a61686d67f83893c78712a42062bc6fc8eeabed4c991825ba2b", arch = "any",
    needs = ["dnscrypt-proxy"],
    description = "runit service scripts for dnscrypt-proxy")
artix("dnscrypt-proxy-s6", "20261202-1", "467f4fda4795c30cc068e138f93a1c4775a3a3b9b7d5323f84d494bf824a975b", arch = "any",
    needs = ["dnscrypt-proxy", "s6-base"],
    description = "s6-rc service scripts for dnscrypt-proxy")
artix("dosbox", "0.74.3-4", "4babcf3774bdf2e93e52d40f70c7e07f0ac868e6ba74aa6b6edc2bcd591c406d",
    needs = ["alsa-lib", "glibc", "glu", "libgcc", "libglvnd", "libpng", "libstdc++", "libx11", "sdl12-compat", "sdl_net", "sdl_sound", "zlib"],
    description = "Emulator with builtin DOS for running DOS Games")
artix("dotnet-host", "10.0.14.sdk114-2", "60d87c20a844db3c188ca51ef3cb1a400c103dbfcb04e40016461736a8851a43",
    needs = ["glibc", "libgcc", "libstdc++"],
    description = "A generic driver for the .NET Core Command Line Interface")
artix("dotnet-runtime", "10.0.14.sdk114-2", "4014780a461cdc70fa5ad6921d561a6e1c75ced48c87ade71e7a4b3cdf3d2d81",
    needs = ["dotnet-host", "glibc", "icu", "krb5", "libgcc", "libstdc++", "libunwind", "zlib", "openssl-3"],
    description = "The .NET Core runtime")
artix("dotnet-runtime-10.0", "10.0.14.sdk114-2", "67e560933589a5492348fb7115e23ab78b164e11c178a250c0aafe60e5048db9",
    needs = ["dotnet-host", "glibc", "libgcc", "libstdc++", "icu", "krb5", "libunwind", "zlib", "openssl-3"],
    description = "The .NET Core runtime")
artix("dotnet-runtime-8.0", "8.0.33.sdk133-2", "b28d7232626402c6669e0892ffb78ef920f3aed681c10b12488e26e0b17a7b25",
    needs = ["dotnet-host", "glibc", "icu", "krb5", "libgcc", "libstdc++", "libunwind", "zlib", "openssl-3"],
    description = "The .NET Core runtime")
artix("dotnet-sdk", "10.0.14.sdk114-2", "4fea92406f67e476c554fb8b868f50fe3dc6ba8914dfb20ae8e437ce603b63ba",
    needs = ["dotnet-runtime", "dotnet-targeting-pack", "glibc", "libgcc", "libstdc++"],
    description = "The .NET Core SDK")
artix("dotnet-sdk-10.0", "10.0.14.sdk114-2", "d3c2639f978de61b4e7147d0c75fe45defcb92df1ed0452899c2585e3858f478",
    needs = ["dotnet-runtime-10.0", "dotnet-targeting-pack-10.0", "glibc", "libgcc", "libstdc++"],
    description = "The .NET Core SDK")
artix("dotnet-sdk-8.0", "8.0.33.sdk133-2", "69eb5207b45434fb1fe78a227333b20938e58069e95baeca848d7d29aabdc8b4",
    needs = ["dotnet-runtime-8.0", "dotnet-targeting-pack-8.0", "glibc", "libgcc", "libstdc++", "netstandard-targeting-pack"],
    description = "The .NET Core SDK")
artix("dotnet-source-built-artifacts", "10.0.14.sdk114-2", "cc284d7c8b0131f68afcd9a4babfe76b75002262158a4c05f2902be04b6670de",
    description = "Internal package for building the .NET Core SDK")
artix("dotnet-source-built-artifacts-10.0", "10.0.14.sdk114-2", "b417e55e0c6163b25aa62f2db13d11c63e7dd34c281e8a618ece205925756f24",
    description = "Internal package for building the .NET Core SDK")
artix("dotnet-source-built-artifacts-8.0", "8.0.33.sdk133-2", "b966cfb2f5c20f8f85e77ee33e168d7d2237312bc51b939998ec9feaa1763597",
    description = "Internal package for building the .NET Core SDK")
artix("dotnet-targeting-pack", "10.0.14.sdk114-2", "13b05584081d472f1674d5f4d76ccd344189ca9cb1d9e0110e6f7a4fc5eecfcf",
    description = "The .NET Core targeting pack")
artix("dotnet-targeting-pack-10.0", "10.0.14.sdk114-2", "d55158e999a92a3cf2468c80086dcdc7674e883dd0b1fd432c66ab3eea023050",
    description = "The .NET Core targeting pack")
artix("dotnet-targeting-pack-8.0", "8.0.33.sdk133-2", "198b5b4759a41562cddf53e81b33c044fb29a2ff3a5c8f785989e16396ca6cef",
    needs = ["netstandard-targeting-pack"],
    description = "The .NET Core targeting pack")
artix("doublecmd-qt5", "1.2.11-1", "c77ec2d5debf5e0b9d8b24daa7178856a57772b20a5a1e31e74f19586bd59859",
    needs = ["qt5pas", "desktop-file-utils", "hicolor-icon-theme", "shared-mime-info"],
    description = "twin-panel (commander-style) file manager (Qt5)")
artix("doublecmd-qt6", "1.2.11-1", "ebaae5df9f9147d4312b4725f1b14a35fc195807487f9a80adbfa1a65fbbf2a5",
    needs = ["qt6pas", "desktop-file-utils", "hicolor-icon-theme", "shared-mime-info"],
    description = "twin-panel (commander-style) file manager (Qt6)")
artix("dovecot", "2.4.5-2", "adc6b738375089fefcb4ac65400bc1ccc4629aeab9e77a40e17e9f197eb9a633",
    needs = ["glibc", "bzip2", "expat", "icu", "krb5", "libcap", "libgcc", "libsodium", "libstdc++", "libstemmer", "libxcrypt", "lz4", "mariadb-libs", "openssl-3", "pam", "pcre2", "postgresql-libs", "sqlite", "zlib", "zstd"],
    description = "An IMAP and POP3 server written with security primarily in mind")
artix("dovecot-dinit", "20230906-2", "5f7c1cfbdfd515d52ab406477fcd9a518ccfad2ffa234487a65c58d9dc69d9b4", arch = "any",
    needs = ["dovecot"],
    description = "dinit service scripts for dovecot")
artix("dovecot-openrc", "20261208-1", "661f308daeeb7cc4e8464aba16817efd003b2826c9aba87e38089f02eb0930ad", arch = "any",
    needs = ["dovecot"],
    description = "OpenRC dovecot init script")
artix("dovecot-runit", "20180314-5", "7188686095160e096dbd88e9d1cd4727c26d75cf5e3272cc8eced38b5c27dd31", arch = "any",
    needs = ["dovecot"],
    description = "Runit service script for dovecot")
artix("dovecot-s6", "20261202-1", "2e9a85305c68c798029d5d3bcb83c45293dc2e4087d2f167bb1c3459502d7954", arch = "any",
    needs = ["dovecot", "s6-base"],
    description = "s6-rc service scripts for dovecot")
artix("dropbear", "2026.94-1", "08ac1cee8fd23311f033274ab5d08f18212af1629493c58632c44be2c3207e2d",
    needs = ["glibc", "libxcrypt", "zlib"],
    description = "Lightweight SSH server")
artix("dropbear-dinit", "20211101-4", "701885feaa8208dbfe1dfbb0d509a98796b122d94bfe34119e06000351f9f67f", arch = "any",
    needs = ["dropbear"],
    description = "dinit service scripts for dropbear")
artix("dropbear-openrc", "20261208-1", "37fe5b450ac17fbbc6dae1308db87cb2af1fc8dc88b9816949d8bf18159c8563", arch = "any",
    needs = ["dropbear"],
    description = "dropbear OpenRC init")
artix("dropbear-runit", "20191211-4", "880334eb464210b3986eeeeeb7b81e173edcf361bf3cf2d6f2dcafec5f7601f1", arch = "any",
    needs = ["dropbear"],
    description = "Runit service script for dropbear")
artix("dropbear-s6", "20261202-1", "c5270ef0c7ab3f29f0e95959907577ece628c3ce8a5e37976c3e8426c1fa76f3", arch = "any",
    needs = ["dropbear", "s6-base"],
    description = "s6-rc service scripts for dropbear")
artix("dropbear-scp", "2026.94-1", "b21eed608b75f3974b8eaa34e78c635e10464c1798b61c420cc2986fb9e87dd0",
    needs = ["glibc"],
    description = "Lightweight application for copying files over SSH")
artix("duf", "0.9.1-1", "8048b14b4a6a8486acf46d36c2f6ddb20d07b4c6cc754c6491a9c3e7e1011289",
    needs = ["glibc"],
    description = "Disk Usage/Free Utility")
artix("dvtm", "0.15-6", "59dad706f9da9019f77f38ca5928448105a0488987b2cde19006892eaf665a3d",
    needs = ["ncurses"],
    description = "Dynamic virtual terminal manager.")
artix("easy-rsa", "3.2.7-1", "264b8b8fd661de44c894fa16075bf94484ea05ee3bb9c612a0835357af5abd00", arch = "any",
    needs = ["bc", "openssl", "bash", "grep"],
    description = "Simple shell based CA utility")
artix("easyeffects", "8.3.3-1", "95cac5e248e5fd37b6152b7d80e1d34e71e94f0c2e7004a7561962ee8ab44027",
    needs = ["kirigami", "kirigami-addons", "kiconthemes", "kconfigwidgets", "qqc2-desktop-style", "breeze-icons", "qt6-base", "qt6-graphs", "pipewire-pulse", "lilv", "libsamplerate", "libsndfile", "zita-convolver", "libebur128", "rnnoise", "soundtouch", "libbs2b", "nlohmann-json", "onetbb", "speexdsp", "gsl", "webrtc-audio-processing"],
    description = "Audio Effects for Pipewire applications")
artix("ecrire", "0.2.0-2.1", "94dcc1e000b5e4ac60cb0b6fdf7d560faee836b8de1ead7ceaf37b779ec9e563",
    needs = ["efl"],
    description = "Simple text editor based on EFL")
artix("edi", "0.8.0.r28.ge9d30f6-1.1", "37b48a8b2f515fe36c755e9b60319ebb77981bddf3363ceb2d084eb2762ab8e1",
    needs = ["efl", "clang", "check"],
    description = "EFL based IDE")
artix("efl", "1.29.0-3", "c7395aa10e7610340fc3d0b30507f0131d8e4ca0ecfcb6723c5e690de8af7472",
    needs = ["curl", "dbus", "fontconfig", "freetype2", "fribidi", "giflib", "glib2", "gstreamer", "gst-plugins-base-libs", "harfbuzz", "hicolor-icon-theme", "libglvnd", "libinput", "libjpeg-turbo", "libpng", "libpulse", "libpipewire", "libsndfile", "libtiff", "libunwind", "libwebp", "libx11", "libxcb", "libxcomposite", "libxcursor", "libxdamage", "libxext", "libxfixes", "libxi", "libxinerama", "libxkbcommon", "libxkbcommon-x11", "libxrandr", "libxrender", "libxss", "libxtst", "libxpresent", "lua52", "mailcap", "mesa", "openjpeg2", "openssl", "shared-mime-info", "libelogind", "gnu-free-fonts", "util-linux-libs", "wayland", "zlib", "libjxl", "libheif", "libavif"],
    description = "Enlightenment Foundation Libraries")
artix("efl-docs", "1.29.0-3", "862c9fbc6bf1fa866ef7526aa5b592c2b2e3fe09a27f440e28ed630e2c4401d2",
    description = "Documentation for the Enlightenment Foundation Libraries")
artix("egvi", "10.0-65.6", "6d07438b94de39263e0b10b637c4a6713915b882fbc2ce454383aaad688dc743",
    needs = ["evi-runtime", "gpm", "libxt", "gtk3", "glibc", "libgcrypt", "zlib", "libcanberra"],
    description = "EVi, a hard-fork of Vim v9.1.0 (Jan 2024) before AI was used in the project. (with advanced features, such as a GUI)")
artix("ejabberd", "26.09.1-2", "1291c2a0a48477cb7600d186916c084c2eacb0030456b9e833d0d2889b846f27",
    needs = ["expat", "openssl", "zlib", "erlang-core", "pam", "iproute2", "libyaml", "sqlite", "gd", "elixir", "erlang-mnesia", "erlang-os_mon", "erlang-odbc", "erlang-syntax_tools", "erlang-xmerl", "libstdc++", "libgcc", "glibc"],
    description = "Jabber server written in Erlang")
artix("ejabberd-dinit", "20230912-2", "13c61e7f831a263531b456fc3fd175e67b75699f56234b174e43854c7a055f00", arch = "any",
    needs = ["ejabberd"],
    description = "dinit service scripts for ejabberd")
artix("ejabberd-openrc", "20261208-1", "f633f94a7230187c2d3326c755f1794a8060157cf0404e6496d2fe0951f6a746", arch = "any",
    needs = ["ejabberd"],
    description = "ejabberd OpenRC init")
artix("ejabberd-runit", "20200607-3", "3b17a1fc30ee85e52afbf996e344cbf9fce6e8123ef7142f16bfd57c80937e8d", arch = "any",
    needs = ["ejabberd"],
    description = "runit service scripts for ejabberd")
artix("ejabberd-s6", "20261202-1", "ccd09d5aff86def71b74a7e054ce489f36c91cff63822d29c33f2f046025d8af", arch = "any",
    needs = ["ejabberd"],
    description = "s6-rc service scripts for ejabberd")
artix("electron", "1:42-1", "e06f6b5f8caa4196e86871173bf5ba55c2338b1e129527063abd49cd0357c26a", arch = "any",
    needs = ["electron42"],
    description = "Meta package providing the latest available stable Electron build")
artix("electron39", "39.8.10-3", "0f37b4abd2e4328cd6c5e4bb98cf92bd7fa3829c1ea779b8ffaa78e9d4ba65bd",
    needs = ["c-ares", "libgcc", "glibc", "gtk3", "libevent", "libffi", "libpulse", "nss", "zlib", "fontconfig", "brotli", "libjpeg-turbo", "flac", "libdrm", "libxml2", "minizip", "opus", "harfbuzz", "libxslt", "libpng", "freetype2"],
    description = "Build cross platform desktop apps with web technologies")
artix("electron40", "40.10.6-2", "547525d78ccf8a03b2a137b18226bcaf0ccc58b3250764b26e06b2bba003b149",
    needs = ["c-ares", "libgcc", "glibc", "gtk3", "libevent", "libffi", "libpulse", "nss", "zlib", "fontconfig", "brotli", "libjpeg-turbo", "flac", "libdrm", "libxml2", "minizip", "opus", "harfbuzz", "libxslt", "freetype2"],
    description = "Build cross platform desktop apps with web technologies")
artix("electron41", "41.10.7-2", "3d2d01fadc8a38c662330c2dd30760ce404d9527f668033e5c60f0b9d3a4c68c",
    needs = ["c-ares", "libgcc", "glibc", "gtk3", "libevent", "libffi", "libpulse", "nss", "zlib", "fontconfig", "brotli", "libjpeg-turbo", "flac", "libdrm", "libxml2", "minizip", "opus", "harfbuzz", "libxslt", "freetype2"],
    description = "Build cross platform desktop apps with web technologies")
artix("element-desktop", "1.12.25-1.3", "abfa36d882e101de1a5d53e9abb508fc584f19648331994bd7695a92a84dd9e4",
    needs = ["element-web", "electron42", "libsecret"],
    description = "Glossy Matrix collaboration client — desktop version.")
artix("element-web", "1.12.25-1.3", "ea5430e7d8bd4385911055d77c7e97bb04aafeb22fa1c6a35f796c5ecf962714",
    description = "Glossy Matrix collaboration client — web version.")
artix("elementary-icon-theme", "9.0.0-1", "88e2e25fca776c004f1eeaa23edfbfdadf37b52e14826eca150893d20403249c", arch = "any",
    needs = ["hicolor-icon-theme"],
    description = "Named, vector icons for elementary OS")
artix("elfinfo", "1.2.2-1", "60f180f188b8fd7d0cd5427cea523bf4c929f3d968ce68908835ec6e67f6f21c",
    description = "Detect which compiler version was used for compiling an ELF file")
artix("emptty", "0.16.1-1", "b1c1659bc0ab6bca51df5fbd6f328dd93b58ab6e65463c5077d36ceac99bd9a3",
    needs = ["pam", "libx11"],
    description = "Dead simple CLI Display Manager on TTY")
artix("engrampa", "1.28.7-1", "51d0fb407f18a213b44e5ce10df3f0a3f6a3057ad0cf171191412a2f2742c2d5",
    needs = ["cairo", "dconf", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "gzip", "hicolor-icon-theme", "json-glib", "libice", "libsm", "pango", "tar", "unzip", "zip"],
    description = "A file archiver for MATE")
artix("entice", "0.0.1-2", "8ce4a55b5026115bdaa82e58d2f8933168e62588ddcad6495f0aaa895833457b",
    needs = ["efl"],
    description = "Video Player based on EFL")
artix("enventor", "1.0.99-1.1", "d9510a36d07a27db56371be2c9092f07b4bdd9fff1d21a4a93a350028a366ba5",
    needs = ["moksha"],
    description = "EFL Edje EDC Theme Editor")
artix("eom", "1.28.1-2", "72713b7eeaf8d6c580f8a536f9bbc7eff981a3f16eb3c2f3fcf587517670b649",
    needs = ["at-spi2-core", "cairo", "dconf", "exempi", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "lcms2", "libexif", "libjpeg-turbo", "libpeas", "librsvg", "libx11", "libxml2", "mate-desktop", "zlib"],
    description = "An image viewer for MATE")
artix("eovim", "2.0.99-2.1", "45932f8014e08fae3400c6360d67d6a981087bbf1002178f2fe3ab93c303fc85",
    needs = ["efl", "neovim", "msgpack-c"],
    description = "EFL powered Neovim GUI")
artix("ephoto", "1.6.7-1", "f0610260ca9ebc75ebbeb05b0bc9c777e2e30763ca00877644be7fe6f1e78e02",
    needs = ["efl"],
    description = "A light image viewer based on EFL")
artix("epour", "0.7.0-2", "73777dcd265cb32dac6b3a73e03b6ba16e5b4ebae3f56217dc7cacaf1c6073a3",
    needs = ["efl"],
    description = "EFL Bittorrent client")
artix("equate", "0.1.1-1.1", "18d947c2c8a3df296bf9033d6883078ee08b198a192d8daef152881457fb1f92",
    needs = ["efl"],
    description = "Calculator based on EFL")
artix("esbuild", "0.28.2-1", "eefd92555d81a62c0d90f9297e91da52a85b8f48aec643518c79249b76e47803",
    needs = ["glibc"],
    description = "An extremely fast JavaScript and CSS bundler and minifier.")
artix("espeakup", "0.90-4", "9d95ca48bb84f67eaa79af98dbf1ad1975bc1268e1e833ff518efe6144079de3",
    needs = ["glibc", "espeak-ng", "alsa-lib"],
    description = "A light weight connector for espeak-ng and speakup")
artix("espeakup-dinit", "20230906-2", "1bd014d8fb1be57e3787dddddb98fe33953244e8096e9d9223d6c4c36146b3bc", arch = "any",
    needs = ["espeakup"],
    description = "dinit service scripts for espeakup")
artix("espeakup-openrc", "20261208-1", "848917b8b667e269432da980cf63140bdef73186f7f8f96c3cba24d63db68ac5", arch = "any",
    needs = ["espeakup"],
    description = "OpenRC espeakup init script")
artix("espeakup-runit", "20180314-5", "4a25c9e7d885f20edb098cc477cd116f174d8926cfb3296a9afc839e18c05a2a", arch = "any",
    needs = ["espeakup"],
    description = "Runit service script for espeakup")
artix("espeakup-s6", "20261202-1", "d66b7604f16ddd2542483509580edd10e7be713a1851f1fe80457c923b4628a0", arch = "any",
    needs = ["espeakup", "s6-base"],
    description = "s6-rc service scripts for espeakup")
artix("espionage", "1.1-2", "d98c8279b1a866edd74e8b53835cdcd8690323f2798b738a3a77ea861ef95a06", arch = "any",
    needs = ["python-efl", "python-distutils-extra"],
    description = "D-Bus inspector written in python that use the EFL")
artix("etherape", "0.9.22-1", "0baabc68e4e07e94d97319bc300f6100cf28953578a5b645ebb1e1a752306cef",
    needs = ["glibc", "glib2", "libpcap", "popt", "cairo", "gdk-pixbuf2", "gtk3"],
    description = "Graphical network monitor for various OSI layers and protocols")
artix("evi", "10.0-65.6", "c0000e5b60d5ac547adea80b63709226e5bfc7f648cb672f217636af99f73d09",
    needs = ["evi-runtime", "gpm", "acl", "glibc", "libgcrypt", "zlib"],
    description = "EVi, a hard-fork of Vim v9.1.0 (Jan 2024) before AI was used in the project.")
artix("evi-runtime", "10.0-65.6", "657c8e9c0942a941a31766303580a8bee21141525075600413bb243321c045ce",
    description = "EVi, a hard-fork of Vim v9.1.0 (Jan 2024) before AI was used in the project. (shared runtime)")
artix("evisum", "0.6.6-1", "4b97b2d5c27a15f7b0bdd27713cafa1c5d4b74e263b07b256e1c3df960a78ce8",
    needs = ["efl"],
    description = "Process monitor like top based on EFL")
artix("ex-evi-compat", "1-2", "3f916391679759d8e3d9f07a7d76711145148642cd69cd590a3411423a2db3a2", arch = "any",
    needs = ["evi"],
    description = "The ex and vi commands based on EVi's compatibility modes")
artix("exaile", "4.1.2-1", "207dfd9bac28eb985c5e669c2dded8dbd33ca37f1cec6fbb3de29ce511ab9025", arch = "any",
    needs = ["python", "gtk3", "gst-python", "gst-plugins-base", "gst-plugins-good", "librsvg", "moodbar", "python-mutagen", "python-dbus", "python-cairo", "python-lxml", "python-beautifulsoup4", "python-musicbrainzngs", "python-gobject"],
    description = "A full-featured Amarok-style media player for GTK+")
artix("execline-man-pages", "2.10.0.0.1-1", "211fd72e8f0911b2163a053a944abcc14fcf9e156b7c0e94d138805b49665d0f", arch = "any",
    description = "Manual pages for execline")
artix("exo", "4.20.0-2", "506e32fa59f11bd716a94a71fa9e7cbc99bf41363ff3279ccc0f212051f81b8d",
    needs = ["libxfce4ui", "hicolor-icon-theme"],
    description = "Application library for the Xfce desktop environment")
artix("express", "0.0.1-2.1", "56407651bdb3a6987cd251d8cdfb5a2ebecff2fe9c2b1bb797c8c6216a81f194",
    needs = ["efl"],
    description = "EFL based IRC Client")
artix("ext4magic", "0.3.2-5.1", "67468fa65908b0cf0196078b5864992589df93a131a4ffd921056fc8d0fdfc15",
    needs = ["bzip2", "file", "util-linux", "e2fsprogs"],
    description = "Recover deleted or overwritten files on ext3 and ext4 filesystems")
artix("extundelete", "0.2.4-2.1", "817cc3327a3df6c0c07dc73479c18146648d6a4fe0a4f6477771fdc7202d41f0", arch = "any",
    needs = ["glibc", "e2fsprogs"],
    description = "extundelete is a utility that can recover deleted files from an ext3 or ext4 partition.")
artix("faenza-icon-theme", "1.3.1-1.1", "c53ba3149e89549aef28387b71257e823f9b8489860d1b0038324b96e6fca399", arch = "any",
    description = "Square shaped, colorful icons for desktops")
artix("fail2ban", "1.1.1-1", "be4f4b17e600090b1e4957e50e14857abbd88b83482de8d3e9ebb0bcea270e63", arch = "any",
    needs = ["python-pyinotify", "sqlite", "whois"],
    description = "Bans IPs after too many failed authentication attempts")
artix("fail2ban-dinit", "20240312-2", "4866ab0207ab3e3aa78eb5d8440a9eda80243bd8ac3d34d204ed497e8f901f4c", arch = "any",
    needs = ["fail2ban"],
    description = "dinit service scripts for fail2ban")
artix("fail2ban-openrc", "20261208-1", "f7e1aa77db4f980c5f92a2b204ffb17bd81e7eb67924d5ae0f57a9ad1bbb366b", arch = "any",
    needs = ["fail2ban"],
    description = "OpenRC fail2ban init script")
artix("fail2ban-runit", "20210407-2", "648c06a93fe399c320684901cece83974dfa14ca1cc30ad94f6329708d0823cb", arch = "any",
    needs = ["fail2ban"],
    description = "Runit service script for fail2ban")
artix("fail2ban-s6", "20261202-1", "bae1dedaaa9eedcbcf38f5e3c5a86ac6cac6579615b6bec98004c432ed6389e6", arch = "any",
    needs = ["fail2ban", "s6-base"],
    description = "s6-rc service scripts for fail2ban")
artix("fastfetch", "2.72.0-1", "155b33d41e3ba1f483f726fd78a4b427c31d910e00c3082a23b2df1cb28077b2",
    needs = ["glibc", "yyjson"],
    description = "A feature-rich and performance oriented neofetch like system information tool")
artix("fceux", "2.8.1-2", "5987efc0ce5c07c08e39539a1f0521cb5f4bf3c60f8ff1f7aa3130cc8094a8ba",
    needs = ["gd", "libarchive", "lua", "minizip", "qt6-base", "sdl2-compat"],
    description = "Fast and ultra-compatible NES/Famicom emulator")
artix("fcgiwrap", "1.1.1-1", "ce1526dea362e03f5e868db2c99654bfc965e084e59ec2ee107150b24bfc0ca1",
    needs = ["fcgi"],
    description = "A simple server for running CGI applications over FastCGI.")
artix("fcgiwrap-dinit", "20220424-3", "341387b6ca58747bcdf140cc8763d094550ea037d93a915a198a300d79cda97b", arch = "any",
    needs = ["fcgiwrap"],
    description = "dinit service scripts for fcgiwrap")
artix("fcgiwrap-openrc", "20261208-1", "b49c1b845892b73666c7b63e897e406c9f27320feee3bd909dc6a96d3c80f4df", arch = "any",
    needs = ["fcgiwrap"],
    description = "fcgiwrap OpenRC init")
artix("fcgiwrap-runit", "20211208-1", "a98e96d4e1da74fd3c1deee2beec51da10bb5f1c501c01157b7cfc73513401bc", arch = "any",
    needs = ["fcgiwrap"],
    description = "runit service scripts for fcgiwrap")
artix("fcgiwrap-s6", "20261202-1", "de61fea6bd7c59485dbecf17f9fc81090b7ed7321d1a462c7a9005f2478374d7", arch = "any",
    needs = ["fcgiwrap", "s6-base"],
    description = "s6-rc service scripts for fcgiwrap")
artix("fcitx5-bamboo", "1.0.11-1", "61e2bfa915c1cf0245761f052494b05af4205a4dc73fec4b1c60caa80f4db21b",
    needs = ["fcitx5"],
    description = "Bamboo (Vietnamese Input Method) engine support for Fcitx")
artix("fcitx5-chinese-addons", "5.1.16-1", "327552ed1c8d404566ac769a02ecdd848d1ab1ec42f3aca262508aebe8e78acd",
    needs = ["curl", "fcitx5-qt", "libime", "opencc", "qt6-webengine"],
    description = "Addons related to Chinese, including IME previous bundled inside fcitx4")
artix("fcitx5-configtool", "5.1.18-1", "52af8da2b3db79dfea9290729466c90041992696709a0510807e4270e22a55f8",
    needs = ["fcitx5", "fcitx5-qt", "kdbusaddons", "kwidgetsaddons", "kitemviews", "kwindowsystem"],
    description = "Configuration Tool for Fcitx5")
artix("fcitx5-lua", "5.0.18-1", "f55c27d06c70508b803ad509bee0c26a1697fda53d23fd320fdfc97a569a9170",
    needs = ["fcitx5", "lua"],
    description = "Lua support for Fcitx 5")
artix("fcitx5-qt", "5.1.17-1", "5db220f8a0d8476777e5230aadde13791f69e55244ecfb0903914718d634925b",
    needs = ["glibc", "libgcc", "libstdc++", "libxcb", "libxkbcommon", "fcitx5", "qt6-base", "wayland"],
    description = "Fcitx5 Qt Library (Qt5 & Qt6 integrations)")
artix("fcitx5-unikey", "5.1.13-1", "6910c4c45bd813459aa568566bd30281aa00dc27354deb66654a8fb1d8821d47",
    needs = ["fcitx5-qt"],
    description = "Unikey engine support for Fcitx5")
artix("ffmpeg-redist-full", "5.0.1-3.1", "1b65bdd8bb7e898a4e2a62c791cd5cb549e3c5738c91f91f396569b4ef8fde80",
    needs = ["alsa-lib", "avisynthplus", "bzip2", "frei0r-plugins", "libgcrypt", "gmp", "gnutls", "ladspa", "libass", "aom", "aribb24", "libbluray", "libbs2b", "libcaca", "libcdio-paranoia", "dav1d", "libdc1394", "libavc1394", "libfdk-aac", "fontconfig", "freetype2", "fribidi", "glslang", "spirv-tools", "libgme", "gsm", "libiec61883", "libmodplug", "lame", "jack2", "opencore-amr", "openjpeg2", "opus", "libpulse", "librabbitmq-c", "rav1e", "librsvg", "rubberband", "rtmpdump", "smbclient", "snappy", "libsoxr", "speex", "srt", "libssh", "svt-hevc", "svt-av1", "libtheora", "twolame", "v4l-utils", "vid.stab", "vmaf", "libvorbis", "libvpx", "libwebp", "x264", "x265", "libxcb", "xvidcore", "libxml2", "zimg", "zeromq", "zvbi", "lv2", "lilv", "xz", "libmysofa", "openal", "ocl-icd", "libglvnd", "sndio", "sdl2-compat", "vapoursynth", "vulkan-icd-loader", "libxv", "libx11", "libxext", "zlib", "libomxil-bellagio", "libdrm", "intel-media-sdk", "libva", "libvdpau"],
    description = "Complete solution to record, convert and stream audio and video (all possible features without non-FOSS AUR dependencies, includes libfdk-aac and libsmbclient )")
artix("finch", "2.14.14-4", "4df2c2aa1e2f9cecd9073e96110d8a66d8f9f4280d956799362d4c057d61c77e",
    needs = ["libpurple", "libx11"],
    description = "ncurses-based messaging client")
artix("firefox", "161.0.1-1", "9e6da478da10acd93d263cef875b1c2518bbd9c7a77051703c6a1d02d6269683",
    needs = ["alsa-lib", "at-spi2-core", "bash", "cairo", "dbus", "ffmpeg", "fontconfig", "freetype2", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "libgcc", "libpulse", "libstdc++", "libx11", "libxcb", "libxcomposite", "libxdamage", "libxext", "libxfixes", "libxrandr", "libxss", "libxt", "mailcap", "nspr", "nss", "pango", "gnu-free-fonts"],
    description = "Fast, Private & Safe Web Browser")
artix("firefox-developer-edition-tridactyl", "1.25.0-1", "797ca39a5acef087b2282d84502abaafd41dc102917f9a8b171c85ba26120118", arch = "any",
    description = "Replace Firefox Developer Edition control mechanism with one modelled on Vim")
artix("firefox-esr", "153.9.0-1", "379e190b7f8312d152bccc8f95991629a4864fd493db7cbef5a044b1c4d42762",
    needs = ["alsa-lib", "at-spi2-core", "bash", "cairo", "dbus", "ffmpeg", "fontconfig", "freetype2", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "libgcc", "libpulse", "libstdc++", "libx11", "libxcb", "libxcomposite", "libxdamage", "libxext", "libxfixes", "libxrandr", "libxss", "libxt", "mailcap", "nspr", "nss", "pango", "gnu-free-fonts"],
    description = "Standalone web browser from mozilla.org, Extended Support Release")
artix("firefox-esr-i18n-ach", "153.9.0-1", "dcc5c4a1f8a871c242ab93b351c18b49a5bdf2b39019ac09d0a5082fa3b64e69",
    needs = ["firefox-esr"],
    description = "Acholi language pack for Firefox ESR")
artix("firefox-esr-i18n-af", "153.9.0-1", "a25442e2f614a31000494ad18d794b7f0113eb9ee3007f8bb1e8625293e77781",
    needs = ["firefox-esr"],
    description = "Afrikaans language pack for Firefox ESR")
artix("firefox-esr-i18n-an", "153.9.0-1", "2e14cdb16d3df8f8d7608ae4bc69d258c36e4880db62478b10eed82e3b8a5522",
    needs = ["firefox-esr"],
    description = "Aragonese language pack for Firefox ESR")
artix("firefox-esr-i18n-ar", "153.9.0-1", "df34021adaf644f104e830d096ba4ccacfe707bdea48a698e7eead962b21ba04",
    needs = ["firefox-esr"],
    description = "Arabic language pack for Firefox ESR")
artix("firefox-esr-i18n-ast", "153.9.0-1", "901ec25dd32e2b293b7486e92d5c78d5512d4981b0a3a731322ac56d87ddc151",
    needs = ["firefox-esr"],
    description = "Asturian language pack for Firefox ESR")
artix("firefox-esr-i18n-az", "153.9.0-1", "724c7b7837afdf715a8eb026b6fa0297be9dbcadf47f980bd475789391adb408",
    needs = ["firefox-esr"],
    description = "Azerbaijani language pack for Firefox ESR")
artix("firefox-esr-i18n-be", "153.9.0-1", "e1c08a9ebe188c0f5f30aabe7a30bb72aecee4889b7a50e860a5f65b65658495",
    needs = ["firefox-esr"],
    description = "Belarusian language pack for Firefox ESR")
artix("firefox-esr-i18n-bg", "153.9.0-1", "0d16eaf9016e7e90ac3716fd30bdae136e8d957b579ad9b0318ceead33db6536",
    needs = ["firefox-esr"],
    description = "Bulgarian language pack for Firefox ESR")
artix("firefox-esr-i18n-bn", "153.9.0-1", "7d51f605438f84255d27583eb0bb8605ca889cb3e3cd41cf5efbde210c45d6dd",
    needs = ["firefox-esr"],
    description = "Bengali language pack for Firefox ESR")
artix("firefox-esr-i18n-br", "153.9.0-1", "afda8a9d2653b872ca2c19fd79ecddebe25a8e65ba4f3cf40583b5a5c28a0866",
    needs = ["firefox-esr"],
    description = "Breton language pack for Firefox ESR")
artix("firefox-esr-i18n-bs", "153.9.0-1", "2d41d0646d4bc1c3c0e01a41142080d5d158d850f467adba49906d8fbb7604df",
    needs = ["firefox-esr"],
    description = "Bosnian language pack for Firefox ESR")
artix("firefox-esr-i18n-ca", "153.9.0-1", "b248f68af223a865d1dbe69b2501b0850aebc06ce6a3119ad15994998e40a2fd",
    needs = ["firefox-esr"],
    description = "Catalan language pack for Firefox ESR")
artix("firefox-esr-i18n-ca-valencia", "153.9.0-1", "524b4884de8573b80158c3b3fc44e784a26330332a41313d7e42d190e63d0005",
    needs = ["firefox-esr"],
    description = "Catalan (Valencian) language pack for Firefox ESR")
artix("firefox-esr-i18n-cak", "153.9.0-1", "1d914d467b7aaf72d2b2b4ce77574b768ba9dbaada55a12c1396d2b9f564109f",
    needs = ["firefox-esr"],
    description = "Maya Kaqchikel language pack for Firefox ESR")
artix("firefox-esr-i18n-cs", "153.9.0-1", "b445f9e87d8da9e87994fb85502957bfe874881dab3e72687f9ddee93a87c9d8",
    needs = ["firefox-esr"],
    description = "Czech language pack for Firefox ESR")
artix("firefox-esr-i18n-cy", "153.9.0-1", "7b8c9a27fcb4a0560dfba12852ccde36052dd1484b21c50f053e0aab4aa71ad6",
    needs = ["firefox-esr"],
    description = "Welsh language pack for Firefox ESR")
artix("firefox-esr-i18n-da", "153.9.0-1", "a12ed57df390672ea43cc1317ee844fc34a4300d27628e4cc56648243966eb41",
    needs = ["firefox-esr"],
    description = "Danish language pack for Firefox ESR")
artix("firefox-esr-i18n-de", "153.9.0-1", "417588bdfde04f7b04a465147a8d9cbc8f843733a51a1e974318b7daa4a011e4",
    needs = ["firefox-esr"],
    description = "German language pack for Firefox ESR")
artix("firefox-esr-i18n-dsb", "153.9.0-1", "a5cd6d1fb4ef5d9a0cd936d17a479c9040a80c6c66cdd3aa20d086a5f0ed32b7",
    needs = ["firefox-esr"],
    description = "Lower Sorbian language pack for Firefox ESR")
artix("firefox-esr-i18n-el", "153.9.0-1", "a57c1c4d69dc370a9657f6add91b1a92b58e25a43735b4cff45c4f06a9b9ff1d",
    needs = ["firefox-esr"],
    description = "Greek language pack for Firefox ESR")
artix("firefox-esr-i18n-en-ca", "153.9.0-1", "e8cb1e07d0688e830f958a0219e3a8269934bc86324477e018e7e31d862e6f6d",
    needs = ["firefox-esr"],
    description = "English (Canadian) language pack for Firefox ESR")
artix("firefox-esr-i18n-en-gb", "153.9.0-1", "6deb3ebcedbd6e4a75fd4d8d0943acdd6829fa65494b9e6f1862572c6c35df60",
    needs = ["firefox-esr"],
    description = "English (British) language pack for Firefox ESR")
artix("firefox-esr-i18n-en-us", "153.9.0-1", "ae45f6200ede3f66b868417135b1e4aadd39b76d4cdbbab663e71a6594ae6f03",
    needs = ["firefox-esr"],
    description = "English (US) language pack for Firefox ESR")
artix("firefox-esr-i18n-eo", "153.9.0-1", "4113c3d78e737afcd2129303431fc42f99dd13533361a0c20c918d33d984b5df",
    needs = ["firefox-esr"],
    description = "Esperanto language pack for Firefox ESR")
artix("firefox-esr-i18n-es-ar", "153.9.0-1", "baee96a24b84a8b4e8c91c9804c401158e53f577b18b0be4cb5f9dd377d36495",
    needs = ["firefox-esr"],
    description = "Spanish (Argentina) language pack for Firefox ESR")
artix("firefox-esr-i18n-es-cl", "153.9.0-1", "6acf274b4bfdb53e8482e8d119bfa0a2d2f69fdd7625c5830d312d9de62ccf63",
    needs = ["firefox-esr"],
    description = "Spanish (Chile) language pack for Firefox ESR")
artix("firefox-esr-i18n-es-es", "153.9.0-1", "2abf47cbca5800d6a944885d939e3ee8752e6f8c2e3a0b82396ae154df1874fc",
    needs = ["firefox-esr"],
    description = "Spanish (Spain) language pack for Firefox ESR")
artix("firefox-esr-i18n-es-mx", "153.9.0-1", "0907a9c844b14da12304ca0ae22b43e634af869bd60b95791e58b2863fe3a898",
    needs = ["firefox-esr"],
    description = "Spanish (Mexico) language pack for Firefox ESR")
artix("firefox-esr-i18n-et", "153.9.0-1", "0ac599749a04f06948f8dd52631c61caa2387c992f198574730771870aebdeb7",
    needs = ["firefox-esr"],
    description = "Estonian language pack for Firefox ESR")
artix("firefox-esr-i18n-eu", "153.9.0-1", "6d70bc42a9f17347dc6198ad92255866148322dfc66b0341467ed7d2231608a2",
    needs = ["firefox-esr"],
    description = "Basque language pack for Firefox ESR")
artix("firefox-esr-i18n-fa", "153.9.0-1", "0c1a1ac2f963ac04500df1a6a164c1d4654a8dca0086a8bcad9ef66432ffaa77",
    needs = ["firefox-esr"],
    description = "Persian language pack for Firefox ESR")
artix("firefox-esr-i18n-ff", "153.9.0-1", "c13fc9635ec62b973763b0994721b22e7864fa2fb0d8fec7f2a5525c148978a3",
    needs = ["firefox-esr"],
    description = "Fulah language pack for Firefox ESR")
artix("firefox-esr-i18n-fi", "153.9.0-1", "19509b94ef67002984a4ab444f1c405ead790ce8b2bf4ac17f0acd6bd3f97ed6",
    needs = ["firefox-esr"],
    description = "Finnish language pack for Firefox ESR")
artix("firefox-esr-i18n-fr", "153.9.0-1", "818b83820f49b2bd595cc373030031e3bb882d2855bca30058025c0cd786a95c",
    needs = ["firefox-esr"],
    description = "French language pack for Firefox ESR")
artix("firefox-esr-i18n-fy-nl", "153.9.0-1", "af660ed9246aae47b95877fb4c88405164a4d3f454d201e00cc30080253e31b4",
    needs = ["firefox-esr"],
    description = "Frisian language pack for Firefox ESR")
artix("firefox-esr-i18n-ga-ie", "153.9.0-1", "5a8f9a20012c595c151a8522fd011b9d301d084917155b8e989aba4969bdbf56",
    needs = ["firefox-esr"],
    description = "Irish language pack for Firefox ESR")
artix("firefox-esr-i18n-gd", "153.9.0-1", "b9580e0cde5fd64b98080604278a4c546796bcf1e97762906cc4a395beb4d6db",
    needs = ["firefox-esr"],
    description = "Gaelic (Scotland) language pack for Firefox ESR")
artix("firefox-esr-i18n-gl", "153.9.0-1", "c65fbdd4b79a7da0e47762d36cecfa1a03c004dd6f649636327fa43799eceed2",
    needs = ["firefox-esr"],
    description = "Galician language pack for Firefox ESR")
artix("firefox-esr-i18n-gn", "153.9.0-1", "c0cbb83e67ed7f2849b95fd95e117daa90d1dd5ae11403de37197189984216fb",
    needs = ["firefox-esr"],
    description = "Guarani language pack for Firefox ESR")
artix("firefox-esr-i18n-gu-in", "153.9.0-1", "2da3bf74a4081117f75f076adf0e845a25ea973d8db9f50492dd0b302f1b4741",
    needs = ["firefox-esr"],
    description = "Gujarati (India) language pack for Firefox ESR")
artix("firefox-esr-i18n-he", "153.9.0-1", "c2c4a92ef82b610302d10572268b3c5b6be87647bfe750283640334ed8e06c97",
    needs = ["firefox-esr"],
    description = "Hebrew language pack for Firefox ESR")
artix("firefox-esr-i18n-hi-in", "153.9.0-1", "d4974e5ff786452d23bf17e92750d1c304eb48e68786884d6b994c7ce4839f96",
    needs = ["firefox-esr"],
    description = "Hindi (India) language pack for Firefox ESR")
artix("firefox-esr-i18n-hr", "153.9.0-1", "158c8a670f836dad1c74afa14fd727256a32c16df8df9aa44f78994fa618b321",
    needs = ["firefox-esr"],
    description = "Croatian language pack for Firefox ESR")
artix("firefox-esr-i18n-hsb", "153.9.0-1", "7832f4861c714206501a9ad3ab22a1beee4d6fde2415db7be75923e01dcc2e02",
    needs = ["firefox-esr"],
    description = "Upper Sorbian language pack for Firefox ESR")
artix("firefox-esr-i18n-hu", "153.9.0-1", "d709ada27c86e79c7603e91a8514c1ed28e33128bfb9734a87beff0ae7533e43",
    needs = ["firefox-esr"],
    description = "Hungarian language pack for Firefox ESR")
artix("firefox-esr-i18n-hy-am", "153.9.0-1", "76030729a4b5d20971ce19199c53b67959f57ac499492b3bd70003c06940ba71",
    needs = ["firefox-esr"],
    description = "Armenian language pack for Firefox ESR")
artix("firefox-esr-i18n-ia", "153.9.0-1", "4ee6ceeafb4b6842dad16ead93b0f621f1e3be3c006327b0bc47e1775daf67f4",
    needs = ["firefox-esr"],
    description = "Interlingua language pack for Firefox ESR")
artix("firefox-esr-i18n-id", "153.9.0-1", "cae0e1862dfd262c98477475b821c6fe3326049528e5e1f4be44e2f5119189c2",
    needs = ["firefox-esr"],
    description = "Indonesian language pack for Firefox ESR")
artix("firefox-esr-i18n-is", "153.9.0-1", "08f8e8f803cfbb0447fdcb9c52c187b64cd02a63a5f96016639f30a59986863d",
    needs = ["firefox-esr"],
    description = "Icelandic language pack for Firefox ESR")
artix("firefox-esr-i18n-it", "153.9.0-1", "4e3a5c3137aacd61702927eaeb8e4d0b74a711e2312255e65c150cd8a33e6f8a",
    needs = ["firefox-esr"],
    description = "Italian language pack for Firefox ESR")
artix("firefox-esr-i18n-ja", "153.9.0-1", "2c42f4716573a15a31e9f1997d64e7911e5bc72378c011eb5dc7044574d1a653",
    needs = ["firefox-esr"],
    description = "Japanese language pack for Firefox ESR")
artix("firefox-esr-i18n-ka", "153.9.0-1", "e0921c26e5cfe4406acf9609cfe84223915e9d3286c203e161ba6d7bce71e0d9",
    needs = ["firefox-esr"],
    description = "Georgian language pack for Firefox ESR")
artix("firefox-esr-i18n-kab", "153.9.0-1", "e2756705a4580474a2ba8a4cafd8bff835616d3e993bb1074a5342d71d1b0247",
    needs = ["firefox-esr"],
    description = "Kabyle language pack for Firefox ESR")
artix("firefox-esr-i18n-kk", "153.9.0-1", "e9dce4d28d2b74f62ef550fce4c42367f6275fde1f4db6474d50f1e0f0461bf4",
    needs = ["firefox-esr"],
    description = "Kazakh language pack for Firefox ESR")
artix("firefox-esr-i18n-km", "153.9.0-1", "3e491bc24e593b42f97f13db951959534be8f76bd5af7b51596604bf74071e86",
    needs = ["firefox-esr"],
    description = "Khmer language pack for Firefox ESR")
artix("firefox-esr-i18n-kn", "153.9.0-1", "d4f26fd90156d6751ed1204177dccd07abefaf1a6aa87660e3b27178ec45af27",
    needs = ["firefox-esr"],
    description = "Kannada language pack for Firefox ESR")
artix("firefox-esr-i18n-ko", "153.9.0-1", "9d2c818d8bb4cd083cbed2449b37c2b0adcf6b443d4b91fbb37e7d73242e1088",
    needs = ["firefox-esr"],
    description = "Korean language pack for Firefox ESR")
artix("firefox-esr-i18n-lij", "153.9.0-1", "5f01f02fda2ddc7a2228bf07ee42666f4e27680acbd6266edb70961b8a619f8e",
    needs = ["firefox-esr"],
    description = "Ligurian language pack for Firefox ESR")
artix("firefox-esr-i18n-lt", "153.9.0-1", "5f13f55b1fa164e76695d0bef69edc155aa7813476c0dd87abd3ce9c58f3fe7d",
    needs = ["firefox-esr"],
    description = "Lithuanian language pack for Firefox ESR")
artix("firefox-esr-i18n-lv", "153.9.0-1", "a37cd7ad65dbd323c75de3d31ecbba951c78b414b0f85773eb280eaaafd544b2",
    needs = ["firefox-esr"],
    description = "Latvian language pack for Firefox ESR")
artix("firefox-esr-i18n-mk", "153.9.0-1", "a38e71f9f55855d1388cf98be0b383ac1ac0e495c10bd2762b7dc163bbc1ab3c",
    needs = ["firefox-esr"],
    description = "Macedonian language pack for Firefox ESR")
artix("firefox-esr-i18n-mr", "153.9.0-1", "205efbcfa8cdc34336259febfabad270ca785a18cbe8dbdab53a97bf779c067f",
    needs = ["firefox-esr"],
    description = "Marathi language pack for Firefox ESR")
artix("firefox-esr-i18n-ms", "153.9.0-1", "a11530b9b33d7614371c0c6a7909e53c3f9ee8e8de95c4deb2b79016ed2c3c67",
    needs = ["firefox-esr"],
    description = "Malay language pack for Firefox ESR")
artix("firefox-esr-i18n-my", "153.9.0-1", "dac8c1c55eff193981c9d3faf13d6cf09586b8d7f07ab1d59b1337f261163ad8",
    needs = ["firefox-esr"],
    description = "Burmese language pack for Firefox ESR")
artix("firefox-esr-i18n-nb-no", "153.9.0-1", "6f59eaec7ba3c28e50c86ef04a1b468f2672ab4971b6a3a23e0498a4386e6769",
    needs = ["firefox-esr"],
    description = "Norwegian (Bokmål) language pack for Firefox ESR")
artix("firefox-esr-i18n-ne-np", "153.9.0-1", "41017d5b4e0fae5bf2151f0a0c3a33efd1fee2c85ed236f2f9df395924157e32",
    needs = ["firefox-esr"],
    description = "Nepali language pack for Firefox ESR")
artix("firefox-esr-i18n-nl", "153.9.0-1", "f16c51e3a0fbea9f08d3e17d7b801c4bb5f7079c9108fb180d7f4c409e8cfe00",
    needs = ["firefox-esr"],
    description = "Dutch language pack for Firefox ESR")
artix("firefox-esr-i18n-nn-no", "153.9.0-1", "cb5cd4e4a9e26fbed6abf26108cb1ffc606db8b14f6262974648f727cf74593e",
    needs = ["firefox-esr"],
    description = "Norwegian (Nynorsk) language pack for Firefox ESR")
artix("firefox-esr-i18n-oc", "153.9.0-1", "33db70998d5a40b0710c151a0c1f99ca421784eb56b65399698d087cb5bcec1b",
    needs = ["firefox-esr"],
    description = "Occitan language pack for Firefox ESR")
artix("firefox-esr-i18n-pa-in", "153.9.0-1", "18f09604d1b05ab9c4903ecd15d8be3119b494c1108cd4d72a03c86b5fc1a149",
    needs = ["firefox-esr"],
    description = "Punjabi (India) language pack for Firefox ESR")
artix("firefox-esr-i18n-pl", "153.9.0-1", "5ad715a5e2f0ec4c5dbeac2db62c0130b1d9867f417d04ef0906d9b842b7b9a3",
    needs = ["firefox-esr"],
    description = "Polish language pack for Firefox ESR")
artix("firefox-esr-i18n-pt-br", "153.9.0-1", "547d3e4379f33f0437160c8c13d2376874400a8df6f28dff2f294ff51d1ed105",
    needs = ["firefox-esr"],
    description = "Portuguese (Brazilian) language pack for Firefox ESR")
artix("firefox-esr-i18n-pt-pt", "153.9.0-1", "f50b7be547493a2c72fd5a6f768b73084d5ba0173d8eca3b25211fdb48524d31",
    needs = ["firefox-esr"],
    description = "Portuguese (Portugal) language pack for Firefox ESR")
artix("firefox-esr-i18n-rm", "153.9.0-1", "be2191c7849b27f417c63c343382abb12f0b26d7ed8ac3c4686c7efe7d82902c",
    needs = ["firefox-esr"],
    description = "Romansh language pack for Firefox ESR")
artix("firefox-esr-i18n-ro", "153.9.0-1", "269aa8be7eb1e69b8ca79c8092ebefee3c6469f7f134f78e65f5c83841b27555",
    needs = ["firefox-esr"],
    description = "Romanian language pack for Firefox ESR")
artix("firefox-esr-i18n-ru", "153.9.0-1", "bdf14480f3f0fb732287ca90243481ffab1421dae7c891af7def1f0f738f2183",
    needs = ["firefox-esr"],
    description = "Russian language pack for Firefox ESR")
artix("firefox-esr-i18n-si", "153.9.0-1", "79005f88847e05961d2f2b55efe06cc45d059b45013eed2e6cc0eed7ec2401c2",
    needs = ["firefox-esr"],
    description = "Sinhala language pack for Firefox ESR")
artix("firefox-esr-i18n-sk", "153.9.0-1", "dcd471ef3fbf29b2a4fc44b6224ab0d8ab1f28657a08bc79217732e7361aa1c3",
    needs = ["firefox-esr"],
    description = "Slovak language pack for Firefox ESR")
artix("firefox-esr-i18n-sl", "153.9.0-1", "fcdf71fc51c23eccc15f938ab2a795707f6477ed53c5e0ef327c8db8f803cf82",
    needs = ["firefox-esr"],
    description = "Slovenian language pack for Firefox ESR")
artix("firefox-esr-i18n-son", "153.9.0-1", "55b3ab61a98414bd2738cffec43317317780f22042e258a8b2e064486565fe3b",
    needs = ["firefox-esr"],
    description = "Songhai language pack for Firefox ESR")
artix("firefox-esr-i18n-sq", "153.9.0-1", "8f17eb551c663dbbe6ed21314c0fed60eb0b7441f8f4a8aa01c13858c7fa18c4",
    needs = ["firefox-esr"],
    description = "Albanian language pack for Firefox ESR")
artix("firefox-esr-i18n-sr", "153.9.0-1", "b71d82170dfc6105198683a2fa67ec29135ab58301ba5d38bc86a6bea2960800",
    needs = ["firefox-esr"],
    description = "Serbian language pack for Firefox ESR")
artix("firefox-esr-i18n-sv-se", "153.9.0-1", "1d87731c505308d184d63e97d4f49e8f9f11982babb829025b55ad0fdd3072df",
    needs = ["firefox-esr"],
    description = "Swedish language pack for Firefox ESR")
artix("firefox-esr-i18n-ta", "153.9.0-1", "1cde987a0b32e01f0488904a7c3f5e1d7b2a7a26fbc9bdc3cd8fdf81fa5d2a0d",
    needs = ["firefox-esr"],
    description = "Tamil language pack for Firefox ESR")
artix("firefox-esr-i18n-te", "153.9.0-1", "f882a26e6b3dc198c42935dc63bc685bd2e855334d334492557829de7d416d71",
    needs = ["firefox-esr"],
    description = "Telugu language pack for Firefox ESR")
artix("firefox-esr-i18n-th", "153.9.0-1", "61bcf8fc0e17134880788dfc3d7c4d106b0ba65612feba14fa7ecba33640f9d8",
    needs = ["firefox-esr"],
    description = "Thai language pack for Firefox ESR")
artix("firefox-esr-i18n-tl", "153.9.0-1", "9fd42f50160f9a1ac70618759543fd15f09e74895bf84881793bb9f27646ef7f",
    needs = ["firefox-esr"],
    description = "Tagalog language pack for Firefox ESR")
artix("firefox-esr-i18n-tr", "153.9.0-1", "479376181912e23b5711ec28f08e62aaaf956f0d4b526737befd9e00e23147b2",
    needs = ["firefox-esr"],
    description = "Turkish language pack for Firefox ESR")
artix("firefox-esr-i18n-trs", "153.9.0-1", "9835f6dd23dfcddadf73a862f15506c33c8f11f4187f4e7721c331c81d44dd7d",
    needs = ["firefox-esr"],
    description = "Chicahuaxtla Triqui language pack for Firefox ESR")
artix("firefox-esr-i18n-uk", "153.9.0-1", "6d6b79e324cdc87e1ffb6f32d08d66c4d43abb6cac2ddd8bc6a09ba4227dfede",
    needs = ["firefox-esr"],
    description = "Ukrainian language pack for Firefox ESR")
artix("firefox-esr-i18n-ur", "153.9.0-1", "d95fcf459424333dcffe59d9e2ef597f09670973c80764fb846b663f9cc60c7d",
    needs = ["firefox-esr"],
    description = "Urdu language pack for Firefox ESR")
artix("firefox-esr-i18n-uz", "153.9.0-1", "815f67f887c4b48f4386deecb0d7e633f9606e16dd74f4d8e3bbc91d0223a03f",
    needs = ["firefox-esr"],
    description = "Uzbek language pack for Firefox ESR")
artix("firefox-esr-i18n-vi", "153.9.0-1", "ce375b72ec624383ab2597de9cfd3bb2d0f6b762b2c1bcf8a09c23b1ce0a744a",
    needs = ["firefox-esr"],
    description = "Vietnamese language pack for Firefox ESR")
artix("firefox-esr-i18n-xh", "153.9.0-1", "4af97fa4336aa529451b63c883e36385e38ae3ad44d487663d9f20a6db5a0e6f",
    needs = ["firefox-esr"],
    description = "Xhosa language pack for Firefox ESR")
artix("firefox-esr-i18n-zh-cn", "153.9.0-1", "63dc677636671693772c4fe69a3733deab5d1595b25f0220a30b9983d7ba2bfb",
    needs = ["firefox-esr"],
    description = "Chinese (Simplified) language pack for Firefox ESR")
artix("firefox-esr-i18n-zh-tw", "153.9.0-1", "93481db5f8ee6d81bddf5ca9be2b5252e7b2ef5841a513a735049c1b64034ca2",
    needs = ["firefox-esr"],
    description = "Chinese (Traditional) language pack for Firefox ESR")
artix("firefox-esr-tridactyl", "1.25.0-1", "f61d2c30f20d11bf2cc1f94f49dc1b8a03da599df26dab1f6faa84d8bffe32ab", arch = "any",
    description = "Replace Firefox ESR control mechanism with one modelled on Vim")
artix("firefox-i18n-ach", "161.0.1-1", "481f92dc8fb462c8db058407c39c9bc1d82168dc44348df9136b54190d558aa6", arch = "any",
    needs = ["firefox"],
    description = "Acholi language pack for Firefox")
artix("firefox-i18n-af", "161.0.1-1", "c14fcc8bcffbdfb0352ecb02f41e4c0d29a284d9536dc66d239fa2519893e513", arch = "any",
    needs = ["firefox"],
    description = "Afrikaans language pack for Firefox")
artix("firefox-i18n-an", "161.0.1-1", "e581909f0deb6265b904dee5ae46cd72e4f0cfa92e4b3b31940a9f392e4c7d4c", arch = "any",
    needs = ["firefox"],
    description = "Aragonese language pack for Firefox")
artix("firefox-i18n-ar", "161.0.1-1", "37580136ca1653b276d39c8fb41c76cfb3df5854fb230fee40a9e014086c78a5", arch = "any",
    needs = ["firefox"],
    description = "Arabic language pack for Firefox")
artix("firefox-i18n-ast", "161.0.1-1", "9554ac9c6aa717716ff97ebca995194c76a7a974f708b03dab3a9ea10e22e72b", arch = "any",
    needs = ["firefox"],
    description = "Asturian language pack for Firefox")
artix("firefox-i18n-az", "161.0.1-1", "48f4f2a37aa16d2f35d956c92a4d92c45485968ddce38a4d3dc827b87eb2073b", arch = "any",
    needs = ["firefox"],
    description = "Azerbaijani language pack for Firefox")
artix("firefox-i18n-be", "161.0.1-1", "bafdbd4092e8bd883f843e77e853ea9dd06ca39a75834781ed56efcf2373122a", arch = "any",
    needs = ["firefox"],
    description = "Belarusian language pack for Firefox")
artix("firefox-i18n-bg", "161.0.1-1", "c3a73b46bfa718a81aed02e54a74e322e44bfdf680291e4173a61a25b6139200", arch = "any",
    needs = ["firefox"],
    description = "Bulgarian language pack for Firefox")
artix("firefox-i18n-bn", "161.0.1-1", "7c062ef8476343e92dff1ce2cd5efb265bf4ee0587343ec2e271b1dce9a04261", arch = "any",
    needs = ["firefox"],
    description = "Bengali language pack for Firefox")
artix("firefox-i18n-br", "161.0.1-1", "33bc9bf01892b9f460b17df303e2307f0d7c07b2756d6a1d1c42934e156b27c5", arch = "any",
    needs = ["firefox"],
    description = "Breton language pack for Firefox")
artix("firefox-i18n-bs", "161.0.1-1", "9fc7e74d23f80f185b5349f47e59774caa386a408ed2f033132ad94b333bb4cd", arch = "any",
    needs = ["firefox"],
    description = "Bosnian language pack for Firefox")
artix("firefox-i18n-ca", "161.0.1-1", "73bca3adebcc546aa5f485f363ab76af384494c85deb56e15368ae1e6266c672", arch = "any",
    needs = ["firefox"],
    description = "Catalan language pack for Firefox")
artix("firefox-i18n-ca-valencia", "161.0.1-1", "0fe582ad1f98b4e2e70055fa3fdabbacec707036341d013243fc4b9f67978ce2", arch = "any",
    needs = ["firefox"],
    description = "Catalan (Valencian) language pack for Firefox")
artix("firefox-i18n-cak", "161.0.1-1", "f385dee8c46e8c7272266df6f6a59263cb84c0f27e0c4121982a86d93e44ebaf", arch = "any",
    needs = ["firefox"],
    description = "Maya Kaqchikel language pack for Firefox")
artix("firefox-i18n-cs", "161.0.1-1", "b24da4b1aa3d874168841a3a30b41adae9a793009e9b3fcca243027e7d78b9df", arch = "any",
    needs = ["firefox"],
    description = "Czech language pack for Firefox")
artix("firefox-i18n-cy", "161.0.1-1", "3246f1f790e07cc381d4d3b499b7574b95ac54f919532898125d05fd4d4772dc", arch = "any",
    needs = ["firefox"],
    description = "Welsh language pack for Firefox")
artix("firefox-i18n-da", "161.0.1-1", "658359d60688a3cfc79a7670cc0d8d013eda6ceb44e18a3e55afa32f9a76d58c", arch = "any",
    needs = ["firefox"],
    description = "Danish language pack for Firefox")
artix("firefox-i18n-de", "161.0.1-1", "8ffe015eb4ed0e54b7e8efc58097eb0d852b792956cea1429daa0a2140a5cac8", arch = "any",
    needs = ["firefox"],
    description = "German language pack for Firefox")
artix("firefox-i18n-dsb", "161.0.1-1", "20b0e9512d8e1069dd1852413efcececcb49b2c67131c4838cd712cf8c391503", arch = "any",
    needs = ["firefox"],
    description = "Lower Sorbian language pack for Firefox")
artix("firefox-i18n-el", "161.0.1-1", "1a28d1df897ce7945345a5ba707abb8f536d9a5ad4692efd7795d388954a1593", arch = "any",
    needs = ["firefox"],
    description = "Greek language pack for Firefox")
artix("firefox-i18n-en-ca", "161.0.1-1", "6f81af32b04380c27728f31e2518f957d4c4c34ff0830518257e0e1b9f6a01b2", arch = "any",
    needs = ["firefox"],
    description = "English (Canadian) language pack for Firefox")
artix("firefox-i18n-en-gb", "161.0.1-1", "54f0a20847bca9cd0307a0294f7277a6ec3be280a4fcb6df281b89cd9396521c", arch = "any",
    needs = ["firefox"],
    description = "English (British) language pack for Firefox")
artix("firefox-i18n-en-us", "161.0.1-1", "a43c1642aab662472f5cb00a1d4849d53520ae4a462c8751ebc85cbbd8127932", arch = "any",
    needs = ["firefox"],
    description = "English (US) language pack for Firefox")
artix("firefox-i18n-eo", "161.0.1-1", "bac0c3b7723eedcbc11cc33f41d6d3e17fd87f9c0272ae2448a6327113880605", arch = "any",
    needs = ["firefox"],
    description = "Esperanto language pack for Firefox")
artix("firefox-i18n-es-ar", "161.0.1-1", "a7b875a3a5dd4de8e2f738c01356eda1ab0331f3d020a56874de08280dbbb5f5", arch = "any",
    needs = ["firefox"],
    description = "Spanish (Argentina) language pack for Firefox")
artix("firefox-i18n-es-cl", "161.0.1-1", "2b31fee715a1b527ddef12a06f9a5c6e034274bfdfef7cbc8ae3fa3a01dcbf0a", arch = "any",
    needs = ["firefox"],
    description = "Spanish (Chile) language pack for Firefox")
artix("firefox-i18n-es-es", "161.0.1-1", "1cddb56ade0eadb81c95c796fef8826b2df88b552225a24ae860befb479057a2", arch = "any",
    needs = ["firefox"],
    description = "Spanish (Spain) language pack for Firefox")
artix("firefox-i18n-es-mx", "161.0.1-1", "c606042c9b23a0053e9152a4092357e2f834319cacca5bc2bba25869f9b063f8", arch = "any",
    needs = ["firefox"],
    description = "Spanish (Mexico) language pack for Firefox")
artix("firefox-i18n-et", "161.0.1-1", "a50fbacfe677ea21937fff0a0f0bed6c60594bd8a4cf0bb89098c16adcd1b090", arch = "any",
    needs = ["firefox"],
    description = "Estonian language pack for Firefox")
artix("firefox-i18n-eu", "161.0.1-1", "8f73f28f95d0505b416b845b4752fe8bed5a5bae71eb44390df2ba39982ed7e8", arch = "any",
    needs = ["firefox"],
    description = "Basque language pack for Firefox")
artix("firefox-i18n-fa", "161.0.1-1", "1ae8847f4a950db3019fe100862e00c1998d7910731f0d7a5ffd21e2d3d18dbb", arch = "any",
    needs = ["firefox"],
    description = "Persian language pack for Firefox")
artix("firefox-i18n-ff", "161.0.1-1", "b0b6421d6db774248ec18899f75ee45159374fdf3556b43e91512e33ade7bfff", arch = "any",
    needs = ["firefox"],
    description = "Fulah language pack for Firefox")
artix("firefox-i18n-fi", "161.0.1-1", "cfe87a86ec27fec1bb2b06bee33066e03aaca28e85677b29cc6459f9bc785d5c", arch = "any",
    needs = ["firefox"],
    description = "Finnish language pack for Firefox")
artix("firefox-i18n-fr", "161.0.1-1", "2e2fe17b8d0e7fc0b6b1267599939a5ec1239372aeafc838b7e8d126ad815ff3", arch = "any",
    needs = ["firefox"],
    description = "French language pack for Firefox")
artix("firefox-i18n-fur", "161.0.1-1", "263dc194565772eca6e2c5029aff910e8e1eb701f0430b3abcae7251b5aebbc1", arch = "any",
    needs = ["firefox"],
    description = "Friulian language pack for Firefox")
artix("firefox-i18n-fy-nl", "161.0.1-1", "e9c3fc3eef85e6effb9dc947189b548174214d695df937103e5607e1e694f60c", arch = "any",
    needs = ["firefox"],
    description = "Frisian language pack for Firefox")
artix("firefox-i18n-ga-ie", "161.0.1-1", "128ce13fa5a477016f3b8512254e179e16fcf28f8a345d476faab4ad1607ca03", arch = "any",
    needs = ["firefox"],
    description = "Irish language pack for Firefox")
artix("firefox-i18n-gd", "161.0.1-1", "0f55758d1d19ed5393023609c3e978d2eb662fbf40641cc394e3f074f112d5bd", arch = "any",
    needs = ["firefox"],
    description = "Gaelic (Scotland) language pack for Firefox")
artix("firefox-i18n-gl", "161.0.1-1", "f29c196b14d17cd2cd426298a7f4f1a4ca2c8366c64969fb48176d2624779354", arch = "any",
    needs = ["firefox"],
    description = "Galician language pack for Firefox")
artix("firefox-i18n-gn", "161.0.1-1", "68a2a0fc48d72c641b32142555832b892ded95401a82da4959d9ff90b0e352cd", arch = "any",
    needs = ["firefox"],
    description = "Guarani language pack for Firefox")
artix("firefox-i18n-gu-in", "161.0.1-1", "002c080d812d69ab6a497f823e26f0b176f4d7813a6215da0179e02302e163b9", arch = "any",
    needs = ["firefox"],
    description = "Gujarati (India) language pack for Firefox")
artix("firefox-i18n-he", "161.0.1-1", "3cb60fcdbbb9b931d88500f4a79a066249ff407f40125369d9463cca105df28f", arch = "any",
    needs = ["firefox"],
    description = "Hebrew language pack for Firefox")
artix("firefox-i18n-hi-in", "161.0.1-1", "cf5391913560df2ca5706ef6873e028d51ce60178bf9d87d6b15e14538a58adf", arch = "any",
    needs = ["firefox"],
    description = "Hindi (India) language pack for Firefox")
artix("firefox-i18n-hr", "161.0.1-1", "4d004e1ae5fc578a1497ef87ef06f205a178f2a283875814540150984fd37bcc", arch = "any",
    needs = ["firefox"],
    description = "Croatian language pack for Firefox")
artix("firefox-i18n-hsb", "161.0.1-1", "323445751299940bdfb6d6c899004fac3ed2f567449b9ac171ae3d470a159199", arch = "any",
    needs = ["firefox"],
    description = "Upper Sorbian language pack for Firefox")
artix("firefox-i18n-hu", "161.0.1-1", "79fa4daed2587a53f08deee9add3e014c3d8eb53d2a3773f24f71080f943f72c", arch = "any",
    needs = ["firefox"],
    description = "Hungarian language pack for Firefox")
artix("firefox-i18n-hy-am", "161.0.1-1", "ef1e88f1951d99fd3cd0ea7471098bed0331d6bd40a69215cd462f8891ec015e", arch = "any",
    needs = ["firefox"],
    description = "Armenian language pack for Firefox")
artix("firefox-i18n-ia", "161.0.1-1", "9c67195e766ae9eff0ac04e171464a0f2530b2a1721d965abefbaa6f5a1f6251", arch = "any",
    needs = ["firefox"],
    description = "Interlingua language pack for Firefox")
artix("firefox-i18n-id", "161.0.1-1", "182edb3604b61a17c8ba5aa16800ee0b1e9d78f6ef24a2f19f9d62968ed5fb6b", arch = "any",
    needs = ["firefox"],
    description = "Indonesian language pack for Firefox")
artix("firefox-i18n-is", "161.0.1-1", "d13058ccdb0a24eec714b9d35ac2891dfb7feee6e2936e085c1f3d97863e4dea", arch = "any",
    needs = ["firefox"],
    description = "Icelandic language pack for Firefox")
artix("firefox-i18n-it", "161.0.1-1", "77c7bccfc2ad88333a375f0f01450d7cfad86337277b102d53e0c45e111649d3", arch = "any",
    needs = ["firefox"],
    description = "Italian language pack for Firefox")
artix("firefox-i18n-ja", "161.0.1-1", "2f5851d07aeb061202b927fd5d1bd20d0699b4abf2e3124cde609ae29ec1da48", arch = "any",
    needs = ["firefox"],
    description = "Japanese language pack for Firefox")
artix("firefox-i18n-ka", "161.0.1-1", "2164f51efea6277af42457b8df610b9106127d54c37d496a41985154463a0b1b", arch = "any",
    needs = ["firefox"],
    description = "Georgian language pack for Firefox")
artix("firefox-i18n-kab", "161.0.1-1", "554a28854669a398e4503f90345f21ce9266eb14d807f79647ebb8d503b7a5f5", arch = "any",
    needs = ["firefox"],
    description = "Kabyle language pack for Firefox")
artix("firefox-i18n-kk", "161.0.1-1", "61cd1ba6525a6ce02bc7fb390de733e07eb36484654dbc234d298ab9fe61302b", arch = "any",
    needs = ["firefox"],
    description = "Kazakh language pack for Firefox")
artix("firefox-i18n-km", "161.0.1-1", "382b3d9d9c632e23260cb6a55575756925af82dbde9e5415ad3dd933baabddca", arch = "any",
    needs = ["firefox"],
    description = "Khmer language pack for Firefox")
artix("firefox-i18n-kn", "161.0.1-1", "47c664eb7228d6ad643088f2854052b2990a350c0f257c5be2c119523181796a", arch = "any",
    needs = ["firefox"],
    description = "Kannada language pack for Firefox")
artix("firefox-i18n-ko", "161.0.1-1", "68c341ddefba6abfb2cc2122db72b5f1c98b141169655b78d420ebe59265bf54", arch = "any",
    needs = ["firefox"],
    description = "Korean language pack for Firefox")
artix("firefox-i18n-lij", "161.0.1-1", "138400c78e2f21d5957a720455ab5e55e8bc2f96a179ff725b2f3cbcf9e8eb88", arch = "any",
    needs = ["firefox"],
    description = "Ligurian language pack for Firefox")
artix("firefox-i18n-lt", "161.0.1-1", "a9df0d67127a96cb0115c4ba2553381a2405a89b97835657d6e6a2a6a7107538", arch = "any",
    needs = ["firefox"],
    description = "Lithuanian language pack for Firefox")
artix("firefox-i18n-lv", "161.0.1-1", "3d498981febc8ad6de52c46507d41872f7d005f841fa8ed494d0f7ca4b479601", arch = "any",
    needs = ["firefox"],
    description = "Latvian language pack for Firefox")
artix("firefox-i18n-mk", "161.0.1-1", "2dee0c01cfcaa2eafe8c045e76e748ecef5a59fee0ed8f45def67119a040d11e", arch = "any",
    needs = ["firefox"],
    description = "Macedonian language pack for Firefox")
artix("firefox-i18n-mr", "161.0.1-1", "751b325b0af92e4b676f678204e545f06ac3444db5eeba90b9fbeafd2d6f2c5f", arch = "any",
    needs = ["firefox"],
    description = "Marathi language pack for Firefox")
artix("firefox-i18n-ms", "161.0.1-1", "fea373beb29723e17b0bf99feecb5d639e7d2841ee6df25326aca5fcb90bbdc2", arch = "any",
    needs = ["firefox"],
    description = "Malay language pack for Firefox")
artix("firefox-i18n-my", "161.0.1-1", "2f3b3b19a036d741164e8873f95e8ef4f939894d1b25e71094d86090376b576a", arch = "any",
    needs = ["firefox"],
    description = "Burmese language pack for Firefox")
artix("firefox-i18n-nb-no", "161.0.1-1", "e5e19d410c55299d112ab132cedd9f6ad498434c4c1ee1439bc7cbf492e297e0", arch = "any",
    needs = ["firefox"],
    description = "Norwegian (Bokmål) language pack for Firefox")
artix("firefox-i18n-ne-np", "161.0.1-1", "37280663b9e6ce2d975946a6c663b026add9174ed60e856435955cf0f97c65da", arch = "any",
    needs = ["firefox"],
    description = "Nepali language pack for Firefox")
artix("firefox-i18n-nl", "161.0.1-1", "8f875f26b7a8ca4229ac141c6ca4e7e8b0f59a231da9feba628acaf8afa030b9", arch = "any",
    needs = ["firefox"],
    description = "Dutch language pack for Firefox")
artix("firefox-i18n-nn-no", "161.0.1-1", "73eecb688636723215c2ad053ce0af04ad0bf22ebaa8543ea8969fc122ddadaa", arch = "any",
    needs = ["firefox"],
    description = "Norwegian (Nynorsk) language pack for Firefox")
artix("firefox-i18n-oc", "161.0.1-1", "62c41f0cf945f6f3d99d93f9f754c3ee0024da6eb22b971cbfda4599ec237ae2", arch = "any",
    needs = ["firefox"],
    description = "Occitan language pack for Firefox")
artix("firefox-i18n-pa-in", "161.0.1-1", "01491057a8d1e9735d2615d92556a8067aa0c35eccc63fa9872b49ef8f313fee", arch = "any",
    needs = ["firefox"],
    description = "Punjabi (India) language pack for Firefox")
artix("firefox-i18n-pl", "161.0.1-1", "bcebe2064509c36b7bdab904488722070cd187b6d33068c2abbd37bb1121ae49", arch = "any",
    needs = ["firefox"],
    description = "Polish language pack for Firefox")
artix("firefox-i18n-pt-br", "161.0.1-1", "d0507773a92db17a0cb6afe47f477ee9f9402345d796699b3ef011874667a19b", arch = "any",
    needs = ["firefox"],
    description = "Portuguese (Brazilian) language pack for Firefox")
artix("firefox-i18n-pt-pt", "161.0.1-1", "0246aebe7c9095375a490fa209544d9e360f6a689a214e1d3548a6376e11ee35", arch = "any",
    needs = ["firefox"],
    description = "Portuguese (Portugal) language pack for Firefox")
artix("firefox-i18n-rm", "161.0.1-1", "a06d193143ff1d7031681853adee352bfb0cf8b7c0ac5a23d418e9a8d884e750", arch = "any",
    needs = ["firefox"],
    description = "Romansh language pack for Firefox")
artix("firefox-i18n-ro", "161.0.1-1", "7c3ba6639810d80ca4a919d1bf043f5e2ef8f67e567462be2f7f81a2aeda5c60", arch = "any",
    needs = ["firefox"],
    description = "Romanian language pack for Firefox")
artix("firefox-i18n-ru", "161.0.1-1", "79a6f0063ab55241487a85b3307ab9c2813b70350d918c71c271b10c5224be63", arch = "any",
    needs = ["firefox"],
    description = "Russian language pack for Firefox")
artix("firefox-i18n-sat", "161.0.1-1", "2ef1afff6c66d8decda841128254670c6b45c7cd4e86cbfa5f0836e65fca81da", arch = "any",
    needs = ["firefox"],
    description = "Santali language pack for Firefox")
artix("firefox-i18n-sc", "161.0.1-1", "96a230a8ef65dd86fabfe8334b02f1f31da9be62cd5c3ddbc408f240c884b324", arch = "any",
    needs = ["firefox"],
    description = "Sardinian language pack for Firefox")
artix("firefox-i18n-sco", "161.0.1-1", "e33f1f2f955ca36bb052a9342dc9f0c8e586db9cf744ff7c25047fa7c410260f", arch = "any",
    needs = ["firefox"],
    description = "Scots language pack for Firefox")
artix("firefox-i18n-si", "161.0.1-1", "29fee86effd4dee9e4c0f0d6df845e8561a9249ce3b90b843ba12da78a1bfc7a", arch = "any",
    needs = ["firefox"],
    description = "Sinhala language pack for Firefox")
artix("firefox-i18n-sk", "161.0.1-1", "68200488a9c04999afbdf2007853f8e684f8d72e8ba7b3a5d221c4914bf3cd4a", arch = "any",
    needs = ["firefox"],
    description = "Slovak language pack for Firefox")
artix("firefox-i18n-skr", "161.0.1-1", "84e346f5eec9caa0fb32121df9c58b7e87a9f12fe4b893c88bad0ae628107dc8", arch = "any",
    needs = ["firefox"],
    description = "Saraiki language pack for Firefox")
artix("firefox-i18n-sl", "161.0.1-1", "78fd7f08c5f44c55740dbfd60bcc690599d7112dcb263adbb060f9e6eeb4bf37", arch = "any",
    needs = ["firefox"],
    description = "Slovenian language pack for Firefox")
artix("firefox-i18n-son", "161.0.1-1", "9e85b03476471149e33a08a82fb0ec2144d6c9bfcbe676f0839538671254947d", arch = "any",
    needs = ["firefox"],
    description = "Songhai language pack for Firefox")
artix("firefox-i18n-sq", "161.0.1-1", "2079734478cb1954fe80e60ec5864e38d7b1b4ebd8c67857d5bf9860f56a79ae", arch = "any",
    needs = ["firefox"],
    description = "Albanian language pack for Firefox")
artix("firefox-i18n-sr", "161.0.1-1", "880450200b7027b799c6ef8fe702f85c801d814c90a3d59c28ef860b802d9e25", arch = "any",
    needs = ["firefox"],
    description = "Serbian language pack for Firefox")
artix("firefox-i18n-sv-se", "161.0.1-1", "4af958e49a23ea6b6b5f54ef5f749ee01d2ab39066450991a30c89db0f37c4e0", arch = "any",
    needs = ["firefox"],
    description = "Swedish language pack for Firefox")
artix("firefox-i18n-szl", "161.0.1-1", "06b0d749be750ec90acfed0ce8159dcee730e8d43b77ec6c6c013826a0556542", arch = "any",
    needs = ["firefox"],
    description = "Silesian language pack for Firefox")
artix("firefox-i18n-ta", "161.0.1-1", "f3c3c3149b16c54d0781c2eb03f216edf8efb35d5b5b99026e1c182e6a7a16a2", arch = "any",
    needs = ["firefox"],
    description = "Tamil language pack for Firefox")
artix("firefox-i18n-te", "161.0.1-1", "b9b6b8630e3b8210a4c554d5c7d4f9095e870b040b15925be4f4a2eb5b52bb64", arch = "any",
    needs = ["firefox"],
    description = "Telugu language pack for Firefox")
artix("firefox-i18n-tg", "161.0.1-1", "770171c6455a1e813262ddf1f635aa23386019456d01419e4d34a98289d92b3f", arch = "any",
    needs = ["firefox"],
    description = "Tajik language pack for Firefox")
artix("firefox-i18n-th", "161.0.1-1", "14defaaf07aaa7ed751d05d644c1726e13caf116257bd6f9e6993e0b5f6d8cf2", arch = "any",
    needs = ["firefox"],
    description = "Thai language pack for Firefox")
artix("firefox-i18n-tl", "161.0.1-1", "8d450b8d8c7a6815f71672a626ed277322fcd68d72d272fe98396772ea3d26e4", arch = "any",
    needs = ["firefox"],
    description = "Tagalog language pack for Firefox")
artix("firefox-i18n-tr", "161.0.1-1", "8e51c09597e91cacde38bf971eb321a3e1f315a6c6b361bbed70b890ffddc1c2", arch = "any",
    needs = ["firefox"],
    description = "Turkish language pack for Firefox")
artix("firefox-i18n-trs", "161.0.1-1", "c0376cb79a5c1929605390d9c5334c994ecfbd62dd7ddb870082bee3b0e7ab8b", arch = "any",
    needs = ["firefox"],
    description = "Chicahuaxtla Triqui language pack for Firefox")
artix("firefox-i18n-uk", "161.0.1-1", "c41739f75eaebbd24595832b9fca0ad2e1bf80b2a0a876009fff1a76de05639a", arch = "any",
    needs = ["firefox"],
    description = "Ukrainian language pack for Firefox")
artix("firefox-i18n-ur", "161.0.1-1", "28519e4cfa6b3ed19edd3659e4119de73e54c36afa0b2114af6474efa653c037", arch = "any",
    needs = ["firefox"],
    description = "Urdu language pack for Firefox")
artix("firefox-i18n-uz", "161.0.1-1", "dbf7a74acf3ff538da75909f38206d1d7e725b13bee39933b8fe8d8fbcf2228e", arch = "any",
    needs = ["firefox"],
    description = "Uzbek language pack for Firefox")
artix("firefox-i18n-vi", "161.0.1-1", "357ca4d2860b8bbab4f519284360bd00b7b45cad05a51ec8f800dec5335987ec", arch = "any",
    needs = ["firefox"],
    description = "Vietnamese language pack for Firefox")
artix("firefox-i18n-xh", "161.0.1-1", "be39a766c86ad73cfd1e3e1e0fc857a5d53e668f236a0d0f6405bd32e1ff406f", arch = "any",
    needs = ["firefox"],
    description = "Xhosa language pack for Firefox")
artix("firefox-i18n-zh-cn", "161.0.1-1", "30bb469fd96ef6afb7610693fa1f38e68c7b438258bc60f1cdf92ca903d26f54", arch = "any",
    needs = ["firefox"],
    description = "Chinese (Simplified) language pack for Firefox")
artix("firefox-i18n-zh-tw", "161.0.1-1", "1477b61d183b0be0f8b052481b955a3d0e6daa7f53d0311934f5173a9c39b9a3", arch = "any",
    needs = ["firefox"],
    description = "Chinese (Traditional) language pack for Firefox")
artix("firefox-noscript", "13.6.40-1", "93f8768114b4a960a6d0360f9255e75731bb5dc789ccb529c01fea5b51fbf7ba", arch = "any",
    description = "Extension for firefox which disables javascript")
artix("firefox-tridactyl", "1.25.0-1", "a54ef8d6bc9018e2bb6b98efbcd69657100db2dff54f2cdaca753d5511c1295f", arch = "any",
    description = "Replace Firefox control mechanism with one modelled on Vim")
artix("firefox-ublock-origin", "1.77.4-1", "52b6ede43f734cff6c772510c75853551f9581660c12addc5bcb8ead9b6a717a", arch = "any",
    description = "Efficient blocker add-on for various browsers. Fast, potent, and lean")
artix("foliate", "3.3.0-3", "ef583fab4bbe6336fcd97e9bbafbe9a8c0fdc395583a1c9d9e96472627f608fa", arch = "any",
    needs = ["gjs", "gtk4", "libadwaita", "webkitgtk-6.0"],
    description = "A simple and modern GTK eBook reader")
artix("font-manager", "0.9.6-1", "cff5521674851dab1e39c01d42b3fe1e9574e202055ea6ea44f8caee11ae612f",
    needs = ["cairo", "dconf", "fontconfig", "freetype2", "glibc", "glib2", "graphene", "gtk4", "harfbuzz", "hicolor-icon-theme", "json-glib", "libgcc", "libsoup3", "libxml2", "pango", "sqlite", "webkitgtk-6.0"],
    description = "A simple font management application for GTK+ Desktop Environments")
artix("foot", "1.28.0-2", "aa306ed5cf42e4e3ea106aff04a066e93d5e870cc0d26249a07b325743a548b5",
    needs = ["fcft", "fontconfig", "libutf8proc", "libxkbcommon", "ncurses", "pixman", "wayland"],
    description = "Fast, lightweight, and minimalistic Wayland terminal emulator")
artix("foot-terminfo", "1.28.0-2", "a3f369d32a1ceb8d491832358eda5073c4f23c67a9b4b03c4432b1ff92e98fce",
    needs = ["ncurses"],
    description = "Extra non-standard terminfo files for foot, a Wayland terminal emulator")
artix("forgejo-runner", "13.3.0-1", "3471a442f2e5e14ec8995126e780d7abe10054c89a612b00af27d8433773745e",
    needs = ["glibc"],
    description = "Continuous integration for Forgejo")
artix("forgejo-runner-openrc", "20260729-2", "cede65848ae26cfa81c8fcea2740edf1d97f84ffa9ac6f4dacabfd700bd51f03", arch = "any",
    needs = ["forgejo-runner"],
    description = "OpenRC forgejo-runner init script")
artix("fpc", "3.2.2-11", "88460a19016da0369fbb6fc82f413e2b4ee6ca4095c921d55df705360e70c023",
    needs = ["ncurses", "zlib", "expat", "binutils", "make"],
    description = "Free Pascal Compiler, Turbo Pascal 7.0 and Delphi compatible.")
artix("fpc-src", "3.2.2-4", "29a09c257ad9b2864a7e80da110220808ba668978ad1ce5b31c91f8797d694aa", arch = "any",
    description = "Sources for the FreePascal compiler (required by the Lazarus IDE)")
artix("freecad", "26.3-1", "3b1b0ba5a7117b2df0bd41dd18f2b0a0cfcdfd401f0d63153d127729b3de44ab",
    needs = ["boost-libs", "coin", "fmt", "freetype2", "glew", "glibc", "hicolor-icon-theme", "icu", "libgcc", "libgomp", "libspnav", "libstdc++", "med", "opencascade", "openmpi", "pugixml", "pybind11", "pyside6", "python", "python-defusedxml", "python-lark-parser", "python-matplotlib", "python-numpy", "python-packaging", "python-pip", "python-pivy", "python-ply", "python-typing_extensions", "python-yaml", "qt6-base", "qt6-svg", "qt6-tools", "shiboken6", "verdict", "vtk", "xerces-c", "yaml-cpp", "zlib"],
    description = "Feature based parametric 3D CAD modeler")
artix("freeradius", "3.2.10-4.1", "9994af634f89726af802031606a8259549142edf91cb5cafada60e6ebea63c37",
    needs = ["krb5", "net-snmp", "postgresql-libs", "mariadb-libs", "talloc", "libpcap", "libxcrypt", "smbclient"],
    description = "The premier open source RADIUS server")
artix("freeradius-dinit", "20211101-4", "bc64770423395ca94a646de5d90cfe3c98cb86ee1677cad889786a8a91b3105b", arch = "any",
    needs = ["freeradius"],
    description = "dinit service scripts for freeradius")
artix("freeradius-openrc", "20261208-1", "416b0e4fb092885068f8e6912a9588ab51a9207a67868d4083caab57d3ba1d76", arch = "any",
    needs = ["freeradius"],
    description = "OpenRC freeradius init script")
artix("freeradius-runit", "20210407-2", "5d4df8726465d8f0d8d8bc3b525b64ddb3fa4cd902e1ea3be5582a1a16b3c5e8", arch = "any",
    needs = ["freeradius"],
    description = "Runit service script for freeradius")
artix("freeradius-s6", "20261202-1", "1e738f26d3bda461c397557a90a673bec406fd763b87c090674b13646d012393", arch = "any",
    needs = ["freeradius", "s6-base"],
    description = "s6-rc service scripts for freeradius")
artix("fu-perl", "0.9-1", "4ba92e0f4c79d7fc43cdc440396e30ca1db88e7d23c760d0e2080b29fcc1a212", arch = "any",
    needs = ["perl", "perl-json-xs", "perl-mouse"],
    description = "A simple perl script to query commandlinefu.com")
artix("fuseiso", "20070708-9", "53672997b1243619d554dde902635cee2cb977d223e5bc6ea724d14416ae3333",
    needs = ["fuse2", "glib2", "zlib"],
    description = "FUSE module to mount ISO filesystem images")
artix("fuzzel", "1.15.0-3", "d9ee066db1f8594dbc65af95fe0d4fddebf9dc5d2de6cd91dc1c148995395d11",
    needs = ["cairo", "fcft", "fontconfig", "libpng", "libxkbcommon", "pixman", "wayland", "resvg"],
    description = "Application launcher for wlroots based Wayland compositors")
artix("fvwm3", "1.1.5-1", "76f2456d85ba3ec52ada83a7fab0e3c03163cef253433c6e6ed03ea9d366b4ce",
    needs = ["bash", "cairo", "fontconfig", "fribidi", "glib2", "glibc", "libevent", "libice", "libpng", "librsvg", "libsm", "libx11", "libxcursor", "libxext", "libxfixes", "libxft", "libxpm", "libxrandr", "libxrender", "perl", "python", "python-pyxdg"],
    description = "Virtual window manager for the X windows system, originally derived from twm")
artix("fwknop", "2.6.11-1", "d227fffcf6ca11c4afa87b13dbde3a717dcde37ef6a02299f3dff5b156a71312",
    needs = ["gpgme", "iptables", "libpcap", "wget"],
    description = "FireWall KNock OPerator: Single Packet Authorization and Port Knocking")
artix("fwknop-dinit", "20211101-4", "038337633c1586fd20a11ac75ece756ef6b2deeb43ad516eb5b5692da111e66e", arch = "any",
    needs = ["fwknop"],
    description = "dinit service scripts for fwknop")
artix("fwknop-openrc", "20261208-1", "ef465216d7072ed7ca8709da2399b5c7ce2918b370cd1cef1b39e83f46cc5534", arch = "any",
    needs = ["fwknop"],
    description = "OpenRC fwknop init script")
artix("fwknop-runit", "20180314-4", "0fabaabe93f531cf84c1efa2028d5f024ff0e3cc796a17bdf217326e59eddae1", arch = "any",
    needs = ["fwknop"],
    description = "Runit service script for fwknop")
artix("fwknop-s6", "20261202-1", "a4e0143b60ba41604df57f300b9f91e41b033c6f3b431cdade877d8c6b0a1e5c", arch = "any",
    needs = ["fwknop", "s6-base"],
    description = "s6-rc service scripts for fwknop")
artix("fzy", "1.1-1", "d83af97d4c088316a3a66299eebb7752e711be8624199b055350a1051958d7e9",
    needs = ["glibc"],
    description = "A better fuzzy finder")
artix("gamemodeswitch", "1.0.1-2", "6cfbcc221d6f71c5cdb7f6e41b570a527c311634c8d2c079c909335551fc8f10", arch = "any",
    needs = ["qt5pas", "kvantum-qt5", "libnotify", "notify-osd", "gamemode"],
    description = "Game mode switch applet for Artix Linux")
artix("gammastep", "2.0.11-2", "5d967aba6215b1d2d8642263d4dafebc9eb1f0e114860986b5234c940b5d85f2",
    needs = ["glibc", "hicolor-icon-theme", "libdrm", "libx11", "libxcb", "libxxf86vm", "wayland", "glib2"],
    description = "Adjust the color temperature of your screen according to your surroundings.")
artix("gaphor", "3.3.2-1", "e83bd7aa6fdb8602289adf4b0537fe300558a7a039547e28beb6768eca62cec8", arch = "any",
    needs = ["dconf", "gdk-pixbuf2", "glib2", "gtk4", "gtksourceview5", "hicolor-icon-theme", "libadwaita", "pango", "python", "python-babel", "python-better-exceptions", "python-cairo", "python-defusedxml", "python-dulwich", "python-gaphas", "python-generic", "python-gobject", "python-jedi", "python-pillow", "python-pydot", "python-tinycss2"],
    description = "Simple UML and SysML modeling tool")
artix("garcon", "4.20.0-2", "f2c1e6646d14a06b19a0bfc6810e6118c03bb8789b369e76ab65d30acd1fd8bf",
    needs = ["libxfce4ui"],
    description = "Freedesktop.org compliant menu library")
artix("gdk-pixbuf2-noglycin", "2.44.7-1", "f4f86e80607ad8031c635aae2db2329c80f80bb8fd0fd68b33a3905e9d1e08cf",
    needs = ["glib2", "glibc", "libjpeg-turbo", "libpng", "libtiff", "shared-mime-info"],
    description = "An image loading library, without glycin")
artix("gdk-pixbuf2-noglycin-docs", "2.44.7-1", "bd982385129d4a3bd687467cf1b1230568318a8a8438763294c5c50c62b651c6",
    description = "An image loading library, without glycin (documentation)")
artix("ghostty", "1.4.0-2", "68a0c53a52129d1493b479bad7e15f98ed4bfa54f8718f0592a4c0c9ce454235",
    needs = ["bzip2", "fontconfig", "freetype2", "glibc", "glib2", "gtk4", "gtk4-layer-shell", "libx11", "harfbuzz", "libadwaita", "libpng", "oniguruma", "pixman", "wayland", "zlib", "ghostty-shell-integration", "ghostty-terminfo"],
    description = "Fast, native, feature-rich terminal emulator pushing modern features")
artix("ghostty-nautilus", "1.4.0-2", "795c69ac6ece111e6213d5f9b776eaebb49d6db7c91aa36efc05d73c93f04f13",
    needs = ["ghostty"],
    description = "Open in Ghostty for GNOME Files")
artix("ghostty-shell-integration", "1.4.0-2", "6887b8412e2ef3e0dd185815325d6837ba619583914640a8937337c8e46a8781",
    description = "Shell integration scripts for ghostty")
artix("ghostty-terminfo", "1.4.0-2", "58d6eea01bf74004f1ebbbc3f4ca87b1c9583684d32e5c77cee852104372db05",
    description = "Terminfo for ghostty")
artix("gigolo", "0.6.0-1", "ff9220032a3d9ff7d024dc62a2fc3746d5d2c51cb2428ef8bc6ca86698568953",
    needs = ["gtk3", "gvfs"],
    description = "Remote filesystem management frontend")
artix("girara", "2026.07.18-1.1", "782489667c882bd4d42e5a07c05849ad8ccac46145c985cbd8b43c2f50c9beaf",
    needs = ["glib2", "glibc"],
    description = "User interface library focused on simplicity and minimalism")
artix("gitoxide", "0.56.0-1", "7c4d172fe6a56a9bb9d2d6fc09b3b4d7900b683e4c25d3752bde77c1dc68199f",
    needs = ["glibc", "libgcc"],
    description = "An idiomatic, lean, fast & safe pure Rust implementation of Git")
artix("gkrellm", "2.4.0-1", "139367a270b557bde72f27b9f66b2f1cd01ee091fb6cb50fdba65927ecdbab92",
    needs = ["gtk2", "libsm", "lm_sensors"],
    description = "System monitor package for GTK2")
artix("glib-perl", "1.329.4-4.1", "d30cdde06d6b090a016d231a7c8b95aefbd881a6b2bfe4826f38d8cc9d681479",
    needs = ["glib2"],
    description = "Perl wrappers for glib 2.x, including GObject")
artix("gmrun", "1.4w-2", "8f7951991c7d9c0af4c70dfa945d4c4cef0bdd0b7c34445406a7f816cfbd9a92",
    needs = ["gtk3", "popt"],
    description = "A simple program which provides a run program window")
artix("gnome-session-sysvinit", "50.0.20260410-2", "3fd8843f22c3412dacfcd42f3243274bb7268608eacd5cde210ef6ff26332db7",
    needs = ["bash", "libgcc", "elogind", "glib2"],
    description = "Init agnostic GNOME session handler from Porteus")
artix("gnome-themes-extra-gtk2", "3.28+r6+g45b1d457-1", "c39f5a09e423a05e19a89ed25adcdb63c2898f03cb14526a8ad96b30b3c696d4",
    needs = ["gtk-engines"],
    description = "Extra Themes for GNOME Applications (GTK2 themes)")
artix("gnote", "51.0-1", "8be6b3040df4d4dd89225ccf9c7f9f2ce84164d4f25e938b263fc4e69b0fbeef",
    needs = ["cairomm-1.16", "dconf", "glib2", "glibc", "glibmm-2.68", "gtk4", "gtkmm-4.0", "hicolor-icon-theme", "libadwaita", "libgcc", "libsecret", "libsigc++-3.0", "libstdc++", "libxml2", "libxslt", "pango", "pangomm-2.48", "util-linux-libs"],
    description = "A note taking application")
artix("godot", "4.7.2-2", "f18fb8cd3404a62b24642aa31537e3710a98b76899871f55c7ec6c1d82526674",
    needs = ["brotli", "ca-certificates", "embree", "freetype2", "graphite", "libglvnd", "libspeechd", "libsquish", "libtheora", "libvorbis", "libwebp", "libwslay", "libxcursor", "libxi", "libxinerama", "libxrandr", "miniupnpc", "openxr", "pcre2"],
    description = "Advanced cross-platform 2D and 3D game engine")
artix("godot-mono", "4.7.2-2", "b82bfb65596b17695818e4ceb7e4d72acd3bab5e96914be8657d6bd9d253241e",
    needs = ["brotli", "ca-certificates", "embree", "freetype2", "graphite", "libglvnd", "libspeechd", "libsquish", "libtheora", "libvorbis", "libwebp", "libwslay", "libxcursor", "libxi", "libxinerama", "libxrandr", "miniupnpc", "openxr", "pcre2", "dotnet-sdk"],
    description = "Advanced cross-platform 2D and 3D game engine")
artix("goocanvas", "3.0.0-10", "4128d2f69ae551ae423cdcafcf6d66b537b228adabb7225b852e7ba4b0a83c0a",
    needs = ["at-spi2-core", "cairo", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "pango"],
    description = "Cairo canvas widget for GTK")
artix("gopass", "1.17.5-1", "59554269ebf1b792bc41ee501bbd0f784d0192d7379951483a049d12636ac65f",
    needs = ["glibc"],
    description = "The slightly more awesome standard unix password manager for teams.")
artix("goverlay", "2.0-1", "61071cb724ebe489211e69dd439985db54122846d166a815cb4d8c7753b75ec4",
    needs = ["glu", "qt6pas", "mangohud", "7zip", "wget", "fontconfig", "sdl2-compat", "ttf-nerd-fonts-symbols"],
    description = "A GUI to help manage Vulkan/OpenGL overlays")
artix("gpu-screen-recorder", "6.2.3-1", "afd43c2d6b757c1f8c7c0978102e874d2e74bc8800802f2c0511f72c2a8a60c2",
    needs = ["bash", "glibc", "libstdc++", "libgcc", "ffmpeg", "libglvnd", "libxcomposite", "libxrandr", "libxfixes", "libxdamage", "libx11", "libpulse", "libva", "libdrm", "libcap", "wayland", "libpipewire", "dbus", "libjpeg-turbo"],
    description = "A shadowplay-like screen recorder for Linux. The fastest screen recorder for Linux")
artix("gpu-screen-recorder-notification", "1.3.12-1", "eb77dff257eb2e73f08fcf26ee707c36d26bb37e940078d6986b860cae6a8fc7",
    needs = ["glibc", "libgcc", "libstdc++", "libglvnd", "libx11", "libxkbcommon", "libxrandr", "libxrender", "libxext", "wayland", "pango", "freetype2"],
    description = "Notification in the style of ShadowPlay")
artix("gpu-screen-recorder-ui", "2.0.3-1", "04f3061a9877d6eced56f7edd755af29a05333f6a80c1902ab0f204af2564ff2",
    needs = ["libstdc++", "libgcc", "glibc", "dbus", "gpu-screen-recorder", "gpu-screen-recorder-notification", "libglvnd", "libx11", "libxkbcommon", "libxrandr", "libxrender", "libxcomposite", "libxfixes", "libxext", "libxi", "libxcursor", "libpulse", "libdrm", "wayland", "pango", "freetype2", "glib2", "ffmpeg", "libva"],
    description = "A fullscreen overlay UI for GPU Screen Recorder in the style of ShadowPlay")
artix("grafana", "13.3.2-1", "b0df24c4061325d91df3ce0a54bb448fbada7f38ae84e3b1b86a0d5054a43715",
    needs = ["glibc", "freetype2", "fontconfig", "gsfonts"],
    description = "Gorgeous metric viz, dashboards & editors for Graphite, InfluxDB & OpenTSDB")
artix("grafana-dinit", "20211101-4", "6cde134e522fc7643220b0930c9aa73871c494c28ea467449ef6227669e8f64d", arch = "any",
    needs = ["grafana"],
    description = "dinit service scripts for grafana")
artix("grafana-openrc", "20261208-1", "ac79a5916c50c7f6fd2c659eda549324d2b060fb2f7335312688b0c455ae7bf8", arch = "any",
    needs = ["grafana"],
    description = "OpenRC grafana init script")
artix("grafana-runit", "20201004-2", "2ae099b9d78808da49e846ec8aea2e95eae07bea9722fcd1c621bc24ac6297d1", arch = "any",
    needs = ["grafana"],
    description = "Runit service script for grafana")
artix("grafana-s6", "20261202-1", "e3501fc95c0833ca4bf4b1c7f856da479ee0f3de513b9943e1ccc96b2713ff91", arch = "any",
    needs = ["grafana", "s6-base"],
    description = "s6-rc service scripts for grafana")
artix("greetd-regreet", "0.5.0-1", "70a27f2b5fdf6a33e1bef7948a8e0b393320495fa1727026e866161ad0214b78",
    needs = ["river", "greetd", "accountsservice", "cairo", "libgcc", "gdk-pixbuf2", "glib2", "glibc", "gtk4", "pango"],
    description = "Clean and customizable greeter for greetd")
artix("grub-btrfs", "4.14-1.1", "df6920b4dc6008f31428439ad0b69b84b4bddfa93bd2ed30bf2c0da2acdd3d8d", arch = "any",
    needs = ["btrfs-progs", "grub"],
    description = "Include btrfs snapshots in GRUB boot options")
artix("grub-customizer", "5.2.5-1", "dbcc532622816db0ffc0e9db3492fbbef4273693f4beed86e09e6e29cb370981",
    needs = ["gcc-libs", "glibc", "grub", "hicolor-icon-theme", "openssl", "atkmm", "cairomm", "gtk3", "glib2", "glibmm", "gtkmm3", "libarchive", "libsigc++", "pangomm"],
    description = "A graphical grub2 settings manager")
artix("gstreamermm", "1.10.0-2", "f51ef2aefe86354466b7ec2c14162b9d40f14185cf6e7909d3766f10e1473c25",
    needs = ["glibmm", "gst-plugins-base"],
    description = "C++ interface for GStreamer")
artix("gstreamermm-docs", "1.10.0-2", "737493b9fa7cadd204c3b3044259b2f6ca61230337f54178bb39eae8fa0676c4",
    description = "C++ interface for GStreamer (documentation)")
artix("gtk-engine-murrine", "0.98.2-4.1", "d09d1ace7c93e2e0f60219de02ca7099682f82a9a730f79b061b6612b084b760",
    needs = ["gtk2"],
    description = "GTK2 engine to make your desktop look like a 'murrina', an italian word meaning the art glass works done by Venicians glass blowers.")
artix("gtk-engines", "2.21.0-6", "762ff66c0b6d68f57e3bc682fc933fb9111814e42513ecf3da93ff754b2ebe79",
    needs = ["gtk2"],
    description = "Theme engines for GTK+ 2")
artix("gtk-session-lock", "0.2.0-2", "b5c438c5a4c98efcb8323921994c6285c8b24804856bfe10d72c0f79df1b51d2",
    needs = ["gtk3", "wayland"],
    description = "A library to create screen lockers for Wayland using the ext-session-lock protocol")
artix("gtk2", "2.24.33-5", "a5821e60eea5bab03914d04352eae8c3c989914fa23511971c3599a31c408a19",
    needs = ["at-spi2-core", "cairo", "desktop-file-utils", "fontconfig", "gdk-pixbuf2", "glib2", "glibc", "gtk-update-icon-cache", "libcups", "librsvg", "libx11", "libxcomposite", "libxcursor", "libxdamage", "libxext", "libxfixes", "libxi", "libxinerama", "libxrandr", "libxrender", "pango", "shared-mime-info"],
    description = "GObject-based multi-platform GUI toolkit (legacy)")
artix("gtk2-ng-git", "2.24.260606-1", "e87b6d601cf4dd28c504b6d4d429b0d18033b0ec1e9f8e9daeaf91c50b4479dc",
    needs = ["at-spi2-core", "cairo", "desktop-file-utils", "fontconfig", "gdk-pixbuf2", "glib2", "glibc", "gtk-update-icon-cache", "libcups", "librsvg", "libx11", "libxcomposite", "libxcursor", "libxdamage", "libxext", "libxfixes", "libxi", "libxinerama", "libxrandr", "libxrender", "pango", "shared-mime-info"],
    description = "GObject-based multi-platform GUI toolkit (community-maintained fork)")
artix("gtk4-layer-shell", "1.3.0-1", "8732ca1d2875b6efcefc3a6528a69b96eaabaac8f103298c2e77d97cbf51e95b",
    needs = ["gtk4", "wayland"],
    description = "Library to create panels and other desktop components for Wayland")
artix("gtkhash-caja", "1.4-4", "e129381f36665d45c682484bef7e0ce9276c9199b233463654f0079157811684",
    needs = ["caja", "dconf", "gtk3", "libb2", "nettle"],
    description = "A GTK+ utility for computing message digests or checksums (Gtkhash with Caja filemanager plugin)")
artix("gtklock", "5.0.1-1", "57824e042097ab2f55f194376b9089755085601be69a2f315e37624c5777364a",
    needs = ["pam", "wayland", "gtk3", "gtk-session-lock"],
    description = "GTK-based lockscreen for Wayland")
artix("guvcview", "2.2.2-4", "a084839b867c0da29f4a0470cae117297659ff3fd2daa423936a7457d4180270",
    needs = ["glib2", "glibc", "gtk3", "guvcview-common"],
    description = "Simple GTK interface for capturing and viewing video from V4L2 devices")
artix("guvcview-common", "2.2.2-4", "8c53a52bcaeeadcd59df48c3cb1e54058ce07af4b7cb5805c553671e9d8475e4",
    needs = ["ffmpeg", "glibc", "gsl", "hicolor-icon-theme", "libpng", "libpulse", "libusb", "portaudio", "sdl2-compat", "libudev", "v4l-utils"],
    description = "Common files for guvcview")
artix("guvcview-qt", "2.2.2-4", "ea0c83957aca14388ca06715d383a656e4f4a12b3f6f288d8517f1ce9b6424e2",
    needs = ["glibc", "guvcview-common", "libgcc", "libstdc++", "qt6-base"],
    description = "Simple Qt interface for capturing and viewing video from V4L2 devices")
artix("halloy", "2026.10.1-1", "38e14a5d41253b77bf08ab3e1e18b3695b482aef559793101fcf4a10ddfd9bd9",
    needs = ["alsa-lib", "libgcc", "glibc", "hicolor-icon-theme", "openssl", "libxcb", "sqlite", "zstd"],
    description = "An open-source IRC client")
artix("hardinfo2", "2.3.1-1", "45a8917e5cdc133912791c6791204fffbb3c3a9d8aeb5114fb539cd284ad38ee",
    needs = ["cairo", "dmidecode", "gawk", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "iperf3", "json-glib", "libdecor", "libgcc", "libsoup3", "libstdc++", "libx11", "libxcb", "lm_sensors", "mesa-utils", "pango", "pciutils", "qt5-base", "sysbench", "udisks2", "usbutils", "vulkan-icd-loader", "vulkan-tools", "wayland", "xdg-utils"],
    description = "System Information and Benchmark for Linux Systems.")
artix("helium-browser", "0.23.1.1-1", "e6f1449fd55964709365d47cc6b620a7ac699085478f086783685fc9e9edbdbb",
    needs = ["gtk3", "nss", "alsa-lib", "xdg-utils", "libxss", "libcups", "libgcrypt", "ttf-liberation", "udev", "dbus", "libpulse", "pciutils", "libva", "libffi", "desktop-file-utils", "hicolor-icon-theme"],
    description = "Private, fast, and honest web browser based on - Ungoogled - Chromium")
artix("helvum", "0.6.2-2", "0673ea7e29765160ec0cd4dd67b834b473bf586dd2a3ebe6a4fa89e4b54d4b5d",
    needs = ["cairo", "glib2", "glibc", "graphene", "gtk4", "hicolor-icon-theme", "libadwaita", "libgcc", "libpipewire", "pipewire"],
    description = "GTK patchbay for PipeWire")
artix("hexchat", "2.16.2-7", "b676f11644a8f3c13d765eadbc4716cc46734bd722052586d618b1bf48cf1c70",
    needs = ["dbus-glib", "desktop-file-utils", "gdk-pixbuf2", "glib2", "gtk2", "libcanberra", "openssl-3", "pango", "pciutils"],
    description = "A popular and easy to use graphical IRC (chat) client")
artix("hostapd", "2.12-3", "10ef895df45f9f6d3722d9bc568934f40aef979a8f5762ec7f9e21a1fa7c5671",
    needs = ["glibc", "libnl", "openssl", "sqlite"],
    description = "IEEE 802.11 AP, IEEE 802.1X/WPA/WPA2/EAP/RADIUS Authenticator")
artix("hostapd-dinit", "20211101-4", "2732129ce743ea8379ad043bfbfd861b03d14baee71bc2c90ffdf0c6547a2738", arch = "any",
    needs = ["hostapd"],
    description = "dinit service scripts for hostapd")
artix("hostapd-openrc", "20261208-1", "0cb0b534ba03222e26cf4fe2d39a6046d1e08fbabd76561acff34dceeeed95c7", arch = "any",
    needs = ["hostapd"],
    description = "OpenRC hostapd init script")
artix("hostapd-runit", "20221002-1", "a1c11eb2a9a77286abb75b940d87e12a658400960679ff14f2c2e429c3a768ea", arch = "any",
    needs = ["hostapd"],
    description = "Runit service script for hostapd")
artix("hostapd-s6", "20261202-1", "cea93d0c1bf9fa7f48041c6a4028705274409324f708549342e2e69e98a08072", arch = "any",
    needs = ["hostapd", "s6-base"],
    description = "s6-rc service scripts for hostapd")
artix("hplip", "2:3.26.10-2", "e7d0e45e62dcff47a4f7e33e7dffd2719dfca07ffa4c277fba0ef6e5c1b4076d",
    needs = ["python-dbus", "python-distro", "ghostscript", "net-snmp", "foomatic-db-engine", "python-gobject", "libjpeg-turbo", "dbus", "libstdc++", "libgcc", "avahi", "python", "xdg-utils", "zlib", "libcups", "glibc", "bash"],
    description = "Drivers for HP DeskJet, OfficeJet, Photosmart, Business Inkjet and some LaserJet")
artix("hsetroot", "1.0.5-2", "c4a579bf125d102a33965c87474bb2c83436504a04a0055a7112a8b5ba2bd7b2",
    needs = ["imlib2", "libxinerama"],
    description = "Tool which allows you to compose wallpapers (\"root pixmaps\") for X. Fork by Hyriand")
artix("htpdate", "1.3.7-1", "d85dbab4ba0ef721e3dab4b949786bda95e5cd92a9e59902d7502a652e1f091f",
    needs = ["glibc"],
    description = "HTTP Time protocol")
artix("http-parser", "2.9.4-2", "cbd5b7ba0ab7179b4e3be220a8f55d7e421b34f582a2ea12030aafc334fd93e9",
    needs = ["glibc"],
    description = "Parser for HTTP Request/Response written in C")
artix("hugo", "0.164.0-1", "66871d2c1f9ad3dc92a72232429d38e0577feaa77d8d374c68bfcd6e69794308",
    needs = ["glibc", "libgcc", "libstdc++"],
    description = "Fast and Flexible Static Site Generator in Go")
artix("hyfetch", "2.1.1-1", "93236a2f2299f7ff1e4b88fd1bc8b615635940df1995a5cc05e6f6b324504b63",
    description = "Neofetch fork with flags")
artix("hyperfine", "2.0.0-1", "b0602ac533a7cf6856194e03099ea643b9d5d86be138df1844ec574fbbe3d9ea",
    needs = ["libgcc"],
    description = "A command-line benchmarking tool")
artix("i2pd", "3.0.0.1-2", "1dfd82dc341976df4ed935a73e6a79b4f916dc882a0d83d4b4cccdefc2a06c7f",
    needs = ["boost-libs", "glibc", "libgcc", "miniupnpc", "libstdc++", "openssl", "zlib"],
    description = "A full-featured C++ implementation of the I2P router")
artix("i2pd-dinit", "20260417-1", "9f2bbbdd6ddae1a38739544c04fb580e23b52a089f5b0640ca0b04a8444a1bf0", arch = "any",
    needs = ["i2pd"],
    description = "dinit service scripts for i2pd")
artix("i2pd-openrc", "20261208-1", "f1d01e110b4ec38785408e7f4e94217c9e8ab351bed14dfe24ce11fd11b2fefe", arch = "any",
    needs = ["i2pd"],
    description = "i2pd OpenRC init script")
artix("i2pd-runit", "20231116-1", "5698e39c6f92d0b8250c5ab576ccbe4cdf0d027bf4e6f0d7029f0bb667942603", arch = "any",
    needs = ["i2pd"],
    description = "i2pd runit service script")
artix("i2pd-s6", "20261202-1", "0759111037f810766ceaafeeda1463563a429fd215de73e3e9e9722b7576bb3e", arch = "any",
    needs = ["i2pd", "s6-base"],
    description = "s6-rc service scripts for i2pd")
artix("impala", "0.9.0-1", "5131a9c67a9cffcab2c4dc633f689cd427084e586ea1648393881d4a76bd4948",
    needs = ["libgcc", "glibc", "iwd"],
    description = "TUI for managing wifi")
artix("imv", "5.0.1-3", "5fc66fc23eefb9113b9c2f6a77a1e80130e0de36f1861ae920fb6147e75b3c2e",
    needs = ["glu", "libheif", "libinih", "libjxl", "libnsbmp", "libnsgif", "librsvg", "libxkbcommon", "libxkbcommon-x11", "pango", "qoi"],
    description = "Image viewer for Wayland and X11")
artix("incron-next", "0.5.17-2", "ef0585881b63ea741a4a69ebdff99f6689f653d0cfbc460fccd71f7293c26c7a",
    needs = ["gcc-libs", "bash"],
    description = "Like the regular cron but is driven by filesystem events instead of time periods")
artix("incron-openrc", "20250303-1", "05d0c1988843adfdbd5a0cd8c19f014135da558ba3961ba3527532466c706cae", arch = "any",
    needs = ["incron-next"],
    description = "OpenRC incron init script")
artix("inja", "3.5.0-1", "f244ec8c8a70be5b037fb91a14cc573b26f8f28d820b1458c22bcf3634e2dea9", arch = "any",
    needs = ["nlohmann-json"],
    description = "A template engine for modern C++")
artix("innernet", "2.0.0-1", "29141260874ca8069576c11c78464dd109ab9c7ec1ea9639a9648867ffa8f445",
    needs = ["sqlite"],
    description = "A private network system that uses WireGuard under the hood")
artix("intel-gpu-tools", "2.6-1", "b365a123b0637af79fa2c99ad9cc118dca587f855cfe03d8ac5d7cccd7da8b9a",
    needs = ["libdrm", "libpciaccess", "cairo", "python", "xorg-xrandr", "pciutils", "libprocps", "kmod", "libxv", "libunwind", "peg", "libudev"],
    description = "Tools for development and testing of the Intel DRM driver")
artix("intel-undervolt", "1.7-3", "890372e65f7573be6119ab8af8174f51e687ea82a274ad524d6e43d38cc64e34",
    needs = ["glibc"],
    description = "Intel CPU undervolting tool")
artix("intel-undervolt-dinit", "20211101-2", "aa16fb9ce6fa65c7236e850afa1bd498144a41fcbb452b385ab2f66234c4c7ab", arch = "any",
    needs = ["intel-undervolt"],
    description = "dinit service scripts for intel-undervolt")
artix("intel-undervolt-openrc", "20261208-1", "da2e8e5b80cfd0a632f4a7dcf81577ae12ce3dc4fb1112a7dca09907a8b63d01", arch = "any",
    needs = ["intel-undervolt"],
    description = "OpenRC script for intel-undervolt")
artix("intel-undervolt-runit", "20210407-3", "d8946471d6ff91b009e8915db68bbe042e5e08070bcc6ae810ece3fd0e01964e", arch = "any",
    needs = ["intel-undervolt"],
    description = "Runit service script for intel-undervolt")
artix("intel-undervolt-s6", "20261202-1", "2c6cbb876ca8791a0e78b74fe602beca98362a74bbbaa35947bfe049f50dede0", arch = "any",
    needs = ["intel-undervolt", "s6-base"],
    description = "s6-rc service scripts for intel-undervolt")
artix("ipp-usb", "0.9.34-2.1", "cd6907190cccca1dd7836c004a180d1a8f092fb6de3b3c07dd82ab0f8249c3e4",
    needs = ["avahi", "libusb", "glibc"],
    description = "allows using the IPP protocol, normally designed for network printers, to be used with USB printers as well")
artix("ipp-usb-openrc", "20260924-1", "fe634dc3254e07d037acc1b28a548f6e64d84d4ea6d514154a4e65771189e69f", arch = "any",
    needs = ["ipp-usb"],
    description = "OpenRC ipp-usb init script")
artix("jaq", "3.2.0-1", "832be7199bc0bdb8c3355a5b2b9709859b1112735e934c78d3774af20977b78d",
    needs = ["glibc", "libgcc"],
    description = "A jq clone focussed on correctness, speed, and simplicity")
artix("jellyfin-ffmpeg", "1:8.1.3p2-4", "f350c2222d0705cb6942459a396532356cd1ef224cff6cc471ec6518614ab7ac",
    needs = ["glibc", "alsa-lib", "bzip2", "fontconfig", "fribidi", "gmp", "gnutls", "lame", "libass", "libbluray", "chromaprint", "dav1d", "libdrm", "freetype2", "libgcc", "libopenmpt", "libplacebo", "libtheora", "libva", "libvdpau", "libvorbis", "libvpx", "libwebp", "libx11", "x264", "x265", "libxext", "libxml2", "zimg", "ocl-icd", "libvpl", "opus", "shaderc", "sndio", "srt", "svt-av1", "vulkan-icd-loader", "xz", "zlib", "zvbi"],
    description = "Jellyfin fork of ffmpeg")
artix("jellyfin-mpv-shim", "3.3.0-2", "6f0ee14b853485e942640b2968a0c916b0a79c1b5f56ad4b211677d38f883b74", arch = "any",
    needs = ["mpv", "python", "hicolor-icon-theme", "python-mpv", "python-requests", "python-mpv-jsonipc", "python-jellyfin-apiclient", "python-pillow"],
    description = "Cast media from Jellyfin Mobile and Web apps to MPV")
artix("jellyfin-server", "12.4-1", "0bafd8f8586049639aeab87cb6e3456543615821744aa40fd6a0a7c351df0d26",
    needs = ["glibc", "libgcc", "libstdc++", "aspnet-runtime-10.0", "bash", "sqlite", "fontconfig", "jellyfin-ffmpeg", "jemalloc"],
    description = "Jellyfin server backend")
artix("jotdown", "0.10.0-1", "aea598a36325f187b9bb103851b505f8d0bb036a70396d21cc0ef88142ab2e0f",
    needs = ["glibc", "libgcc"],
    description = "a pull parser Rust library for the Djot markup language")
artix("joyutils", "1.8.1-4", "71e82682154aa776fda7e2b532170e0ac734e6aa938bc859bdfeb2e44c7d7f91",
    needs = ["sdl2-compat"],
    description = "jscal, jstest and jsattach utilities for the Linux joystick driver")
artix("json-schema-validator", "2.4.1-1", "9ac0ae3e1b5937a954ddd784944b0657c9f4cd564b8fe29a23b634a40b2d9760",
    needs = ["glibc", "libstdc++", "libgcc"],
    description = "JSON schema validator for JSON for Modern C++")
artix("just", "1.59.0-1", "72a4b8ef50a248fca41d7f9fd5045267d4b0d65be197918f2704c27da14333a3",
    needs = ["glibc", "libgcc"],
    description = "A handy way to save and run project-specific commands")
artix("kanshi", "1.9.0-1", "21841d7ef2b7e0b09efd665b1ba45d2df7f40af001c9f0fa8e20aa6612d0c950",
    needs = ["glibc", "libscfg", "vali", "wayland"],
    description = "Dynamic output configuration for Wayland WMs")
artix("kernel-headers-musl", "6.12.77-1", "22629e462f358d2a54d7d82db0cc85bff6d455f27d0140d3bbef4a2731bd266d",
    needs = ["musl"],
    description = "Linux kernel headers sanitized for use with musl libc")
artix("keyd", "2.6.0-5.1", "bd445f20ae45a3ceee0b1a02e0162f6bd769bb5a46905d0de6990316427ab550",
    description = "A key remapping daemon for linux")
artix("keyd-openrc", "20260522-1", "604d78e5dc381b64bc126c441682185b1cceb986fb928129e5067257af6ae2f2", arch = "any",
    needs = ["keyd"],
    description = "OpenRC init scripts for keyd")
artix("kfiredragonhelper", "5.0.6-1", "94f2bb4d247ee0b7d58ee202b5a691231b3be17a6fe4c860daba1dd4f681e0ce",
    needs = ["kio", "knotifications", "kwindowsystem", "ki18n"],
    description = "FireDragon Integration (kmozillahelper from openSUSE).")
artix("khal", "0.14.1-1", "adfa665b980803c9c58a48f94e3317244f0ffe89f2ea7ac272dda8525ffba56b", arch = "any",
    needs = ["python", "python-click", "python-click-log", "python-configobj", "python-dateutil", "python-icalendar", "python-pytz", "python-pyxdg", "python-tzlocal", "python-urwid"],
    description = "CLI calendar application built around CalDAV")
artix("khard", "0.22.0-1.1", "0dd0fbf5f6cb9df5b6dc3167351095d9a6c7ef3426bab496452c833e6003f47c", arch = "any",
    needs = ["python", "python-configobj", "python-ruamel-yaml", "python-vobject"],
    description = "Console address book manager")
artix("kile", "2.9.94-3", "c32f21b320d2841a3d5ac9febdabe237174864fbe0a7b51af9d3161b249cec95",
    needs = ["glibc", "kcodecs", "kcolorscheme", "kcompletion", "kconfig", "kconfigwidgets", "kcoreaddons", "kcrash", "kdbusaddons", "kguiaddons", "ki18n", "kiconthemes", "kio", "kparts", "kservice", "ktexteditor", "ktextwidgets", "kwidgetsaddons", "kwindowsystem", "kxmlgui", "libgcc", "libstdc++", "okular", "perl", "poppler-qt6", "qt6-5compat", "qt6-base", "qt6-declarative", "texlive-basic"],
    description = "A user friendly TeX/LaTeX frontend for KDE")
artix("kitty", "0.51.1-1", "3c2bb7df05369ff6086e86924ad2876fe00182e75adc2bd81418a62ee2b5677a",
    needs = ["cairo", "dbus", "freetype2", "fontconfig", "harfbuzz", "hicolor-icon-theme", "lcms2", "libglvnd", "libpng", "librsync", "libx11", "libxcursor", "libxkbcommon", "libxkbcommon-x11", "libxi", "openssl", "python", "wayland", "xxhash", "zlib", "kitty-terminfo", "kitty-shell-integration"],
    description = "A modern, hackable, featureful, OpenGL-based terminal emulator")
artix("kitty-shell-integration", "0.51.1-1", "dab6696fe4c89682aff78c16222c94c225ca488a5527a62d1d0d0e5c4d8cd84c",
    needs = ["python"],
    description = "Shell integration scripts for kitty, an OpenGL-based terminal emulator")
artix("kitty-terminfo", "0.51.1-1", "ac3fa4d4f5bb4f7b3966e3047062a26edf7d441d01138ed69797862fe06ea6da",
    needs = ["ncurses"],
    description = "Terminfo for kitty, an OpenGL-based terminal emulator")
artix("knockd-openrc", "20250331-1", "90d25a2072a8e09e3219cf3e224f6bc54de22c6c596a4971e56610e3f4f977ca", arch = "any",
    needs = ["knockd"],
    description = "OpenRC knockd init script")
artix("knot", "3.6.1-1", "d733f48d9329c2a56bc04a44887fe5435efc87db939ff6dff5a8473113244e9b",
    needs = ["fstrm", "glibc", "gnutls", "libbpf", "libcap-ng", "libedit", "libgcc", "libidn2", "libmaxminddb", "libmnl", "libnghttp2", "libngtcp2", "liburcu", "libxdp", "lmdb", "protobuf-c"],
    description = "High-performance authoritative-only DNS server")
artix("knot-dinit", "20211102-4", "d08c154b737a39c832b0e7ef0ff8295ce19cadc8ad36c600e6ce36f2db6c90ca", arch = "any",
    needs = ["knot"],
    description = "dinit service scripts for knot")
artix("knot-openrc", "20261208-1", "d168bb2bc6d0f7b1314a2e3e8f4bed4ec2bfcd8b8fd15677fc1e67b23e826c06", arch = "any",
    needs = ["knot"],
    description = "OpenRC knot init script")
artix("knot-runit", "20200425-4", "87d88acd1caa123778cd60fb8d1d04801ae25f185758f762fc1b1f859cebcb04", arch = "any",
    needs = ["knot"],
    description = "runit service scripts for knot")
artix("knot-s6", "20261202-1", "1ba06f3fa4f1aba4ebad84a99ba4b0ba37ce07d313aa6e04640577220c1dda13", arch = "any",
    needs = ["knot", "s6-base"],
    description = "s6-rc service scripts for knot")
artix("kodi", "21.3-14", "749e7c5bbc8ee42f561b2043ce967e7a2e2ee23308262322027bc70d2a24b8f5",
    needs = ["bluez-libs", "curl", "dav1d", "desktop-file-utils", "hicolor-icon-theme", "fmt", "lcms2", "libass", "libbluray", "libcdio", "libcec", "libmicrohttpd", "libnfs", "libpulse", "libva", "libvdpau", "libxslt", "lirc", "lzo", "mariadb-libs", "mesa", "libpipewire", "python-pillow", "python-pycryptodomex", "python-simplejson", "smbclient", "sndio", "spdlog", "sqlite", "tinyxml", "taglib", "libxrandr", "libxkbcommon", "waylandpp", "libinput", "pcre2", "tinyxml2", "libdisplay-info"],
    description = "A software media player and entertainment hub for digital media (gl renderer)")
artix("kodi-dev", "21.3-14", "64479b033d8c79f96e7089ed435294399d7b23716bb1e5f41ff4e4699746b832",
    needs = ["kodi"],
    description = "Kodi dev files")
artix("kodi-eventclients", "21.3-14", "d977de7466ee3d1fb6bdbd944df09096d9548d5c7dc07a67505b9cc5de75fea8",
    description = "Kodi Event Clients")
artix("kodi-gles", "21.3-14", "0de72263bed481c31285ff04b47229317a1925f31cf0c9bc53334341d6bcbf4f",
    needs = ["bluez-libs", "curl", "dav1d", "desktop-file-utils", "hicolor-icon-theme", "fmt", "lcms2", "libass", "libbluray", "libcdio", "libcec", "libmicrohttpd", "libnfs", "libpulse", "libva", "libvdpau", "libxslt", "lirc", "lzo", "mariadb-libs", "mesa", "libpipewire", "python-pillow", "python-pycryptodomex", "python-simplejson", "smbclient", "sndio", "spdlog", "sqlite", "tinyxml", "taglib", "libxrandr", "libxkbcommon", "waylandpp", "libinput", "pcre2", "tinyxml2", "libdisplay-info"],
    description = "A software media player and entertainment hub for digital media (gles renderer)")
artix("kodi-tools-texturepacker", "21.3-14", "bb7e2a70a8db4370fba93a49996a6fd3f10ba1b2e2bf1467b79fa2ef790e82bb",
    needs = ["libpng", "giflib", "libjpeg-turbo", "lzo"],
    description = "Kodi Texturepacker tool")
artix("konform-browser", "1:153.9.0.100-1", "75aa8cfc619e5e885dbc1ab90e313f22b3265522cbd1c9340658ae9caed341ba",
    needs = ["dbus", "alsa-lib", "at-spi2-core", "cairo", "fontconfig", "freetype2", "gcc-libs", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "libpulse", "libvpx", "libx11", "libxcb", "libxcomposite", "libxdamage", "libxext", "libxfixes", "libxrandr", "libxss", "libxt", "libwebp", "mailcap", "nspr", "pango", "pixman", "bash", "zlib"],
    description = "Firefox ESR fork with increased security, privacy, and customizability")
artix("konform-browser-tridactyl", "1.25.0-1", "b53fb43cb02974ae9a4a97abf7f3ef6f75f08a1e316e74cd8a472196c2087d17", arch = "any",
    description = "Replace Konform Browser control mechanism with one modelled on Vim")
artix("labwc", "0.20.3-2", "e2716c4d430a21e700308d14ba676972abb4a105210baf8ff24652aa0fbc0de7",
    needs = ["cairo", "glib2", "glibc", "libinput", "libpng", "librsvg", "libsfdo", "wlroots0.20", "libxcb", "libxkbcommon", "libxml2", "pango", "pixman", "seatd", "gnu-free-fonts", "wayland"],
    description = "stacking wayland compositor with look and feel from openbox")
artix("lact", "0.10.1-1", "e1be60f6a0e8be4ecd38e13c6f48bcf258ba0c9ad5c3a455e5c8165c5e40e9f9",
    needs = ["hwdata", "libdisplay-info", "libgcc", "libstdc++", "glibc", "gtk4", "libadwaita", "vulkan-tools", "ocl-icd"],
    description = "Linux GPU Configuration Tool")
artix("lact-dinit", "20261203-1", "6b199f3509d7217821de59756ed65e49594f6cf491dbd67fca92942408c6bb22", arch = "any",
    needs = ["lact", "dinit-base"],
    description = "dinit init script for lact")
artix("lact-libadwaita", "0.8.4-2", "07758cf6368766b7ad1f032fef18822dd67a91380550833e5d4eaa5727c1725f",
    needs = ["hwdata", "libgcc", "libstdc++", "glibc", "gtk4", "vulkan-tools", "ocl-icd", "libadwaita"],
    description = "Linux GPU Configuration Tool (libadwaita edition)")
artix("lact-openrc", "20261203-2", "3ec87068cce2823e763d53e9258ba5256f9d1df9909bb984bad037982fe54b58", arch = "any",
    needs = ["lact"],
    description = "OpenRC init script for lact.")
artix("lagrange", "2.0.5-1", "c0174541d20c05cbf5aca00f0acaa71be08b98e540ed3e4e82ccd0e0a631a816",
    needs = ["hicolor-icon-theme", "libunistring", "openssl", "pcre2", "zlib", "freetype2", "fribidi", "harfbuzz", "libx11", "sdl3", "mpg123", "lagrange-common"],
    description = "Beautiful Gemini Client")
artix("lagrange-common", "2.0.5-1", "de6ee2abaac73233eb9ed8a780a91536b736b2c7e4a45f656197bb42396915b6", arch = "any",
    description = "Beautiful Gemini Client")
artix("lazarus", "4.8-1", "4f9c03cdc7d28482aba5ee84747e13731a52794f0dbdf743693342b02bca5217",
    needs = ["fpc", "fpc-src", "gdb"],
    description = "Delphi-like IDE for FreePascal common files")
artix("lazarus-gtk3", "4.2-2", "9f5be619d5caeea8d7d440611167bd0df0fb006b23b400892dfb80142c57322b",
    needs = ["lazarus", "desktop-file-utils", "gtk3"],
    description = "Delphi-like IDE for FreePascal GTK3 version (alpha quality)")
artix("lazarus-qt5", "4.8-1", "2a0f68a06889941e5580432bfbd84ca7e00c8fcd1f18da701846868df01c6510",
    needs = ["lazarus", "qt5pas"],
    description = "Delphi-like IDE for FreePascal Qt5 version")
artix("lazarus-qt6", "4.8-1", "b8090b67fc69f4dce20a5efbdb0ffa10b93670aa082b51cbeb0fa5d25917e61f",
    needs = ["lazarus", "qt6pas"],
    description = "Delphi-like IDE for FreePascal Qt6 version")
artix("lazygit", "0.67.0-1", "b2f49d561b5f691dc11b4034ae87a05b6cb2f7bdccbfe9d9ec38ddde401a9f76",
    needs = ["git", "glibc"],
    description = "Simple terminal UI for git commands")
artix("ldoc", "1.5.0-5.1", "342c06d1646b0848f56a83703c663e6fcc83551259d3040955dbbc980f5d8c38", arch = "any",
    needs = ["lua54", "lua54-penlight"],
    description = "LuaDoc-compatible documentation generation system")
artix("leafpad", "0.8.19-3", "0d966b6aed235c1793c4e044400ba2fd1e233bbc871909758bc37badae69f4f8",
    needs = ["gtk2"],
    description = "A notepad clone for GTK+ 2.0")
artix("leftwm", "0.5.4-2", "6800304d493f18ac37c9fcbb24ecb5e2e81ba97e5471480738fbdb2d1f4845b1",
    needs = ["gcc-libs"],
    description = "A tiling window manager for the adventurer")
artix("lemonbar", "1.5-1", "46663c0c84e66231a966692c8c132fbbf943b494f0afdfe3b21c6bda4bc98a51",
    needs = ["libxcb"],
    description = "A featherweight, lemon-scented, bar based on xcb.")
artix("lemurs", "0.4.0-1", "33bba55effa266efd8b301b08c59fd2849943726ea9d647edc910003b0fc80ec",
    needs = ["udev", "pam"],
    description = "A customizable TUI display/login manager written in Rust")
artix("lf", "42-1", "9820f762ba2a7bb7e99e21042f4e0cf525e467ff8b00e7f519403282606ec222",
    needs = ["glibc"],
    description = "A terminal file manager inspired by ranger")
artix("lib32-artix-archlinux-support", "4.2-2", "d7629f88a12737c0a50ef1b13b96a14f7231c6d015a28e5cdaa8b7a692179a38", arch = "any",
    needs = ["lib32-elogind"],
    description = "Add Arch Linux repo support")
artix("lib32-libusb-compat", "0.1.7-1", "03d4d311e982d6a95cc62498a0fcf539c3d02db2a404017231d2d71ea077f199",
    needs = ["lib32-libusb"],
    description = "Library to enable user space application programs to communicate with USB devices (32 bit)")
artix("lib32-nvidia-390xx-utils", "390.157-2", "a02c2c85a2335367240c3826948b4396e7ff5ad8ae5c5e2637f5b45532299288",
    needs = ["lib32-zlib", "lib32-gcc-libs", "lib32-libglvnd"],
    description = "NVIDIA drivers utilities (32-bit), 390xx legacy branch")
artix("lib32-opencl-nvidia-390xx", "390.157-2", "92ef83c0e49d1e5704c98a3fd83a46cbe7ca4cca8ee43b3777d4379c6926ade7",
    needs = ["lib32-zlib", "lib32-gcc-libs"],
    description = "OpenCL implemention for NVIDIA (32-bit), 390xx legacy branch")
artix("libaacs", "0.11.1-4", "8fa4205149154852d9d2d4bcadb622d95b6147248f652f6957eff6a641451d51",
    needs = ["libgcrypt"],
    description = "Advanced Access Content System")
artix("libcec", "8.1.7-1", "eea9687cf485fc50e64514dad9156889145a8e78dd584e34cfa2418fc5e1b113",
    needs = ["udev", "libxrandr"],
    description = "Pulse-Eight's libcec for the Pulse-Eight USB-CEC adapter")
artix("libcgroup", "0.41-1", "ebd6b1200b9c0fa6259be47648d1071ce2fd72ae16ee5a2c30ecdf662133bce2",
    needs = ["pam"],
    description = "Tools and libraries to configure and manage kernel control groups with OpenRC support")
artix("libcgroup-openrc", "0.41-1", "3a17cb0b759432ed958cec5e456b00b6e651026efd294e34dddb4bc9bf3a2467", arch = "any",
    description = "Tools and libraries to configure and manage kernel control groups with OpenRC support")
artix("libchamplain", "0.12.21-1.3", "45f3f3d89b1d6ba3dd3440d73263e3ce7e9d1f731451ee1161e777e27c9ecf96",
    needs = ["libsoup3", "cairo", "sqlite"],
    description = "Map widget for GTK 3")
artix("libcmis", "0.6.3-2", "4926ecec267fa0a9e9a1fa050be26f098d6ee5063c9f803bf2984602975bbcbd",
    needs = ["boost-libs", "curl", "libxml2", "glibc", "libstdc++", "libgcc"],
    description = "a C/C++ client library for the CMIS protocol")
artix("libcryptui", "1:3.12.2+r71+ged4f890e-2", "5da5e5a97eca1f7b3cb42f55e85af1c1fca81e7e60b87842aba5da53fffcde6a",
    needs = ["gtk3", "gpgme", "dbus-glib", "libnotify", "gcr", "dconf", "libsm"],
    description = "Library for OpenPGP prompts")
artix("libdbusmenu-lxqt", "0.5.0-1", "2ca838f685e685e699eecc163b216e9f9a02bcc82ce132840726821237534244",
    needs = ["qt6-base"],
    description = "A library that provides a Qt implementation of the DBusMenu spec")
artix("libe-book", "0.1.5-1", "18f753bc31659b87815f3e4b83cfd23b5589343256acd88de026dcfc498bcd8d",
    needs = ["librevenge", "libxml2", "liblangtag", "zlib", "icu", "glibc", "libstdc++", "libgcc"],
    description = "Library for import of reflowable e-book formats.")
artix("libexsid", "2.1-1", "d080519a8ab1e286b67326b6693c419229341d5f31ed19be91b681e7b30a4e4a",
    needs = ["glibc"],
    description = "Driver for exSID USB")
artix("libexttextcat", "3.4.9-1", "d40c20a5fb76756355113bb9f063496aecfcd6c661c2e6893849a3b219cf066c",
    needs = ["glibc"],
    description = "N-Gram-Based Text Categorization library primarily intended for language guessing")
artix("libfm-gtk2", "1.4.0-2", "6f2e5e3b30c13cfe765678174c1abaad94e51463e81db7e70cec247c7d339f25",
    needs = ["gtk2", "menu-cache", "libfm"],
    description = "GTK+ 2 library for file management")
artix("libfm-qt", "2.5.0-2", "7298f4cf22e680030cc4cdceb48dd63733f935813325a4c06875841ec8dc0af6",
    needs = ["libexif", "qt6-base", "lxqt-menu-data"],
    description = "Core library of PCManFM-Qt (Qt binding for libfm)")
artix("libfoo", "1.0.0-13", "7922c3037184389203101abf3b71a6491241fb49a32be6457937af1c91e6db20",
    needs = ["bash"],
    description = "libfoo package, do not install")
artix("libgadu", "1.12.2-14", "442ec9a972cb4758db7ec616de7a155987b29c58dab6e006646ade2ad4a22a2d",
    needs = ["gnutls", "protobuf-c"],
    description = "Client-side library for the Gadu-Gadu protocol")
artix("libglade", "2.6.4-9", "478a6f1c6c8266ff63e8176145bda7a7e544709b3edbfe41b357f0d0ecaaa996",
    needs = ["gtk2", "libxml2"],
    description = "Allows you to load glade interface files in a program at runtime")
artix("libhx", "5.7-1", "60f7e4fb23a2caff29eeebbd7726e485213a7d5932c6094962be8cf1739290f6",
    needs = ["glibc"],
    description = "A library providing queue, tree, I/O and utility functions")
artix("libime", "1.1.18-1", "be7ce289f9a2a05efe63cfa39a107213b1bc4d44f1ec198bd8501a544ac0af7a",
    needs = ["boost-libs", "fcitx5"],
    description = "A library to support generic input method implementation")
artix("libiodbc", "3.52.16-2", "f20982f914fc572fb23ac3af7939b9c82112dbad09e186502cba6c56e9904a1e",
    needs = ["bash"],
    description = "Independent Open DataBase Connectivity for Linux")
artix("libkeybinder2", "0.3.1-4", "d66888a61be1f485e793941af4c755b47e2ea91e07f384501d1dcab449e1a237",
    needs = ["gtk2"],
    description = "Library for registering global keyboard shortcuts")
artix("liblastfm-qt5", "1.1.0-1", "2f5d856ec58b75a47f44cd8dce88159217bad178d92e1c5ef66bd55871fb48fc",
    needs = ["qt5-base", "fftw", "libsamplerate"],
    description = "A Qt C++ library for the Last.fm webservices")
artix("liblsp-audio-jack-lib", "1.2.37-1", "6065e35f2b542c85df6e736dddf92f37ad25be672575a03fe8abe83d9f64fff0",
    needs = ["glibc", "jack2"],
    description = "Audio backend for JACK")
artix("liblsp-audio-pipewire-lib", "1.2.37-1", "01f040c16c9698391833734db1cdbc1e84d82ffc4c7b4e61b2cce93bd8df6137",
    needs = ["glibc", "libpipewire"],
    description = "Audio backend for PipeWire")
artix("liblsp-r3d-glx-lib", "1.2.37-1", "8ed9b22ca5d889ddc42386548fcf323231d8fa177312c25815157c0f4b2524e6",
    needs = ["glibc", "libglvnd", "libx11"],
    description = "GLX-based 3D backend library for rendering scenes")
artix("liblxqt", "2.5.1-1", "53b5c716df19b770b1402a00ccd77bd445cedb60b6a5da1f6f28e899b93ee730",
    needs = ["kwindowsystem", "libxss", "polkit-qt6", "libqtxdg"],
    description = "Common base library for LXQt components")
artix("libmatekbd", "1.28.0-3", "b2d82e14d1943a1b99a1c56427e8b8279dbb3c0d2bf4392209156697b7cc7e80",
    needs = ["cairo", "dconf", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "libx11", "libxklavier", "pango"],
    description = "MATE keyboard library")
artix("libmatemixer", "1.28.0-3", "47491a89b0ea25b582c935d6c4ae07e12da0633c2370adabfdad25646bc5a98d",
    needs = ["alsa-lib", "glib2", "glibc", "libpulse", "libelogind"],
    description = "Mixer library for MATE Desktop")
artix("libmateweather", "1.28.2-3", "ef43adf3a31a242f4ae821409acf2222d1d0481cca9900824a8e00552046a596",
    needs = ["dconf", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "libsoup3", "libxml2"],
    description = "Provides access to weather information from the Internet")
artix("libmgba", "0.10.5-5", "1df8736301284659ac5d420f9b7d9dc159add192d87609628dc81ca248a7f88a",
    needs = ["ffmpeg", "glibc", "libedit", "libelf", "libglvnd", "libpng", "libzip", "sqlite", "zlib"],
    description = "A Nintendo Gameboy Advance Emulator focusing on speed and accuracy (shared library)")
artix("libmodbus", "3.2.0-1", "dbd83d593f393d0c03cb6064da5989c8064d2d8014f7a8fe37fde1c05a6cbca8",
    needs = ["glibc"],
    description = "A Modbus library for Linux, Mac OS, FreeBSD and Windows")
artix("libmspub", "0.1.6-1", "8d72b6ab54775498452aa5fc9a7d842622139a213eda4fd6be044fbcd025f8b0",
    needs = ["libwpd", "icu", "librevenge", "zlib", "glibc", "libstdc++", "libgcc"],
    description = "Microsoft Publisher file format parser library (latest snapshot)")
artix("liboctopi", "1.0.1-3", "efbaa00046cec5e5d46a7b6f02510f6efb73eef634a31066475c4e9ccc4bdfbb",
    needs = ["glibc", "glib2", "pacman"],
    description = "Alpm utils for Octopi (alpm_octopi_utils fork)")
artix("libopenshot", "1.1.1-2", "0898977f6b37636c55a76e49c30b23f04e7b35f234212ec5cc28efbe9ccfa682",
    needs = ["babl", "libgomp", "libstdc++", "libgcc", "glibc", "imagemagick", "python", "qt6-base", "ffmpeg", "jsoncpp", "libopenshot-audio", "protobuf", "zeromq"],
    description = "A video editing, animation, and playback library for C++, Python, and Ruby")
artix("libopenshot-audio", "1.0.2-1", "153c31178229ddf664ff5ac6e3078892cb1c81dd82c8db046fed6c7c2d1906c4",
    needs = ["alsa-lib", "libgcc", "libstdc++", "glibc", "zlib"],
    description = "A high-quality audio editing and playback library used by libopenshot.")
artix("libopenshot-audio-docs", "1.0.2-1", "1ae7b210009feeca6bba7b977948816d00496751869e09e34370753fa78d3af4",
    description = "A high-quality audio editing and playback library used by libopenshot. - documentation")
artix("libpamac", "11.7.4-4", "d0a3a6b9df4d6d4884285193011fe798917d2ddfed6ab6ed47989178c5fc4820",
    needs = ["appstream", "bash", "glib2", "glibc", "json-glib", "libsoup3", "pacman", "polkit"],
    description = "Pamac package manager library based on libalpm")
artix("libpurple", "2.14.14-4", "6b2bdf841abd6b6a2915a5e7bcff8af9e3c9fbe65f1c0c43e1298b93c223ad7d",
    needs = ["farstream", "libsasl", "libidn", "libnsl", "libgadu", "dbus-glib", "nss", "libnm", "libxcrypt"],
    description = "IM library extracted from Pidgin")
artix("libqtxdg", "4.5.0-2", "fbf988b88b223f75750162f3a445d74ca3eb8d60b116972b31fdb7875077b7b3",
    needs = ["qt6-base", "qt6-svg"],
    description = "Library providing freedesktop.org XDG specs implementations for Qt")
artix("libratbag", "0.18-1", "b5b93ccd0a71bb732278d7e8b0646296476c0e10ae0a5b69e215059c04ab9692",
    needs = ["glib2", "libevdev", "libudev", "libunistring", "json-glib", "python", "python-evdev", "python-gobject"],
    description = "A DBus daemon to configure gaming mice")
artix("libreoffice-extension-texmaths", "0.52.6-1", "688410e9cd7a47ecb5751396d34115aee475e67d7a5061ca8757ec24e70fb39e", arch = "any",
    needs = ["libreoffice-fresh", "texlive-basic"],
    description = "A LaTeX equation editor for LibreOffice")
artix("libreoffice-extension-writer2latex", "1.6.1-3.1", "6758e7c7b4819af667bb37357af6f1f82044c86bbc1cee58d6d633dac3147564", arch = "any",
    needs = ["jdk-openjdk", "libreoffice-fresh"],
    description = "A java program and collection of LibreOffice extensions for converting to and working with LaTeX in LibreOffice")
artix("libreoffice-fresh", "26.8.3-2", "986eb0a00960d54bba53712ac521207e6a82d8c0c6daead2ddf1f2bad99e5935",
    needs = ["curl", "hunspell", "python", "libwpd", "libwps", "neon", "pango", "nspr", "libjpeg-turbo", "libxrandr", "libglvnd", "redland", "hyphen", "lpsolve", "libstdc++", "libgcc", "bash", "graphite", "icu", "libxslt", "lcms2", "poppler", "libvisio", "libetonyek", "libodfgen", "libcdr", "libmspub", "harfbuzz-icu", "nss", "clucene", "hicolor-icon-theme", "libpagemaker", "libxinerama", "libabw", "libmwaw", "libe-book", "libcups", "liblangtag", "libexttextcat", "liborcus", "libwebp", "libcmis", "libtommath", "libzmf", "libatomic_ops", "xmlsec", "libnumbertext", "gpgmepp", "libfreehand", "libstaroffice", "libepubgen", "libqxp", "libepoxy", "zxing-cpp", "xdg-utils", "libldap", "fontconfig", "zlib", "libpng", "freetype2", "raptor", "libxml2", "cairo", "libx11", "expat", "glib2", "boost-libs", "libtiff", "dbus", "glibc", "librevenge", "libxext", "openjpeg2", "argon2", "md4c"],
    description = "LibreOffice branch which contains new features and program enhancements")
artix("libreoffice-fresh-ab", "26.8.3-1", "6e12ca1aae1eae8c3678cff5664551b5c24453073d84c015f542aa5ea4730932", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Abkhazian language pack for LibreOffice Fresh")
artix("libreoffice-fresh-af", "26.8.3-1", "9329fbe8e9dee0304f47f365c5a3f2e043cb75158279658b10675666df245a6d", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Afrikaans language pack for LibreOffice Fresh")
artix("libreoffice-fresh-am", "26.8.3-1", "ae0b6ae3866448226c03664229ab3cacfa0ebcd54ad415bdc368ce93919f1157", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Amharic language pack for LibreOffice Fresh")
artix("libreoffice-fresh-ar", "26.8.3-1", "621ec60a5350aa80f9b661e97425abfce483e91aff0557a8faf52aef281033ee", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Arabic language pack for LibreOffice Fresh")
artix("libreoffice-fresh-as", "26.8.3-1", "79408f557f41fb3c05cf212e6f499600281aac727543680d82b50babaf304af4", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Assamese (India) language pack for LibreOffice Fresh")
artix("libreoffice-fresh-ast", "26.8.3-1", "42b862063d460c79031988797b0705af8fe38b163c5b41ac7928f65294d7179b", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Asturianu language pack for LibreOffice Fresh")
artix("libreoffice-fresh-be", "26.8.3-1", "74b7d92a414ab48235946c8caaa853ca1c31107a280f050fc6f0a771c3d34bec", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Belarusian language pack for LibreOffice Fresh")
artix("libreoffice-fresh-bg", "26.8.3-1", "b1a43d3668b81d237695f2127553ea5794154ddb7842d54e616f2fff3c629883", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Bulgarian language pack for LibreOffice Fresh")
artix("libreoffice-fresh-bn", "26.8.3-1", "e8eccb9179020e61090186be7bf0c1a01d8ab7b9c43c96e26cd3d42c76d7db52", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Bengali language pack for LibreOffice Fresh")
artix("libreoffice-fresh-bn-in", "26.8.3-1", "881b2d38d50ff042a01649fe143282557535519970272aba93ca046c06c81024", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Bengali (India) language pack for LibreOffice Fresh")
artix("libreoffice-fresh-bo", "26.8.3-1", "df8c9e894c15dff1969c7150a7518dd324844f877350d134a82e0b4bb4b481e2", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Tibetan language pack for LibreOffice Fresh")
artix("libreoffice-fresh-br", "26.8.3-1", "68a18c668b51e58edc3497ffd0862d054ecf330f30dae26ccc4e64f020ec4637", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Breton language pack for LibreOffice Fresh")
artix("libreoffice-fresh-brx", "26.8.3-1", "74b79107284b9facd2b9bcc57bc9d911bffad7a86c406949bc0593f75b568b5d", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Bodo language pack for LibreOffice Fresh")
artix("libreoffice-fresh-bs", "26.8.3-1", "b3550eaeef2191feb3fba9dd62b24495e74aaf56b93103dcb78560d72d89a226", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Bosnian language pack for LibreOffice Fresh")
artix("libreoffice-fresh-ca", "26.8.3-1", "ac46e9196a655d2121e9857efdf99f9ae47fb3c7a7a5752c84d2ccded687720f", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Catalan language pack for LibreOffice Fresh")
artix("libreoffice-fresh-ca-valencia", "26.8.3-1", "f3c6a3671d102d5490f935ace1ab5b6e3e9fd7d755621f5f35dba8ec79c2d272", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Catalan (Valencia) language pack for LibreOffice Fresh")
artix("libreoffice-fresh-ckb", "26.8.3-1", "abfa35a3c61d8fad23b52e6396ac9f864cf71b2589728a72dca13f13648b9b57", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Central Kurdish language pack for LibreOffice Fresh")
artix("libreoffice-fresh-cs", "26.8.3-1", "8b0bcb585eed8f32ef75064deb45ae58815dfac28ce6f980351b28737eb7b0c2", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Czech language pack for LibreOffice Fresh")
artix("libreoffice-fresh-cy", "26.8.3-1", "d349424b1baa81668bd61f76ceb14755563483018346b55ea6233d8a5822e7ff", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Welsh language pack for LibreOffice Fresh")
artix("libreoffice-fresh-da", "26.8.3-1", "2a22d57e139126d670e34763ff7015d52c0aa01b44bc6edba03265f432adaf18", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Danish language pack for LibreOffice Fresh")
artix("libreoffice-fresh-de", "26.8.3-1", "38d86a42eeb46c8c8644faa4989c06905144ee51ac37754a1faf7ab2b92583da", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "German language pack for LibreOffice Fresh")
artix("libreoffice-fresh-dgo", "26.8.3-1", "0a500041bccebaf61dcd510137c645bcaf763c0e4f040231436325feb58b1ac7", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Dogri language pack for LibreOffice Fresh")
artix("libreoffice-fresh-dsb", "26.8.3-1", "58ea4c6ed6794531839218f85817be775907524eeb67c9551eb1ca49c516732e", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Sorbian: Lower Sorbian / Dolnoserbski language pack for LibreOffice Fresh")
artix("libreoffice-fresh-dz", "26.8.3-1", "b4d0992d477b8134c1ebdd106fd7036bb255b10d9b2a1f5369d4373beb0d88ef", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Dzongkha language pack for LibreOffice Fresh")
artix("libreoffice-fresh-el", "26.8.3-1", "a964b747f295943253222a7dd94b848fe3647354e118010b43a70c5b3440eb6a", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Greek language pack for LibreOffice Fresh")
artix("libreoffice-fresh-en-gb", "26.8.3-1", "e524465eb049c7cc26be7e56f382081a2c937bc4f1aba9c2af63d2f63dc12c3a", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "English (GB) language pack for LibreOffice Fresh")
artix("libreoffice-fresh-en-za", "26.8.3-1", "23cb03e9139465e875b825a9330e9387f677a8bdb9f157ae8c9c68b0b9c50afe", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "English (ZA) language pack for LibreOffice Fresh")
artix("libreoffice-fresh-eo", "26.8.3-1", "63ef56f8329f62ea083e64ad29f82e0527a7d038b046f7f101b8f259f83eaf26", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Esperanto language pack for LibreOffice Fresh")
artix("libreoffice-fresh-es", "26.8.3-1", "5186c053e9ddb6fa85c3af8155b442ac683e03186d631ed4029898108ce9b13c", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Spanish language pack for LibreOffice Fresh")
artix("libreoffice-fresh-et", "26.8.3-1", "f7ff10d82c8dd4ef68a5cab04a212edfe1d9fbbf433317b187d91ea966349586", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Estonian language pack for LibreOffice Fresh")
artix("libreoffice-fresh-eu", "26.8.3-1", "331932bb69dcaf54dc6481313f6999f10815a7d2ad3bac851779fd4f5ae41c8a", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Basque language pack for LibreOffice Fresh")
artix("libreoffice-fresh-fa", "26.8.3-1", "28a6d3ad631dd81e335fe585134b32c1eccc26302c85df712808e0610c1cff2f", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Persian language pack for LibreOffice Fresh")
artix("libreoffice-fresh-fi", "26.8.3-1", "755ce5f0e699873d37f9ada2372fbe055a35bf6286dbcd26a4ded3e0c8e886cc", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Finnish language pack for LibreOffice Fresh")
artix("libreoffice-fresh-fr", "26.8.3-1", "611b4239e1e83c88fecfb0c57f2ca422d16a90c569287e01dbef4b6e34f2b486", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "French language pack for LibreOffice Fresh")
artix("libreoffice-fresh-fur", "26.8.3-1", "20be2ac7e5a43087c0197b85532d30c75e8a62257baa6e288ff017285ce2aa26", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Friulian / Friulan language pack for LibreOffice Fresh")
artix("libreoffice-fresh-fy", "26.8.3-1", "9fa142fc3db87f70d08b44f785e5a237cdacbc4304ce35723958dd9e5a3c821e", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Frisian / West Frisian / Frysk / Fries language pack for LibreOffice Fresh")
artix("libreoffice-fresh-ga", "26.8.3-1", "89fdafc0c01ffaf0be4a6363c98b973ddefc1e03c811ca5ce828bcfccfdef902", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Irish language pack for LibreOffice Fresh")
artix("libreoffice-fresh-gd", "26.8.3-1", "c5f90ab866d5ee5c5c5fb4dc4c4e892da589c25b616d14e0432ce2eab783efaf", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Gaelic (Scottish) language pack for LibreOffice Fresh")
artix("libreoffice-fresh-gl", "26.8.3-1", "ed6108db9ba56dd746a9abdf85c4daf1ace741af1fd31275ed1ac647b77d5939", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Galician language pack for LibreOffice Fresh")
artix("libreoffice-fresh-gu", "26.8.3-1", "a550b513384afe8f177b36156c3058f9a9957a483db64d96a8edf5e991f3fa2c", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Gujarati language pack for LibreOffice Fresh")
artix("libreoffice-fresh-gug", "26.8.3-1", "f54275b4fb2892fee8a88d0cf75c0b9d4a7706a2af0c434c2fe4e57fb7704463", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Guarani language pack for LibreOffice Fresh")
artix("libreoffice-fresh-he", "26.8.3-1", "8856a8b83024b25048de0a138cdaf359b7deeeac08f96ec0d8ccc99c7fc80bf6", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Hebrew language pack for LibreOffice Fresh")
artix("libreoffice-fresh-hi", "26.8.3-1", "fa76948ea4fff30c4bd51ac8eec735436d6072f73c0df2cf3226a7f9bdb3e7b7", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Hindi language pack for LibreOffice Fresh")
artix("libreoffice-fresh-hr", "26.8.3-1", "b9577bce6ce2ce2e27a52d97278bd6ec3404414ad56f04f3d0ffbaf55c17b809", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Croatian language pack for LibreOffice Fresh")
artix("libreoffice-fresh-hsb", "26.8.3-1", "10b4e9d8568e295db3b7d69edf354ff26242963c21c4191334b0be2041eb3d1f", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Sorbian: Upper Sorbian / Hornjoserbšćina language pack for LibreOffice Fresh")
artix("libreoffice-fresh-hu", "26.8.3-1", "495030a39439cf64b38ac0be52cea07c0c0e4c5d0535fc3d6773cb0dc075df06", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Hungarian language pack for LibreOffice Fresh")
artix("libreoffice-fresh-hy", "26.8.3-1", "34c8dbe221a206d9a83b5b1d98aa699634515b6980f817cc08933d3716d1bcda", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Armenian language pack for LibreOffice Fresh")
artix("libreoffice-fresh-id", "26.8.3-1", "445b34c6c81be64d51a64a3745ab0492dc168fb05b55f98b23c636845641945d", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Indonesian language pack for LibreOffice Fresh")
artix("libreoffice-fresh-is", "26.8.3-1", "d32cd5e682370a93011c5bb48a2a1fd3caee9e0d39941399338cd0e3ce868882", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Icelandic language pack for LibreOffice Fresh")
artix("libreoffice-fresh-it", "26.8.3-1", "9e466b83db0b8e7b556092e499398fead47e4e761f370fb698ba9f5e1b826670", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Italian language pack for LibreOffice Fresh")
artix("libreoffice-fresh-ja", "26.8.3-1", "81c4aa41ec80c2607f23f0eaa8c22d74403bea97afc91ff7893447aea397d778", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Japanese language pack for LibreOffice Fresh")
artix("libreoffice-fresh-ka", "26.8.3-1", "d984fb11c0c2e8810527cd850a3970aa18c6a787aba52399f1547bb7cb00a0d2", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Georgian language pack for LibreOffice Fresh")
artix("libreoffice-fresh-kab", "26.8.3-1", "a5869ceab96dd33bfa1b3420311663e0096fec5403891250e52853a18a701f02", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Kabyle / Kabylian / Taqbaylit / Taqbaylit / Tazwawt language pack for LibreOffice Fresh")
artix("libreoffice-fresh-kk", "26.8.3-1", "b94753ae026c0a61a6a5e971f6d4a8652e10213c273cbecb7dc6e97c829ec60a", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Kazakh language pack for LibreOffice Fresh")
artix("libreoffice-fresh-km", "26.8.3-1", "a961f5a55d4f4c59b46689740d7743a92b7f4f7ac4eaafd8dd521d7bf9197d73", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Khmer (Cambodia) language pack for LibreOffice Fresh")
artix("libreoffice-fresh-kmr-latn", "26.8.3-1", "e1e789bbb2ce6df1a4f080089f6c94ee3b060c734b415f987b34ae19cf6c17d5", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Kurdish language pack for LibreOffice Fresh")
artix("libreoffice-fresh-kn", "26.8.3-1", "74179617649c003acd9d8d520f5eba8c09a41f9309dc2bf1ab4a06c0bff9057f", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Kannada language pack for LibreOffice Fresh")
artix("libreoffice-fresh-ko", "26.8.3-1", "9f23156776d11bb90358b37ce16c1d5da042a8860628c0169264617d77c21e98", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Korean language pack for LibreOffice Fresh")
artix("libreoffice-fresh-kok", "26.8.3-1", "78eed6aec216986399545c9e65147017af4a5c8cc29784ad284637c443c1990d", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Konkani language pack for LibreOffice Fresh")
artix("libreoffice-fresh-ks", "26.8.3-1", "56f117f0645cff03edd27286c5da0b3f22984b601bda27aa72ecd307ec45ab3c", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Kashmiri language pack for LibreOffice Fresh")
artix("libreoffice-fresh-lb", "26.8.3-1", "517be7bc2f485ca5f2dac0ca6d223e42169cc3ea91bc0b7019ae53e06931bd25", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Luxembourgish language pack for LibreOffice Fresh")
artix("libreoffice-fresh-lo", "26.8.3-1", "6763fd002ed0d614baf57c8a813585271212fd929c7f27b9b9bc8e19caa3da4d", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Lao language pack for LibreOffice Fresh")
artix("libreoffice-fresh-lt", "26.8.3-1", "16d86875689625bc826a723a9f1577349efb65229875c5e63e86683180470774", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Lithuanian language pack for LibreOffice Fresh")
artix("libreoffice-fresh-lv", "26.8.3-1", "728c848b6f2f32b68c77a763ad75e22175d511140b53ab57f42772a801e57eb9", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Latvian language pack for LibreOffice Fresh")
artix("libreoffice-fresh-mai", "26.8.3-1", "1d4c994283fb87bc40144f6a623afb42c52c20534250bcf4ecb03f27d445123c", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Maithili language pack for LibreOffice Fresh")
artix("libreoffice-fresh-mk", "26.8.3-1", "501585aa8f45be7dd36b5b5bfeb9c362bacb7586125ca1e32eb9bbdb94cbdacb", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Macedonian language pack for LibreOffice Fresh")
artix("libreoffice-fresh-ml", "26.8.3-1", "1408fe2fd1533c79ee82d4ae60643f2b0ba17213bacd6ba648f8d904f2dfd9e1", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Malayalam language pack for LibreOffice Fresh")
artix("libreoffice-fresh-mn", "26.8.3-1", "be9e3d921f3c9154371df3fda8857dc265aeb190bdec50cd119c5e3a5ddbd5d8", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Mongolian language pack for LibreOffice Fresh")
artix("libreoffice-fresh-mni", "26.8.3-1", "a5c1b674d4e5b2910cc480965ef6f6fa5dcad3713468175cf65d92a30d969aae", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Manipuri language pack for LibreOffice Fresh")
artix("libreoffice-fresh-mr", "26.8.3-1", "64a5b1156e6128cd468d5d0f9a9aeba74b12bdd5b54055b15d002f7de440c3ee", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Marathi language pack for LibreOffice Fresh")
artix("libreoffice-fresh-my", "26.8.3-1", "4995bdc524eb9820c453e940d18321a610e3a47435f77f2f2311dbdd9df2ab0e", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Burmese language pack for LibreOffice Fresh")
artix("libreoffice-fresh-nb", "26.8.3-1", "65571bdd5ea452115627b91b30c6cce2b4a0004b7dfa16e913cbda9961ae2e79", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Norwegian Bokmal language pack for LibreOffice Fresh")
artix("libreoffice-fresh-ne", "26.8.3-1", "0ad44b4f346488a31446edbd4fbadab5c615ac9c7a8501b20da1f806aa0e8538", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Nepali language pack for LibreOffice Fresh")
artix("libreoffice-fresh-nl", "26.8.3-1", "bc6cbde223a7c8f82a9ea3c3458c1ae13ab496fb4b047d7206382cf8e71c40ce", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Dutch language pack for LibreOffice Fresh")
artix("libreoffice-fresh-nn", "26.8.3-1", "683d104a4c70eeba2ec609d09512d5a541e683e90527415ce57a809f6ee3a571", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Norwegian Nynorsk language pack for LibreOffice Fresh")
artix("libreoffice-fresh-nr", "26.8.3-1", "aae4367e4c17d19d1bb13031424c73bd1d89befeb1f54bc2412db1da5e61adee", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Ndebele (South) language pack for LibreOffice Fresh")
artix("libreoffice-fresh-nso", "26.8.3-1", "1f2d2a385427e412096c89e7405e5e45a27bef78f3b8890edfc460e4112421e0", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Northern Sotho language pack for LibreOffice Fresh")
artix("libreoffice-fresh-oc", "26.8.3-1", "13adfc0eaf9a6f6ba52d4f51e6a44f164f0fe051a8a01ac2c1aef5e9708f8c31", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Occitan language pack for LibreOffice Fresh")
artix("libreoffice-fresh-om", "26.8.3-1", "92bd4e882a5b2631358274a54037d3e223afc9603d141052cb939461ef06530f", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Oromo language pack for LibreOffice Fresh")
artix("libreoffice-fresh-or", "26.8.3-1", "6f08f96f8f750f98e23467f30a703d0403a72d3a056b16224666b063dd975823", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Oriya language pack for LibreOffice Fresh")
artix("libreoffice-fresh-pa-in", "26.8.3-1", "c910951ab40009d68bb41af93ced0ffd36f7c9c629dc74cd7ce8c281065822f9", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Punjabi (India) language pack for LibreOffice Fresh")
artix("libreoffice-fresh-pl", "26.8.3-1", "c6248d3062c0ca9145deba662a29aafabbdc3ba1845889a3d44bf2ab6534fde4", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Polish language pack for LibreOffice Fresh")
artix("libreoffice-fresh-pt", "26.8.3-1", "b131dc04ce9a21bddf7a4be8832fe646e62bfb8d97716be851caa5ab9b8f33a0", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Portuguese language pack for LibreOffice Fresh")
artix("libreoffice-fresh-pt-br", "26.8.3-1", "e38bbf76c556df4ce99eda17a0d726f29ce337b8122418792ca07a6864c1f8bf", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Portuguese (Brasil) language pack for LibreOffice Fresh")
artix("libreoffice-fresh-qtz", "26.8.3-1", "0bc0c387f50a9662f78592c5e1c69985d2ca481523f50c5d2e88bb69a477abe8", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "KeyID pseudo language allows to display the KeyID reference of each string in the menus and dialogs. language pack for LibreOffice Fresh")
artix("libreoffice-fresh-ro", "26.8.3-1", "e2ca8dfeae88e7e187db849e6025f2f118f5ddd1bd63ee9634e9918c68bee9b5", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Romanian language pack for LibreOffice Fresh")
artix("libreoffice-fresh-ru", "26.8.3-1", "a8cd2c5e0ecec178b5e09c5beeb154c77e9af46c2cdf517b865f5d5331dc89f5", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Russian language pack for LibreOffice Fresh")
artix("libreoffice-fresh-rw", "26.8.3-1", "b4386bbe061b0cfedc233a937a6180ce6bb7b5f7497e931bac4ad9af91984925", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Kinyarwanda language pack for LibreOffice Fresh")
artix("libreoffice-fresh-sa-in", "26.8.3-1", "7d3bb082d0d526c12c5f2043e7608a55c20caad942197d43fd141cd0cc725e8a", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Sanskrit (India) language pack for LibreOffice Fresh")
artix("libreoffice-fresh-sat", "26.8.3-1", "3996f8c4b30dfcf7f965aae838a0b500a2ced88617e026c7e79abc25add4b19e", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Santali language pack for LibreOffice Fresh")
artix("libreoffice-fresh-sat-olck", "26.8.3-1", "42a268afd62632d47ad78374b0095e77156d1a34146376815b2a513343c5e0f9", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Santali (Ol Chiki) language pack for LibreOffice Fresh")
artix("libreoffice-fresh-sd", "26.8.3-1", "1534ab8abd82d269a9216a7fea0e17896de4e023e166ec667d215724801c9b26", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Sindhi language pack for LibreOffice Fresh")
artix("libreoffice-fresh-sdk", "26.8.3-2", "b2be135c0afc3286371f74cf7d9a41cf9059a10b272a78a8862fea843ca97ff0",
    needs = ["libreoffice-fresh", "bash", "make", "zip", "gcc", "libstdc++", "libgcc", "jdk-openjdk", "glibc"],
    description = "Software Development Kit for LibreOffice Fresh")
artix("libreoffice-fresh-si", "26.8.3-1", "7441d6704dfd2b2be62ac01dedb4b2e144105655e92abbaec7107f7289ff1274", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Singhalese language pack for LibreOffice Fresh")
artix("libreoffice-fresh-sid", "26.8.3-1", "a71ff3bf71f09b56ed899a397d7f5bbb3153a8f1b8c3405c6d5487a6e9d64b78", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Sidama language pack for LibreOffice Fresh")
artix("libreoffice-fresh-sk", "26.8.3-1", "dc5d56c664a318a452a5ff38f4864c9c6d0c074a5ade3c1c22e4c205bfc5e1ac", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Slovak language pack for LibreOffice Fresh")
artix("libreoffice-fresh-sl", "26.8.3-1", "fda918199d500aea0d24f4ec15f78881ae736f00817b9fd5d741654cf2fde35d", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Slovenian language pack for LibreOffice Fresh")
artix("libreoffice-fresh-sq", "26.8.3-1", "2cbca2f6cf7e7b752c1adb6c34654fea8dee0d77f8faf8474771de8430554ea7", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Albanian language pack for LibreOffice Fresh")
artix("libreoffice-fresh-sr", "26.8.3-1", "6da61930fb1dc255faeea182c8874dd3214f9153533bd152788c5ab017eb0b7f", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Serbian language pack for LibreOffice Fresh")
artix("libreoffice-fresh-sr-latn", "26.8.3-1", "87162b9fecbf87a2f415b82e0a7660ebfebf301b502ff1e46cc8df1b164248a0", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Serbian (Latin) language pack for LibreOffice Fresh")
artix("libreoffice-fresh-ss", "26.8.3-1", "db5b38aad9c39169ab44ef621840f38a29634e2bb66d219ab16f2fe4ac9f8d31", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Swati language pack for LibreOffice Fresh")
artix("libreoffice-fresh-st", "26.8.3-1", "cd2f721f29d29060c778a197397595673f1a79a21a34e6a0d8cb80af23f5a1c4", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Southern Sotho language pack for LibreOffice Fresh")
artix("libreoffice-fresh-sv", "26.8.3-1", "2cf893dacbfbbd1ee355f691815b3983b3101306bd643417a99d87e3668249e2", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Swedish language pack for LibreOffice Fresh")
artix("libreoffice-fresh-sw-tz", "26.8.3-1", "5f1ef2face9ed5e4d52e87760c8187b7b5d287f449706cd8d2d91a978c7f8366", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Swahili (Tanzania) language pack for LibreOffice Fresh")
artix("libreoffice-fresh-szl", "26.8.3-1", "e74208a50761a54cdb4851138ffba5d521e118d763ca26d75cdb69e1ea04f473", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Silesian language pack for LibreOffice Fresh")
artix("libreoffice-fresh-ta", "26.8.3-1", "3ad3a891c288c3351c2f6acd85709e431495679d66d1c2971e0fd324ea57edac", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Tamil language pack for LibreOffice Fresh")
artix("libreoffice-fresh-te", "26.8.3-1", "fad5b19e14f93fe66d47d79be6376e16543b43aab1531512483019edfb698097", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Telugu language pack for LibreOffice Fresh")
artix("libreoffice-fresh-tg", "26.8.3-1", "22168bfc68730270b7809c635865a35343003ab3aa0906ceb42b11f0941c9e4b", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Tajik language pack for LibreOffice Fresh")
artix("libreoffice-fresh-th", "26.8.3-1", "6e429804a9088c9544145b671f26d2c2536752f149a2e29240869d5f8425900f", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Thai language pack for LibreOffice Fresh")
artix("libreoffice-fresh-tl", "26.8.3-1", "89f19e1650630ddf6de448f56f24b72a5445e53b17604bad22d644b495a02bdb", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Tagalog (Filipino, Pilipino) language pack for LibreOffice Fresh")
artix("libreoffice-fresh-tn", "26.8.3-1", "fa1c95c3272605fb201ca6673a568682fa5e5b8cdcd4a75ed76da8d4e5b32ab3", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Tswana language pack for LibreOffice Fresh")
artix("libreoffice-fresh-tr", "26.8.3-1", "3b722262f2c566ca237ec4dc8f5395497dfe35d4180d7d989391dd34e3f0ed51", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Turkish language pack for LibreOffice Fresh")
artix("libreoffice-fresh-ts", "26.8.3-1", "889b24538cfefe512cba993d9175fabf02ae12cbcbd9e0c3f703de32a1b43fa7", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Tsonga language pack for LibreOffice Fresh")
artix("libreoffice-fresh-tt", "26.8.3-1", "01384f6425fe79c78e225489c456e3059196cc2e8bf1c22c54931f95ef37ff2c", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Tatar language pack for LibreOffice Fresh")
artix("libreoffice-fresh-ug", "26.8.3-1", "4dbff779e70621477b0cfd6c9da9e37021137589ef04ce905f37d12a6ac53b1e", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Uighur language pack for LibreOffice Fresh")
artix("libreoffice-fresh-uk", "26.8.3-1", "07d73e7545f31137fd8593fb96e4dcdfd7c5f1e3d0facfe6bca84825b1596790", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Ukrainian language pack for LibreOffice Fresh")
artix("libreoffice-fresh-uz", "26.8.3-1", "a5a7da346776aa5fe19af650000a4292121c298b219b18f26e9ade5febbeae8e", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Uzbek language pack for LibreOffice Fresh")
artix("libreoffice-fresh-ve", "26.8.3-1", "eef43ae9fa75762917c9bc37454fcd8ddb27aa3a72758e482c3320fab9702716", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Venda language pack for LibreOffice Fresh")
artix("libreoffice-fresh-vec", "26.8.3-1", "5732f28e643146f9ed09139c401d97fd0bed5bbdf91bea062cac8de48cb408f9", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Venetian language pack for LibreOffice Fresh")
artix("libreoffice-fresh-vi", "26.8.3-1", "7afb6609833bfe466ca7e83fd2a87ad5552096c4c8c1d0a0dec531f05e5bfcb7", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Vietnamese language pack for LibreOffice Fresh")
artix("libreoffice-fresh-xh", "26.8.3-1", "e7e3d3a9803e04374191fa6362b538d7e96978cd32e81bacf40292a862ce4197", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Xhosa language pack for LibreOffice Fresh")
artix("libreoffice-fresh-zh-cn", "26.8.3-1", "1621714c51033d988348e7f7b272bc44f7656b93f3faedc7d4c0fde5aa18e214", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Chinese (simplified) language pack for LibreOffice Fresh")
artix("libreoffice-fresh-zh-tw", "26.8.3-1", "4562f7bf10075a67be5f27d6f60e543ea7ea9fa02088bce407eaaf6221174c5b", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Chinese (traditional) language pack for LibreOffice Fresh")
artix("libreoffice-fresh-zu", "26.8.3-1", "32bd2c22eaf31a4cf05f364c8aa4c6004b99530663ab845e64b15d2caf7333ea", arch = "any",
    needs = ["libreoffice-fresh"],
    description = "Zulu language pack for LibreOffice Fresh")
artix("libreoffice-still", "26.2.7-5", "7bff96775b5db329ef9e7950d8532df72ab75d268b9154a223820d16b2329ed9",
    needs = ["curl", "hunspell", "python", "libwpd", "libwps", "neon", "pango", "nspr", "libjpeg-turbo", "libxrandr", "libglvnd", "redland", "hyphen", "lpsolve", "libstdc++", "libgcc", "bash", "graphite", "icu", "libxslt", "lcms2", "poppler", "libvisio", "libetonyek", "libodfgen", "libcdr", "libmspub", "harfbuzz-icu", "nss", "clucene", "hicolor-icon-theme", "libpagemaker", "libxinerama", "libabw", "libmwaw", "libe-book", "libcups", "liblangtag", "libexttextcat", "liborcus", "libwebp", "libcmis", "libtommath", "libzmf", "libatomic_ops", "xmlsec", "libnumbertext", "gpgmepp", "libfreehand", "libstaroffice", "libepubgen", "libqxp", "libepoxy", "zxing-cpp", "xdg-utils", "libldap", "fontconfig", "zlib", "libpng", "freetype2", "raptor", "libxml2", "cairo", "libx11", "expat", "glib2", "boost-libs", "libtiff", "dbus", "glibc", "librevenge", "libxext", "openjpeg2", "argon2", "md4c"],
    description = "LibreOffice maintenance branch")
artix("libreoffice-still-af", "26.2.7-1", "3593a31d318eedc4a9ca51aa6b76a4fe2557113115e3261a5da2d5b1682ce06a", arch = "any",
    needs = ["libreoffice-still"],
    description = "Afrikaans language pack for LibreOffice still")
artix("libreoffice-still-am", "26.2.7-1", "0287910515ca90dc27013c4d511e6dba5c680000ff06f8093979a6489b32be24", arch = "any",
    needs = ["libreoffice-still"],
    description = "Amharic language pack for LibreOffice still")
artix("libreoffice-still-ar", "26.2.7-1", "2794772479945d5a4c67b9f12af7b5d47c4e25433ff90484f08e2c6f402c819e", arch = "any",
    needs = ["libreoffice-still"],
    description = "Arabic language pack for LibreOffice still")
artix("libreoffice-still-as", "26.2.7-1", "b7ddc8814bd432e5824fa2e97d13ea318b516f2afcdeff22fa4759d1f853f86e", arch = "any",
    needs = ["libreoffice-still"],
    description = "Assamese (India) language pack for LibreOffice still")
artix("libreoffice-still-ast", "26.2.7-1", "c075d0b7841b664722db7f68a35ee3546c55740ece7210c9408e564591c51f83", arch = "any",
    needs = ["libreoffice-still"],
    description = "Asturianu language pack for LibreOffice still")
artix("libreoffice-still-be", "26.2.7-1", "e6bac21b59ae6a8ec9b3062212398061d5ae45f9573ee48242a7ed1a22151d37", arch = "any",
    needs = ["libreoffice-still"],
    description = "Belarusian language pack for LibreOffice still")
artix("libreoffice-still-bg", "26.2.7-1", "6b425b2d56942c2b52d7a7b7f07bac6c6e1ebea776f3d93b39a35070bdde8358", arch = "any",
    needs = ["libreoffice-still"],
    description = "Bulgarian language pack for LibreOffice still")
artix("libreoffice-still-bn", "26.2.7-1", "51ca993f7c617fda834ad5f6134d9e82dc91d39ae8694845f2cb21ac78f39a1f", arch = "any",
    needs = ["libreoffice-still"],
    description = "Bengali language pack for LibreOffice still")
artix("libreoffice-still-bn-in", "26.2.7-1", "b6b3c98c0ae8d0286380e2b00f6de31a7b14468d9ae70ff533b591e9859cd04a", arch = "any",
    needs = ["libreoffice-still"],
    description = "Bengali (India) language pack for LibreOffice still")
artix("libreoffice-still-bo", "26.2.7-1", "846d1d6a4a26bac8d0c3d1839641ed1ce137d3cbf5d187ea18e39f0ebeb271f1", arch = "any",
    needs = ["libreoffice-still"],
    description = "Tibetan language pack for LibreOffice still")
artix("libreoffice-still-br", "26.2.7-1", "6a1cc20c8e5ed1417ed244dd597d8c88c96c7a94ee44d720554f2999e4e8d1b4", arch = "any",
    needs = ["libreoffice-still"],
    description = "Breton language pack for LibreOffice still")
artix("libreoffice-still-brx", "26.2.7-1", "8fa07671b32699c17337a019072d973ae7f4eddc27d7ff25a064d3c653307798", arch = "any",
    needs = ["libreoffice-still"],
    description = "Bodo language pack for LibreOffice still")
artix("libreoffice-still-bs", "26.2.7-1", "4a169e6df27bb57985d300afb4aa81bec9a54d354d9d7ff6965d38638291dbf0", arch = "any",
    needs = ["libreoffice-still"],
    description = "Bosnian language pack for LibreOffice still")
artix("libreoffice-still-ca", "26.2.7-1", "c6518a72b8ea08956376dfddfa3f69c2be6abf5c147120fdfc05e86f9fdd08cb", arch = "any",
    needs = ["libreoffice-still"],
    description = "Catalan language pack for LibreOffice still")
artix("libreoffice-still-ca-valencia", "26.2.7-1", "aa0e2e0768f8e283022139e192d95f8448c375a3e54f374b0d3fbcb482ac9e99", arch = "any",
    needs = ["libreoffice-still"],
    description = "Catalan (Valencia) language pack for LibreOffice still")
artix("libreoffice-still-ckb", "26.2.7-1", "2d1d0c95030fe24c423b15419c340aaa1c5f000224d210bd9b7ad6b68570926d", arch = "any",
    needs = ["libreoffice-still"],
    description = "Central Kurdish language pack for LibreOffice still")
artix("libreoffice-still-cs", "26.2.7-1", "89771e987aecfd91e1adbd7dd7c535c4e9dc6a4b1e0b31b9e777a5e623469eef", arch = "any",
    needs = ["libreoffice-still"],
    description = "Czech language pack for LibreOffice still")
artix("libreoffice-still-cy", "26.2.7-1", "5857f00ea1d759659beddee304b6a44bceedf162ccccf57e95f684724d39b441", arch = "any",
    needs = ["libreoffice-still"],
    description = "Welsh language pack for LibreOffice still")
artix("libreoffice-still-da", "26.2.7-1", "391c68fb3f1f3145582649b2452190b39f1efd18915ec5eb6cceee988e80df70", arch = "any",
    needs = ["libreoffice-still"],
    description = "Danish language pack for LibreOffice still")
artix("libreoffice-still-de", "26.2.7-1", "00826013cd923967c010d9e87743d99623c1dc0b7b0b0ff3808efb3238c80830", arch = "any",
    needs = ["libreoffice-still"],
    description = "German language pack for LibreOffice still")
artix("libreoffice-still-dgo", "26.2.7-1", "3cfe633e3cb8d6d941b655356b4130be4df309655e6446d695ed4cdf12d604a3", arch = "any",
    needs = ["libreoffice-still"],
    description = "Dogri language pack for LibreOffice still")
artix("libreoffice-still-dsb", "26.2.7-1", "fffa0fb1b8455ea56496482d79c233bc0edf169544dc6299ffb4db40688cafbe", arch = "any",
    needs = ["libreoffice-still"],
    description = "Sorbian: Lower Sorbian / Dolnoserbski language pack for LibreOffice still")
artix("libreoffice-still-dz", "26.2.7-1", "5630bbfe27596ab7073187da935a65e2977223fa10aca39c7f481c7c12119d3a", arch = "any",
    needs = ["libreoffice-still"],
    description = "Dzongkha language pack for LibreOffice still")
artix("libreoffice-still-el", "26.2.7-1", "b1c01261579afe452fc51e0056069235c71fe590b1ac59e23e42a54bd6bc75d1", arch = "any",
    needs = ["libreoffice-still"],
    description = "Greek language pack for LibreOffice still")
artix("libreoffice-still-en-gb", "26.2.7-1", "7424bb3729823cb0ca6cbf21fc06a92a5f2da01f27692a49b250956009d3e481", arch = "any",
    needs = ["libreoffice-still"],
    description = "English (GB) language pack for LibreOffice still")
artix("libreoffice-still-en-za", "26.2.7-1", "a77d4a246d21e4dea1ccb61ed8d6df79035682a74185a6aa6eb58fc335cb106a", arch = "any",
    needs = ["libreoffice-still"],
    description = "English (ZA) language pack for LibreOffice still")
artix("libreoffice-still-eo", "26.2.7-1", "ae48b8bda8b48e6eaa73cb8acff78741a654838a10913e4ac1a47ed43ddf6833", arch = "any",
    needs = ["libreoffice-still"],
    description = "Esperanto language pack for LibreOffice still")
artix("libreoffice-still-es", "26.2.7-1", "4df0649bbfd1eb05ec99bc3f6e27d019754f33052d24439f8039be4695f4800c", arch = "any",
    needs = ["libreoffice-still"],
    description = "Spanish language pack for LibreOffice still")
artix("libreoffice-still-et", "26.2.7-1", "83770330c44faeef72cdb9b2591b882bdd54b52c25f9b976916acdc3579abf43", arch = "any",
    needs = ["libreoffice-still"],
    description = "Estonian language pack for LibreOffice still")
artix("libreoffice-still-eu", "26.2.7-1", "114bdaf63e615d9a7478174a0fe638f194edf4e75120e16d6a7a7f1c6a553814", arch = "any",
    needs = ["libreoffice-still"],
    description = "Basque language pack for LibreOffice still")
artix("libreoffice-still-fa", "26.2.7-1", "856360df8ae35a2b81f4451f9b4c67349bb69d078fed5cf48c9b6f740b99e608", arch = "any",
    needs = ["libreoffice-still"],
    description = "Persian language pack for LibreOffice still")
artix("libreoffice-still-fi", "26.2.7-1", "4866d54d73dc8bef942f010498d3a1526339b8336e48dd71fb44f38df6722595", arch = "any",
    needs = ["libreoffice-still"],
    description = "Finnish language pack for LibreOffice still")
artix("libreoffice-still-fr", "26.2.7-1", "4cd242b7ded8fed8f8a27c3455ccd7ef2ba60bdad171b2f54b7ea09ef7b07e3f", arch = "any",
    needs = ["libreoffice-still"],
    description = "French language pack for LibreOffice still")
artix("libreoffice-still-fur", "26.2.7-1", "5f91d230bc92563871c609aebf416a201979ed255692350cf65328ed89501343", arch = "any",
    needs = ["libreoffice-still"],
    description = "Friulian / Friulan language pack for LibreOffice still")
artix("libreoffice-still-fy", "26.2.7-1", "e0ac6e4266e7f13f34ce9d46d3cac5c0af7a6709f32c87e8a83934341360e372", arch = "any",
    needs = ["libreoffice-still"],
    description = "Frisian / West Frisian / Frysk / Fries language pack for LibreOffice still")
artix("libreoffice-still-ga", "26.2.7-1", "698c50d9eca0e2958bac6e2dd7086be22fee11c7b7c4f98cf8cb06f72d7ae35c", arch = "any",
    needs = ["libreoffice-still"],
    description = "Irish language pack for LibreOffice still")
artix("libreoffice-still-gd", "26.2.7-1", "e43b92c11b0ce442f3df6e95dfc58c7e91849ef968ba5009f8f2e5f9988dfbf3", arch = "any",
    needs = ["libreoffice-still"],
    description = "Gaelic (Scottish) language pack for LibreOffice still")
artix("libreoffice-still-gl", "26.2.7-1", "8c3a0c6be3ef699cf664d1be8888e86b62245110aa6ea1e6764d20820b68380b", arch = "any",
    needs = ["libreoffice-still"],
    description = "Galician language pack for LibreOffice still")
artix("libreoffice-still-gu", "26.2.7-1", "1a4289d8fea18b3c168ae6e13f738faec18e3cfe07caceff214ae0fbd48adb36", arch = "any",
    needs = ["libreoffice-still"],
    description = "Gujarati language pack for LibreOffice still")
artix("libreoffice-still-gug", "26.2.7-1", "e1f613257bb4f3432faf28313fcd55e054f748e7e8df15c22ae073966c69c627", arch = "any",
    needs = ["libreoffice-still"],
    description = "Guarani language pack for LibreOffice still")
artix("libreoffice-still-he", "26.2.7-1", "3f6867eeafa1de8cf0b90b927ab72ff3b2dce4084ac62c2563634235647b0fcc", arch = "any",
    needs = ["libreoffice-still"],
    description = "Hebrew language pack for LibreOffice still")
artix("libreoffice-still-hi", "26.2.7-1", "440417f32a3c87fa65dfee37c0276e81fff1e7e43316c374f98165ad6d33dbc5", arch = "any",
    needs = ["libreoffice-still"],
    description = "Hindi language pack for LibreOffice still")
artix("libreoffice-still-hr", "26.2.7-1", "5af1bae49fd08c3f14d39600637cac9c149202b4e81518a693da86d2a597dcce", arch = "any",
    needs = ["libreoffice-still"],
    description = "Croatian language pack for LibreOffice still")
artix("libreoffice-still-hsb", "26.2.7-1", "9042e0f834d518143a015d06d2b6d49bfe6e552275a6cb5317df31fecf08f3f4", arch = "any",
    needs = ["libreoffice-still"],
    description = "Sorbian: Upper Sorbian / Hornjoserbšćina language pack for LibreOffice still")
artix("libreoffice-still-hu", "26.2.7-1", "9d0a5f7bbe7bf1b9c8b54761ddf2c8fc7c6d12d327401b61cd8df378c35cdde5", arch = "any",
    needs = ["libreoffice-still"],
    description = "Hungarian language pack for LibreOffice still")
artix("libreoffice-still-id", "26.2.7-1", "6006cc20228d33eafd33b369c276ef6b6471c38e6efb550d2234b5ee9f5ef73e", arch = "any",
    needs = ["libreoffice-still"],
    description = "Indonesian language pack for LibreOffice still")
artix("libreoffice-still-is", "26.2.7-1", "240192d2b45032ac54a4391cf78e699f9e1e1597af1817f8c4e8336b47661604", arch = "any",
    needs = ["libreoffice-still"],
    description = "Icelandic language pack for LibreOffice still")
artix("libreoffice-still-it", "26.2.7-1", "c182d70af3e3651b55963f27528a650f3f128be13677c6e55c790dc46d5d3899", arch = "any",
    needs = ["libreoffice-still"],
    description = "Italian language pack for LibreOffice still")
artix("libreoffice-still-ja", "26.2.7-1", "835e4a3fd8b2aac964218728425c98fa3901b443b7533fcd77ada186feb589c7", arch = "any",
    needs = ["libreoffice-still"],
    description = "Japanese language pack for LibreOffice still")
artix("libreoffice-still-ka", "26.2.7-1", "29a164889bf8cd562ecb5dd16b5afa9d85e5e891489cdbcc0ec392a8e79e64bb", arch = "any",
    needs = ["libreoffice-still"],
    description = "Georgian language pack for LibreOffice still")
artix("libreoffice-still-kab", "26.2.7-1", "1991829e405a354cb92bb5ae32b20adb9e1586feb6df67728df0c9d2e8cf114e", arch = "any",
    needs = ["libreoffice-still"],
    description = "Kabyle / Kabylian / Taqbaylit / Taqbaylit / Tazwawt language pack for LibreOffice still")
artix("libreoffice-still-kk", "26.2.7-1", "e1ad2559656490308b4acd7cebff05c675e68c3b8a66aae06f782d1f90fe0cf5", arch = "any",
    needs = ["libreoffice-still"],
    description = "Kazakh language pack for LibreOffice still")
artix("libreoffice-still-km", "26.2.7-1", "326f9d743ed4b89cf76d3f04ca522853f5f61afd426377d29263fee9bf935e2a", arch = "any",
    needs = ["libreoffice-still"],
    description = "Khmer (Cambodia) language pack for LibreOffice still")
artix("libreoffice-still-kmr-latn", "26.2.7-1", "778851bcde07769c510ed3524cd03f91ce2ebcddfd9cf6c05102caf9299fc81f", arch = "any",
    needs = ["libreoffice-still"],
    description = "Kurdish language pack for LibreOffice still")
artix("libreoffice-still-kn", "26.2.7-1", "9ac1fb43a30e390bc75a385bfb84b2310f7574d4414c83566f74edfc8bca7320", arch = "any",
    needs = ["libreoffice-still"],
    description = "Kannada language pack for LibreOffice still")
artix("libreoffice-still-ko", "26.2.7-1", "e9d63cf642922d040bca598ffffcc453891cb5719561be531986c440d3e4dcd3", arch = "any",
    needs = ["libreoffice-still"],
    description = "Korean language pack for LibreOffice still")
artix("libreoffice-still-kok", "26.2.7-1", "b632f2d7af09c83022ddcb2bfad44420e1998a0c8ed8538496686fbbde9a6358", arch = "any",
    needs = ["libreoffice-still"],
    description = "Konkani language pack for LibreOffice still")
artix("libreoffice-still-ks", "26.2.7-1", "43a89be62f40723d0b48179b5653d401789a503591fcf95821404a6151b23f44", arch = "any",
    needs = ["libreoffice-still"],
    description = "Kashmiri language pack for LibreOffice still")
artix("libreoffice-still-lb", "26.2.7-1", "4bfdd0038b59b3939bddd2ba40f066656ff3be87c0fa6539530d170af9fe5406", arch = "any",
    needs = ["libreoffice-still"],
    description = "Luxembourgish language pack for LibreOffice still")
artix("libreoffice-still-lo", "26.2.7-1", "4917a3fadf670cf1bcb447375c09162841224325cb77e904c8259192ae92258e", arch = "any",
    needs = ["libreoffice-still"],
    description = "Lao language pack for LibreOffice still")
artix("libreoffice-still-lt", "26.2.7-1", "0dde3ec2cc083537666f90eaf438844d29dcd32946077b0bf368263504866d5d", arch = "any",
    needs = ["libreoffice-still"],
    description = "Lithuanian language pack for LibreOffice still")
artix("libreoffice-still-lv", "26.2.7-1", "b17f8237e876697893e7ed09ea2232d1ec8b9d93b6c1caa670ce7825f36aa79a", arch = "any",
    needs = ["libreoffice-still"],
    description = "Latvian language pack for LibreOffice still")
artix("libreoffice-still-mai", "26.2.7-1", "040062fcbf435ee37a24ec56d5393883ea49b33aa713b4d7eed8fb19adbba059", arch = "any",
    needs = ["libreoffice-still"],
    description = "Maithili language pack for LibreOffice still")
artix("libreoffice-still-mk", "26.2.7-1", "d49e6f8c0db2aca40cf132274f9fe6e6ca207b4e1704f99b1c06ce53af9c7698", arch = "any",
    needs = ["libreoffice-still"],
    description = "Macedonian language pack for LibreOffice still")
artix("libreoffice-still-ml", "26.2.7-1", "a29748473af92451b63e04322e11a46696f313bee9025b8abbfb025337046e8c", arch = "any",
    needs = ["libreoffice-still"],
    description = "Malayalam language pack for LibreOffice still")
artix("libreoffice-still-mn", "26.2.7-1", "3e1e322798449c170fe87443448d2ba816eb8f0a973d8a49165cae5c1bd800d9", arch = "any",
    needs = ["libreoffice-still"],
    description = "Mongolian language pack for LibreOffice still")
artix("libreoffice-still-mni", "26.2.7-1", "55d610a4dee28157b4ce694d18ee4c6a134eb0ae5fe23436e9b4b7e4fd889794", arch = "any",
    needs = ["libreoffice-still"],
    description = "Manipuri language pack for LibreOffice still")
artix("libreoffice-still-mr", "26.2.7-1", "e513404a1f4ad79e28657108d5df1b0768ff8eb504eb78b627b6df26f0487987", arch = "any",
    needs = ["libreoffice-still"],
    description = "Marathi language pack for LibreOffice still")
artix("libreoffice-still-my", "26.2.7-1", "9324552076dabb547ddd2f9ddb68ff18d321419eca8eb8959b399f9ca1ba9ee6", arch = "any",
    needs = ["libreoffice-still"],
    description = "Burmese language pack for LibreOffice still")
artix("libreoffice-still-nb", "26.2.7-1", "1d3208fcc71fe6757c546dc7abdab033566151a78b5ec48086f3fc725a46fc7c", arch = "any",
    needs = ["libreoffice-still"],
    description = "Norwegian Bokmal language pack for LibreOffice still")
artix("libreoffice-still-ne", "26.2.7-1", "a058a03aff410d3bf39cefd8db6420e6b95fae38a895069fa68ad47b45648883", arch = "any",
    needs = ["libreoffice-still"],
    description = "Nepali language pack for LibreOffice still")
artix("libreoffice-still-nl", "26.2.7-1", "749ae40c15bb472ec23367c9909f6c7eb64f39b8cf14f61ee65704dac5054c01", arch = "any",
    needs = ["libreoffice-still"],
    description = "Dutch language pack for LibreOffice still")
artix("libreoffice-still-nn", "26.2.7-1", "ca670d1c0808dd6f1ceef5c612560c56627cba89865ef8207e13d6080b027adf", arch = "any",
    needs = ["libreoffice-still"],
    description = "Norwegian Nynorsk language pack for LibreOffice still")
artix("libreoffice-still-nr", "26.2.7-1", "d2de8aa5e0c249e94dee0cb0f472336a0cdcdf00966a1f137ffb5d80736ebc1f", arch = "any",
    needs = ["libreoffice-still"],
    description = "Ndebele (South) language pack for LibreOffice still")
artix("libreoffice-still-nso", "26.2.7-1", "0cd075c5df614d5c5e16dab46610ec9205bc59c08083164a276fee4dbf136cb7", arch = "any",
    needs = ["libreoffice-still"],
    description = "Northern Sotho language pack for LibreOffice still")
artix("libreoffice-still-oc", "26.2.7-1", "09165065c55087ff72a6db6ad78f477e627c2a9f49d09ed24a5f4bccb87ac934", arch = "any",
    needs = ["libreoffice-still"],
    description = "Occitan language pack for LibreOffice still")
artix("libreoffice-still-om", "26.2.7-1", "fd96bc1534ee0abc54a0a45a5af04b01c2317a46f8424860a746baa7706eebc4", arch = "any",
    needs = ["libreoffice-still"],
    description = "Oromo language pack for LibreOffice still")
artix("libreoffice-still-or", "26.2.7-1", "027bcf4e7a47dfe11ccfba3c9f109fe500a2eee98ef8a70a9975607209416e97", arch = "any",
    needs = ["libreoffice-still"],
    description = "Oriya language pack for LibreOffice still")
artix("libreoffice-still-pa-in", "26.2.7-1", "11e379e598fc03bae8ce0966b1e24f255fa7468cb9bedd2803714bd26c034f62", arch = "any",
    needs = ["libreoffice-still"],
    description = "Punjabi (India) language pack for LibreOffice still")
artix("libreoffice-still-pl", "26.2.7-1", "6a6d79eb4780e400066ff407b83b52fcd11e42bd9a354ac640528be1fac874ee", arch = "any",
    needs = ["libreoffice-still"],
    description = "Polish language pack for LibreOffice still")
artix("libreoffice-still-pt", "26.2.7-1", "3cdf8276ca16d58937a274029cb40b7f9766782824a3a2975d0bda9ca694ea51", arch = "any",
    needs = ["libreoffice-still"],
    description = "Portuguese language pack for LibreOffice still")
artix("libreoffice-still-pt-br", "26.2.7-1", "450a14d95f790ac90edd4d7c6b53a8e8db7af9e0d14efd1b822f65f39d9fa54c", arch = "any",
    needs = ["libreoffice-still"],
    description = "Portuguese (Brasil) language pack for LibreOffice still")
artix("libreoffice-still-ro", "26.2.7-1", "a8a6c5145299ea66204bb3d8585034b30cc3af2da5b407aa01f453eb170d2142", arch = "any",
    needs = ["libreoffice-still"],
    description = "Romanian language pack for LibreOffice still")
artix("libreoffice-still-ru", "26.2.7-1", "49366e3387041efe1892221b5c9af7b2e20ce4fe44380d83415209a19155711e", arch = "any",
    needs = ["libreoffice-still"],
    description = "Russian language pack for LibreOffice still")
artix("libreoffice-still-rw", "26.2.7-1", "074696f754508dbb19dfa37e6b1b309bba0bca4f8425d9106d583e32751202be", arch = "any",
    needs = ["libreoffice-still"],
    description = "Kinyarwanda language pack for LibreOffice still")
artix("libreoffice-still-sa-in", "26.2.7-1", "38b9bd383a2760e4968f88ca0ecfd45810f4a6f6ae85161150faab8409f620a8", arch = "any",
    needs = ["libreoffice-still"],
    description = "Sanskrit (India) language pack for LibreOffice still")
artix("libreoffice-still-sat", "26.2.7-1", "97303f3541829c24bc86a8d297efc544fbcf224c61d7fbc3aab4530235a6421c", arch = "any",
    needs = ["libreoffice-still"],
    description = "Santali language pack for LibreOffice still")
artix("libreoffice-still-sd", "26.2.7-1", "a3e419d7baff3034265490a3ad5f9ec9e1904fa0608c8a5d4a68476fd8ef36cf", arch = "any",
    needs = ["libreoffice-still"],
    description = "Sindhi language pack for LibreOffice still")
artix("libreoffice-still-sdk", "26.2.7-5", "6a9e3226645327bfcd62fdf0bb1777e68cc5097e15f7af67147320c8ee35c786",
    needs = ["libreoffice-still", "bash", "make", "zip", "gcc", "libstdc++", "libgcc", "jdk-openjdk", "glibc"],
    description = "Software Development Kit for LibreOffice maintenance branch")
artix("libreoffice-still-si", "26.2.7-1", "aaa06ddb1114049612fc7ac77edcd7db7a6f4e36bc0b3c2dbb34c423f32c034d", arch = "any",
    needs = ["libreoffice-still"],
    description = "Singhalese language pack for LibreOffice still")
artix("libreoffice-still-sid", "26.2.7-1", "8a3167b322ba0949f3975fbe88f1c34cb44cae8fb947b835e4ce1af3e1a48c7f", arch = "any",
    needs = ["libreoffice-still"],
    description = "Sidama language pack for LibreOffice still")
artix("libreoffice-still-sk", "26.2.7-1", "05c837e369876cf4f53afb566a98f22742b08ce1e309cf7c8d2b4aa23e87be07", arch = "any",
    needs = ["libreoffice-still"],
    description = "Slovak language pack for LibreOffice still")
artix("libreoffice-still-sl", "26.2.7-1", "da67ef9497558e743eb7a6aa171ec781f3f6b2061b74f5f1fd6de7f8bd97a624", arch = "any",
    needs = ["libreoffice-still"],
    description = "Slovenian language pack for LibreOffice still")
artix("libreoffice-still-sq", "26.2.7-1", "557c441e4fd8b1b12a00701a30839ee18d0146a74198ccf1ff47e4a7eddd9829", arch = "any",
    needs = ["libreoffice-still"],
    description = "Albanian language pack for LibreOffice still")
artix("libreoffice-still-sr", "26.2.7-1", "632bae062c41c82c70ac44086c13dd24faf1542086591d178fc8c43cdb2e9b63", arch = "any",
    needs = ["libreoffice-still"],
    description = "Serbian language pack for LibreOffice still")
artix("libreoffice-still-sr-latn", "26.2.7-1", "01e59142e44ad7f8ef3dd0e68086336e89198d781f4008a660f23b968706dcc2", arch = "any",
    needs = ["libreoffice-still"],
    description = "Serbian (Latin) language pack for LibreOffice still")
artix("libreoffice-still-ss", "26.2.7-1", "afe75db7ef932bc8eaa5e647ced1a9a0f2af172990088190c63e376f78545a00", arch = "any",
    needs = ["libreoffice-still"],
    description = "Swati language pack for LibreOffice still")
artix("libreoffice-still-st", "26.2.7-1", "fedde2999e8af8a82f701f8cde8aa7e2e90df0fe6ff1d8e7bae9ea25dc22d2e7", arch = "any",
    needs = ["libreoffice-still"],
    description = "Southern Sotho language pack for LibreOffice still")
artix("libreoffice-still-sv", "26.2.7-1", "c084a919487505b7fe228c29189c0d8f567fac8d226ce26f9e7fdbe041cbc454", arch = "any",
    needs = ["libreoffice-still"],
    description = "Swedish language pack for LibreOffice still")
artix("libreoffice-still-sw-tz", "26.2.7-1", "e8c4d9b8b47855cb7d050048b0eea4aff918cd94d3bcf17a083c6fcd23c6bf59", arch = "any",
    needs = ["libreoffice-still"],
    description = "Swahili (Tanzania) language pack for LibreOffice still")
artix("libreoffice-still-szl", "26.2.7-1", "8c07c604d18d584e220702fd6f2cffa1cb826eb4a372a9e403616bdcbb17fb5a", arch = "any",
    needs = ["libreoffice-still"],
    description = "Silesian language pack for LibreOffice still")
artix("libreoffice-still-ta", "26.2.7-1", "5bfa75231a4667b3ef5a9a59dd61cdb94fe027eb8c094e4077c4f90db0e583cf", arch = "any",
    needs = ["libreoffice-still"],
    description = "Tamil language pack for LibreOffice still")
artix("libreoffice-still-te", "26.2.7-1", "cdad20e616f5151deb83fccc42204b818e085ff1b25c21a03f051ce186ecc2fa", arch = "any",
    needs = ["libreoffice-still"],
    description = "Telugu language pack for LibreOffice still")
artix("libreoffice-still-tg", "26.2.7-1", "422825535322c38a3e158ebb4e739af47fda118ae61edc6e27d149871ac82fcf", arch = "any",
    needs = ["libreoffice-still"],
    description = "Tajik language pack for LibreOffice still")
artix("libreoffice-still-th", "26.2.7-1", "5df32727f1b87fcd38ff85836d13fbf37062e244a5747647246d66e470c05c28", arch = "any",
    needs = ["libreoffice-still"],
    description = "Thai language pack for LibreOffice still")
artix("libreoffice-still-tn", "26.2.7-1", "9255875eb3cfd57f654242cf8b0cc66e99c0021810d06c3d2261af5664b7bb1d", arch = "any",
    needs = ["libreoffice-still"],
    description = "Tswana language pack for LibreOffice still")
artix("libreoffice-still-tr", "26.2.7-1", "20db2641636193a4630ece6ba6f2427bdf4cd18e12c4d91b149d1f0a09c62b82", arch = "any",
    needs = ["libreoffice-still"],
    description = "Turkish language pack for LibreOffice still")
artix("libreoffice-still-ts", "26.2.7-1", "2a7c9b823ce31beff7f4c405845ccccde62be52ca6e9678f77aa9a36d20f7569", arch = "any",
    needs = ["libreoffice-still"],
    description = "Tsonga language pack for LibreOffice still")
artix("libreoffice-still-tt", "26.2.7-1", "dcdba9fa34a548624b94bf1cc604ef8a2bf318c62391a032bd3f63e733427c02", arch = "any",
    needs = ["libreoffice-still"],
    description = "Tatar language pack for LibreOffice still")
artix("libreoffice-still-ug", "26.2.7-1", "9c16c95dc4283b3860a8d9aff77b2708bac85f7515c47d48c70907cac7725e1d", arch = "any",
    needs = ["libreoffice-still"],
    description = "Uighur language pack for LibreOffice still")
artix("libreoffice-still-uk", "26.2.7-1", "91249ef8f0188cf817c826ea61058a4003beec81052f5c26331a49980bc4e920", arch = "any",
    needs = ["libreoffice-still"],
    description = "Ukrainian language pack for LibreOffice still")
artix("libreoffice-still-uz", "26.2.7-1", "36c217e902c855778eae3c4e868c96d25d83c19c60930acc7e53b2518307523c", arch = "any",
    needs = ["libreoffice-still"],
    description = "Uzbek language pack for LibreOffice still")
artix("libreoffice-still-ve", "26.2.7-1", "dd5136edb845accb9d2aa96e0b069e273daa0b6ac8f09bb980a90d4823596afc", arch = "any",
    needs = ["libreoffice-still"],
    description = "Venda language pack for LibreOffice still")
artix("libreoffice-still-vec", "26.2.7-1", "bb8cf59f6e3a4d7b3af82fce22450e6116339160fdcbdcf6e599e4d05f203aae", arch = "any",
    needs = ["libreoffice-still"],
    description = "Venetian language pack for LibreOffice still")
artix("libreoffice-still-vi", "26.2.7-1", "782dde01cb3497fc0feb46d194f0cf3ef801938efda2f13bfcb7f18f7657c058", arch = "any",
    needs = ["libreoffice-still"],
    description = "Vietnamese language pack for LibreOffice still")
artix("libreoffice-still-xh", "26.2.7-1", "ffc2596a826be8183246b218313b051e9dfbad5497bd4e2595fa0ec4f3c0022a", arch = "any",
    needs = ["libreoffice-still"],
    description = "Xhosa language pack for LibreOffice still")
artix("libreoffice-still-zh-cn", "26.2.7-1", "1f4827ba1ed3a3f0cec8d5a501846d21ff747cde75b0301a6081c16935bd2ed2", arch = "any",
    needs = ["libreoffice-still"],
    description = "Chinese (simplified) language pack for LibreOffice still")
artix("libreoffice-still-zh-tw", "26.2.7-1", "2d608a294971ecce3076eeeb1409637881156a5d0a76d54e11fe4a132087349e", arch = "any",
    needs = ["libreoffice-still"],
    description = "Chinese (traditional) language pack for LibreOffice still")
artix("libreoffice-still-zu", "26.2.7-1", "2953443a0d84035575402d08f695782ea7424c96c7355b54ab29b19505242839", arch = "any",
    needs = ["libreoffice-still"],
    description = "Zulu language pack for LibreOffice still")
artix("libresidfp", "1.3.0-1", "0d52244dd8feb6c2b1ca9ee7a6b36753f44bfa053723b5825cba62970844d2f6",
    needs = ["glibc", "libgcc", "libstdc++"],
    description = "Cycle exact SID emulation")
artix("libretro-beetle-psx", "20261024.114641.gea14d6a877f8-1", "1163372bcc6a587ce45300456ad5ca065a36adb5f1f3a4fcd3f93d4ed86cc4b0",
    needs = ["libgcc", "libretro-core-info", "libstdc++", "zlib"],
    description = "Sony PlayStation core")
artix("libretro-beetle-psx-hw", "20261024.114641.gea14d6a877f8-1", "191587d18032340562e2e1f2ee66178e333348a9185b066b8b3d6b697050ab65",
    needs = ["libgcc", "libretro-core-info", "libstdc++", "zlib", "libglvnd"],
    description = "Sony PlayStation core")
artix("libretro-core-info", "1.22.2-1", "7cf43ca16a6e7a841674a6830158cc9fe62c4b854f1099c7334ae91ffba2602a", arch = "any",
    description = "Libretro core info files")
artix("libretro-dolphin", "20261023.115053.g3aac3f052f73-1", "d5a21303956de2917da9ab2874298f68c7046d3db550bbdcd04b5baa4d6c4925",
    needs = ["bluez-libs", "bzip2", "curl", "enet", "glibc", "glslang", "hidapi", "libglvnd", "libretro-core-info", "libspng", "libusb", "libx11", "libxi", "lz4", "lzo", "pugixml", "sfml", "xz", "xxhash", "zlib", "zlib-ng", "zstd"],
    description = "Nintendo GC/Wii core")
artix("libretro-gambatte", "20261023.110651.g7809bb68ee96-1", "d960306611fd01026a31b81d1b468f1115cecbff904ae7d04faf80e755a16d08",
    needs = ["glibc", "libretro-core-info", "libstdc++"],
    description = "Nintendo Game Boy/Game Boy Color core")
artix("libretro-mesen", "20241218.081837.ge1180957b319-1.1", "3ff86a09b2364ba05e8f95da1a1be3d90c7b897f152f2e1e67172d25518c44b2",
    needs = ["glibc", "libgcc", "libretro-core-info", "libstdc++"],
    description = "Nintendo Entertainment System core")
artix("libretro-mesen-s", "20241218.084431.g1768b4fc83fa-1", "bc04a416e80255e947437ca2f990974f0b61efcc40837108cd5be798cf3da2b7",
    needs = ["glibc", "libgcc", "libretro-core-info", "libstdc++"],
    description = "Super Nintendo Entertainment System core")
artix("libretro-mgba", "20260917.021300.g7a12d6d4b9ac-1", "7307c8faf6d6f8d9f7ce5250d0adf49ee1083eadcec16b8c6297875d6c696946",
    needs = ["glibc", "libretro-core-info"],
    description = "Nintendo Game Boy Advance core")
artix("libretro-mupen64plus-next", "1:20261022.205042.g15bada859065-1", "67407e34d0ab07b98d1713faf7895f970964108562f6f87a206dcff51def3ccb",
    needs = ["glibc", "libgcc", "libglvnd", "libpng", "libretro-core-info", "libstdc++", "minizip", "xxhash", "zlib"],
    description = "Nintendo 64 core")
artix("libretro-overlays", "20261015.024946.g84250057ec47-1", "412efea65303054f0e00afb8f5a69a2d17c0db101e6b6ec11f0a48c1e1a49672", arch = "any",
    needs = ["bash", "python", "python-pillow"],
    description = "Collection of overlays for libretro")
artix("libretro-parallel-n64", "20261023.101947.ga467ddaf904c-1", "b5374f941ddb87a02ff8173296f88f37b632457b4bfaef2cfa369e3f287cc70c",
    needs = ["glibc", "libgcc", "libglvnd", "libretro-core-info", "libstdc++"],
    description = "Nintendo 64 core")
artix("libretro-play", "20261022.144909.g505dac73149f-1", "c9695beb5abc0b3d17cea31383e4d10f6b5fdcf7e6d3a051f9a17c08d0a3771b",
    needs = ["bzip2", "glew", "glibc", "glu", "icu", "libglvnd", "libretro-core-info", "zlib"],
    description = "Sony PlayStation 2 core")
artix("libretro-ppsspp", "20261024.114650.g13ffe2873f06-1", "0ea5453d2a96ff5bccff30886bd3c8132cb5bf43a239f7cf52dbc5dccd199d88",
    needs = ["glibc", "libgcc", "libglvnd", "libretro-core-info", "libstdc++", "ppsspp-assets"],
    description = "Sony PlayStation Portable core")
artix("libretro-sameboy", "20260722.225329.gaa158a889a48-1", "bc5c05b942c6c537f547c922bc1e7903cc1c272fece822dd4362263d74ae4c76",
    needs = ["glibc", "libretro-core-info", "libglvnd"],
    description = "Nintendo Game Boy/Game Boy Color core")
artix("libretro-shaders-slang", "20260620.024025.g8ec4c82cf61a-1", "72f348053bdcd21b52a270bd2d61d5862aab6a5f0c99901f4e96ed312a3e5755", arch = "any",
    description = "Collection of shaders for libretro")
artix("libretro-snes9x", "1:20260919.102324.gfae2fea08f74-1", "2189ae4e516200007007d51d1318ee2ae833c78b26999417bb98da27c700dfe6",
    needs = ["glibc", "libretro-core-info", "libstdc++", "zlib"],
    description = "Super Nintendo Entertainment System core")
artix("librewolf", "162.0.0_1-1", "27f6e7688359774d4b91d73a55a56cce7999e2c60e9927f2abd966254a66cdc0",
    needs = ["alsa-lib", "at-spi2-core", "bash", "cairo", "dbus", "ffmpeg", "fontconfig", "freetype2", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "libgcc", "libpulse", "libstdc++", "libx11", "libxcb", "libxcomposite", "libxdamage", "libxext", "libxfixes", "libxrandr", "libxss", "libxt", "mailcap", "nspr", "nss", "pango", "gnu-free-fonts"],
    description = "Community-maintained fork of Firefox, focused on privacy, security and freedom")
artix("librsvg-noglycin", "2.62.3-1", "8aa6bae37e5232135de6f53445f18e8af725e5a92ab7ec9424be589774f9d877",
    needs = ["cairo", "dav1d", "fontconfig", "freetype2", "gdk-pixbuf2-noglycin", "glib2", "glibc", "harfbuzz", "libgcc", "libxml2", "pango"],
    description = "SVG rendering library, compatible with gdk-pixbuf2-noglycin")
artix("librsvg-noglycin-docs", "2.62.3-1", "29db1a9393690af3c941917bb981dcc33b6a1595c9eae691f9a788ede8924832",
    description = "SVG rendering library, compatible with gdk-pixbuf2-noglycin (documentation)")
artix("libscfg", "0.2.0-1.1", "65eba55f2957c4d8c9dda9ffc321e1118ead453e85c5ccee33012f09a4bd21fd",
    description = "A C library for scfg")
artix("libsfdo", "0.1.4-1", "f7ac4ccffc79d58d85bbb9e4b9b2e95b5b2806386e70e271e259a6e116ba26de",
    needs = ["glibc"],
    description = "collection of libraries which implement some of the freedesktop.org specifications")
artix("libsidplayfp", "3.2.0-1", "6a1d33303b66badccc9a82455428c001039fd6d966de1d2c14250c83a5ce4065",
    needs = ["glibc", "libgcc", "libstdc++", "libresidfp", "libexsid"],
    description = "Library to play Commodore 64 music")
artix("libsignal-protocol-c", "2.3.3-3", "798d8611025abfc371e325bc5458a1bf641fcfb092aad86193f32c54bbb4fc0a",
    needs = ["glibc"],
    description = "Signal Protocol C Library")
artix("libstaroffice", "0.0.8-1", "383dbef83738ab539a7744ec2bff6ed3587c9c4971fa6d3827a1fd708afb1167",
    needs = ["librevenge", "zlib", "glibc", "libstdc++", "libgcc"],
    description = "filter for old StarOffice documents(.sdc, .sdw, ...) based on librevenge")
artix("libstaroffice-doc", "0.0.8-1", "f79632e86a680d05ae0daea6a9b670b4bbfebfbc00aff4f6a44df162fd48cef4",
    description = "filter for old StarOffice documents(.sdc, .sdw, ...) based on librevenge - documentation")
artix("libstrophe", "1:0.14.0-2", "9ba3b5191fb3ff698b3cdc5d81fa01186099a1c5f8e08cbffa7958008da4c119",
    needs = ["glibc", "openssl", "expat", "zlib"],
    description = "Simple, lightweight C library for writing XMPP clients")
artix("libstrophe-doc", "1:0.14.0-2", "d2e95e27ad92715a579891dc0570ee5e1462a93a05c044bc701c76b88f380d9a",
    description = "Simple, lightweight C library for writing XMPP clients (documentation and samples)")
artix("libsysstat", "1.1.0-1", "e616161d6840123c4cdd1efc7f60223ed0a96299ad58e40527d57c83f54b4c2d",
    needs = ["qt6-base"],
    description = "Library to query system statistics (net, resource usage, ...)")
artix("libtg_owt", "1:r572.a9aea5d-1", "f68d7a9622c877bef876dbdeea9e04e5b7b5b9af2edd7345fd372eb8701caf6c",
    needs = ["libdrm", "libxdamage"],
    description = "WebRTC library")
artix("libtree", "3.1.1-1", "ea1d7c3e81c0ce2a757062e00db491ab22b348021a70b70178fdfc9c5dd7b50a",
    needs = ["gcc-libs"],
    description = "ldd as a tree")
artix("libunique", "1.1.6-8", "762f66826c73fdf97810cc3e04579139f564be50f53a071cc3dfb90c7836c48a",
    needs = ["gtk2"],
    description = "Library for writing single instance applications")
artix("libusbsio", "2.1.11-4", "66bbbfd41183771ea88b6f6a1dbb811317bd885dd2fc677f326eafdf1b7dca3a",
    needs = ["glibc", "libudev"],
    description = "Library for USB-HID communication over SPI, I2C or GPIO")
artix("libusrsctp", "0.9.5.0-5", "4f8038d6a7e8d905bafd43969c506f83ded82d18f16bebefb4ff96eb0bec78d0",
    needs = ["glibc"],
    description = "A portable SCTP userland stack")
artix("libutp", "r99.fda9f4b-2", "8d19d04b15e469e198047d0dcf2465ab397d745ae8392e35ebcdacd95e4244a0",
    description = "uTorrent Transport Protocol library")
artix("libva-nvidia-driver", "0.0.18-1", "f3c381417bd8cbf33d5dee57add7c62bbceb73a6497e227b38811be8bcb1320c",
    needs = ["glibc", "gst-plugins-bad-libs", "libglvnd"],
    description = "VA-API implementation that uses NVDEC as a backend")
artix("libvarlink", "24.0.1-1", "1fd160b9103731fc7f743f73a6226e2dc08818d247864cbf183ded25dd6046dd",
    needs = ["libgcc", "glibc"],
    description = "Varlink C library and command line tool")
artix("libvdpau-va-gl", "0.4.2-5", "cad59632800de501dd48fe4dba29d951ea7ae4830f20e6260932d5fe8e76e7ef",
    needs = ["glibc", "libgcc", "libglvnd", "libstdc++", "libva", "libx11"],
    description = "VDPAU driver with OpenGL/VAAPI backend")
artix("libwireplumber-4.0-compat", "0.4.16-1", "75ebe4df7165e60e99f35518a85d6f14fe14ffa650d335ddcdf37b7e2d513c2f",
    needs = ["gcc-libs", "glibc", "glib2", "libpipewire"],
    description = "Compatibility version 4.x of libwireplumber - client library")
artix("libwnck", "2.31.0-6", "db2c70b7f278b8380ab8e6716964735f3c01309cac05c1db41877b52ffe46923",
    needs = ["at-spi2-core", "cairo", "fontconfig", "freetype2", "gdk-pixbuf2", "glib2", "glibc", "gtk2", "harfbuzz", "libx11", "libxres", "pango", "startup-notification"],
    description = "Window Navigator Construction Kit")
artix("libxfce4ui", "4.20.2-1", "067ad130e66f0c0d0057fcb24413bc0584e9cf0d619c4122e8ecdf00cfcb1416",
    needs = ["libxfce4util", "gtk3", "xfconf", "libsm", "startup-notification", "libgtop", "libepoxy", "hicolor-icon-theme", "libgudev"],
    description = "Widgets library for the Xfce desktop environment")
artix("libxfce4util", "4.20.1-1", "3ce4779e49eca16fe7b07a423f0fd74e8a3632ad694919ca986caee322377c5a",
    needs = ["glib2"],
    description = "Basic utility non-GUI functions for Xfce")
artix("libxfce4windowing", "4.20.7-1", "e5d6901fa155d2b24978295c9a08c7ac4a8ecc27647c89bb3983943b9ed7b235",
    needs = ["gdk-pixbuf2", "glib2", "gtk3", "libwnck3", "libdisplay-info", "libx11", "wayland"],
    description = "Windowing concept abstraction library for X11 and Wayland")
artix("libxml2-legacy", "2.13.9-2", "96bc621bd78c34af8a46dd5ad2bd74db18ab17e164e723f9112e9fbd9109e342",
    needs = ["glibc", "icu", "xz", "zlib"],
    description = "XML C parser and toolkit (legacy version)")
artix("libxnvctrl-580xx", "580.196.07-1", "442e232273e36ef00a350851703b10ff2ff8e6e56520af02061717a17dcd076a",
    needs = ["libxext"],
    description = "NVIDIA NV-CONTROL X extension (580xx)")
artix("light", "1.2.2-5", "928180b5b9439294ad54d2f3d2b2b8b702306fa92ab9df4d579c271605e77e72",
    description = "A program to control backlights (and other hardware lights)")
artix("lightdm-gtk-greeter", "1:2.0.9-2", "86757731e86699117e1b00fae789a54f436dc8bb0de68778e10cc6e1f85cd68c",
    needs = ["gtk3", "lightdm"],
    description = "GTK+ greeter for LightDM")
artix("lightdm-gtk-greeter-settings", "1.2.3-5", "6efe54ad5d8ce9d91fe2cb0e38ce074fa67c4b8ea95137e5fa2576dac1544b5c", arch = "any",
    needs = ["bash", "gdk-pixbuf2", "glib2", "gtk-update-icon-cache", "gtk3", "hicolor-icon-theme", "lightdm-gtk-greeter", "pango", "python", "python-gobject"],
    description = "Settings editor for the LightDM GTK+ Greeter")
artix("lightdm-settings", "2.0.9-1", "749f8d1e66fe28d441bd070c383cb8e37a6fec805aa965436208d75876597d0f", arch = "any",
    needs = ["hicolor-icon-theme", "lightdm-slick-greeter", "polkit", "python-gobject", "python-setproctitle", "python-xapp"],
    description = "A configuration tool for the LightDM display manager")
artix("lightdm-slick-greeter", "2.2.14-1", "1fd48b88aa17019e598152317f2a6d4cb88dd0d1f914df4385ce1f012ed9f2f2",
    needs = ["cairo", "freetype2", "gtk3", "libcanberra", "libxext", "lightdm", "pixman", "python", "xorg-server", "xapp"],
    description = "A slick-looking LightDM greeter")
artix("limine", "12.12.0-1", "5f1442a34a2c7d447f5b5b6a2f4e7b443431a56ef1911a9ec1bb431c08369225",
    needs = ["glibc"],
    description = "Modern, secure, portable, multiprotocol bootloader and boot manager")
artix("limine-mkinitcpio-hook", "1.37.0-1.1", "b7616ad5b555bd98847d59fb4bb7de7e10912b34a91565d648a84de6a6b15c8b",
    needs = ["bash", "grep", "tar", "limine", "mkinitcpio", "efibootmgr"],
    description = "Install kernels for the Limine bootloader.")
artix("limine-snapper-sync", "1.31.0-1.1", "7379ed6b56b608cd2e580f1d62ea2894d74cda3e50a295a95cfe1b5b8387dfdd",
    needs = ["bash", "inotify-tools", "limine", "snapper", "btrfs-progs", "libnotify"],
    description = "Integrates Limine boot entries with Snapper snapshots.")
artix("limine-snapper-sync-dinit", "20260420-1", "c9c02f2122bbfadc07f9e07db2da8e7b68698325a46d27c7591e8c3a1df73e61", arch = "any",
    needs = ["limine-snapper-sync"],
    description = "dinit service scripts for limine-snapper-sync")
artix("limine-snapper-sync-openrc", "20260624-2", "c3494c4dd36e801b36889b8022ccc3ed4f7cfce641dfa0dd0e8e5f1cefc55804", arch = "any",
    needs = ["limine-snapper-sync"],
    description = "OpenRC limine-snapper-sync init script")
artix("linux-ck", "5.12.19-14", "f62edc36492bf3e6c223605c21e6caf772c58b1dc08c5d11de5e30e78a9984b5",
    needs = ["coreutils", "kmod", "dracut"],
    description = "The Linux-ck kernel and modules with the ck1 patchset featuring MuQSS CPU scheduler - last full CK version, pkgrel is gcc version",
    extra = "for k in usr/lib/modules/*/vmlinuz; do\n    [ -e \"$k\" ] || continue\n    v=${k#usr/lib/modules/}\n    install -Dm644 \"$k\" \"boot/vmlinuz-${v%/vmlinuz}\"\ndone")
artix("linux-ck-headers", "5.12.19-14", "e828c7ae05a4b00e5150f08b7bcfda0290dbd9620a3167572e26ac0e58271d58",
    needs = ["linux-ck"],
    description = "Headers and scripts for building modules for Linux-ck kernel")
artix("linux-firmware-bnx2x-xz", "20230625.ee91452d-4", "c44545e37c3a8043d8803b2562535a6d88a93371b25d796f6ee1fd58e935a8a6", arch = "any",
    needs = ["linux-firmware-whence-xz"],
    description = "Firmware files for Linux - bnx2x / Firmware for Broadcom NetXtreme II 10Gb ethernet adapters")
artix("linux-firmware-liquidio-xz", "20230625.ee91452d-4", "d48a3d5f95811d7da79756c54b75ccdb05ca3a972f118a55fb9267abc93b3994", arch = "any",
    needs = ["linux-firmware-whence-xz"],
    description = "Firmware files for Linux - liquidio / Firmware for Cavium LiquidIO server adapters")
artix("linux-firmware-marvell-xz", "20230625.ee91452d-4", "f0c5e5c74de6e42e709f99596189c5ca2b512102a6ac429e85d95d3feb120bbc", arch = "any",
    needs = ["linux-firmware-whence-xz"],
    description = "Firmware files for Linux - marvell / Firmware for Marvell devices")
artix("linux-firmware-mellanox-xz", "20230625.ee91452d-4", "2e9b010a881f13d325664916931aec5b815433026c8f4a5e210a6305da338af6", arch = "any",
    needs = ["linux-firmware-whence-xz"],
    description = "Firmware files for Linux - mellanox / Firmware for Mellanox Spectrum switches")
artix("linux-firmware-nfp-xz", "20230625.ee91452d-4", "1a7f007acc39b9f40008c7af4f58f0a3c65ae8f66ee11c809d3dc44ea7f96eaf", arch = "any",
    needs = ["linux-firmware-whence-xz"],
    description = "Firmware files for Linux - nfp / Firmware for Netronome Flow Processors")
artix("linux-firmware-qcom-xz", "20230625.ee91452d-4", "1bb0116a5595d88ec505ac856bb308f855980083f72ca80a9c41e87dba4ae027", arch = "any",
    needs = ["linux-firmware-whence-xz"],
    description = "Firmware files for Linux - qcom / Firmware for Qualcomm SoCs")
artix("linux-firmware-qlogic-xz", "20230625.ee91452d-4", "81277ba9d9ac58008f61ed765946b13fca4263f601a515d62652a59857588190", arch = "any",
    needs = ["linux-firmware-whence-xz"],
    description = "Firmware files for Linux - qlogic / Firmware for QLogic devices")
artix("linux-firmware-whence-xz", "20230625.ee91452d-4", "0177caedfc3103d000a77d16dafae2aec16803dfcb2e3c6457bc299bcf9d99a9", arch = "any",
    description = "Firmware files for Linux - contains the WHENCE license file which documents the vendor license details")
artix("linux-firmware-xz", "20230625.ee91452d-4", "eb7d0156bfaadf30a5665382ba9eede2796e0559540ebbb4cab33178049f85ab", arch = "any",
    needs = ["linux-firmware-whence-xz"],
    description = "Firmware files for Linux")
artix("linux-hardened", "7.3.7.hardened1-1", "dce7757be52a0acce1bded8e1519556f49f625dc96a4a36aab5544c60202050a",
    needs = ["coreutils", "dracut", "kmod"],
    description = "The Security-Hardened Linux kernel and modules",
    extra = "for k in usr/lib/modules/*/vmlinuz; do\n    [ -e \"$k\" ] || continue\n    v=${k#usr/lib/modules/}\n    install -Dm644 \"$k\" \"boot/vmlinuz-${v%/vmlinuz}\"\ndone")
artix("linux-hardened-docs", "7.3.7.hardened1-1", "13687c56efa0218d0c74194c75ec960a50f107ce6c2377503032934bb7057b19",
    description = "Documentation for the Security-Hardened Linux kernel")
artix("linux-hardened-headers", "7.3.7.hardened1-1", "5d23f8168b8580e776139b92857e837712b70a99301dda318c15c5f63f44cf52",
    needs = ["binutils", "glibc", "libelf", "libgcc", "openssl", "pahole", "xxhash", "zlib", "zstd"],
    description = "Headers and scripts for building modules for the Security-Hardened Linux kernel")
artix("linux-lts515", "5.15.226-1", "4d37626f093decc42b4fcdd0dd7ba3c88f2d3e67b7c8fe3a86b0979788f8668b",
    needs = ["coreutils", "kmod", "dracut"],
    description = "The LTS Linux 5.15.x kernel and modules",
    extra = "for k in usr/lib/modules/*/vmlinuz; do\n    [ -e \"$k\" ] || continue\n    v=${k#usr/lib/modules/}\n    install -Dm644 \"$k\" \"boot/vmlinuz-${v%/vmlinuz}\"\ndone")
artix("linux-lts515-docs", "5.15.226-1", "d58e1d0edc5e1234b13d226d3d6543d86380528823b3cbefe767a1647731b504",
    description = "Documentation for the LTS Linux 5.15.x kernel")
artix("linux-lts515-headers", "5.15.226-1", "27128ebb9a0d2a6734fbe1eb98fe067a18eed3c9e26c1740e1d07e594308f12e",
    needs = ["pahole"],
    description = "Headers and scripts for building modules for the LTS Linux 5.15.x kernel")
artix("linux-rt", "7.2.15.rt3.artix1-5", "25d5f9459ac721a3a0beda0add0af0ca05689d15bbe0aad1076a2dbe4eb92e50",
    needs = ["coreutils", "dracut", "kmod"],
    description = "The Linux RT kernel and modules",
    extra = "for k in usr/lib/modules/*/vmlinuz; do\n    [ -e \"$k\" ] || continue\n    v=${k#usr/lib/modules/}\n    install -Dm644 \"$k\" \"boot/vmlinuz-${v%/vmlinuz}\"\ndone")
artix("linux-rt-docs", "7.2.15.rt3.artix1-5", "2a80939d4d110a3faff57e8b525883330cfea1e50aac91c7c4d637de549c5a6f",
    description = "Documentation for the Linux RT kernel")
artix("linux-rt-headers", "7.2.15.rt3.artix1-5", "aa7fe6b162cf7376256a7ef991904d56928fc4dfc5df06b27887145c657cdd24",
    needs = ["binutils", "glibc", "libelf", "libgcc", "openssl", "pahole", "xxhash", "zlib", "zstd"],
    description = "Headers and scripts for building modules for the Linux RT kernel")
artix("linux-rt-lts", "6.18.67.rt10.artix1-1", "870cc796f66a9402b3db4f03e84ee7bde4c54c8a37812a60e0aff0f9cf5f4b9a",
    needs = ["coreutils", "dracut", "kmod"],
    description = "The Linux RT LTS kernel and modules")
artix("linux-rt-lts-docs", "6.18.67.rt10.artix1-1", "5f64e35058251e9c9b2ca0f57c2a4cc299fe0a3c662a73ceee3b2bccff6e28ec",
    description = "Documentation for the Linux RT LTS kernel")
artix("linux-rt-lts-headers", "6.18.67.rt10.artix1-1", "8c1b94c29df4440a8f43947376e70c5703e882fc7a764ecb954dc5b2df422916",
    needs = ["binutils", "glibc", "libelf", "libgcc", "openssl", "pahole", "xxhash", "zlib", "zstd"],
    description = "Headers and scripts for building modules for the Linux RT LTS kernel")
artix("linux-wifi-hotspot", "4.7.2-1", "019b3c0cc21c2d011176fe16ce17bfe0964f745c304dd9b0486b15dba86ee675",
    needs = ["gtk3", "hostapd", "iproute2", "iw", "procps-ng", "qrencode"],
    description = "Feature-rich wifi hotspot creator")
artix("linux-zen", "7.3.8.zen1-1", "2da5556fb0bbaa084de9c4a02b377c339dadf92c5e6a23d9ddaae7cf7264230c",
    needs = ["coreutils", "dracut", "kmod"],
    description = "The Linux ZEN kernel and modules",
    extra = "for k in usr/lib/modules/*/vmlinuz; do\n    [ -e \"$k\" ] || continue\n    v=${k#usr/lib/modules/}\n    install -Dm644 \"$k\" \"boot/vmlinuz-${v%/vmlinuz}\"\ndone")
artix("linux-zen-docs", "7.3.8.zen1-1", "083217f1cbf4bd901b3189c8b6a0ee06b77e356e271860db98d0cf9d20a05cf0",
    description = "Documentation for the Linux ZEN kernel")
artix("linux-zen-headers", "7.3.8.zen1-1", "b48571f9bb794a08789638c7699f497bc3a8711fb2381fe982879b43a251058f",
    needs = ["binutils", "glibc", "libelf", "libgcc", "openssl", "pahole", "xxhash", "zlib", "zstd"],
    description = "Headers and scripts for building modules for the Linux ZEN kernel")
artix("localepurge", "0.7.3.10-0", "da146f0e832603ffb089fc4abb65adc924e27509c0514cec08b28fa46ab20c81", arch = "any",
    description = "Script to remove disk space wasted for unneeded localizations.")
artix("logalize", "0.9.0-1", "37aec1abc3b118abf8199167cbf4cf664461dc1d0f49d0ff38999293e718fb16",
    needs = ["glibc"],
    description = "Fast and extensible log colorizer. Alternative to ccze.")
artix("logstalgia", "1.1.5-1.2", "1bf253e9100f3fa63ccbf3196dd248ed0f53237105e16882105a328023d1ac98",
    needs = ["libgcc", "libstdc++", "pcre2", "sdl2-compat", "sdl2_image", "ftgl", "glew", "glu", "glm", "boost", "boost-libs", "libpng", "libglvnd", "freetype2"],
    description = "a visualization tool that replays or streams web server access logs as a retro arcade game simulation")
artix("love", "11.5-3", "0e04132d77849e0be6aafa2deb4fb2922074d3828b0762732158d1effb8dbed4",
    needs = ["luajit", "freetype2", "mpg123", "openal", "libvorbis", "libmodplug", "sdl2-compat", "shared-mime-info", "hicolor-icon-theme", "desktop-file-utils", "libtheora"],
    description = "An open-source 2D game engine which uses the versatile Lua scripting language to create dynamic gaming experiences")
artix("lsp-plugins", "1.2.37-1", "a3159f5b1622d820ae34b6e5f767486b309201a63cd3ee70422f99575dca63c5",
    needs = ["lsp-plugins-clap", "lsp-plugins-gst", "lsp-plugins-ladspa", "lsp-plugins-lv2", "lsp-plugins-standalone", "lsp-plugins-vst", "lsp-plugins-vst3"],
    description = "Collection of open-source plugins")
artix("lsp-plugins-clap", "1.2.37-1", "efea6d991422253dd7c762159a2e208dcfed84df718c4981788ec30e65ac84c6",
    needs = ["cairo", "reaper", "fontconfig", "freetype2", "glibc", "libglvnd", "libsndfile", "libstdc++", "libx11", "libxrandr"],
    description = "Collection of open-source plugins - CLAP")
artix("lsp-plugins-docs", "1.2.37-1", "eeb2c40d10f241c3f1734fa3ef4404f31748fcd536dbd30114f53c8a61915cf8",
    description = "Collection of open-source plugins (documentation)")
artix("lsp-plugins-gst", "1.2.37-1", "37e7dede3e2b9cf111916d7b321712aed86c09b1f16cbdaa4612adf8fb12e913",
    needs = ["glib2", "glibc", "gstreamer", "gst-plugins-base-libs", "libsndfile", "libstdc++"],
    description = "Collection of open-source plugins - GStreamer")
artix("lsp-plugins-ladspa", "1.2.37-1", "0a5f6697940351c9606862fb74fa104ace2da0bacb54fb355041990269c3865d",
    needs = ["glibc", "ardour", "libsndfile", "libstdc++"],
    description = "Collection of open-source plugins - LADSPA")
artix("lsp-plugins-lv2", "1.2.37-1", "6fd3fc8ab3b41af7acde779a5d9f08a1523c076e1fe08591735ab31f0c182363",
    needs = ["cairo", "fontconfig", "freetype2", "glibc", "libglvnd", "libsndfile", "libstdc++", "libx11", "libxrandr", "ardour"],
    description = "Collection of open-source plugins - LV2")
artix("lsp-plugins-standalone", "1.2.37-1", "f41339eab43eb8f38b112bec51307c46feec2e639827939e9cd8bf942b3a09d7",
    needs = ["cairo", "fontconfig", "freetype2", "glibc", "hicolor-icon-theme", "libglvnd", "libsndfile", "libstdc++", "libx11", "libxrandr"],
    description = "Collection of open-source plugins - JACK standalone")
artix("lsp-plugins-vst", "1.2.37-1", "57aa9771e16f23017de721f45c8de7c5da75eff7cba64b3075e8ce4c0916f479",
    needs = ["cairo", "fontconfig", "freetype2", "glibc", "libglvnd", "libsndfile", "libstdc++", "libx11", "libxrandr", "ardour"],
    description = "Collection of open-source plugins - VST2")
artix("lsp-plugins-vst3", "1.2.37-1", "586829187f8b10110953160aea2883e812f45a2302af422e21a506bab2784243",
    needs = ["cairo", "fontconfig", "freetype2", "glibc", "libglvnd", "libsndfile", "libstdc++", "libx11", "libxrandr", "ardour"],
    description = "Collection of open-source plugins - VST3")
artix("lua-busted", "2.3.0-3.1", "eaa493e4727e69586acaa98170c8061cdeaf5c197f202a6c686668b518b66f6e", arch = "any",
    needs = ["lua", "lua-cliargs", "lua-dkjson", "lua-filesystem", "lua-luassert", "lua-mediator", "lua-penlight", "lua-say", "lua-system", "lua-term"],
    description = "Elegant Lua unit testing")
artix("lua-cassowary", "2.3.2-3.3", "beeae000c08fdf9d31ee01d43f4803a908f98e395f2e46c40b41361eba11a3bf", arch = "any",
    needs = ["lua", "lua-penlight"],
    description = "The cassowary constraint solver")
artix("lua-cliargs", "3.0.2-2.6", "a35225ff5f78e95301d3369a5fd3372b5352b21865f09e3fe368e799356029ed", arch = "any",
    needs = ["lua"],
    description = "A command-line argument parser")
artix("lua-dkjson", "2.11-1", "d9e9874edf0b596c3856db0297323ce321f5b8a938dee6a6a741cd1f6dd8c845", arch = "any",
    needs = ["lua"],
    description = "David Kolf’s Pure Lua JSON module with UTF-8 support and no external dependencies")
artix("lua-inifile", "1.1-2", "48eb1a99c32d42c9949624463b43f47e00b71e6615a43a3ea094b26b2c82e1fb", arch = "any",
    needs = ["lua"],
    description = "a simple, complete ini parser for lua")
artix("lua-luassert", "1.9.0-3", "8189855bc91c514f2d43827ec9e120fe801273fde3439bfc88d3710b53480d89", arch = "any",
    needs = ["lua", "lua-say"],
    description = "Assertion library for Lua for Lua 5.5")
artix("lua-lub", "1.1.0-7", "61eeaf3aa62b429acb286cc2325a49b23ee34d9cd6ddd974e540ca8e46e65b67", arch = "any",
    needs = ["lua", "lua-filesystem"],
    description = "Lubyk base module")
artix("lua-lut", "1.2.1-3.2", "3d8c018cbd84703dbf2782c8cfef8c76246de633b5a772a1c3d646d37d847c1c", arch = "any",
    needs = ["lua", "lua-filesystem", "lua-lub"],
    description = "Lubyk utility module")
artix("lua-mediator", "1.1.2-8.2", "494787765c2e029aea0f6b6165473287024a21b0004659a575afe02a2a79e0f1", arch = "any",
    needs = ["lua"],
    description = "Event handling through channels")
artix("lua-penlight", "1.15.0-3.5", "959b7bde4ea91e86acc1ddb33104ec326cb3f9c48361cbb64a85e5a7cb1e03e8", arch = "any",
    needs = ["lua-filesystem"],
    description = "Lua libraries focusing on input data handling for Lua 5.5")
artix("lua-say", "1.4.1-3.1", "69837c5672b9e8d0ee6b80dacc9393aa584922e39de1b337b409e6cd1a3c02c9", arch = "any",
    needs = ["lua"],
    description = "Lua string hashing library, useful for internationalization for Lua 5.5")
artix("lua-semver", "1.2.1-3.3", "c6506d3d462c7325e1f69ecd8c061420ac6044d913e1f6b6afc8d04c0e5d7119", arch = "any",
    needs = ["lua"],
    description = "an implementation of semantic versioning (semver.org 2.0.0) in pure Lua")
artix("lua-system", "0.7.1-1.2", "b0c90875cedfcbaf8e8f8b922c70b3ebfebe47703c5f3f3506d7c831905700ff",
    needs = ["lua"],
    description = "Platform independent system calls for Lua")
artix("lua-term", "0.8-2", "11575fec5ad51320a553505f70dcf431caeb3c090a7e202faf92219fbd0c82bb",
    needs = ["lua"],
    description = "Terminal functions for Lua")
artix("lua-yaml", "1.1.2-9.2", "021309457d89e9888883f12b16c2858414850fe2a6da8e042bce234e8e6d3acb",
    needs = ["lua", "lua-lub"],
    description = "LibYAML binding for Lua")
artix("lua51-busted", "2.3.0-3.1", "aac0522402c371ac9f60a6764ea09561bd2244b50fb1d3962c8ecbd48f33f7df", arch = "any",
    needs = ["lua51", "lua51-cliargs", "lua51-dkjson", "lua51-filesystem", "lua51-luassert", "lua51-mediator", "lua51-penlight", "lua51-say", "lua51-system", "lua51-term"],
    description = "Elegant Lua unit testing")
artix("lua51-cassowary", "2.3.2-3.3", "53998a8df1c05300d7e7a1cf6fd366d71c11f08fb6acf9fcc6048bd03958ddfb", arch = "any",
    needs = ["lua51", "lua51-penlight"],
    description = "The cassowary constraint solver")
artix("lua51-cliargs", "3.0.2-2.6", "d4d35e3af53db85f07c34641d9872b590d01f1b75ad71c957bb98030cbe59e3a", arch = "any",
    needs = ["lua51"],
    description = "A command-line argument parser")
artix("lua51-dkjson", "2.11-1", "fa71ea5368956e3b258299aa6a0890b65f89ef998b95a5d94b3da677c278b884", arch = "any",
    needs = ["lua51"],
    description = "David Kolf’s Pure Lua JSON module with UTF-8 support and no external dependencies")
artix("lua51-inifile", "1.1-2", "18192a356d4e7d671accf84eff8de2382a831c2a6fed578757a9957b50409667", arch = "any",
    needs = ["lua51"],
    description = "a simple, complete ini parser for lua")
artix("lua51-luassert", "1.9.0-3", "137c29392e9e5514a64d0b3a275a938566d7a327f949523a737458894b5765d2", arch = "any",
    needs = ["lua51", "lua51-say"],
    description = "Assertion library for Lua for Lua 5.1")
artix("lua51-lub", "1.1.0-7", "62f64a177e72dc2a00756922553ff6091870a18a4e768dd5e2d61aba7c751284", arch = "any",
    needs = ["lua51", "lua51-filesystem"],
    description = "Lubyk base module")
artix("lua51-lut", "1.2.1-3.2", "75e7d7af6a73220b8bfe26f3567370aaca5f0d2c49c66ed2db8c9d94b9f9c6c8", arch = "any",
    needs = ["lua51", "lua51-filesystem", "lua51-lub"],
    description = "Lubyk utility module")
artix("lua51-mediator", "1.1.2-8.2", "cd05fa7ee433eb476d28f80c826838995a0903bbb208b21f7333783e3a9cf83c", arch = "any",
    needs = ["lua51"],
    description = "Event handling through channels")
artix("lua51-penlight", "1.15.0-3.5", "356adef00ecd45d42bcf8f1a85faf9c67429de3901341779eedbd950f5c6b8e9", arch = "any",
    needs = ["lua51-filesystem"],
    description = "Lua libraries focusing on input data handling for Lua 5.1")
artix("lua51-say", "1.4.1-3.1", "049639cc06448af923d23272132d637a7e7e17df4f427658c19fed779f30eca9", arch = "any",
    needs = ["lua51"],
    description = "Lua string hashing library, useful for internationalization for Lua 5.1")
artix("lua51-semver", "1.2.1-3.3", "b1c1b30ea3c06848be7dffe529d920b4be8c34f4705ea6b468ef3ec0cb284cf2", arch = "any",
    needs = ["lua51"],
    description = "an implementation of semantic versioning (semver.org 2.0.0) in pure Lua")
artix("lua51-system", "0.7.1-1.2", "4a580e59aa21b18b5bfe1990172b0356e7b74b923a8c3362809e8909e2939d63",
    needs = ["lua51"],
    description = "Platform independent system calls for Lua")
artix("lua51-term", "0.8-2", "2bbd4cf5a3fac6f98d685a2d6e9eb40e76852eb0e874562505c79b03368154de",
    needs = ["lua51"],
    description = "Terminal functions for Lua")
artix("lua51-yaml", "1.1.2-9.2", "61f74b8b3e1c86f4ff1032d770365eea82a4b361d4bf13d56437317a76e5c1d8",
    needs = ["lua51", "lua51-lub"],
    description = "LibYAML binding for Lua")
artix("lua52-busted", "2.3.0-3.1", "f8155382c14a698e729a4060b139e2b8e97ec083f8aa040451233554b300734a", arch = "any",
    needs = ["lua52", "lua52-cliargs", "lua52-dkjson", "lua52-filesystem", "lua52-luassert", "lua52-mediator", "lua52-penlight", "lua52-say", "lua52-system", "lua52-term"],
    description = "Elegant Lua unit testing")
artix("lua52-cassowary", "2.3.2-3.3", "33363d8beca88470af879cb5ae5f04a70c0efac5c47a4a9a1192e1565f79055d", arch = "any",
    needs = ["lua52", "lua52-penlight"],
    description = "The cassowary constraint solver")
artix("lua52-cliargs", "3.0.2-2.6", "5e85c6237254ed29a2cf308308db12a91371e9ad55a9e34a4ca13a8e41f0edcf", arch = "any",
    needs = ["lua52"],
    description = "A command-line argument parser")
artix("lua52-dkjson", "2.11-1", "71eea3b396bec83103c9dba57351079971564ddc73c0fee9967fc065319bf714", arch = "any",
    needs = ["lua52"],
    description = "David Kolf’s Pure Lua JSON module with UTF-8 support and no external dependencies")
artix("lua52-inifile", "1.1-2", "3e2c4a300def2ba44d999784bfdb01bedd81f972d9be08fc9750fee3ef95baf4", arch = "any",
    needs = ["lua52"],
    description = "a simple, complete ini parser for lua")
artix("lua52-luassert", "1.9.0-3", "753ec5771f5a729eb4df1ae887ca9854152eead78f466ae86a52ff120ec12a0b", arch = "any",
    needs = ["lua52", "lua52-say"],
    description = "Assertion library for Lua for Lua 5.2")
artix("lua52-lub", "1.1.0-7", "07ad9e8d8c4f2ece3fd40eb009c232e5e32862995e46ec49cd54040d8fbf11d0", arch = "any",
    needs = ["lua52", "lua52-filesystem"],
    description = "Lubyk base module")
artix("lua52-lut", "1.2.1-3.2", "04274dac8e060a9ff5ccbd8df9667c561fef6b41bfd339fa952206b04664380b", arch = "any",
    needs = ["lua52", "lua52-filesystem", "lua52-lub"],
    description = "Lubyk utility module")
artix("lua52-mediator", "1.1.2-8.2", "f45833788bd6d69ae3f368da7b995accc026221adf2d942910867f3379fec8b5", arch = "any",
    needs = ["lua52"],
    description = "Event handling through channels")
artix("lua52-penlight", "1.15.0-3.5", "6ddd30384503af016a654f1e54fe7755c78af8b1e3c608a2877019c6e964e0e4", arch = "any",
    needs = ["lua52-filesystem"],
    description = "Lua libraries focusing on input data handling for Lua 5.2")
artix("lua52-say", "1.4.1-3.1", "67859017970faad2482fc5ca4815b1fb3d6ef8ba27f32aa311c2aec2b0337df4", arch = "any",
    needs = ["lua52"],
    description = "Lua string hashing library, useful for internationalization for Lua 5.2")
artix("lua52-semver", "1.2.1-3.3", "d739910f82dc3d573767c42a85032154be4a6217eba06c08a68c026815ea1f57", arch = "any",
    needs = ["lua52"],
    description = "an implementation of semantic versioning (semver.org 2.0.0) in pure Lua")
artix("lua52-system", "0.7.1-1.2", "c28839dca547bb26094a0483d732902ca3164ae378d5dbb90e008e46d44d6297",
    needs = ["lua52"],
    description = "Platform independent system calls for Lua")
artix("lua52-term", "0.8-2", "bef0acf2d2f5d952a67592e5572840a7d7e0b0e1dcd1f2c7386355768b009d61",
    needs = ["lua52"],
    description = "Terminal functions for Lua")
artix("lua52-yaml", "1.1.2-9.2", "9580d41b8fe60a80a09a18a9f7d6334841e9e818a4f88e0bb8c101f9e1910377",
    needs = ["lua52", "lua52-lub"],
    description = "LibYAML binding for Lua")
artix("lua53-busted", "2.3.0-3.1", "a4e4da2d34faa7c1202e71ea22fa5c63a0d5d38917bc8dc4745a120b64a46d8c", arch = "any",
    needs = ["lua53", "lua53-cliargs", "lua53-dkjson", "lua53-filesystem", "lua53-luassert", "lua53-mediator", "lua53-penlight", "lua53-say", "lua53-system", "lua53-term"],
    description = "Elegant Lua unit testing")
artix("lua53-cassowary", "2.3.2-3.3", "a651a9d78374979da3ecee9cef915682c87f9925ae8473ef4cd7cf03a730e10a", arch = "any",
    needs = ["lua53", "lua53-penlight"],
    description = "The cassowary constraint solver")
artix("lua53-cliargs", "3.0.2-2.6", "2fd402272000c0cd1d5896f5cdb7388c42399c982557960baada4da10e60c006", arch = "any",
    needs = ["lua53"],
    description = "A command-line argument parser")
artix("lua53-dkjson", "2.11-1", "8df18b5dcf1522b14382257dd20b1e07bfa65c2d0b571c846018d2c70231ad81", arch = "any",
    needs = ["lua53"],
    description = "David Kolf’s Pure Lua JSON module with UTF-8 support and no external dependencies")
artix("lua53-inifile", "1.1-2", "1422833f8853e2be05f70101fc68a232fc0d0b1511aa40c05916d9a0628ef83e", arch = "any",
    needs = ["lua53"],
    description = "a simple, complete ini parser for lua")
artix("lua53-luassert", "1.9.0-3", "09596483144d7f67645b3e5eaeeb70f4c21266b045c551af29871bae4064966c", arch = "any",
    needs = ["lua53", "lua53-say"],
    description = "Assertion library for Lua for Lua 5.3")
artix("lua53-lub", "1.1.0-7", "8fe276300e08cb2a7865d5bfb51ccb7ce5cef7fb0f073e098273cef83bfffc23", arch = "any",
    needs = ["lua53", "lua53-filesystem"],
    description = "Lubyk base module")
artix("lua53-lut", "1.2.1-3.2", "9fef7fa1d7d5a2ba3bfaa407d3e5da0bd85d43df486e4a0089afa09c846983d7", arch = "any",
    needs = ["lua53", "lua53-filesystem", "lua53-lub"],
    description = "Lubyk utility module")
artix("lua53-mediator", "1.1.2-8.2", "345ab69ffa03efcf9d6ee364a6c4c218a784ae837b9c068c60214fa3f197b73a", arch = "any",
    needs = ["lua53"],
    description = "Event handling through channels")
artix("lua53-penlight", "1.15.0-3.5", "b85972548a635ea1f1bd38ed99e94736bbaa72a16bf741b71dc13c54f54b8b71", arch = "any",
    needs = ["lua53-filesystem"],
    description = "Lua libraries focusing on input data handling for Lua 5.3")
artix("lua53-say", "1.4.1-3.1", "626ab2ad5cae6dcdd27f78ab6dc8cbdfe26bf195609eb720e1f45baf2659cfb8", arch = "any",
    needs = ["lua53"],
    description = "Lua string hashing library, useful for internationalization for Lua 5.3")
artix("lua53-semver", "1.2.1-3.3", "99aa791c8713e48ed8fd16bacc5a609dba86aadccea6a159dc936662a8491eaa", arch = "any",
    needs = ["lua53"],
    description = "an implementation of semantic versioning (semver.org 2.0.0) in pure Lua")
artix("lua53-system", "0.7.1-1.2", "c99caf7822fbb1b7d81a72432ef2195fe4800a6416e7a0fb348060ad3e43d8c8",
    needs = ["lua53"],
    description = "Platform independent system calls for Lua")
artix("lua53-term", "0.8-2", "4c4ed315eae00a996d5c9e0103d4dd700363cd977dc6efdc5b670e2078342c70",
    needs = ["lua53"],
    description = "Terminal functions for Lua")
artix("lua53-yaml", "1.1.2-9.2", "80588cf1350085f982b60f90118032d0e163c094dcd3cbf5d1face15f28e06f8",
    needs = ["lua53", "lua53-lub"],
    description = "LibYAML binding for Lua")
artix("lua54-busted", "2.3.0-3.1", "ee4ea199ed4b3e19fc8f37ac8ecd22c2cd3f6246c936290ffda6798012af77de", arch = "any",
    needs = ["lua54", "lua54-cliargs", "lua54-dkjson", "lua54-filesystem", "lua54-luassert", "lua54-mediator", "lua54-penlight", "lua54-say", "lua54-system", "lua54-term"],
    description = "Elegant Lua unit testing")
artix("lua54-cassowary", "2.3.2-3.3", "8580527a3f8433d441b153797c62719f5b8dfa967cd33c69db205aaebfc283e5", arch = "any",
    needs = ["lua54", "lua54-penlight"],
    description = "The cassowary constraint solver")
artix("lua54-cliargs", "3.0.2-2.6", "8c395e30b6e04bf16495a7f8952ea99be87c25f19dd878d5fe3b08109c5e47d1", arch = "any",
    needs = ["lua54"],
    description = "A command-line argument parser")
artix("lua54-dkjson", "2.11-1", "44a7db5a1788641e0ba6e38ba0862c9ce21f145d88455e4bac5fb3ed8661b94f", arch = "any",
    needs = ["lua54"],
    description = "David Kolf’s Pure Lua JSON module with UTF-8 support and no external dependencies")
artix("lua54-inifile", "1.1-2", "0ef3c428d0e5a5d7dea562d0f90758f6cd46dc88c6c9373e25afc3cce87b5645", arch = "any",
    needs = ["lua54"],
    description = "a simple, complete ini parser for lua")
artix("lua54-luassert", "1.9.0-3", "4ec2f50637cb8c9036a97743d36b31278cfb6a57657935f84535e3475fe99167", arch = "any",
    needs = ["lua54", "lua54-say"],
    description = "Assertion library for Lua for Lua 5.4")
artix("lua54-lub", "1.1.0-7", "8df0d7ce19f839c5ea3247526648f5a4d3f1aefcf9a5d1e059c6e679879f98da", arch = "any",
    needs = ["lua54", "lua54-filesystem"],
    description = "Lubyk base module")
artix("lua54-lut", "1.2.1-3.2", "321752fa3e9ced401a52bf0c69e496507b2ce916d0ed97cc1f930c5d2473a63a", arch = "any",
    needs = ["lua54", "lua54-filesystem", "lua54-lub"],
    description = "Lubyk utility module")
artix("lua54-mediator", "1.1.2-8.2", "4a0a173d27eabc30b89977091295e311298e0f1584e423e28c5e266ec48a5374", arch = "any",
    needs = ["lua54"],
    description = "Event handling through channels")
artix("lua54-penlight", "1.15.0-3.5", "68bb6af11a7e6d99cef5e2a450b54c4f5e49470c04a78a5217ed8597835a1262", arch = "any",
    needs = ["lua54-filesystem"],
    description = "Lua libraries focusing on input data handling for Lua 5.4")
artix("lua54-say", "1.4.1-3.1", "1093c811a06a0f84af1a3ed11c2b2cbc20d3e742372f287af8e975ad3a68b1f2", arch = "any",
    needs = ["lua54"],
    description = "Lua string hashing library, useful for internationalization for Lua 5.4")
artix("lua54-semver", "1.2.1-3.3", "41176788388e54b30e3c4aeec17243a5a780c313005384fd5b847bce3e571b35", arch = "any",
    needs = ["lua54"],
    description = "an implementation of semantic versioning (semver.org 2.0.0) in pure Lua")
artix("lua54-system", "0.7.1-1.2", "43a6239c56c4e5461b5ed4c6ef6720c17c15fafbbd758f7ed588dc1195e80ed0",
    needs = ["lua54"],
    description = "Platform independent system calls for Lua")
artix("lua54-term", "0.8-2", "39de67476971a6af5cae26ccf860d5a88ec010b47bdbd95e0cc52d2fa0b27682",
    needs = ["lua54"],
    description = "Terminal functions for Lua")
artix("lua54-yaml", "1.1.2-9.2", "0d8e0290b10556305a1163395dfd00bfd78c68b263497e70bb30b1edd6ea796b",
    needs = ["lua54", "lua54-lub"],
    description = "LibYAML binding for Lua")
artix("lutris", "0.5.23-2", "0ae93174dc05cc107eaefdeeea511cb98e502c4d31554a7f0588f027321e749d", arch = "any",
    needs = ["cabextract", "curl", "gdk-pixbuf2", "glib2", "gobject-introspection-runtime", "gtk3", "hicolor-icon-theme", "mesa-utils", "7zip", "pango", "psmisc", "python", "python-cairo", "python-certifi", "python-dbus", "python-distro", "python-evdev", "python-gobject", "python-lxml", "python-moddb", "python-pillow", "python-requests", "python-urllib3", "python-yaml", "unzip", "webkit2gtk-4.1", "xdg-desktop-portal-wlr", "xorg-xrandr"],
    description = "Open Gaming Platform")
artix("lv2lint", "0.16.2-3", "4da231dc520fbf917c04886f443f1ace5fe64fa593c4be5540b18c42f297707f",
    needs = ["glibc", "libelf", "curl", "lilv"],
    description = "Check whether a given LV2 plugin is up to the specification")
artix("lxappearance", "0.6.4-3", "d3ec819fc0b85afc1dcdcbe6df07b358e62761dc58fc93c1279a378dc59dd8ef",
    needs = ["gdk-pixbuf2", "glib2", "glibc", "gtk3", "libx11"],
    description = "Feature-rich GTK theme switcher of the LXDE Desktop")
artix("lxappearance-gtk2", "0.6.4-3", "541ba712070162c5c019864b4e1a921984d18c5a65df96cd084bc25061aa47c4",
    needs = ["gtk2"],
    description = "Feature-rich GTK+ theme switcher of the LXDE Desktop, GTK2 version")
artix("lxappearance-obconf", "0.2.4-3", "1be482da6bdd536aa5e3773a1cdd62420b4dba495e850a3d5e0d74b30f98bcbc",
    needs = ["cairo", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "libx11", "libxml2", "lxappearance", "openbox"],
    description = "Plugin for LXAppearance to configure Openbox")
artix("lxappearance-obconf-gtk2", "0.2.4-3", "756d306f85fe646b816d0697fbb7bd453bad8c879e63b8b88683c7d953bdd963",
    needs = ["cairo", "gdk-pixbuf2", "glib2", "glibc", "gtk2", "libx11", "libxml2", "lxappearance", "openbox"],
    description = "Plugin for LXAppearance to configure Openbox")
artix("lxcfs-openrc", "20200525-1", "47fd3d7479587ce91a99632b259b90cfdf17bac970e883d0e5f3a3a65bf3932b", arch = "any",
    needs = ["lxcfs"],
    description = "lxcfs OpenRC init")
artix("lxde-common", "0.99.4-1", "07752342d311ceb43bb3cfe698684cadf18b13d448821b72b9be44a2ac821864", arch = "any",
    needs = ["bash"],
    description = "Common files of the LXDE Desktop")
artix("lxde-icon-theme", "0.5.2-2", "5661ba2f15e0dd1c23d1529d16e843bf511321abdd1233e0007f1f6ff0551e86", arch = "any",
    description = "LXDE default icon theme based on nuoveXT2")
artix("lxdm", "0.5.3-10", "3652c604871f95f70a4eb542089cb6e679286ea49040cc25761d9c6912efc340",
    needs = ["bash", "cairo", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "libx11", "libxcb", "pam", "pango", "xorg-server"],
    description = "Lightweight X11 Display Manager")
artix("lxdm-dinit", "20211102-5", "6b7dece57c79fd3275c48c247e07aeaec295549b84072e824f28b16cb24262fd", arch = "any",
    needs = ["lxdm"],
    description = "dinit service scripts for lxdm")
artix("lxdm-gtk2", "0.5.3-9", "befa5d02ad2e840f67106b624595d1bd1205fd926cac8cdef410dffabc0294ce",
    needs = ["gtk2", "lightdm-slick-greeter"],
    description = "Lightweight X11 Display Manager")
artix("lxdm-openrc", "20251102-1", "d80f62e6d340a74692d4c6fafc2a459f2ae7732fa647ec155e014f3d8a63b349", arch = "any",
    needs = ["lxdm"],
    description = "OpenRC lxdm init script")
artix("lxdm-runit", "20180314-7", "35adab9fe46bdb4f5e5e0bbcb6501917110967bf111bb04b424f493a5b994864", arch = "any",
    needs = ["lxdm"],
    description = "Runit service script for lxdm")
artix("lxdm-s6", "20261202-1", "025f482d810b1c8251bc365726d775987c8ead79f3c7d444486d4f781a0c90e6", arch = "any",
    needs = ["lxdm", "s6-base"],
    description = "s6-rc service scripts for lxdm")
artix("lxhotkey", "0.1.2-3", "ee46bf47fa7783c022a88b70f4a951f35e97e5d7f4a4f796197d87ead1d58f80",
    needs = ["glib2", "glibc", "gtk3", "libfm", "libfm-extra", "libunistring", "libx11"],
    description = "Keyboard shortcuts configurator (part of LXDE)")
artix("lxhotkey-gtk2", "0.1.1-2.1", "bff16353e9994d62885a39454a81e15e83e230ab5f1f33da62513108610c0445",
    needs = ["gtk2", "libfm"],
    description = "Keyboard shortcuts configurator (part of LXDE), GTK2 version")
artix("lximage-qt", "2.5.0-1", "7aee60955d5dc7361c17e7ad650935255592ba350eed4a903804f58b904e71e8",
    needs = ["hicolor-icon-theme", "libfm-qt", "qt6-svg", "libexif", "libxfixes"],
    description = "The LXQt image viewer and screenshot tool")
artix("lxinput", "0.3.6-3", "8353b50c98ffbcb44f2c8e367a27eab49c26e24c83ad1c2b28480c3283f9a81a",
    needs = ["glib2", "glibc", "gtk3", "libx11", "xorg-xmodmap", "xorg-xset"],
    description = "Small program to configure keyboard and mouse for LXDE")
artix("lxinput-gtk2", "0.3.6-2", "3ca8ae994e8ffc8baf38dbc37a574f7accad1e9506f4f89577ec8ded3b0c593f",
    needs = ["gtk2"],
    description = "Small program to configure keyboard and mouse for LXDE, GTK2 version")
artix("lxlauncher", "0.2.8-3", "5db2616655fb3f96848d382ba26037ac188887e2562f7835edac7a7a59e7a126",
    needs = ["cairo", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "libx11", "lxmenu-data", "menu-cache", "startup-notification"],
    description = "Clone of the Asus launcher for EeePC")
artix("lxlauncher-gtk2", "0.2.8-2.1", "4ecde6822ecf14bea58eeee9b936351cd137388ec39a7a435c17d9d785badaa6",
    needs = ["cairo", "gdk-pixbuf2", "glib2", "gtk2", "libx11", "lxmenu-data", "menu-cache", "startup-notification"],
    description = "Open source clone of the Asus launcher for EeePC, GTK2 version")
artix("lxmenu-data", "0.1.7-1", "f6e199afc99b18861e97e66bdfa6153f2ca6662c93a7e829808133f24c18f878", arch = "any",
    description = "Freedesktop.org desktop menus for LXDE")
artix("lxmusic", "0.4.8-3", "69f4e0a1ddf0a22f95873720168537b6b74335463a4371fa41bc362dc6c3bb93",
    needs = ["gdk-pixbuf2", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "libnotify", "xmms2"],
    description = "Lightweight music player (XMMS2 client)")
artix("lxmusic-gtk2", "0.4.8-1.1", "be5a187f98aab8f8cc89d91ecd82df6d801e1188c0d1cc2325d911b89840ac8f",
    needs = ["gdk-pixbuf2", "glib2", "glibc", "gtk2", "hicolor-icon-theme", "libnotify", "xmms2"],
    description = "Lightweight music player (XMMS2 client), GTK2 version")
artix("lxpanel", "0.11.1-4", "920091b6904146ea037d7bbdd69f0dd5ef9936d3a3da85690be31f0745aced36",
    needs = ["alsa-lib", "cairo", "curl", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "libfm", "libfm-gtk3", "libkeybinder3", "libwnck3", "libx11", "libxml2", "lxmenu-data", "menu-cache", "pango"],
    description = "Lightweight X11 desktop panel for LXDE")
artix("lxpanel-gtk2", "0.11.1-3.1", "42d2b3251d14336908dbcdbbbdbb3fd25646af380f51d6538e673d031ea33a81",
    needs = ["alsa-lib", "curl", "menu-cache", "lxmenu-data", "libwnck", "libfm-gtk2", "libkeybinder2"],
    description = "Lightweight X11 desktop panel for LXDE, GTK2 version")
artix("lxqt-about", "2.5.0-1", "775646b8b603e3deb6cb2502a5687847dc7901500c553c8a7fc15eb12e4b6379",
    needs = ["liblxqt", "libqtxdg"],
    description = "LXQt about dialog.")
artix("lxqt-admin", "2.5.0-1", "f8f3bd4e031031dc4d14c1cbec397f508271ec6311fb0be4286f39ce0ac27388",
    needs = ["qt6-base", "liblxqt", "polkit-qt6"],
    description = "LXQt system administration tool.")
artix("lxqt-archiver", "1.5.0-1", "9a3b6d7170833055fe9a2a49100d2cb6f6fa62b1d704058ccd05bf85d53798d7",
    needs = ["libfm-qt", "qt6-base", "glib2", "json-glib"],
    description = "A simple & lightweight desktop-agnostic Qt file archiver")
artix("lxqt-build-tools", "2.5.0-1", "9de74a12fa8560ee6a32bea7149e332aac0b114eb05f5d0c1ef1d0f45d154b2a", arch = "any",
    needs = ["cmake", "qt6-tools", "git", "perl"],
    description = "Various packaging tools and scripts for LXQt applications")
artix("lxqt-config", "2.5.1-1", "2da2262f2f9020dcf54586db186b2c80ce59951bb13dd803b91db87b3444deea",
    needs = ["glibc", "libstdc++", "qt6-base", "qt6-svg", "libkscreen", "libqtxdg", "liblxqt", "lxqt-themes", "lxqt-menu-data", "libx11", "libxcb", "libxcursor", "libxfixes", "libxi", "xf86-input-libinput", "libudev", "zlib"],
    description = "LXQt system configuration.")
artix("lxqt-globalkeys", "2.5.0-1", "e349fa65e28824b3929172e2900d41e0dff3c4bb506f47a2a3ae7fe2e145f200",
    needs = ["liblxqt"],
    description = "LXQt daemon and library for global keyboard shortcuts registration.")
artix("lxqt-menu-data", "2.5.0-1", "a8f1539f845cf7e3932aeea4d53cf482f5a6cb65d19175c6e42ab141f0068d57", arch = "any",
    description = "LXQt menu files")
artix("lxqt-notificationd", "2.5.0-1", "0fd6e41b02419d14988f13b55db536799e30c3a61f28841bcda2e9e479ae779b",
    needs = ["qt6-base", "liblxqt", "kwindowsystem", "libqtxdg", "layer-shell-qt"],
    description = "LXQt notification daemon and library.")
artix("lxqt-openssh-askpass", "2.5.0-1", "7ff3fcb12ef0223489294ac37b01dab391ac6a31d2ce8362cf08871309b83331",
    needs = ["liblxqt"],
    description = "LXQt openssh password prompt")
artix("lxqt-panel", "2.5.1-1", "a197e9a4eacae4597d958f3e390d5d0b86c4fbf259f96adbcf90d819d49b0501",
    needs = ["libdbusmenu-lxqt", "lxqt-menu-data", "lxqt-themes", "libxtst", "lxqt-globalkeys", "solid", "libxcb", "libqtxdg", "layer-shell-qt"],
    description = "The LXQt desktop panel")
artix("lxqt-policykit", "2.5.0-1", "65dd251e0ddbc5e742ef22981e61b266b0980b243284eddd1d0a00583a37f936",
    needs = ["liblxqt", "polkit-qt6"],
    description = "The LXQt policykit authentication agent")
artix("lxqt-powermanagement", "2.5.0-1", "52aa0b72a57927787d185b43040341c8960bbad1f4e30a7dc6cf401d759e4c55",
    needs = ["qt6-svg", "upower", "kidletime", "solid", "hicolor-icon-theme", "lxqt-globalkeys"],
    description = "LXQt power management daemon")
artix("lxqt-qtplugin", "2.5.0-2", "43e40ac7d7a751cb07c0f8b61c81ffa755431fc2f05d7d8d5737ed086a4f55a9",
    needs = ["libdbusmenu-lxqt", "libqtxdg", "libfm-qt"],
    description = "LXQt platform integration for Qt")
artix("lxqt-runner", "2.5.0-1", "9613ba61bcd1390def2ef57019e8c29d34a0bae3c9069bb408d902babac407de",
    needs = ["lxqt-globalkeys", "muparser", "libqtxdg", "layer-shell-qt"],
    description = "The LXQt application launcher")
artix("lxqt-session", "2.5.0-1", "beadfba52b88c375554e141a6690e309411bea102b19d24182a56a24c226ac06",
    needs = ["liblxqt", "qtxdg-tools", "xdg-user-dirs", "libx11", "udev", "kwindowsystem", "libqtxdg", "procps-ng", "layer-shell-qt", "gnu-free-fonts", "breeze-icons"],
    description = "The LXQt session manager")
artix("lxqt-sudo", "2.5.0-1", "5130900e47e6ece9cdd57960b5165a3db7de3d739c00eedd8127227670655b6d",
    needs = ["liblxqt"],
    description = "LXQt privilege program (lxsu).")
artix("lxqt-themes", "2.5.0-1", "79cbcf709646c43f0d522719d895b825fdaef267a7390d973b68d768aa2373d4", arch = "any",
    needs = ["hicolor-icon-theme"],
    description = "LXQt themes, graphics and icons.")
artix("lxqt-wayland-session", "0.5.0-1", "2438f59c541bb3a54c202f888faaa3aa4d9b44980fcaecc3ee7c9d50fd71b71c", arch = "any",
    needs = ["bash", "lxqt-session", "qtxdg-tools", "layer-shell-qt"],
    description = "Files needed for the LXQt Wayland Session")
artix("lxrandr", "0.3.3-3", "f417845e0e2fcd3f30b5bee636eaef32302d62a95357d7dd455b7a23ec0f6636",
    needs = ["glib2", "glibc", "gtk3", "xorg-xrandr"],
    description = "Monitor configuration tool (part of LXDE)")
artix("lxrandr-gtk2", "0.3.3-1", "72ef5c1059d77c0bc93c2637eb8342733310ce96a226f2d71f01df5e47b34250",
    needs = ["glib2", "gtk2", "xorg-xrandr"],
    description = "Monitor configuration tool (part of LXDE), GTK2 version")
artix("lxsession", "1:0.5.7-1", "191ac4bf4dba66716a6dcdbfd9ccc47f67318ee71c20001ad01acbb707d98b21",
    needs = ["bash", "cairo", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "libx11", "polkit"],
    description = "Lightweight X11 session manager")
artix("lxsession-gtk2", "1:0.5.6-3", "c0a004fa9a2eca67198b2e1cc3ae46076fb52f78a80d0318ce64847fc2685889",
    needs = ["gtk2", "polkit"],
    description = "Lightweight X11 session manager, GTK2 version")
artix("lxtask", "0.1.12-2.1", "2764573d5ae44af293fee70570c634b00c0b8ea9e00f43bfd8ef05e0c2f4e7f6",
    needs = ["glib2", "glibc", "gtk3"],
    description = "Task manager of the LXDE Desktop")
artix("lxtask-gtk2", "0.1.12-1", "c502236767f0c0f968a8777b225500579b7ba04dbe0e0ba965027b9f7d33975c",
    needs = ["glib2", "gtk2"],
    description = "Task manager of the LXDE Desktop, GTK2 version")
artix("lxterminal", "0.4.1-2", "28e4705c0f9602780392892e6cd6d25525085fc02443842e19baece9d30f49c1",
    needs = ["gdk-pixbuf2", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "libx11", "pango", "vte3"],
    description = "VTE-based terminal emulator (part of LXDE)")
artix("lxterminal-gtk2", "0.4.1-1", "57c2ffa912c0e9dd7fd48c8bec21d86a350710816272a4df2c759f947c6738c8",
    needs = ["gdk-pixbuf2", "glib2", "gtk2", "hicolor-icon-theme", "libx11", "pango", "vte-legacy"],
    description = "VTE-based terminal emulator (part of LXDE), GTK2 version")
artix("ly-s6", "20261202-1", "cca9a314a5300b5833045d713c84ed866f1d71ab3e43d00a7f797dbb7ef4e5bc", arch = "any",
    needs = ["ly", "s6-base"],
    description = "s6-rc service scripts for ly")
artix("mailgraph", "1.14-7", "691cab1f0ae041c6518ec81dce8f8b237972d6bf5d028604a353eea64e814fee", arch = "any",
    needs = ["rrdtool", "perl-file-tail"],
    description = "A very simple mail statistics RRDtool frontend for Postfix and Sendmail")
artix("mailgraph-openrc", "20210419-1", "29e37d8a77e3fa6cdf0204d48849ae9e9d1b60b7dda71f97dd33d65f88a49ea8", arch = "any",
    needs = ["mailgraph"],
    description = "OpenRC mailgraph init script")
artix("mame", "0.289-1", "cdb6aad39b3f7d5f99dfa576defacd544eb04a260711e94af5b3907d4398577e",
    needs = ["expat", "flac", "fontconfig", "libgcc", "glibc", "libglvnd", "libjpeg-turbo", "libpulse", "libstdc++", "libutf8proc", "libx11", "libxi", "lua", "portaudio", "portmidi", "pugixml", "qt6-base", "sdl2-compat", "sdl2_ttf", "bash", "sqlite", "zlib", "zstd"],
    description = "Port of the popular Multiple Arcade Machine Emulator using SDL with OpenGL support")
artix("mame-tools", "0.289-1", "c052ac8083d253c1814b1acc356c16e6fdf02ccf407794ee0d757657600b88a2",
    needs = ["flac", "glibc", "libgcc", "libstdc++", "libutf8proc", "sdl2-compat", "zlib", "zstd"],
    description = "Port of the popular Multiple Arcade Machine Emulator using SDL with OpenGL support (tools)")
artix("marco", "1.29.0-3", "891a2bd8c6ae28cf102e13a65f119c32c84fa1627d0c45b75fed1291e06f780f",
    needs = ["at-spi2-core", "cairo", "dconf", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "libcanberra", "libgtop", "libice", "libsm", "libx11", "libxcomposite", "libxcursor", "libxdamage", "libxext", "libxfixes", "libxinerama", "libxpresent", "libxrandr", "libxrender", "libxres", "mate-desktop", "mate-settings-daemon", "pango", "startup-notification", "xenity"],
    description = "MATE default window manager")
artix("mate-applets", "1.28.1-4", "f20bf9bef7895750d229518b7bedb8bfef05adfff5402771e8fac1799b9eafda",
    needs = ["at-spi2-core", "cairo", "cpupower", "dbus-glib", "dconf", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "libgtop", "libmateweather", "libnl", "libnotify", "libwnck3", "libx11", "libxml2", "mate-desktop", "mate-panel", "pango", "polkit", "upower"],
    description = "Applets for MATE panel")
artix("mate-backgrounds", "1.28.0-3", "778b0400c026d1ae9d5061f32da5aec99a4f5dc15cdcd121e76c8fbda557874e", arch = "any",
    description = "Background images and data for MATE")
artix("mate-calc", "1.28.0-4", "2e5e12efed7d941ab7a9dadfc808addfc90eec34c8be67efc36a1aaf53c31e88",
    needs = ["at-spi2-core", "dconf", "glib2", "glibc", "gtk3", "libmpc", "libxml2", "mpfr", "pango"],
    description = "Calculator for the MATE desktop environment")
artix("mate-common", "1.28.0-3", "b1b332cf9a2464bfb0d51bd30f92f8a8aa547423100979cd987ab45b78175e06", arch = "any",
    needs = ["autoconf", "autoconf-archive", "automake", "bash", "gettext", "glib2", "gtk-doc", "intltool", "libtool", "pkgconf", "yelp-tools"],
    description = "Common development macros for MATE")
artix("mate-control-center", "1.28.2-2", "ccdffd2378d25cca046c607335bef8e7c57cc654688285811809389c16eddb26",
    needs = ["accountsservice", "at-spi2-core", "cairo", "dconf", "fontconfig", "freetype2", "gdk-pixbuf2", "glib2", "glibc", "gnome-themes-extra", "gtk3", "hicolor-icon-theme", "libappindicator", "libcanberra", "libgcc", "libgtop", "libmatekbd", "libx11", "libxcursor", "libxi", "libxklavier", "libxml2", "libxss", "marco", "mate-desktop", "mate-menus", "mate-panel", "mate-settings-daemon", "pango", "polkit", "udisks2"],
    description = "The Control Center for MATE")
artix("mate-desktop", "1.28.2-3", "dd233e19eb55bea15d6471c15fef5e953902ac2557fb5ab4cee5197b4410af8a",
    needs = ["at-spi2-core", "cairo", "dconf", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "iso-codes", "libgcc", "libx11", "libxrandr", "startup-notification"],
    description = "Library with common API for various MATE modules")
artix("mate-icon-theme", "1.28.0-3", "7c0ec32c62c09171352d6a304441dfbbb4ad36fd62c170a194ac318934e7e947", arch = "any",
    description = "MATE icon theme")
artix("mate-icon-theme-faenza", "1.20.0-5", "8dade8bc92efbe4e48b1ef9ab1c3d00f326d06a97f5ecfa3b985eb64612e0b50", arch = "any",
    description = "Faenza icon theme for MATE")
artix("mate-media", "1.28.2-1", "b7a59542a6b4becfd8effd7fb6aee7764be351ef09e7b7055afc1451cb26fbc4",
    needs = ["at-spi2-core", "cairo", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "libcanberra", "libgcc", "libmatemixer", "libxml2", "mate-desktop", "pango"],
    description = "MATE Media Tools")
artix("mate-menus", "1.28.1-3", "923b4d5c07a631a649c440414d4b069c42d11bf34d26340ef13bf2f62d0df8c0",
    needs = ["glib2", "glibc"],
    description = "MATE menu specifications")
artix("mate-netbook", "1.27.0-5", "7e3c383d5eb6e81721b04bbf83534abddfe272aeacc1d7fdfdc1997c140324c7",
    needs = ["at-spi2-core", "cairo", "dconf", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "libfakekey", "libwnck3", "libx11", "mate-panel", "pango"],
    description = "A simple window management tool")
artix("mate-notification-daemon", "1.29.0-4", "3db4bbc7a5481650c01fbcdb1389b22737b02eb3ae82782cf8ffe8fa5b3a56ff",
    needs = ["at-spi2-core", "cairo", "dconf", "gdk-pixbuf2", "glib2", "glibc", "gtk-layer-shell", "gtk3", "hicolor-icon-theme", "libcanberra", "libnotify", "libwnck3", "libx11", "libxml2"],
    description = "Notification daemon for MATE")
artix("mate-panel", "1.28.7-4", "2856a0a98d38f42edf23db1dff2775213019c431114d20916b0a5b1839faafd7",
    needs = ["at-spi2-core", "cairo", "dconf", "gdk-pixbuf2", "glib2", "glibc", "gtk-layer-shell", "gtk3", "hicolor-icon-theme", "libgcc", "libice", "libmateweather", "libsm", "libwnck3", "libx11", "libxrandr", "mate-desktop", "mate-menus", "pango", "wayland"],
    description = "The MATE Panel")
artix("mate-polkit", "1.28.1-4", "4be51dc2fee5ed9a5b5e9ca9ee99ff60140671b8ffa823426b08ae31e4cc7324",
    needs = ["accountsservice", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "libappindicator", "polkit"],
    description = "PolicyKit integration for the MATE desktop")
artix("mate-power-manager", "1.28.1-3", "05d73407d0678c464a1e8ee598dced465e16685f5980f1f0adddc576666d3bec",
    needs = ["cairo", "dbus", "dbus-glib", "dconf", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "libcanberra", "libnotify", "libsecret", "libx11", "libxext", "libxrandr", "mate-desktop", "pango", "polkit", "upower"],
    description = "Power management tool for the MATE desktop")
artix("mate-screensaver", "1.28.1-1", "2ea42cfb640dbb81b1f198c0eaf2a8f195b4abe8b1ab774e45a1f21c11e8a7aa",
    needs = ["cairo", "dbus", "dbus-glib", "dconf", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "libglvnd", "libmatekbd", "libnotify", "libx11", "libxext", "libxklavier", "libxss", "libxxf86vm", "mate-desktop", "mate-menus", "mate-panel", "mate-session-manager", "pam", "pango", "libelogind"],
    description = "Screensaver for MATE")
artix("mate-sensors-applet", "1.28.0-6", "89a4bbd07a293c985ee8eceecd4b689db87214028fb53f08eb3ed6df8066fd25",
    needs = ["cairo", "dconf", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "libnotify", "libx11", "libxnvctrl", "lm_sensors", "mate-panel"],
    description = "A MATE Panel applet to display readings from hardware sensors, including CPU temperature, fan speeds and voltage readings")
artix("mate-session-manager", "1.28.2-1", "ca7c2b100d65ccdbd310c8166876b422eb4c07a51ea88e3e777ce7138ab01eb6",
    needs = ["bash", "cairo", "dbus", "dbus-glib", "dconf", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "libepoxy", "libgcc", "libglvnd", "libice", "libsm", "libx11", "libxau", "libxcomposite", "libxext", "libxrender", "libxtst", "mate-desktop", "libelogind"],
    description = "The MATE Session Handler")
artix("mate-settings-daemon", "1.28.0-3", "679d98f7b69a7eaf7ca33ce5c3ce2902a308141fc4b08917f206d783e6898fea",
    needs = ["at-spi2-core", "cairo", "dbus", "dbus-glib", "dconf", "fontconfig", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "libcanberra", "libgcc", "libmatekbd", "libmatemixer", "libnotify", "libpulse", "libx11", "libxi", "libxklavier", "mate-desktop", "nspr", "nss", "polkit"],
    description = "The MATE Settings daemon")
artix("mate-system-monitor", "1.28.2-1", "e8cb089ad597f5562643fc84e5eeba695ff3c2227662e3a6479843458b987721",
    needs = ["cairo", "dconf", "gdk-pixbuf2", "glib2", "glibc", "glibmm", "gtk3", "gtkmm3", "libgcc", "libgtop", "librsvg", "libsigc++", "libstdc++", "libxml2", "pango", "polkit", "libelogind"],
    description = "A system monitor for MATE")
artix("mate-terminal", "1.28.3-1", "fc6657db73e6dffd59013008923c366a4f8b424822970b3a2e3cf86286c34295",
    needs = ["at-spi2-core", "cairo", "dconf", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "libice", "libsm", "libx11", "mate-desktop", "pango", "perl", "vte3"],
    description = "The MATE Terminal Emulator")
artix("mate-themes", "3.22.26-4", "278557dd8c586cc5326951326e28b6a5e85837f2eef3e3da3d242e7573ee8566", arch = "any",
    description = "Official themes for the MATE desktop")
artix("mate-user-guide", "1.28.0-3", "7645affa5418afb7ccb465d89682fcfe79b97784ae4da56c3eccb48379c11dea", arch = "any",
    needs = ["yelp"],
    description = "MATE User Guide")
artix("mate-user-share", "1.28.0-3", "b969792c9bd661c29a18eb04a3ce82d957036348c1d88e6f82d3be5bbc2be350",
    needs = ["dconf", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "libx11", "mod_dnssd"],
    description = "User level public file sharing via WebDAV for MATE")
artix("mate-utils", "1.28.3-2", "47ffd4e2cef02a836e54bf23a3441315bf172622f70c1ec87d5ff24e82000499",
    needs = ["at-spi2-core", "cairo", "dconf", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "libcanberra", "libgcc", "libgtop", "libice", "libsm", "libx11", "libxext", "mate-desktop", "pango", "udisks2", "zlib"],
    description = "Common MATE utilities for viewing disk usage, logs and fonts, taking screenshots, managing dictionaries and searching files")
artix("mathjax", "4.1.3-1", "2932ed8327c0ccf7ecd8029e8399decefe708e1c054e2f68882a03d1d1561605", arch = "any",
    description = "An open source JavaScript display engine for mathematics that works in all modern browsers")
artix("matomo", "4.14.2-1", "4f5a082ff19d4725608217cab9129c5f6169755fe2d87aa2d8f9f91a9f2cc9a5", arch = "any",
    needs = ["php", "php-gd"],
    description = "A real-time web analytics platform")
artix("matrix-synapse", "1.166.0-1", "228887e81b6c3b3fbf1efe6e5d7640b5b097d047c7684ce6bacf81ad16c962d5",
    needs = ["glibc", "libgcc", "libwebp", "python", "python-attrs", "python-bcrypt", "python-beautifulsoup4", "python-bleach", "python-canonicaljson", "python-idna", "python-ijson", "python-immutabledict", "python-jinja", "python-jsonschema", "python-matrix-common", "python-msgpack", "python-netaddr", "python-phonenumbers", "python-pillow", "python-prometheus_client", "python-pyasn1", "python-pyasn1-modules", "python-pydantic", "python-pymacaroons", "python-pynacl", "python-pyopenssl", "python-pyparsing", "python-pyrsistent", "python-pysaml2", "python-python-multipart", "python-service-identity", "python-signedjson", "python-sortedcontainers", "python-treq", "python-twisted", "python-typing_extensions", "python-unpaddedbase64", "python-yaml"],
    description = "Matrix reference homeserver")
artix("matrix-synapse-dinit", "20211102-4", "ed0655515ba2cf4524bc36cf685a11d4eea36d192520b32647725bf5295ad063", arch = "any",
    needs = ["matrix-synapse"],
    description = "dinit service scripts for matrix-synapse")
artix("matrix-synapse-openrc", "20261208-1", "08c203c3efdcff67b2809db24dbcaca8512eadc3439fd1d94be07ca75e77e119", arch = "any",
    needs = ["matrix-synapse"],
    description = "matrix-synapse OpenRC init")
artix("matrix-synapse-runit", "20200704-3", "e48b17a647a29bc3fc160a1873e3c14d533aa6a62d6ce1c4994e7bad8ab7dad9", arch = "any",
    needs = ["matrix-synapse"],
    description = "runit service scripts for matrix-synapse")
artix("matrix-synapse-s6", "20261202-1", "df65eb0607743fd7c8418f4a69f1b5c38864f380b13989fe689be420948a135d", arch = "any",
    needs = ["matrix-synapse", "s6-base"],
    description = "s6-rc service scripts for matrix-synapse")
artix("matterbridge", "1.26.0-3", "817f2fb5b8587d0bf1080487ba48392e4200b2969fff1fb819b8d63132e73be0",
    needs = ["glibc"],
    description = "Multi-protocols (IRC/XMPP/Mattermost/Slack/Matrix/etc) bridge")
artix("matterbridge-dinit", "20211102-4", "bf855a2029fa3fd926a5b1fccee855758a1f6b95ec8d22143b00f6752045d28b", arch = "any",
    needs = ["matterbridge"],
    description = "dinit service scripts for matterbridge")
artix("matterbridge-openrc", "20261208-1", "d6db1301b796b03e1d20955bc53226ff2c121e30ff3e7bdee0ef93a1e2cbbb93", arch = "any",
    needs = ["matterbridge"],
    description = "OpenRC script for matterbridge")
artix("matterbridge-runit", "20210407-2", "e61e354a112114863d8640ba507e401cc80a8432b6b58a50cff708bfae8043c2", arch = "any",
    needs = ["matterbridge"],
    description = "Runit service script for matterbridge")
artix("matterbridge-s6", "20261202-1", "7d9849498a9baa12ef0fa82df8dac5b30f551d3640d5ab82e7804318c321643a", arch = "any",
    needs = ["matterbridge", "s6-base"],
    description = "s6-rc service scripts for matterbridge")
artix("mcomix", "3.1.1-1.1", "41bbd876a46727aa0ff5d7452e2d6d552d3def779fbd8ac9ddd6637e49fa50fd", arch = "any",
    needs = ["gtk3", "python-cairo", "python-gobject", "python-pillow"],
    description = "GTK comic book viewer")
artix("med", "5.0.0-4.1", "2ae0e86e1373fefb330bdf507a93f21fb0624bf12c02bba4b6f38a3342ef40c2",
    needs = ["hdf5", "python", "tk"],
    description = "Library for reading and writing MED files")
artix("mednafen", "1.32.1-2", "7a64db78ec26c37066d80a375048737ea4a0b6bcd3a226335df9ddf7a0bf917f",
    needs = ["flac", "sdl2-compat", "zlib", "alsa-lib"],
    description = "Command-line multi-system gaming emulator")
artix("metacity", "3.58.1-1", "9b01f5c747a50d798a6e0e7fc5f60f3213962d530ef573d9e1d51a6d36655556",
    needs = ["at-spi2-core", "cairo", "dconf", "gdk-pixbuf2", "glib2", "glibc", "gsettings-desktop-schemas", "gtk3", "libcanberra", "libgtop", "libice", "libsm", "libx11", "libxcomposite", "libxcursor", "libxdamage", "libxext", "libxfixes", "libxinerama", "libxpresent", "libxrandr", "libxrender", "libxres", "pango", "startup-notification"],
    description = "Window manager of GNOME Flashback")
artix("mg", "20260719-1", "8e0009aec03cdbe93104d2a28aec13d455733567ed845d5bc320d77ee85c34c5",
    needs = ["ncurses", "libbsd"],
    description = "Micro GNU/emacs")
artix("mgba-qt", "0.10.5-5", "d6eac5f4422787ddeeccd1e6a9d153da2d523f02d1abe6716efb20f373195a07",
    needs = ["ffmpeg", "glibc", "libgcc", "libglvnd", "libmgba", "libstdc++", "qt5-base", "qt5-multimedia", "sdl2-compat"],
    description = "A Nintendo Gameboy Advance Emulator focusing on speed and accuracy (Qt5 UI)")
artix("mgba-sdl", "0.10.5-5", "2dc2a3424fccbbf17a2685e35fcc133c55ca675bd8f876c88dd57ad80ed8fd37",
    needs = ["glibc", "libmgba", "sdl2-compat"],
    description = "A Nintendo Gameboy Advance Emulator focusing on speed and accuracy")
artix("mimetic", "0.9.8-3", "9562cf6404d0cfe275f3395ca3c0d48916d02fffc7eaf2de1f2f806242966f79",
    needs = ["gcc-libs"],
    description = "A free, MIT licensed, Email library (MIME) written in C++")
artix("miniaudio", "0.11.26-1", "6d73a9bf81ebae7e20a9a8db74fa4561b8fd95b14c0871ae24bbfbd9f29985b0",
    needs = ["glibc", "opusfile", "libvorbis"],
    description = "Single file audio playback and capture library")
artix("minidlna", "1.3.3-7", "3607672c9d7d169f74f83e33b65030fe9ae9321e24ee212f67b177381b4a001a",
    needs = ["libexif", "libjpeg-turbo", "libid3tag", "flac", "libvorbis", "ffmpeg", "sqlite"],
    description = "A DLNA/UPnP-AV Media server (aka ReadyMedia)")
artix("minidlna-dinit", "20211102-4", "e1e291224c59e70ab854c1125bd0e2eb670b637ffe5c48e45ca06b7d84d1c83d", arch = "any",
    needs = ["minidlna"],
    description = "dinit service scripts for minidlna")
artix("minidlna-openrc", "20261208-1", "e83b4ce512fe98fd89fea25f3bd193c5d501f4aa8dee411984daf503e2f64a0a", arch = "any",
    needs = ["minidlna"],
    description = "OpenRC minidlna init script")
artix("minidlna-runit", "20180625-3", "b8c0e9a170a44f5f68d3f06ee841965666d9cc3427644a3c84ca807e2117640c", arch = "any",
    needs = ["minidlna"],
    description = "Runit service script for minidlna")
artix("minidlna-s6", "20261202-1", "2868bbed5b0e3e18a9887ab9e2106372e2c37e002a2ccc159d3eda8321010445", arch = "any",
    needs = ["minidlna", "s6-base"],
    description = "s6-rc service scripts for minidlna")
artix("minio-client", "2025.08.13-1", "b54a07660b17b9840d5152510d04fa218b828fca0e4dd1494765cfdddf69d0fa",
    needs = ["glibc"],
    description = "Replacement for ls, cp, mkdir, diff and rsync commands for filesystems and object storage")
artix("miniz", "3.1.2-1", "cf3deac1f448fd4db0b6a73bebf4678560f97f5d2de870fa72524a655ab9443a",
    needs = ["glibc"],
    description = "Compression library implementing zlib (RFC 1950) & deflate (RFC 1951) specifications")
artix("mint-themes", "2.3.8-1", "df7857c591e25286e19f927f8190a610bf8eaaba40884f0a7c07a0dec825d386", arch = "any",
    needs = ["ttf-ubuntu-font-family"],
    description = "A collection of Mint themes.")
artix("mint-themes-legacy", "2.0.2-1", "4479413b251816cabd0b6f3ccfecc04643c54c637dc16902fa91c947e3a6a550", arch = "any",
    needs = ["ttf-ubuntu-font-family"],
    description = "A collection of legacy mint themes.")
artix("mint-x-icons", "1.7.5-1", "219202963a458d853ae7e2308a91a78f495abdec5d479af2faf8aac7420b14ab", arch = "any",
    needs = ["gdk-pixbuf2", "gtk-update-icon-cache", "hicolor-icon-theme"],
    description = "A mint/metal theme based on mintified versions of Clearlooks Revamp, Elementary and Faenza")
artix("mint-y-icons", "1.9.1-1", "44173a2935c3d37efb5a7ba4f826425cdd4507c2ef93d0e93c8e57ea8fab5b3f", arch = "any",
    needs = ["gtk-update-icon-cache", "hicolor-icon-theme"],
    description = "A flat, colorful, and modern theme based on Paper and Moka")
artix("mintlocale", "1.5.8-2", "a5d13c2a268100674c9a6c0e80c3fe3643b87aeee2afe61e78b1c8944ea210bd", arch = "any",
    needs = ["accountsservice", "gdk-pixbuf2", "glib2", "gtk3", "python", "python-cairo", "python-gobject", "xapp"],
    description = "Language and locale selection tool")
artix("mixxx", "2.5.6-9", "ff25ca26e86170179a7329499571ce43aa548b3e924189816673e66dfc8ddc28",
    needs = ["glibc", "hicolor-icon-theme", "hidapi", "lame", "libebur128", "libgcc", "libkeyfinder", "libmad", "libmodplug", "libstdc++", "libx11", "openssl", "opus", "opusfile", "qt6-5compat", "qt6-base", "qt6-declarative", "qt6-svg", "qtkeychain-qt6", "soundtouch", "sqlite", "taglib", "upower", "wavpack", "chromaprint", "flac", "ffmpeg", "glib2", "libglvnd", "libid3tag", "libogg", "libsndfile", "libusb", "libvorbis", "lilv", "portaudio", "portmidi", "protobuf", "rubberband", "zlib"],
    description = "Free, open source software for digital DJing")
artix("mkinitcpio-utils", "0.0.6-1", "147afac3ae7a11570d42b118a56c3c24b6fddc714c1fc88e2555a748b0d43cb6", arch = "any",
    needs = ["cryptsetup"],
    description = "Collection of Archlinux mkinitcpio utilities performing various tasks")
artix("mkvtoolnix-cli", "103.0-1", "51e879bc8d0a56b878d8a6b6b400c0433bc496919b5a727058a762118915a342",
    needs = ["boost-libs", "flac", "fmt", "glibc", "gmp", "libdvdread", "libgcc", "libebml", "libmatroska", "libvorbis", "libstdc++", "pugixml", "qt6-base", "libogg", "zlib"],
    description = "Set of tools to create, edit and inspect Matroska files")
artix("mkvtoolnix-gui", "103.0-1", "8d96d5e4f2b2ac857340ba97d21534a04cf68e3b5f9156652ca78632825ff729",
    needs = ["boost-libs", "flac", "fmt", "glibc", "gmp", "libdvdread", "libgcc", "libebml", "libmatroska", "libvorbis", "libstdc++", "pugixml", "qt6-base", "cmark", "hicolor-icon-theme", "mkvtoolnix-cli", "qt6-multimedia", "qt6-svg"],
    description = "Set of tools to create, edit and inspect Matroska files")
artix("mnxdom", "3.0.1-1", "e2a494c8a3ac1d2043b9e319c08c0d4443b1d26d343527e30ce8098ef473cf93",
    needs = ["glibc", "libgcc", "libstdc++", "json-schema-validator", "nlohmann-json"],
    description = "Document object model for the MNX music interchange format")
artix("moksha", "0.4.2-6", "82489eb653e2b169fdbd612be1a9e9daac7a19b3699d36acfd7ce0b24f0c8426",
    needs = ["efl", "terminology", "moksha-menu", "moksha-arandr", "moksha-help", "desktop-file-utils", "xorg-server", "xorg-xinit", "xorg-xauth", "xsel", "xclip", "xdg-utils", "xdg-user-dirs", "xdg-dbus-proxy", "xcb-util-keysyms", "rrdtool", "thunar"],
    description = "Moksha Desktop and Window Manager for Artix Linux, fork of Enlightenment DR17")
artix("moksha-arandr", "0.1.11-3.2", "9fec15adcee12aaac03beb98025e97fb4fe03dfc01e4659523e2b5468ec491aa", arch = "any",
    needs = ["gtk3", "python-cairo", "python-gobject", "xorg-xrandr", "libffi"],
    description = "Visual front end for XRandR 1.2")
artix("moksha-artix", "2-4", "2d48c17446c1ab96fbc6991ab87d820c745223578e5aa2fc9d0216d37821c706",
    needs = ["edi", "efl", "elementary-icon-theme", "entice", "ephoto", "equate", "espionage", "evince", "evisum", "faenza-icon-theme", "mint-x-icons", "moksha", "moksha-arandr", "moksha-background-artix-classic", "moksha-help", "moksha-menu", "moksha-module-alarm", "moksha-module-calendar", "moksha-module-cpu", "moksha-module-deskshow", "moksha-module-desktitle", "moksha-module-dictionary", "moksha-module-diskio", "moksha-module-emprint", "moksha-module-engage", "moksha-module-extramenu", "moksha-module-flame", "moksha-module-forecasts", "moksha-module-mail", "moksha-module-mem", "moksha-module-net", "moksha-module-news", "moksha-module-penguins", "moksha-module-picom", "moksha-module-photo", "moksha-module-productivity", "moksha-module-rain", "moksha-module-screenshot", "moksha-module-slideshow", "moksha-module-snow", "moksha-module-spellchecker", "moksha-module-stickynotes", "moksha-module-tclock", "moksha-module-trash", "moksha-module-wincontrol", "moksha-module-winlist-ng", "moksha-module-winselector", "moksha-theme-arc", "moksha-theme-arc-dark", "moksha-theme-arc-green", "moksha-theme-blingbling", "moksha-theme-blueelectric", "moksha-theme-crema", "moksha-theme-detour", "moksha-theme-dimensions", "moksha-theme-e17gtk", "moksha-theme-forum", "moksha-theme-green", "moksha-theme-ice", "moksha-theme-japan", "moksha-theme-kl4k", "moksha-theme-moonlight", "moksha-theme-passion", "moksha-theme-pink", "moksha-theme-radiance", "moksha-theme-seven", "moksha-theme-sunshine", "moksha-theme-viceversa", "moksha-theme-wood-grey", "moksha-theme-zenithal", "numix-icon-theme", "pacifica-icon-theme", "papirus-icon-theme", "python-efl", "rlottie", "sdcv", "terminology"],
    description = "Programs and Themes for Moksha Desktop on Artix Linux")
artix("moksha-background-artix-classic", "1.0-1", "bd380c5c3dd1d61c43b7dba9f07f3c854c79ee39d78315646a65f36aeea826d5", arch = "any",
    needs = ["moksha"],
    description = "Artix Clasic Wallpaper for Moksha")
artix("moksha-efl-programs", "1-1", "f5e115bfab9aed1c244234711e74467dda6aa00fa104fc50f2cf9b050b11c8db",
    needs = ["edi", "entice", "ephoto", "equate", "espionage", "evisum", "terminology"],
    description = "EFL Programs for Moksha Desktop on Artix Linux")
artix("moksha-help", "0.0.2-1.5", "fefc1106a1d002399618a45e0ca41f76cde40e84acd41e94ffc3c2d945ba5693", arch = "any",
    description = "Help for Moksha")
artix("moksha-icon-themes", "1.1-1.1", "dcf7a4b9123bbe966201ae6c4c133b9c77dcfef6c355b94a0c96ae4d4e7eec14",
    needs = ["elementary-icon-theme", "faenza-icon-theme", "mint-x-icons", "numix-icon-theme", "pacifica-icon-theme", "papirus-icon-theme"],
    description = "Icon Themes for Moksha Desktop on Artix Linux")
artix("moksha-icon-themes-basic", "2-1", "44cca5736e87ffeb2584418e5ba79875647ff8d76601eca64ec5b9bb6f55ecde",
    needs = ["elementary-icon-theme", "adwaita-icon-theme"],
    description = "Basic Icon Themes for Moksha Desktop on Artix Linux")
artix("moksha-icon-themes-extra", "2-1", "ed85194990132c554c26f1c049994c5882963e577e804197bf44b33fe67e5755",
    needs = ["faenza-icon-theme", "mint-x-icons", "numix-icon-theme", "pacifica-icon-theme", "papirus-icon-theme"],
    description = "Extra Icon Themes for Moksha Desktop on Artix Linux")
artix("moksha-menu", "1.0-3", "8939ac5eef2508373359d3d8044aecadf63f35134a671d57c8cfea9fc1572fd6", arch = "any",
    description = "Desktop menus for Moksha")
artix("moksha-module-alarm", "0.1.1-6.1", "087cbb749c0ba329fd17707661e964ec379a27a5382d288c0ccdaf9a9035775d",
    needs = ["moksha"],
    description = "A module which allows you to set popup reminders.")
artix("moksha-module-calendar", "0.1.1-5.1", "d2aaa57e00e450986d21433583571587f477a61db17aad442c7558213340b533",
    needs = ["moksha"],
    description = "Calendar sheet showing the current day.")
artix("moksha-module-compton", "0.1.1-7.1", "afe43abd760479007bb25e8b3494ad03dcf3a37d0753781ce59a3144c916590f",
    needs = ["moksha"],
    description = "Moksha module for a compositor")
artix("moksha-module-cpu", "0.1.1-7.2", "4ba0066345979710c39931eada61d000098315cfe936898bcfdde9b938f0828d",
    needs = ["moksha"],
    description = "Used to monitor CPU utilization.")
artix("moksha-module-deskshow", "0.1.1-4.2", "b4f89d9f59755336070795662c5de7c7ce4ecea87a3625a9d400c4692f541000",
    needs = ["moksha"],
    description = "Moksha module to quickly uncover your desktop")
artix("moksha-module-desktitle", "0.1.1-6.1", "eda658a76894273ff16673df18cd8179432944df84601910f1af7b5b514e86e6",
    needs = ["moksha"],
    description = "Gadget to display the current desktop's name.")
artix("moksha-module-dictionary", "0.1.1-5", "a52d0f7540e66de702ef160770a38a9a25cbd0797d2c6787b3715b72fbb55eee",
    needs = ["moksha", "sdcv"],
    description = "Launcher Dictionary Frontend, use 'd ' as trigger.")
artix("moksha-module-diskio", "0.1.1-7", "45e0f8498468f86a6a656b2dc86530834bc993fcf6d8d29f7240b1acfc3e406a",
    needs = ["moksha"],
    description = "Visualize disk i/o.")
artix("moksha-module-drawer", "0.0.1-1", "37b24f0b106d370dc30302a2bf19698d6de994b01909b1480308e65547341f64",
    needs = ["moksha"],
    description = "A drawer module, which is/will be able to present different types of information")
artix("moksha-module-emprint", "0.1.1-2.2", "d93636c63354b86aacdab90ed39683526c9d064fc6bdf6407f462d2330f1f5f3",
    needs = ["moksha"],
    description = "Emprint is a utility for taking screenshots of the entire screen, a specific window, or a specific region.")
artix("moksha-module-engage", "0.1.2-8.1", "d0b575b3ce05c4c95078f8b7328c32c2b2216c0ec41485d391cb3da84ab9470e",
    needs = ["moksha"],
    description = "A dock that holds a taskbar and application launcher. Add instances with: Config Panel > Extensions > Engage")
artix("moksha-module-extramenu", "0.0.1-1.1", "803d96eb38a2b076d30740df71758e5bec1c4810e9941f533ccb1e175c791689",
    needs = ["efl"],
    description = "Add custom menus to the enlightenment main menu. Look at the README file for instructions.")
artix("moksha-module-flame", "0.1.1-5.1", "1ef3dfb18193a8be80fe029fbbf69c53ae4e34b80b8c43183b3918fec62fb3a9",
    needs = ["moksha"],
    description = "Display flames on the desktop.")
artix("moksha-module-forecasts", "0.1.1-8", "1b98fff71cb2f13ca70bef51a55511c70a0ae5f896b386bc9c7bbdb6fcb6110e",
    needs = ["moksha"],
    description = "The forecasts gadget will display the current weather conditions plus a few days forecast.")
artix("moksha-module-mail", "0.1.1-5.1", "6d2004601760e51d92501a2a76f7b9f017bcf588cb3cc655267a4062792b8642",
    needs = ["moksha"],
    description = "Mail notification gadget. Checks POP3, IMAP, maildir, and mbox mailboxes.")
artix("moksha-module-mem", "0.1.2-8.1", "04c0e0e218f901adf3af2f53a02d03912674626fc1bb57a66965f00cf401e723",
    needs = ["moksha"],
    description = "Used to monitor memory utilization.")
artix("moksha-module-mixer", "0.4.2-6", "e95d2d1d75e8daf8d49585d99193cce4d98387b63ac7e869731173812db4cdf7",
    needs = ["moksha", "pulseaudio"],
    description = "Moksha Desktop and Window Manager for Artix Linux, fork of Enlightenment DR17")
artix("moksha-module-moon", "0.2.1-1", "318d4153a9effed16b3a1f5c803f4f5277a35158891f9b6d3f773e6eea279743",
    needs = ["moksha"],
    description = "Moon phase module for the E/Moksha desktop")
artix("moksha-module-net", "0.1.1-7", "43b1cbcdb0649a9830e41083586c6aead8df497dd06584cb9a5f2d3412fec5dc",
    needs = ["moksha"],
    description = "=Network interface monitor.")
artix("moksha-module-news", "0.1.2-5.1", "af71c5b019c4a00f7b86af70fa36a68310b38bc299ab1b481cd9f75ee7219eea",
    needs = ["moksha"],
    description = "Gadget to monitor RSS feeds.")
artix("moksha-module-penguins", "0.1.1-4.1", "3dea926115d3374f3212ccd0984610183f9592c26f03492b69bffa564d3f9163",
    needs = ["moksha"],
    description = "Module to display fancy penguins walking around your desktop.")
artix("moksha-module-photo", "0.1.1-4.1", "a61ca1cfc9c651c74527e17f0a0b5ac6aaa2c281ed06e68be663e5973c0fb79b",
    needs = ["moksha"],
    description = "View photos or a mini slideshow within this gadget.")
artix("moksha-module-picom", "0.0.1-1", "e2f570bea9f536ae3c86fb0f924e724857e500f4d3334fa9b9681f419c05b4b1",
    needs = ["picom", "moksha", "efl"],
    description = "Picom module for Moksha desktop")
artix("moksha-module-productivity", "0.1.1-3.4", "e22a16233751459425a1aa9aa02b02e940ca6f99e4c75d603e82812d221e8b03",
    needs = ["moksha"],
    description = "Moksha module productivity")
artix("moksha-module-rain", "0.1.1-4.1", "c9d52a115b8420b6b22fa336e886bb13f3fea981cb5ac58e07dc4e2cd5ca4ab8",
    needs = ["moksha"],
    description = "Module to display rain on the desktop.")
artix("moksha-module-screenshot", "0.1.1-9.1", "251278b4a7d95f78c9436543625606eb8c0c8588001c5bd2a21c93bed88208f5",
    needs = ["moksha", "moksha-module-emprint"],
    description = "Gadget to take screenshots using emprint.")
artix("moksha-module-slideshow", "0.1.1-5.1", "8b1521ece093f6149b8d629df1abdf15c3b486fe128604159a47354b8400d151",
    needs = ["moksha"],
    description = "Turns your desktop background into a slideshow.")
artix("moksha-module-snow", "0.1.1-4.1", "059f3c318efe0fa85fff133d9b903eb3571829c1b5de7c288a4c3c50c0eb126e",
    needs = ["moksha"],
    description = "Module to display snow on the desktop.")
artix("moksha-module-spellchecker", "0.1.1-4", "cb9a8209201b5539d34c48a479e28ab63089168594e4ad96b09d19f41c9c0294",
    needs = ["moksha", "aspell"],
    description = "Aspell Frontend, use 's ' as trigger.")
artix("moksha-module-stickynotes", "0.1.1-8", "0cf9b2bd3fdf0910820157547798e0edc3ba2fb905ddae2d2ac8881871352067",
    needs = ["moksha"],
    description = "Sticky Notes module for the E/Moksha desktop")
artix("moksha-module-tclock", "0.1.1-9.1", "ae4fbfb76e06e49864b7ab7cb94d34ae2a81e040b542ce3c77e5459ba1f8f7f2",
    needs = ["moksha"],
    description = "A digital clock gadget.")
artix("moksha-module-trash", "0.0.6-4.1", "c710e1ad2e1799b0b6493e1b208a4f235d52e146772187b1188d86dd881965ad",
    needs = ["moksha"],
    description = "A freedesktop compliant trash module.")
artix("moksha-module-wallscape", "0.1.1-2", "cea8c2629f7d93562cef09ffbcf8c976791326d2179f778a9c9b396ad83932f7",
    needs = ["moksha"],
    description = "Alternative module for changing Moksha wallpapers.")
artix("moksha-module-wincontrol", "0.1.1-7.1", "98e4131ad85b1e6ce9d15bba4ec4980a6d6a5c1c869bc92e330462e85ea59628",
    needs = ["moksha"],
    description = "Gadget for controlling window actions.")
artix("moksha-module-winlist-ng", "0.1.1-4.1", "733f887f0d4f6cf76b6689a1e50dc37ffc523959edf69e0471e96d77a926644f",
    needs = ["moksha"],
    description = "Winlist Switcher Module. Configure it with: Config Panel > Extensions > Winlist NG")
artix("moksha-module-winselector", "0.1.1-3.2", "d09634eef9a9fb24643a9f4483ff56f424c6b0890e9629e22dc4d46465d8f3b9",
    needs = ["moksha"],
    description = "This module provides a menu-based access to all the windows.")
artix("moksha-modules-extra", "5-1", "e32a5a826ef80eac80c6084c135d902b6352d409367f971b4082835379b03f23",
    needs = ["moksha-module-alarm", "moksha-module-calendar", "moksha-module-compton", "moksha-module-cpu", "moksha-module-deskshow", "moksha-module-desktitle", "moksha-module-dictionary", "moksha-module-diskio", "moksha-module-drawer", "moksha-module-emprint", "moksha-module-engage", "moksha-module-extramenu", "moksha-module-flame", "moksha-module-forecasts", "moksha-module-mail", "moksha-module-mem", "moksha-module-net", "moksha-module-news", "moksha-module-penguins", "moksha-module-photo", "moksha-module-productivity", "moksha-module-rain", "moksha-module-screenshot", "moksha-module-slideshow", "moksha-module-snow", "moksha-module-spellchecker", "moksha-module-stickynotes", "moksha-module-tclock", "moksha-module-trash", "moksha-module-wallscape", "moksha-module-wincontrol", "moksha-module-winlist-ng", "moksha-module-winselector"],
    description = "Extra Modules for Moksha Desktop on Artix Linux")
artix("moksha-theme-arc", "0.3.1-1.19", "3cc662d9a24a320137361583c911295b793a56e7355958a9a12ee09a37f9043f", arch = "any",
    description = "Moksha Arc theme")
artix("moksha-theme-arc-dark", "0.8.14.r0.gc794f70-1", "e9f62dbe739d353814386565700e591f64e11f32c9f04099fbbafc82e4c0aeff", arch = "any",
    description = "Moksha Arc Dark theme")
artix("moksha-theme-arc-green", "0.5.0-17", "d0704f37f2c1a3613396c463741d23db0e840d1605fbc12edec173180fcb9d7a", arch = "any",
    description = "Moksha Arc Green theme")
artix("moksha-theme-blingbling", "0.10.0.8-2", "cf445afc880a6f502a2d7bf2a0d509b69e10892bc1a2ed0aa5803f5913fce767", arch = "any",
    description = "Moksha Bling theme")
artix("moksha-theme-blueelectric", "0.5.18-2", "6c947162f7fc6d42a135f5424058fd5ffe204e60eb1a843c6c300750a6c264d1", arch = "any",
    description = "Moksha Blue Electric theme")
artix("moksha-theme-crema", "0.10.0-11", "de99ce7c763a234fe73ad9a6faf09de3a35eab9317e2a6267ceaebcf2f538642", arch = "any",
    description = "Moksha Crema theme")
artix("moksha-theme-detour", "0.12.11-2", "d0cc4c0c0ac1b61cfeb844a7b1a1bc5ee3b307700e4ad730fbfba4bf15c5bf4f", arch = "any",
    description = "Moksha Detour theme")
artix("moksha-theme-dimensions", "0.0.1-14", "428290f2d5e4cbaec65ea1b48cae901e460efad1a0f752a353e081b719b001a7", arch = "any",
    description = "Moksha Dimensions theme")
artix("moksha-theme-e17gtk", "0.2-1.1", "ae4134b21799652e34d98cc3345bc3de27be0ab49970a16470de6b4f4f27ea9c", arch = "any",
    description = "Moksha E17gtk theme")
artix("moksha-theme-forum", "0.7.4.9-2", "33f1dfc1674d65402816e9941d12d45dfcc986fd8b7ee4a366fbcb80c94adb6b", arch = "any",
    description = "Moksha Forum theme")
artix("moksha-theme-green", "1.17.10.r0.g722766e-3", "581f31d5732438e2337a7e1508bbf43f537a51148bb48ea56181740ac9d66bae", arch = "any",
    needs = ["bash"],
    description = "Moksha Green theme")
artix("moksha-theme-ice", "0.0.1-12", "d8b3b7058fd2f073042534c53f971c93f702a6a32749f1fb1bc65639a8ec3e92", arch = "any",
    description = "Moksha Ice theme")
artix("moksha-theme-japan", "0.4.0-11", "39afbb2c9fc7c4b37045261ff64f06396f61e3247b3872febf933454667a3fe3", arch = "any",
    description = "Moksha Japan theme")
artix("moksha-theme-kl4k", "0.3.8-11", "1d578ede350da6f7918366a167bdc58f7064f2ada5777d4abf23c9de290e2e8e", arch = "any",
    description = "Moksha KL4K theme")
artix("moksha-theme-moonlight", "0.11.0-10", "db83bf03fc8d5671d2a72a630df7d45cf6dcff870643ecc1d1599cd34c64d8ac", arch = "any",
    description = "Moksha Moonlight theme")
artix("moksha-theme-passion", "2.6.18-2", "caa60d5a28677bb1140775953fb6469c32241f023ce18baa350d6fec17134891", arch = "any",
    description = "Moksha Passion theme")
artix("moksha-theme-pink", "0.3.6-9", "a8a3febde420fd07df04b78d062ca5b657150acb1ea25f225e4334528912cd46", arch = "any",
    description = "Moksha Pink theme")
artix("moksha-theme-radiance", "0.21.0-10", "cfe5fd2be353aaf105d9419e0ae574ddbb8804b97a70544c9baf88f4309da7db", arch = "any",
    description = "Moksha Radiance Grey theme")
artix("moksha-theme-seven", "0.3.9-9", "e2d9de94b47ee0ac819bcfa188a91f3178a0c86ddddf9cd93a65f2b08e79a58c", arch = "any",
    description = "Moksha Seven theme")
artix("moksha-theme-sunshine", "0.10.0-11", "cee2372d216f26da399e35c711fe0ece0132a7ff6c202f69cf1cfcac170117e3", arch = "any",
    description = "Moksha Sunshine theme")
artix("moksha-theme-viceversa", "0.1.4-10", "780f0e111055b2a8aa9f68f2b1b5510f782f8c2d4bdd797bb1ae7290efd4c88a", arch = "any",
    description = "Moksha Vice Versa theme")
artix("moksha-theme-wood-grey", "0.1.0-9", "d6beabb55791465445ec92601a7061f3c2ea9288e131ce19f0e1b30cf8370ea6", arch = "any",
    description = "Moksha Wood Grey theme")
artix("moksha-theme-zenithal", "0.0.2-2", "6130141bca96778b46facf11ef6ae1108c336040abf8f111b029f25d7e61633b", arch = "any",
    description = "Moksha Zenithal theme")
artix("moksha-themes", "1-3", "e78ac02171297a02a4dad9de6e804fece755cae135ffca0d7f77b4d0b8d063ad",
    needs = ["moksha-background-artix-classic", "moksha-theme-arc", "moksha-theme-arc-dark", "moksha-theme-arc-green", "moksha-theme-blingbling", "moksha-theme-blueelectric", "moksha-theme-crema", "moksha-theme-detour", "moksha-theme-dimensions", "moksha-theme-e17gtk", "moksha-theme-forum", "moksha-theme-green", "moksha-theme-ice", "moksha-theme-japan", "moksha-theme-kl4k", "moksha-theme-moonlight", "moksha-theme-passion", "moksha-theme-pink", "moksha-theme-radiance", "moksha-theme-seven", "moksha-theme-sunshine", "moksha-theme-viceversa", "moksha-theme-wood-grey", "moksha-theme-zenithal"],
    description = "Themes for Moksha Desktop on Artix Linux")
artix("mokutil", "0.7.2-3", "03b018517b77a155a018470a7fd6f9953600f1ef70e8a2143ac0ab673a3b748d",
    needs = ["efivar", "openssl", "keyutils", "libxcrypt"],
    description = "Shim.efi Machine Owner Key management tool")
artix("monero", "0.18.5.4-2", "6437d4174f40d345aec2cb8933070a683afca8e18a0a1bcca05d9be53cdc0233",
    needs = ["glibc", "boost-libs", "libgcc", "hidapi", "readline", "libsodium", "openssl", "libstdc++", "unbound", "libunwind", "libusb", "zeromq", "pcsclite", "protobuf"],
    description = "Monero: the secure, private, untraceable peer-to-peer currency")
artix("monero-gui", "0.18.5.4-2", "505aa039936096b2237cd84a8a056c359d52d84aa7b031908c745711ea2c7b52",
    needs = ["glibc", "hicolor-icon-theme", "boost-libs", "libgcc", "libgcrypt", "hidapi", "libsodium", "openssl", "libstdc++", "unbound", "libunwind", "libusb", "libx11", "monero", "pcsclite", "qt5-base", "qt5-declarative", "qt5-graphicaleffects", "qt5-quickcontrols", "qt5-quickcontrols2", "qt5-svg", "qt5-xmlpatterns"],
    description = "Qt GUI wallet for Monero: the secure, private, untraceable peer-to-peer currency")
artix("moodbar", "1.3.0-1", "3a98af692be4e0bc1ca28fc156b6e53727b109261db6639b6eebe7a03ad2e45b",
    needs = ["fftw", "gst-plugins-base", "gst-plugins-base-libs", "gst-plugins-bad", "gst-plugins-good", "gst-plugins-ugly"],
    description = "moodbar binaries and script for Amarok")
artix("mopidy", "4.0.0a2-2", "6160cfecb97dcc65e305d929aa9a72284d0412de0ff663de5ad59a2932ff9f75", arch = "any",
    needs = ["python", "python-pykka", "python-requests", "gstreamer", "python-setuptools", "gst-python", "gst-plugins-good", "gst-plugins-ugly", "python-tornado", "gst-plugins-base", "python-dbus"],
    description = "An extensible music server written in Python")
artix("mopidy-dinit", "20211102-4", "1bef8e7b8997afb62e17eb923e23d548dd1f3e11c49f20fc5352aff9ce5b087d", arch = "any",
    needs = ["mopidy"],
    description = "dinit service scripts for mopidy")
artix("mopidy-openrc", "20261208-1", "e4193e672c5f41e0ae958dc27b3493a5b68b5ed70f50b2e76481fbb63bf86d92", arch = "any",
    needs = ["mopidy"],
    description = "mopidy OpenRC init")
artix("mopidy-runit", "20200803-3", "03b1e644b07c73ecaf6609f0fbf2f49d3e6b2d7882a4716597fba41d906f4a25", arch = "any",
    needs = ["mopidy"],
    description = "Runit service script for mopidy")
artix("mopidy-s6", "20261202-1", "156d538361b24cc343dce1bd408984616a83e0b214f0eec82dccc0745f1ab025", arch = "any",
    needs = ["mopidy", "s6-base"],
    description = "s6-rc service scripts for mopidy")
artix("motion", "4.7.1-2", "308b866ba40f0dde8b3aa760285de1e1e99c87d0a24dde361c1b8d298fca2eac",
    needs = ["sqlite", "ffmpeg", "libmicrohttpd", "libwebp", "mariadb-libs"],
    description = "Monitor and record video signals from many types of cameras")
artix("motion-dinit", "20211102-4", "5f1bd1c70c6e0542a0eb6adb50635fec5978b2443a2d09438ede531c304a648a", arch = "any",
    needs = ["motion"],
    description = "dinit service scripts for motion")
artix("motion-openrc", "20261208-1", "b76fb150d7a023d5024521c345cea7a91c42c89867e3996f7176ecfd8b1c56a6", arch = "any",
    needs = ["motion"],
    description = "motion OpenRC init")
artix("motion-runit", "20210407-2", "b9e77c939741f9655b3d363d6e349789f0cd280ad15fddcdebff7ff9155544e8", arch = "any",
    needs = ["motion"],
    description = "Runit service script for motion")
artix("motion-s6", "20261202-1", "cfeb1e9f304cf00b105e0edcd6b8ce8ee90a3cc295fec1c3c1b103474ed00962", arch = "any",
    needs = ["motion", "s6-base"],
    description = "s6-rc service scripts for motion")
artix("mousepad", "0.7.0-1", "7473803bb971b996b7f9a01c6e84532f620a20fdeed529d98a833396aeefc3bb",
    needs = ["gtksourceview4", "desktop-file-utils", "hicolor-icon-theme"],
    description = "Simple text editor for Xfce")
artix("mozo", "1.28.0-7", "af80f19f5a6da8e1ba7a90344b22b72b9400710e3aae9989cacd8ccb0bdd1a6c", arch = "any",
    needs = ["gdk-pixbuf2", "glib2", "gtk3", "hicolor-icon-theme", "mate-menus", "mate-panel", "python", "python-gobject"],
    description = "MATE menu editing tool")
artix("mpc", "0.35-2", "aad6dbb648f2049f52e38978e4fc0d3ada513dcd0ca91bc57ae0dd02aef45739",
    needs = ["glibc", "libmpdclient"],
    description = "Minimalist command line interface to MPD")
artix("mpd", "0.25.2-1", "9808bc65d759b5a0466da70eee01584b8b1a9e6e895745841f8f7e9b75127b07",
    needs = ["glibc", "hicolor-icon-theme", "libcdio", "libcdio-paranoia", "libgcc", "libgme", "libmad", "libmodplug", "libmpcdec", "libnfs", "libshout", "libsidplayfp", "libsoxr", "libstdc++", "pcre2", "wavpack", "wildmidi", "zlib", "zziplib", "alsa-lib", "avahi", "bzip2", "chromaprint", "curl", "dbus", "expat", "faad2", "ffmpeg", "flac", "fluidsynth", "fmt", "icu", "jack2", "lame", "libao", "libid3tag", "libmikmod", "libmpdclient", "libogg", "libopenmpt", "libpipewire", "libpulse", "libsamplerate", "libsndfile", "libupnp", "libvorbis", "mpg123", "openal", "opus", "sqlite", "twolame"],
    description = "Flexible, powerful, server-side application for playing music")
artix("mpd-dinit", "20240815-3", "6512298c29feaab2b16be6caf93cea40be1adcfa79e2776a3dbd51c739b8ca39", arch = "any",
    needs = ["mpd"],
    description = "dinit service scripts for mpd")
artix("mpd-openrc", "20261206-2", "f587b8054e555102b65e75592670a79221f7f592a9d1976169ec32ee5946c1be", arch = "any",
    needs = ["mpd"],
    description = "mpd OpenRC init")
artix("mpd-s6", "20261202-1", "eac47ab013384c8a769cd13ef1ff8bd58491d8774fb4c665ee779674c52380e0", arch = "any",
    needs = ["mpd", "s6-base"],
    description = "s6-rc service scripts for mpd")
artix("mpv-shim-default-shaders", "3.0.0-2", "8c87dea46081388e157b232cbdd80669c8e9f5faa17d9561d88b39c1b01cc7f1", arch = "any",
    description = "Preconfigured set of MPV shaders and configurations for MPV Shim media clients")
artix("msedit", "2.0.0-1", "86135c6dfea07488cf69b476d921aa32ce2f3779fdcf852fa3d39faee7c1c9d9",
    needs = ["glibc", "hicolor-icon-theme", "libgcc"],
    description = "A simple editor for simple needs (Microsoft Edit)")
artix("muffin", "6.8.7-2", "06b4357b23005daf4bdc61895a7fcca4df7b03f2bbee4e7df798fa94459f848d",
    needs = ["at-spi2-core", "cairo", "cinnamon-desktop", "cinnamon-settings-daemon", "dconf", "fontconfig", "fribidi", "gdk-pixbuf2", "glib2", "glibc", "graphene", "gtk3", "json-glib", "libcanberra", "libdrm", "libgcc", "libglvnd", "libgudev", "libice", "libinput", "libpipewire", "libsm", "libwacom", "libx11", "libxau", "libxcb", "libxcomposite", "libxcursor", "libxdamage", "libxext", "libxfixes", "libxi", "libxinerama", "libxkbcommon", "libxkbcommon-x11", "libxkbfile", "libxrandr", "libxtst", "mesa", "pango", "pipewire", "python", "startup-notification", "artix-archlinux-support", "wayland", "xenity", "xorg-xwayland"],
    description = "Cinnamon window manager based on Mutter")
artix("mugshot", "0.4.3-7", "442a217c3459d20448e0fba89bccfbe385bd4a76c1dda410fda8e6ad34ad0296", arch = "any",
    needs = ["gtk3", "python", "python-pexpect", "python-cairo", "python-gobject", "accountsservice", "hicolor-icon-theme", "which"],
    description = "User Management Utility for Linux")
artix("mullvad-vpn", "2026.5-1", "46d930b0d4ea0c86e3bddbc3f99b7592114f94e938557144445dc2563152eee4",
    needs = ["electron41", "hicolor-icon-theme", "mullvad-vpn-daemon"],
    description = "Mullvad VPN client (desktop application)")
artix("mullvad-vpn-daemon", "2026.5-1", "32a6b42aef248095d4ce791e8d3f16000feec9a9d5d2335ea9abe58fb98dd5af",
    needs = ["dbus", "glibc", "libgcc"],
    description = "Mullvad VPN client (daemon and CLI)")
artix("mullvad-vpn-dinit", "1.1-1", "eed5138528fbbb7552de6c3001a609eedb314561c9b7fc39f502515fc2ab0acd", arch = "any",
    needs = ["mullvad-vpn-daemon"],
    description = "dinit service for Mullvad")
artix("mullvad-vpn-openrc", "1.0-2", "b99d2cf9c381d3ee9763ab632c6d4f6cd306d533cf45744403961369156ea05f", arch = "any",
    needs = ["mullvad-vpn-daemon"],
    description = "OpenRC service for Mullvad VPN")
artix("mullvad-vpn-runit", "1.0-1", "db85fe6397ab7ae02c16716720541b21a8eea1b0fe662bfb815ca7861bdef6f6", arch = "any",
    needs = ["mullvad-vpn-daemon"],
    description = "runit service for Mullvad VPN")
artix("musescore", "4.7.8-1", "8fd99162adaf1f580dd63117a2f477406143bee8849ce46fc574956561fa7462",
    needs = ["alsa-lib", "bash", "flac", "freetype2", "glibc", "harfbuzz", "hicolor-icon-theme", "lame", "libgcc", "libstdc++", "libopusenc", "mnxdom", "pugixml", "qt6-5compat", "qt6-base", "qt6-declarative", "qt6-networkauth", "qt6-svg", "zlib"],
    description = "Create, play and print beautiful sheet music")
artix("nemo", "6.8.6-1", "b344c7f06bc752474ffc7d43eea1d570f472e58b6e51f72a4180b7ae1e6c1b80",
    needs = ["at-spi2-core", "bash", "cairo", "cinnamon-desktop", "dconf", "exempi", "gdk-pixbuf2", "glib2", "glibc", "gst-plugins-base-libs", "gstreamer", "gtk-layer-shell", "gtk3", "gvfs", "hicolor-icon-theme", "json-glib", "libexif", "libgcc", "libx11", "libxmlb", "pango", "python", "python-cairo", "python-gobject", "wayland", "xapp"],
    description = "File manager for Cinnamon (Nautilus fork)")
artix("neofetch", "7.1.0-2.1", "6ba8f6daf1066d21e91020f85764403d264e870d63bcb93f17f5bf9d1153720e", arch = "any",
    needs = ["bash"],
    description = "A CLI system information tool written in BASH that supports displaying images.")
artix("neovide", "0.17.7-1", "db42651986c92387e55297cea4e0d7f0e7bc29bae2007e06f08d1bcd00a977eb",
    needs = ["libgcc", "libstdc++", "fontconfig", "freetype2", "glibc", "hicolor-icon-theme", "libglvnd", "libjpeg-turbo", "libxkbcommon", "neovim", "sndio", "libpng", "harfbuzz", "icu", "expat", "zlib"],
    description = "No Nonsense Neovim Client in Rust")
artix("netstandard-targeting-pack", "1:2.1.0-2", "bef481b7a0fb2411b38ad87b42da18322a125856c7cb9cbb85d152954744406f", arch = "any",
    description = "The .NET Standard targeting pack")
artix("newsraft", "0.38-2", "16e63132f69264dcb333a4a2770b0267653890921b2647fccf542f69da0d1d4a",
    needs = ["sqlite", "curl", "expat", "gumbo-parser"],
    description = "Feed reader with text-based user interface")
artix("nicotine+", "3.3.11-1", "906a5606130ddfe853fcd583aa837ff81468791e54699b62ec48e67b84c59420", arch = "any",
    needs = ["gdk-pixbuf2", "glib2", "gtk4", "gobject-introspection-runtime", "pango", "python", "python-gobject"],
    description = "Soulseek music-sharing client, written in python")
artix("nim", "2.4.2-1", "f3baebac07d5fa8d14a713354f538a8ff524c2170c01a576e2013c644e7cebda",
    needs = ["bash", "gcc", "libgcc", "glibc", "pcre"],
    description = "Imperative, multi-paradigm, compiled programming language")
artix("nitrux-icon-theme", "3.5.4-1", "95397643ea9d05b59d4deb4d50386dd0e427f672911751c15566843810f9e6bd", arch = "any",
    needs = ["librsvg"],
    description = "New squared icon set for Linux that sports clean lines, smooth gradients, and simple icon logos")
artix("nl-ease", "0.0.1-1", "39714878e28e787ceef554f1c7a11775538b8b041f6c921fde4fb6b21e0cab3d",
    needs = ["moksha"],
    description = "A tool to easily set the night light")
artix("nlopt", "2.11.0-2", "3fcd92b1d7dda9bd3b5bb36856c9b51f16fc9b080d4456df0290cfa3205c996d",
    needs = ["glibc", "libgcc", "libstdc++"],
    description = "Nonlinear optimization library")
artix("noctalia", "5.6.0-1", "1a53be1ddc75cf3e454a5d8838656760ed9486bcde4a83a1427fbcce903c8bdc",
    needs = ["bash", "cairo", "curl", "fontconfig", "freetype2", "git", "glib2", "glibc", "harfbuzz", "hicolor-icon-theme", "jemalloc", "libgcc", "libglvnd", "libical", "libjxl", "libpipewire", "libqalculate", "librsvg", "libsecret", "libsndfile", "libsodium", "libstdc++", "libwebp", "libwireplumber", "libxkbcommon", "libxml2", "md4c", "pam", "polkit", "pango", "sdbus-cpp", "tomlplusplus", "wayland"],
    description = "A sleek, customizable desktop shell crafted for Wayland")
artix("nsd", "4.15.3-2", "fca281a696d5fbc7c138b1cf0f4b7019831bf22484d6074b7d02b973e6a4a91a",
    needs = ["openssl", "libevent", "fstrm", "protobuf-c"],
    description = "Authoritative only, high performance and simple DNS server")
artix("nsd-dinit", "20211102-4", "d756fcb226b0a51b48dcf3ab88921cedf2481a12c1af3a239fa740c76e5ee05f", arch = "any",
    needs = ["nsd"],
    description = "dinit service scripts for nsd")
artix("nsd-openrc", "20261208-1", "1a36c856f2286b39e67b1dda8b19992babf9056dcb5e8da02fa652df6e990f2e", arch = "any",
    needs = ["nsd"],
    description = "nsd OpenRC init")
artix("nsd-runit", "20200925-2", "54ca2d878a1c859e9df62d984c76acecfa62e770b4cbfc685f36bd77c8253433", arch = "any",
    needs = ["nsd"],
    description = "Runit service script for nsd")
artix("nsd-s6", "20261202-1", "6063d3473394a51f0bd085a45ef54ae70b92915d2509da23b398e33a59020962", arch = "any",
    needs = ["nsd", "s6-base"],
    description = "s6-rc service scripts for nsd")
artix("numix-icon-theme", "1.0.1-1", "a7d97ff7f0869430f0fa2941ae51c45208e24d4c33225f9e391a20d2f6aac74f", arch = "any",
    needs = ["gtk-update-icon-cache"],
    description = "Base icon theme from the Numix project")
artix("nushell", "0.117.0-2.1", "de444c551c39d7bab3720adff1c45e43334742a47df6094ab72a410d4978a5ad",
    needs = ["curl", "glibc", "libgcc", "libgit2", "libssh2", "openssl", "sqlite", "zstd"],
    description = "A new type of shell")
artix("nut", "2.8.5-3", "b77a89df4ac3026171d1fe2a1e752285a0d3eebef4576e748e408ffa3cc8be76",
    needs = ["glib2", "glibc", "libgcc", "libmodbus", "libstdc++", "libtool", "libusb", "neon", "net-snmp", "openssl", "bash"],
    description = "A collection of programs which provide a common interface for monitoring and administering UPS, PDU and SCD hardware")
artix("nvidia-580xx", "580.196.11-1", "6093090d7c3b68dfb6ca0d433a7516d95c8ec916774b3b9bff97fbb27a177e8c",
    needs = ["linux", "nvidia-utils", "libglvnd"],
    description = "NVIDIA kernel modules")
artix("nvidia-580xx-dkms", "580.196.11-1", "9e01799f5c5ff1e0798ab44667a265097a1d7a2b62a6ea60e3378bceac65a311",
    needs = ["dkms", "nvidia-580xx-utils", "libglvnd"],
    description = "NVIDIA kernel modules - module sources (580xx)")
artix("nvidia-580xx-settings", "580.196.07-1", "2759f20d10adebea9d72d22cc6addbcc9bc3da34cc8244b9c486322ab38b4b47",
    needs = ["jansson", "gtk3", "libxv", "libvdpau", "nvidia-utils", "libxnvctrl-580xx"],
    description = "Tool for configuring the NVIDIA graphics driver (580xx)")
artix("nvidia-580xx-utils", "580.196.11-1", "899c1306fb09a8987dd975e100dcd4460344bc69556dddef87638dd295f79008",
    needs = ["libglvnd", "egl-wayland", "egl-wayland2", "egl-gbm", "egl-x11"],
    description = "NVIDIA drivers utilities (580xx)")
artix("nvidia-settings-beta", "590.48.01-1", "8ea3ae16a8afefcb63c6ceaf390963e8871f3c9ad6ec5afa0b4e81973904c5c6",
    needs = ["at-spi2-core", "cairo", "glib2", "glibc", "gdk-pixbuf2", "gtk3", "hicolor-icon-theme", "libx11", "libxext", "nvidia-utils-beta", "pango", "wayland"],
    description = "Tool for configuring the NVIDIA graphics driver (beta version)")
artix("nvidia-utils-beta", "590.48.01-1", "bc7f80f6042f21607326ef355baf8501144ed4320437c43627c178c3b565e941",
    needs = ["bash", "egl-gbm", "egl-wayland", "egl-x11", "gcc-libs", "glibc", "libglvnd", "libx11", "libxext", "openssl"],
    description = "NVIDIA drivers utilities (beta version)")
artix("nvm", "0.40.8-1", "e31b1912203cc1fac8e4b532b01cd4c3a493e86351fe6692579083e178daa389", arch = "any",
    description = "Node Version Manager - Simple bash script to manage multiple active node.js versions")
artix("nwg-hello", "0.5.1-1", "13580d6ea6e5096a3d823cee8fbd8cb519f473167b85fae6d977bab58ddd7f33", arch = "any",
    needs = ["greetd", "python", "python-gobject", "gtk3", "gtk-layer-shell", "gnome-themes-extra"],
    description = "GTK3-based greeter for greetd written in python")
artix("nwg-look", "1.2.1-1", "3fa397ba9fd78f0d3e6193e6d122ebda4fa4ce33344858bdbf190a1a4636790b",
    needs = ["glibc", "gtk3", "at-spi2-core", "cairo", "fontconfig", "freetype2", "gdk-pixbuf2", "glib2", "harfbuzz", "pango", "zlib", "xcur2png"],
    description = "GTK settings editor adapted to work on wlroots-based compositors")
artix("nyx", "2.1.0-10", "d0b1453e60017644046078ff6916a82b0e38561cf388e593f45829e9868b5015", arch = "any",
    needs = ["python", "python-stem", "net-tools", "procps-ng", "lsof"],
    description = "Command-line status monitor for tor")
artix("obconf-qt", "0.16.6-1", "0ef85a82cc23e5e5cf4bce87d2b0064062c3381376eeff0a3293a0efa4facab5",
    needs = ["hicolor-icon-theme", "openbox", "qt6-base"],
    description = "Openbox configuration tool. Qt port of ObConf")
artix("obfuscate", "0.0.10-3", "5b9f82935bb0305fea9609278d38a8676836638f099493574d6e713ddcabd115",
    needs = ["dconf", "glib2", "glibc", "graphene", "gtk4", "hicolor-icon-theme", "libadwaita", "libgcc"],
    description = "Censor private information from any image")
artix("obs-studio", "33.0.3-1", "7656186e12a89b5ca4699f28ab2575c2742fc4bc27cc06d4319dfb9ef2ec7b17",
    needs = ["alsa-lib", "cef", "curl", "ffmpeg", "fontconfig", "freetype2", "glib2", "glibc", "hicolor-icon-theme", "jack2", "jansson", "libdatachannel", "libdrm", "libfdk-aac", "libgcc", "libglvnd", "libpipewire", "libpulse", "libstdc++", "libva", "libvpl", "libx11", "libxcb", "libxkbcommon", "luajit", "mbedtls3", "pciutils", "python", "qrcodegencpp-cmake", "qt6-base", "qt6-svg", "rnnoise", "speexdsp", "artix-archlinux-support", "util-linux-libs", "v4l-utils", "wayland", "x264", "zlib"],
    description = "Free, open source software for live streaming and recording")
artix("obs-studio-plugin-browser", "32.2.2-1", "4ec4df3ab936839b82f9120461e95d02db392657c73bfe34992cef4c80fbd377",
    needs = ["cef", "glibc", "libgcc", "libstdc++", "libx11", "obs-studio", "qt6-base"],
    description = "CEF-based OBS Studio browser plugin")
artix("obsidian-icon-theme", "4.15-3", "64a9d2a63ba3d8b4db6c89938b4513b7b699b7f565517de11d391087c94ffa0f", arch = "any",
    description = "Obsidian icon theme")
artix("octave", "11.3.0-1", "db3036230279ea330e8b32a151142b2d152b3f1b84e2edc3948343f7f7374633",
    needs = ["fftw", "curl", "graphicsmagick", "glpk", "hdf5", "qhull", "arpack", "glu", "ghostscript", "sundials", "gl2ps", "qscintilla-qt6", "libsndfile", "qt6-5compat", "qt6-tools", "qrupdate", "pcre2"],
    description = "A high-level language, primarily intended for numerical computations")
artix("octopi", "0.19.0-1", "449fac4e95d439d7549edbf2d0a0010549f06b376454ebc55114c5958e439bb5",
    needs = ["glibc", "libgcc", "libstdc++", "qt6-base", "qt6-multimedia", "qtermwidget", "liboctopi", "pacman", "pacman-contrib", "qt-sudo"],
    description = "This is Octopi, a powerful Pacman frontend using Qt libs")
artix("octopi-notifier", "0.19.0-1", "7384a428b6302b3e605de34ebfed0390d0c2960dd7e81b881e8a8f4541e469cd",
    needs = ["glibc", "libgcc", "libstdc++", "qt6-base", "qt6-multimedia", "qtermwidget", "liboctopi", "pacman", "octopi", "kstatusnotifieritem"],
    description = "This is Octopi, a powerful Pacman frontend using Qt libs (notifier)")
artix("ofono", "1.31-3", "f17f4030fbf0aeb075bd6f83d609d465fc183820255b805743b790cb7adc110a",
    needs = ["bluez", "dbus", "glib2", "udev", "mobile-broadband-provider-info"],
    description = "Infrastructure for building mobile telephony (GSM/UMTS) applications")
artix("ofono-openrc", "20210119-2", "5879f0fed0c9d19d754cbac8acd787de1a02c9602e27041f9db213067a323202", arch = "any",
    needs = ["ofono"],
    description = "Infrastructure for building mobile telephony (GSM/UMTS) applications support for OpenRC Init")
artix("ofono-runit", "20210119-1", "89f1c68eb4399a80b338635f06cee9453f489bffa78a32f2db88da5ae55f6f84", arch = "any",
    needs = ["ofono", "bash"],
    description = "Infrastructure for building mobile telephony (GSM/UMTS) applications support for Runit Init")
artix("ofono-s6", "20210119-1", "f612e169fb9554c9a3f8d74b7745b369fe04ff7d334f297526b0d0d7b04d6c93", arch = "any",
    needs = ["ofono", "bash"],
    description = "Infrastructure for building mobile telephony (GSM/UMTS) applications support for s6 Init")
artix("onioncircuits", "0.7+2+g4c620c7-1", "8aa8df88680990214a6805b84c1a9bb64ca619e5350865ba7634251eae279203", arch = "any",
    needs = ["tor", "hicolor-icon-theme", "python", "python-gobject", "python-stem", "gobject-introspection", "python-pycountry"],
    description = "GTK application to display Tor circuits and streams")
artix("onionshare", "2.7.3-1", "d2aa17cd2352371b600aab254bb68e4ab2b217e78c5a072fb0ad25d06824969d", arch = "any",
    needs = ["hicolor-icon-theme", "pyside6", "python", "python-cffi", "python-colorama", "python-eventlet", "python-flask", "python-flask-compress", "python-flask-socketio", "python-gevent", "python-gevent-websocket", "python-gnupg", "python-packaging", "python-psutil", "python-pynacl", "python-pysocks", "python-qrcode", "python-requests", "python-setuptools", "python-stem", "python-unidecode", "python-urllib3", "python-waitress", "python-werkzeug", "tor"],
    description = "Share a file over Tor Hidden Services anonymously and securely")
artix("openbox", "3.6.1-14", "98a8aaffa2c1d6eef9a2c4b105949c986d02d34fdebdbfb14ccacf006be737c5",
    needs = ["startup-notification", "libxml2", "libxinerama", "libxrandr", "libxcursor", "pango", "imlib2", "librsvg", "libsm"],
    description = "Highly configurable and lightweight X11 window manager")
artix("opencl-nvidia-580xx", "580.196.11-1", "b1c935c963c7b626e4a56b8c07d9dfe17508bff54d448a9b13f3e5642bdc4796",
    needs = ["zlib"],
    description = "OpenCL implemention for NVIDIA (580xx)")
artix("opencl-nvidia-beta", "590.48.01-1", "41e1ad52b6b2cb22d8c28e49841d7e7a31258297267d485cea5af33bb4fffee5",
    needs = ["glibc", "nvidia-utils-beta", "zlib"],
    description = "OpenCL implemention for NVIDIA (beta version)")
artix("openfire", "5.1.2-1", "1a8f3f6200c25bda338fcb635893ab719945f0a86592c54d22051426411bd5bb", arch = "any",
    needs = ["jdk-openjdk"],
    description = "High performance XMPP (Jabber) server.")
artix("openfire-dinit", "20211102-4", "a234a0cc56d79add609059bed3f41f7ee2bc13c3749a485c1b5f6a186bca7df5", arch = "any",
    needs = ["openfire"],
    description = "dinit service scripts for openfire")
artix("openfire-openrc", "20261208-1", "a79a6e3d648d6583ed8dba6e744958fae5eae2082606049f8b2a622832cf86a2", arch = "any",
    needs = ["openfire"],
    description = "openfire OpenRC init")
artix("openfire-runit", "20200704-2", "d7e763d0b5af05f46a11d458be990c675226f9a6589c8acc293a4ae63377bb12", arch = "any",
    needs = ["openfire"],
    description = "runit service scripts for openfire")
artix("openfire-s6", "20261202-1", "24bbb36667bace90f56746670385e49593e44c002be614a30bbb230e698e7db6", arch = "any",
    needs = ["openfire", "s6-base"],
    description = "s6-rc service scripts for openfire")
artix("openntpd", "7.9p1-1", "37124b67c45b33ec0e84c26b446ece1b88243656d00201f6df2eb62512265d47",
    needs = ["glibc", "libretls"],
    description = "Free, easy to use implementation of the Network Time Protocol")
artix("openntpd-dinit", "20211025-4", "1601e9eed7adb5e50da1287ebec3ce0d1274d226698606d68a37054fbd231f51", arch = "any",
    needs = ["openntpd"],
    description = "dinit service scripts for openntpd")
artix("openntpd-openrc", "20261208-1", "05d91ef6dc920cc680b5f3504d0b51058e0f49dcf74f69c2ab216e2dca68edbd", arch = "any",
    needs = ["openntpd"],
    description = "OpenRC openntpd init script")
artix("openntpd-runit", "20220306-1", "24b5c94afde7127b9a8528d01ccc345eea3a52babbf8bf7b3967b783b21ab166", arch = "any",
    needs = ["openntpd"],
    description = "Runit service script for openntpd")
artix("openntpd-s6", "20261202-1", "3529149dc2aa5d52ea7c4331314180b3b6e8ebb1111919ce1c9162e4e6e087da", arch = "any",
    needs = ["openntpd", "s6-base"],
    description = "s6-rc service scripts for openntpd")
artix("openrct2", "0.5.8-1", "dbc2e8dafffb68da751bb77d1165044ecfe1514f6dcf12f11dfc9fdfc41f903e",
    needs = ["hicolor-icon-theme", "sdl2-compat", "curl", "speexdsp", "fontconfig", "libpng", "openssl", "libzip", "icu", "benchmark", "flac", "libvorbis"],
    description = "Open source re-implementation of Roller Coaster Tycoon 2 (requires full copy of the game)")
artix("opensc", "0.27.1-3", "f28dead5aac40633f32f32e060ac84656935a9bb9ba2f974012a68b065a3426a",
    needs = ["glib2", "openpace", "pcsclite"],
    description = "Tools and libraries for smart cards")
artix("openshot", "4.1.1-1", "3c0f263e1663874ce8d9ea6ee77d333740a182177c466f4953da338588f8a2f6", arch = "any",
    needs = ["ffmpeg", "hicolor-icon-theme", "libopenshot", "libopenshot-audio", "python", "python-pyqt6", "python-pyzmq", "python-requests", "python-certifi", "python-defusedxml", "python-distro", "python-numpy", "python-opengl", "python-pillow", "qt6-base", "qt6-svg", "qt6-scxml"],
    description = "An award-winning free and open-source video editor")
artix("opensips", "4.0.3-1", "6d8b0c967265f7e6432e49f517d0f73eeb03c3ca96f2a33df866d5e21374f37c",
    description = "An Open Source SIP Server able to act as a SIP proxy, registrar, location server, redirect server ...")
artix("opensips-dinit", "20230907-2", "184f6d7cb7aad2e43fb86413063ada48708c8e35c8ce97d0c48c77c2105ce713", arch = "any",
    needs = ["opensips"],
    description = "dinit service scripts for opensips")
artix("opensips-openrc", "20261208-1", "6e5cda90d71367e9dbe193386581584564e0d38d1ba674c55a4ec5de5b30cd4e", arch = "any",
    needs = ["opensips"],
    description = "opensips OpenRC init")
artix("opensips-runit", "20210407-2", "d4ad3b206766654b156256e846ba3a591560f8306158dae46324fd62f76ed382", arch = "any",
    needs = ["opensips"],
    description = "Runit service script for opensips")
artix("opensips-s6", "20261202-1", "e9aed26ea194a02bf5ec218537097c8c6c3222e30d2f60e4181521639910638b", arch = "any",
    needs = ["opensips", "s6-base"],
    description = "s6-rc service scripts for opensips")
artix("opensmtpd-filter-rspamd", "0.1.9-1", "8ad9d6098a0162d474859dd4aec2c9109db684c26a1dfa9d87710b4dfb37b457",
    needs = ["glibc", "rspamd"],
    description = "OpenSMTPD filter integration for Rspamd")
artix("opensnitch", "1.7.2-4.1", "8fc0140c62a21418570110182eca5d92cb56dd91ccb2b528182e83620efa91b3",
    needs = ["glibc", "hicolor-icon-theme", "libnetfilter_queue", "libnfnetlink", "python", "python-grpcio", "python-protobuf", "python-slugify", "python-pyqt5", "python-pyinotify", "python-notify2", "python-packaging"],
    description = "A GNU/Linux application firewall")
artix("opensnitch-openrc", "20250117-1", "602c874540c0c9dcc853b935615456bdf584c00f39ee62e11dc351e1974fde8f", arch = "any",
    needs = ["opensnitch"],
    description = "OpenRC opensnitch init script")
artix("openssl-1.1", "1.1.1.w-9", "39ff462e6440e8bce56d7ce03c790915b76c1e6fc489fff7b27b4582e1e2be67",
    needs = ["glibc"],
    description = "The Open Source toolkit for Secure Sockets Layer and Transport Layer Security")
artix("opentracker", "1.0-3.1", "f1d8acda92e803ce276799aad133fce994d88aff861e6fe4b4882d8f66f6018a",
    needs = ["glibc", "zlib"],
    description = "A free and open torrent tracker")
artix("orage", "4.20.4-1", "e9cc404196c1bf428019a4b7cc097e870c98bb4bdcb2d677b1e9223d6eeea893",
    needs = ["glib2", "libxfce4ui", "libnotify", "libical"],
    description = "A simple calendar application with reminders for Xfce")
artix("osdlyrics", "0.5.15-4", "c71eb6b6ce02ea300789f7f434c9ed9ddec5ebffbbda976d9353f80878467874",
    needs = ["gtk2", "dbus-glib", "curl", "libnotify", "libmpd", "xmms2", "desktop-file-utils", "hicolor-icon-theme", "sqlite", "python", "python-pycurl", "python-dbus", "python-chardet", "python-gobject", "libappindicator-gtk2"],
    description = "A lyric show compatible with various media players")
artix("otf-atkinsonhyperlegiblemono-nerd", "3.5.1-2", "92a43032f5f66b276d6db14449d5d596fd5333fa087d8cae1a96aab50c8610f8", arch = "any",
    description = "Patched font Atkinson Hyperlegible Mono from nerd fonts library")
artix("otf-aurulent-nerd", "3.5.1-2", "9498440b538d4c96f369b2ac9fe1eae67880de448be2092b85ec98a014e62141", arch = "any",
    description = "Patched font Aurulent Sans Mono from nerd fonts library")
artix("otf-codenewroman-nerd", "3.5.1-2", "5712f53e3b7d29e4942671457e9af018d93d7817b9bd4b7315c5068f7ebddf9b", arch = "any",
    description = "Patched font Code New Roman from nerd fonts library")
artix("otf-comicshanns-nerd", "3.5.1-2", "d448d835fb06abf0657b2b7fece2fd3c77ce68ee58502e7cbd11d7a1a7c16c6a", arch = "any",
    description = "Patched font Comic Sans (Comic Shanns) from nerd fonts library")
artix("otf-commit-mono-nerd", "3.5.1-2", "ff1ccb2afd5714e462137464e18743a16df401631319cfd242ed980aa42c0884", arch = "any",
    description = "Patched font Commit Mono from nerd fonts library")
artix("otf-droid-nerd", "3.5.1-2", "c6dd96f6b3df906427a42024e1a53b832a9c5ad413c6cc654373353330d55da8", arch = "any",
    description = "Patched font Droid Sans Mono from nerd fonts library")
artix("otf-firamono-nerd", "3.5.1-2", "ef852d3fe8f6c207f5fc4c2dcb0197dc03fcc593208217bbad55f167d3b57010", arch = "any",
    description = "Patched font Fira (Fura) Mono from nerd fonts library")
artix("otf-font-awesome", "7.3.1-1", "a497148190013a66f5b7e51fdbe9c92370b5c144f81c42bc78fb5d6382ac44d6", arch = "any",
    description = "Iconic font designed for Bootstrap - otf format")
artix("otf-geist-mono-nerd", "3.5.1-2", "04378bc25e070fdad0495cc0a9892bc5a30ee1670a04b4d20a46f8e191fc0ddb", arch = "any",
    description = "Patched font Geist Mono from nerd fonts library")
artix("otf-hasklig-nerd", "3.5.1-2", "327a421e7badda36ac21c8be4ce82d4d1b23676d9a55876a53a05296f774ef74", arch = "any",
    description = "Patched font Hasklig (Hasklug) from nerd fonts library")
artix("otf-hermit-nerd", "3.5.1-2", "9d99c6b7715743ab49022dfb655e96df7621a4234caabbce5a52234ec093930c", arch = "any",
    description = "Patched font Hermit from nerd fonts library")
artix("otf-monaspace-nerd", "3.5.1-2", "660b9db0972e2e7bbdd5ec650628e88be228f502072a4c87add332380829967e", arch = "any",
    description = "Patched font Monaspace (Monaspice) from nerd fonts library")
artix("otf-opendyslexic-nerd", "3.5.1-2", "18f8aecea7df76228463e50bd1fefb10ffb70f06fb791564db0f9372a1b27fd1", arch = "any",
    description = "Patched font OpenDyslexic from nerd fonts library")
artix("otf-overpass-nerd", "3.5.1-2", "d45ab6d8243131e332775378de37af1c78d71ebcf263999728b07ed47d7a7b9c", arch = "any",
    description = "Patched font Overpass from nerd fonts library")
artix("ouch", "0.8.3-1", "043b1847617e34a73032239db270e79af19c1d31a301c4af843b5f2192dde83e",
    needs = ["bzip3", "glibc", "libgcc", "libstdc++", "zstd"],
    description = "A command line utility for easily compressing and decompressing files and directories")
artix("oxipng", "10.2.1-1", "0b63595f39665f95ee86553a299349d1ab17427d9ea68d488cca91f3445d51b2",
    needs = ["libgcc", "glibc"],
    description = "A lossless PNG compression optimiser")
artix("p8-platform", "2.2.0-1", "620e7e02cf604785000c5ea72c65861cd62fb5904944d22663488ddec63be5e5",
    needs = ["glibc", "libgcc", "libstdc++"],
    description = "Platform support library used by libCEC and binary add-ons for Kodi")
artix("pacifica-icon-theme", "0.4.1-1.3", "83aafce5e852aaa6663c131d2143601daa8aefcc5ec23fcfd25fb9208aec0d6b", arch = "any",
    needs = ["elementary-icon-theme"],
    description = "Pacifica icon theme by bokehlicia")
artix("package-query", "1.12.2-1.4", "85f3343b52d315642d7ff584c02fc747db5478ccf118ea3471035a910ef66ecb",
    needs = ["pacman", "yajl"],
    description = "Query ALPM and AUR")
artix("packer", "1.16.3-1", "aca6744380873ad3e66e6b4e617b79259387223dffb0bf393156b16e8c2ea7b9",
    needs = ["glibc"],
    description = "tool for creating machine images for platforms from a single source configuration")
artix("pacman-static", "7.1.0.r9.g54d9411-6", "d7d5138ee76ff66e35afc8d2caa6cfd9e7a52a64d285102935da5d5f1867a457", file = "pacman-static-7.1.0.r9.g54d9411-6-x86_64.pkg.tar.xz",
    needs = ["pacman"],
    description = "Statically-compiled pacman (to fix or install systems without libc)")
artix("pam_mount", "2.23-2", "5b9df47944560c7f2047c83e382376769588ddad6c5fe1cdb3aeae1f2e03e22f",
    needs = ["cryptsetup", "glibc", "libhx", "libxml2", "openssl", "pam", "pcre2", "util-linux-libs"],
    description = "A PAM module that can mount volumes for a user session")
artix("pamac", "11.7.5-1", "d49246a497374cab5b5607c966d2be7df55d37fd24e6dcb5dc415f3704a4e69b",
    needs = ["gdk-pixbuf2", "glib2", "glibc", "gtk3", "gtk4", "libadwaita", "libnotify", "libpamac"],
    description = "A Gtk3 frontend, Package Manager based on libalpm with AUR and Appstream support")
artix("pamixer", "1.6-4", "3a73f08ddc136646b68de068c7f436fc4821fd7a9f214a90f3cca2d02b1ff2e3",
    needs = ["glibc", "libgcc", "libpulse"],
    description = "Pulseaudio command-line mixer like amixer")
artix("paper-icon-theme", "1.5.0-3", "af94c5d1d1d64dd27971d479278ba070de19bf514745bd238bf39e6e36f537d3", arch = "any",
    needs = ["gtk-update-icon-cache"],
    description = "Paper is an open source desktop theme and icon project by Sam Hewitt")
artix("parole", "4.20.0-1", "fc759a3782d80d76fef368497f35ade92be13588e04592f4158a5c71ce8a2119",
    needs = ["dbus-glib", "gst-plugins-base", "gst-plugins-good", "libnotify", "libxfce4ui"],
    description = "Modern media player based on the GStreamer framework")
artix("pavucontrol-qt", "2.5.1-1", "7891d3cebd7882ed023330ab7a37bd791f4f0c73bf9006d16996f149a34419d8",
    needs = ["pulse-native-provider", "qt6-base"],
    description = "A Pulseaudio mixer in Qt (port of pavucontrol)")
artix("pcmanfm", "1.4.0-2", "144a8f0e338375f9ae5ebb23f6428c270075311f8b2d3948c2200d136cbfdece",
    needs = ["at-spi2-core", "cairo", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "libfm", "libfm-gtk3", "libx11", "lxmenu-data", "pango"],
    description = "Extremely fast and lightweight file manager")
artix("pcmanfm-gtk2", "1.4.0-1", "c265947f78c997adfe86a78116418e75aea81d43f8b8bf71181818ac0196c151",
    needs = ["at-spi2-core", "cairo", "gdk-pixbuf2", "glib2", "gtk2", "libfm", "libfm-gtk2", "libx11", "lxmenu-data", "pango"],
    description = "Extremely fast and lightweight file manager, GTK2 version")
artix("pcmanfm-qt", "2.5.0-1", "0fecba30cbbde4d389ad8b1ad36be2934ef68874d1def4be4ed48e25a2569eef",
    needs = ["desktop-file-utils", "libfm-qt", "layer-shell-qt"],
    description = "The LXQt file manager, Qt port of PCManFM")
artix("pdfjs", "6.5.438-1", "1c7e9f8b62df69deb561f0f09eaf28a3b3c7b04eaf0480888fbb4273acc0e75e", arch = "any",
    description = "PDF reader in javascript")
artix("pdnsd", "1.2.9.a-16", "9049bd7edb8ae88193209864bb09cb8cc3c3c67a0c5944b61600bcd0f60874e6",
    description = "Proxy DNS server with permanent caching")
artix("pdnsd-dinit", "20211102-4", "a7f0fbe2292560ccc719909d2ab9a59260bcf62004c09057462c771480348ad2", arch = "any",
    needs = ["pdnsd"],
    description = "dinit service scripts for pdnsd")
artix("pdnsd-openrc", "20261208-1", "738a44571b388e9ad40bb061d03896f459d173aca275a84135476f955089590a", arch = "any",
    needs = ["pdnsd"],
    description = "OpenRC pdnsd init script")
artix("pdnsd-runit", "20180314-4", "1a8732024ee4f5ab835f6bfed4e00d53eba48058a54700a96ffc1d14c23bcb23", arch = "any",
    needs = ["pdnsd"],
    description = "Runit service script for pdnsd")
artix("pdnsd-s6", "20261202-1", "d2c4bf631da6dbafbd0bfa5a986199d72663cccb7112f490f352b34da15315de", arch = "any",
    needs = ["pdnsd", "s6-base"],
    description = "s6-rc service scripts for pdnsd")
artix("peek", "1.5.1-5", "3b1d32f605531afd5801d97698a2501049a8d0e84595037a4a8b43be1240d27d",
    needs = ["gtk3", "libkeybinder3", "ffmpeg", "which"],
    description = "Simple screen recorder with an easy to use interface")
artix("peg", "0.1.19-1.1", "aec9c40f4ab83f9c09a2c2054c875e5903671450fceb19a0676eb4bbfb0ee948",
    description = "recursive-descent parser generators for C")
artix("pekwm", "0.4.4-1", "ed3f82f2d86c3280388e6e49f59afec45a908117eddee369d6a6cb49d1dd8c93",
    needs = ["curl", "libjpeg-turbo", "libpng", "libxft", "libxinerama", "libxpm", "libxrandr", "artix-archlinux-support"],
    description = "Tabbed X11 window manager")
artix("perl-autovivification", "0.18-13", "07cd8deaa696ed3341745e3727b18b53edcd965c6b48a1aba7f31d482732f7fc",
    needs = ["perl"],
    description = "Lexically disable autovivification.")
artix("perl-business-isbn", "3.014-1", "bde0050b99b6dfc6f626576741d30c352bfdd58f3d69d102e6ff2d6dfd676fd0", arch = "any",
    needs = ["perl", "perl-business-isbn-data"],
    description = "Perl package to deal with International Standard Book Numbers")
artix("perl-business-isbn-data", "20261128.001-1", "da0ae1b1e2dd2887d6908c1d7feeee8b8d9bb202a1db45bf760f19bf15ef9b55", arch = "any",
    needs = ["perl"],
    description = "Data pack for Business::ISBN")
artix("perl-business-ismn", "1.205-3", "04775dfa9fe941deac6a63f2db7bd8fba5a0925bef0a209742f60530304bee91", arch = "any",
    needs = ["perl", "perl-tie-cycle"],
    description = "Perl package to work with International Standard Music Numbers")
artix("perl-business-issn", "1.008-3", "8b773566921ef422e16f289bd76c9ed6a458568ee6c68fd59c35290310de449d", arch = "any",
    needs = ["perl"],
    description = "Perl package to work with International Standard Serial Numbers")
artix("perl-cairo-gobject", "1.005-6.1", "145d86b2c952917bbc8603a796dd69c051ce5d883157710c84c8c254eca6a4f6",
    needs = ["glib-perl", "cairo-perl"],
    description = "Integrate Cairo into the Glib type system")
artix("perl-class-accessor", "0.51-4", "a4fc9f2e37447ec500bc90b037d532c226cacfa72c5947eb570d6d702a0debbd", arch = "any",
    needs = ["perl"],
    description = "Automated accessor generation")
artix("perl-config-grammar", "1.13-6", "a805f6b1eb158d2cd98bf3ab86121d6b75be50b1c33274bf4aa367af050650ce", arch = "any",
    needs = ["perl"],
    description = "A grammar-based, user-friendly config parser")
artix("perl-convert-asn1", "0.34-6", "3ebbcaee93076aa7ebbfef0ea0d5db2965a5e0d50a571e9124b040950e2571ca", arch = "any",
    description = "Perl/CPAN Module Convert::ASN1 : Standard endecode of ASN1 structures")
artix("perl-crypt-des", "2.09-2.1", "b5f1a17ded760b22c840ab3a5502b5532c587e395b7e47359fe90ecb1fac8de4",
    needs = ["glibc"],
    description = "Perl DES encryption module")
artix("perl-curses", "1.46-2.1", "b911571a22b868421b78f71f47e9b389e1eca7fe2059ad44a18968f2a0c195bb",
    needs = ["perl", "ncurses"],
    description = "Character screen handling and windowing")
artix("perl-data-compare", "1.29-6", "81739b58a3fbe6ea77cad5b51b276e7eb385d82780b38225271f2b9e79790958", arch = "any",
    needs = ["perl-file-find-rule", "perl-clone"],
    description = "compare perl data structures")
artix("perl-data-uniqid", "0.12-15", "ef5b754ad10bdb039b98cf7759caa5c124dcdf108cee221fcc67d9435587faaa", arch = "any",
    needs = ["perl"],
    description = "Perl extension for simple generation of unique IDs")
artix("perl-datetime-calendar-julian", "0.108-1", "8698ce436adc1639b52c3a59842d586a842ec0b3381b81ef8073ce44fedb715d", arch = "any",
    needs = ["perl-datetime"],
    description = "Perl module for Dates in the Julian calendar")
artix("perl-datetime-format-builder", "1:0.83-8", "2e2b621430fe3fb20b9ed5f0ef854e401cd3442677208f990306e9aa7ebfe899",
    needs = ["perl", "perl-datetime", "perl-datetime-format-strptime", "perl-params-validate"],
    description = "Create DateTime parser classes and objects")
artix("perl-datetime-format-strptime", "1.80-2", "4ada75e4df9b1b26ebdd6b20af5a8a4288735cd0b1b88c804a1b60de30e90ecf", arch = "any",
    needs = ["perl-datetime", "perl-datetime-locale", "perl-datetime-timezone", "perl-params-validate", "perl-package-deprecationmanager"],
    description = "Parse and Format DateTimes using Strptime")
artix("perl-file-mimeinfo", "0.37-1", "10faf0b4c5abcd835352eed390ab7098b111346c88f8a43c1774aaddaa684240", arch = "any",
    needs = ["perl-encode-locale", "perl-file-basedir", "perl-file-desktopentry", "shared-mime-info"],
    description = "Determine file type, includes mimeopen and mimetype")
artix("perl-file-next", "1.18-7", "6f86343e7439aececce93f108af506b8924f66f292d85267940137af2fe42e70", arch = "any",
    needs = ["perl"],
    description = "File-finding iterator")
artix("perl-glib-object-introspection", "0.052-2.1", "77ed4aea4bf4fcb1389befdfe923a81b6c8f1854a5fda40be6b360d7e6976ee2",
    needs = ["glib-perl", "gobject-introspection-runtime"],
    description = "Dynamically create Perl language bindings")
artix("perl-gtk3", "0.038-5", "9a0844e25ab4d71fa2f469c89050e3bbaf7a5373cbc115ea75c27c82150f6404", arch = "any",
    needs = ["gtk3", "perl-cairo-gobject", "perl-glib-object-introspection"],
    description = "Perl interface to the 3.x series of the GTK+ toolkit")
artix("perl-ldap", "0.68-8", "dca70d74e8f6783388679b55e3a5b8a6a5ea7760cd4c8557c581ce9007f11914", arch = "any",
    needs = ["perl-convert-asn1", "perl-xml-sax-writer", "perl-text-soundex"],
    description = "Interface to LDAP Protocol (RFC1777)")
artix("perl-lingua-translit", "0.29-6", "51041abcc2153f1b99803f720611feb54cd11dd13a34451cb8673fda70c6062d", arch = "any",
    needs = ["perl"],
    description = "Transliteration of text between writing systems")
artix("perl-log-log4perl", "1.58-1", "fd4c2e714477e1c2b99b8d2db2f0aa66c2e2016702160e446913a7b830f1d558", arch = "any",
    needs = ["perl"],
    description = "Log4j implementation for Perl")
artix("perl-net-openssh", "0.84-5", "4c33fd7d9c0a9452d2fecad8b1331e4176ca7e14ec4f32bb6f7d5761a2b3a729", arch = "any",
    needs = ["perl"],
    description = "Perl SSH client package implemented on top of OpenSSH")
artix("perl-net-snmp", "6.0.1-15", "72ed4665b2cdda0d49f2558126a4e0ce0061f1b3fb2cf1db6a763ae2e7db0eba", arch = "any",
    needs = ["perl", "perl-digest-hmac", "perl-digest-sha1", "perl-crypt-des"],
    description = "Perl interface to SNMP")
artix("perl-net-telnet", "3.05-8", "8f6b5ef1e463b240b93a685441fdbb691234f563bd63cfd2eb6566dc195e6f29", arch = "any",
    description = "Perl/CPAN Module Net::Telnet : Interact with TELNET port or other TCP ports")
artix("perl-perl4-corelibs", "0.005-2", "781c55edcc12c40e69dc807ee9e161c58d163efc705fd20f1b4a903ddc872247", arch = "any",
    needs = ["perl", "inetutils"],
    description = "Libraries historically supplied with Perl 4")
artix("perl-perlio-utf8-strict", "0.010-6", "ab880cab8500a2e89f3fad6b22a62b260b8b68ccf5fddd0dee7d4bd0eac21c4d",
    needs = ["perl"],
    description = "Fast and correct UTF-8 PerlIO")
artix("perl-sort-key", "1.33-16", "f00a78f3727fa179d45b78ae3c6aaed4826147a4e20e9a9e725aef1bdbc411b5",
    needs = ["perl"],
    description = "Sort::Key - the fastest way to sort anything in Perl")
artix("perl-term-animation", "2.6-14", "25259494bb206a24bdf0d3a040d501f0f5d78374938ff9d3693139a37f8a220c", arch = "any",
    needs = ["perl-curses"],
    description = "Perl/CPAN Module Term::Animation")
artix("perl-test-differences", "0.73-1", "571c52a21340245f667a21b750e5bb57e38ba7c7ab949a08d88b5bd0f084067a", arch = "any",
    needs = ["perl-text-diff"],
    description = "Perl/CPAN Module Test::Differences")
artix("perl-text-iconv", "1.7-27", "af0173f55981751cc7f2ba6d3fc77f9c2879814a301fdbef35bd1ae5ca2049f9",
    needs = ["perl"],
    description = "Interface to iconv codeset conversion")
artix("perl-text-roman", "3.5-14", "b9c6bf782d91a2fb235b02def83ae5146863515309c295bc2a2fb4842e3def53", arch = "any",
    needs = ["perl"],
    description = "Allows conversion between Roman and Arabic algarisms")
artix("perl-text-soundex", "3.05-15", "da44200bc4752296e4d1b31cfe929c166edb212f9263bc623127115aaf64104c",
    needs = ["perl"],
    description = "Implementation of the soundex algorithm")
artix("perl-tie-cycle", "1.233-1", "7028e124677419010d7bf9e82b5898cc80cb4c1aed6c066de8ad16e2dff2f3ac", arch = "any",
    needs = ["perl"],
    description = "Cycle through a list of values via a scalar")
artix("perl-xml-filter-buffertext", "1.01-10", "6352dd3c131ba17274924c5189a358f23bc63e91a37e5bd2851101a5339a09e5", arch = "any",
    needs = ["perl", "perl-xml-sax"],
    description = "XML-Filter-BufferText perl module (filter to put all characters() in one event)")
artix("perl-xml-libxml-simple", "1.01-6", "e91b539ee888ac1f84c212f9b2ea113a20f7988a4d2a5633d0c1c15cfbb24975", arch = "any",
    needs = ["perl", "perl-xml-libxml", "perl-file-slurp-tiny"],
    description = "An analogue of XML::Simple using libxml")
artix("perl-xml-libxslt", "2.003000-4", "7faf53a5ca6af776f75c5cb54448c3570f8a8090f512d7ce6a44af0440ec58d5",
    needs = ["perl-xml-libxml", "libxslt"],
    description = "Interface to the gnome libxslt library")
artix("perl-xml-sax-writer", "0.57-3", "c8273678b8ccbbe2c61bb3e9b13a0cc6fb1b99a89281b4363c90a204f11cf7b2", arch = "any",
    needs = ["perl", "perl-text-iconv", "perl-xml-filter-buffertext"],
    description = "XML-SAX-Writer perl module (SAX2 writer)")
artix("pigeonhole", "2.4.5-1", "1952dc34d677337d767a6a4cc4e6a3b41ca415c477dc29b93d14491dfe89d173",
    needs = ["dovecot", "glibc"],
    description = "Sieve implementation for Dovecot")
artix("pinentry-bemenu", "0.14.0-2", "82ae463e252965aa751b4262a0699d7e19c5ec5d760dee9727a566fff76a2d4c",
    needs = ["bemenu", "libassuan", "libgpg-error", "popt"],
    description = "Pinentry based on bemenu")
artix("piper", "0.8-5", "ecea53db9b5f3d1532b8f8c27c491981ab8ba8c44be50b3ac2f82c124ed2930f", arch = "any",
    needs = ["gtk3", "python", "python-gobject", "libratbag", "python-evdev", "python-lxml", "python-cairo"],
    description = "GTK application to configure gaming mice")
artix("pix", "3.4.14-1", "2b7f3b2e77a9df87d4b499f1df2588839f093249c61fdef2ad0813bd9df89715",
    needs = ["desktop-file-utils", "librsvg", "gst-plugins-base-libs", "gsettings-desktop-schemas", "libwebp", "xapp"],
    description = "Image viewer and browser based on gthumb. X-Apps Project.")
artix("pluma", "1.28.1-4", "6de6b212eeb0958029f2508fab0cc10967ad36acfe092aab0e1e65dfba76aa0d",
    needs = ["at-spi2-core", "cairo", "dconf", "enchant", "gdk-pixbuf2", "glibc", "gtk3", "gtksourceview4", "iso-codes", "libice", "libpeas", "libsm", "libx11", "libxml2", "mate-desktop", "pango", "xenity"],
    description = "A powerful text editor for MATE")
artix("pod2man", "5.40.2-1", "927eef36604763993b5d8daa6629cace3b345d737cb826c1db10dec2cde694e4",
    needs = ["perl"],
    description = "Make pod2man easily accessible")
artix("pop-icon-theme", "3.5.1-1", "9d3195f42612ced045f0df50ef0d3cab9e1a73953cc62bd7455a725995c527b4", arch = "any",
    needs = ["adwaita-icon-theme"],
    description = "System76 Pop Icon Theme")
artix("pop-launcher", "1.12.0-1", "81c46f30b0425371776a3c94a86e415446772c940e1ba6d585e6f650fcad8ebe",
    needs = ["dbus", "fd", "glibc", "libglvnd", "libgcc", "libqalculate", "libxkbcommon", "pop-icon-theme", "bash", "xdg-utils"],
    description = "Modular IPC-based desktop launcher service")
artix("popsicle", "1.12.0-1", "644f6e4bf6e35d6efaeb6ea9fccae2174d07e4b1135efcfcf482c982c191feb7",
    needs = ["libgcc", "glibc", "hicolor-icon-theme", "libxkbcommon", "udisks2", "wayland"],
    description = "USB flasher for the COSMIC desktop environment")
artix("postgrey", "1.37-7", "57a8d6615c4a431b0ac9f5159221322fab4bd4269130f48ffd0132c64c435878", arch = "any",
    needs = ["perl", "perl-berkeleydb", "perl-io-multiplex", "perl-net-server", "perl-netaddr-ip"],
    description = "a Postfix policy server implementing greylisting")
artix("postgrey-dinit", "20211102-4", "52ba8c49ba1817d797006aa43fb673c6c35176858fa04f097e7c4c16c71e28ac", arch = "any",
    needs = ["postgrey"],
    description = "dinit service scripts for postgrey")
artix("postgrey-openrc", "20261208-1", "c49199d2521be7908937cd60d02aa32d4fd65915ed7f31dfc91a44f9e3620813", arch = "any",
    needs = ["postgrey"],
    description = "OpenRC postgrey init script")
artix("postgrey-runit", "20210407-2", "5cc1f8e876bdc027ec97d364aaf1230f3ea4729d4e0bb54560fbe9cfb466b8d0", arch = "any",
    needs = ["postgrey"],
    description = "Runit service script for postgrey")
artix("postgrey-s6", "20261202-1", "d1c93a8466752715d29ad963bc30a210e666ffd7d580e072f6957645b1796c3c", arch = "any",
    needs = ["postgrey", "s6-base"],
    description = "s6-rc service scripts for postgrey")
artix("powerdns-recursor", "5.4.9-1", "f86308ccc7702d1e042a23518e17364a3de60b88118c3b614349e39f52df9858",
    needs = ["boost-libs", "fstrm", "glibc", "gnutls", "libcap", "curl", "libgcc", "libsodium", "libstdc++", "luajit", "net-snmp", "openssl", "esysusers"],
    description = "Resolving DNS server")
artix("powerdns-recursor-dinit", "20230907-2", "ea357c501780994e76b407c6ffdc8b4e5d3f78169b3e001654f1327fca7d5440", arch = "any",
    needs = ["powerdns-recursor"],
    description = "dinit service scripts for powerdns-recursor")
artix("powerdns-recursor-openrc", "20261208-1", "664064bf0e3558aecf0dad6683c1073a4c63307db8f919188445b745c9e81f02", arch = "any",
    needs = ["powerdns-recursor"],
    description = "powerdns-recursor OpenRC init")
artix("powerdns-recursor-runit", "20200928-2", "e27b24e3febe82d22a83193947264310f11a8b84dca89af08f3e0436832ebe10", arch = "any",
    needs = ["powerdns-recursor"],
    description = "Runit service script for powerdns-recursor")
artix("powerdns-recursor-s6", "20261202-1", "8c28e2443f4e97b34537c440857e5005f3b001d0c33964937f701dba98a528a7", arch = "any",
    needs = ["powerdns-recursor", "s6-base"],
    description = "s6-rc service scripts for pdns-recursor")
artix("ppsspp", "1.20.4-4", "e81db82b205d5a01e7441ea74ab5f1e5fc6b0941500f9bde025850a764d2d617",
    needs = ["glew", "glibc", "hicolor-icon-theme", "libgcc", "libglvnd", "libpng", "libstdc++", "libzip", "miniupnpc", "openxr", "ppsspp-assets", "sdl2-compat", "sdl2_ttf", "snappy", "zlib", "zstd"],
    description = "A PSP emulator written in C++")
artix("ppsspp-assets", "1.20.4-4", "a46cc1a55a29be29de07e42828a423d021384431e25d8e9db150f40e694f155a",
    description = "A PSP emulator written in C++")
artix("pptpd", "1.5.0-1", "4472e76e371c3f104795bd13f719557ae3d4d08788a01f8fc5396a0cbb44bdae",
    needs = ["ppp"],
    description = "Poptop server")
artix("pptpd-dinit", "20211105-4", "fdcb3e040486fc7053b9a8ac62bb298fbc4b244f5ba60392d4749e341efed183", arch = "any",
    needs = ["pptpd"],
    description = "dinit service scripts for pptpd")
artix("pptpd-openrc", "20261208-1", "876281299b61581bac7621b8f7e926f87b5fc2c91da7e3cdc1e2dea29af32ffa", arch = "any",
    needs = ["pptpd"],
    description = "pptpd OpenRC init")
artix("pptpd-runit", "20200704-2", "152500a0335ef0b2233467601c40302ea4815260ba4291f25e91ddab596be88d", arch = "any",
    needs = ["pptpd"],
    description = "runit service scripts for pptpd")
artix("pptpd-s6", "20261202-1", "c23f750bc14027a89e347f2e69f7444281b02964c87180bd8ad25ad89924fb44", arch = "any",
    needs = ["pptpd", "s6-base"],
    description = "s6-rc service scripts for pptpd")
artix("prismlauncher", "12.0.0-1", "18303f0d68442fb3f1ffc322347bbc0ba741fa619272cef2326d7c78680fac77",
    needs = ["glibc", "libarchive", "libglvnd", "pciutils", "qrencode", "qt6-base", "qt6-imageformats", "qt6-networkauth", "qt6-svg", "zlib", "hicolor-icon-theme", "tomlplusplus", "cmark", "libstdc++", "libgcc"],
    description = "Minecraft launcher with ability to manage multiple instances")
artix("privoxy", "4.1.0-1", "de25e912593d2d8340b6d686ab2462a1aff9f8898aec8d548b9b54f0377bc795",
    needs = ["pcre2", "zlib", "zstd"],
    description = "A web proxy with advanced filtering capabilities.")
artix("privoxy-dinit", "20211102-4", "539fffb96c862ef9bdec3e10aeeac6779ed7a056382b2366813d2c04d17eb6b3", arch = "any",
    needs = ["privoxy"],
    description = "dinit service scripts for privoxy")
artix("privoxy-openrc", "20261208-1", "98800dae0dbb6e386c1704b9abf3d1f19cdfbc7b4af28c191ff8897c64a888d8", arch = "any",
    needs = ["privoxy"],
    description = "OpenRC privoxy init script")
artix("privoxy-runit", "20180314-5", "7b5c18a5e6df11a04911999c1f50de9f62693104fa8daea071c57334f2a266c9", arch = "any",
    needs = ["privoxy"],
    description = "Runit service script for privoxy")
artix("privoxy-s6", "20261202-1", "f6fa2ed48ab271f035041670ac1cecc9ea109b7d8913341da215163eeb06bcde", arch = "any",
    needs = ["privoxy", "s6-base"],
    description = "s6-rc service scripts for privoxy")
artix("profanity", "1:0.20.0-2", "3f31f5b0916b0fa9630d9e868c7ca4ac42d62ee3cc9ca96e78209d308199ba5c",
    needs = ["expat", "glib2", "glibc", "libassuan", "curl", "libgcrypt", "libgpg-error", "gpgme", "ncurses", "libnotify", "libotr", "readline", "libsignal-protocol-c", "libstrophe", "lua"],
    description = "Console based XMPP client")
artix("profanity-gtk", "1:0.20.0-2", "0b6d23fda56b253330bd1126477d2a51dc25ef5975b164360212b32e746aac46",
    needs = ["expat", "glib2", "glibc", "libassuan", "curl", "libgcrypt", "libgpg-error", "gpgme", "ncurses", "libnotify", "libotr", "readline", "libsignal-protocol-c", "libstrophe", "lua", "cairo", "enchant", "gdk-pixbuf2", "gtk3", "libx11", "libxss", "qrencode"],
    description = "Console based XMPP client (gtk support)")
artix("profile-sync-daemon", "1:7.04-1", "4113cff9ff1e59fc3d429e21ac9f3f4e42b994d281648afa1ab4f461e95281b7", arch = "any",
    needs = ["bash", "findutils", "fuse-overlayfs", "procps-ng", "rsync"],
    description = "Symlinks and syncs browser profile dirs to RAM")
artix("prosody", "1:13.0.8-1", "0777ae06fd1054793a115bf79e7d4331ff8b5ab65404a0915541df414178320e",
    needs = ["lua54", "lua54-sec", "lua54-socket", "lua54-expat", "lua54-filesystem", "icu", "openssl"],
    description = "Lightweight and extensible Jabber/XMPP server written in Lua")
artix("prosody-dinit", "20230915-2", "5c0bbde0c76f3332ecbfa05b715b41e0b3d0117b7103ecd3bdef6347646cfc88", arch = "any",
    needs = ["prosody"],
    description = "dinit service scripts for prosody")
artix("prosody-openrc", "20261208-1", "eb3b72e19c73a0f05b28c38c48ec9c6ff33f544d3fd825c4ce0494092252f999", arch = "any",
    needs = ["prosody"],
    description = "OpenRC prosody init script")
artix("prosody-runit", "20200704-2", "84209b2ced24189f7a91d7604d9e669e91aef7f8daa2d53c7e58a7f15f7d8b88", arch = "any",
    needs = ["prosody"],
    description = "runit service scripts for prosody")
artix("prosody-s6", "20261202-1", "7623dde18b3cb60cabafeea7ef756f04d437352b4b9ffe0d87cc240e81ad0eeb", arch = "any",
    needs = ["prosody", "s6-base"],
    description = "s6-rc service scripts for prosody")
artix("protontricks", "1.14.1-1", "b8fbb9f005e20170d95433748ea9f175ac4a6279fcbbb0526f8b5f52cb7a07a2", arch = "any",
    needs = ["python", "python-pillow", "python-vdf", "winetricks"],
    description = "Run Winetricks commands for Steam Play/Proton games among other common Wine features")
artix("psi-plus", "1.5.2132-1", "372b6e136eeb6f726d4ec899f9411bf85463245118648dfdde7fc88082e6d1a7",
    needs = ["qt6-multimedia", "qca-qt6", "qt6-svg", "hunspell", "qtkeychain-qt6", "libotr", "tidy", "http-parser", "gstreamer", "gst-libav", "libxss", "libusrsctp", "libomemo-c", "libb2"],
    description = "Powerful XMPP client (Qt, C++) designed for the XMPP power users")
artix("pure-ftpd", "1.0.50-1", "660c3cadae35f199d07e24d7175cdcc70394694749a5c600059fa1fda000175f", arch = "any",
    needs = ["openssl", "mariadb-libs", "libsodium"],
    description = "A secure, production-quality and standard-conformant FTP server, focused on efficiency and ease of use.")
artix("pure-ftpd-openrc", "20211104-1", "8b769ef89d0cc142c0b32c71c18811c8fa52f719c790cd5d221d8c1a1d535e98", arch = "any",
    needs = ["pure-ftpd"],
    description = "OpenRC pure-ftpd init script")
artix("pwgen", "2.08-3", "a0b9bb0fcfdbfbddb225e152223f5269d3a070c860d26ea83d17668fbe69acaf",
    needs = ["glibc"],
    description = "Password generator for creating easily memorable passwords")
artix("pwvucontrol", "0.5.2-1", "77590b5f5be3fa8bb30f5b0dd16c577ffae5cb00d0abb104c73b30301bd89d88",
    needs = ["glib2", "gtk4", "libadwaita", "wireplumber", "libwireplumber-4.0-compat"],
    description = "Pipewire volume control")
artix("pygtk", "2.24.0-14", "3bae95748c785ad9778079f9d9ed9e4203111c3e4fd89d1739438a5a93fba4b1",
    needs = ["python2-cairo", "python2-gobject2", "gtk2", "python2-numpy", "libglade"],
    description = "Python bindings for the GTK widget set")
artix("pysolfc", "3.6.1-1", "1e672eda05ad112a97bce008a48c2ebfe2959271555c84d07e1c25fb743b8c65", arch = "any",
    needs = ["hicolor-icon-theme", "pysolfc-cardsets", "python", "python-attrs", "python-configobj", "python-pillow", "python-pygame", "python-pysol_cards", "tk"],
    description = "PySol (Fan Club edition) is an exciting collection of more than 1000 solitaire games")
artix("pysolfc-cardsets", "3.1-1", "2b128addf5a0f1e8bb8259a0c1012b500528cc680d12e89268937c10b0646e88", arch = "any",
    description = "A collection of cardsets adapted for use with PySolFC")
artix("python-cudnn-frontend", "1.34.0-1", "8a3aab1f364dba9f2d97c0dabb5a7ff260b4a5afae456db23a3111d2910a8d7e",
    needs = ["glibc", "libstdc++", "libgcc", "python", "cuda", "cudnn"],
    description = "Modern, open-source entry point to the cuDNN library")
artix("python-efl", "0.4.1.1261.gc8d7bdd-1.1", "b1388f7cc7dc473b85d2ce0ee9b8c90475155684ce2b7cc996202e786258ee92",
    needs = ["efl", "python-dbus"],
    description = "Python bindings for the Enlightenment Foundation Libraries")
artix("python-icalendar", "7.3.2-1", "1730a6f25b41d5f42a5dfa67b6c27c0808d4e4bdf90f06ba6e31ae7d6079e4c3", arch = "any",
    needs = ["python", "python-dateutil"],
    description = "A parser/generator of iCalendar files (RFC 2445)")
artix("python-jellyfin-apiclient", "1.21.0-2", "a8d1d44b07371a175e4f7f84a622a37d98abee596b1c0ef712821d969bf8c1d4", arch = "any",
    needs = ["python", "python-requests", "python-urllib3", "python-websocket-client", "python-certifi"],
    description = "Python API client for Jellyfin")
artix("python-libusbsio", "2.1.11-4", "e21935c168451f35eeca0756cce21334159e35ead9b373723f1e0285bfbdeee7",
    needs = ["libusbsio", "python"],
    description = "Library for USB-HID communication over SPI, I2C or GPIO - Python bindings")
artix("python-mpv", "1.0.8-3", "11365b09880c223ba5da7754d2c773b1d3b2af927fae9fca85a307cc5ee0ee54", arch = "any",
    needs = ["mpv", "python"],
    description = "Python interface to the awesome mpv media player")
artix("python-mpv-jsonipc", "1.5.0-2", "ec54d5d0e07353386eafeae48777cf49013e8743e935d496c26508b4cc471e3a", arch = "any",
    needs = ["python"],
    description = "Python API to MPV using JSON IPC")
artix("python-pivy", "1:0.6.11-2.1", "b26f770a4bb312c10603e8de77268463494642a4c7982afcad566219f9e4bdce",
    needs = ["glibc", "libgcc", "libstdc++", "coin", "python", "pyside6", "python-numpy", "qt6-base", "soqt"],
    description = "Python bindings to Coin3D")
artix("python-pluginbase", "1.0.1-1", "d3f517501b7675deb84397cb6f087d3ace299b457755dbdd8e5d418bd658723c", arch = "any",
    needs = ["python"],
    description = "A support library for building plugins systems in Python.")
artix("python-pyqt5-webengine", "5.15.7-2", "2f1c16cebe5b5b4a5cf1a24efc74e72731a7ba5743b4d87c7f9b5cfea2e8f97d",
    needs = ["python-pyqt5", "qt5-webengine"],
    description = "Python bindings for QtWebEngine")
artix("python-pystray", "0.19.5-7", "3ead19e886def5a7041c1e592f22ab3538d1f416fdf6bcbd1e18164838b401cf", arch = "any",
    needs = ["glib2", "python-six", "python-pillow", "python-xlib", "libappindicator-gtk3", "python-gobject", "gtk3", "python", "gobject-introspection-runtime"],
    description = "Allows to create a system tray icon")
artix("python-sphinxcontrib-newsfeed", "0.1.4-16", "4a653f18dec232f191386d0c02325b748e98a9c86fb899a731c8178532419c82", arch = "any",
    needs = ["python-sphinx"],
    description = "News Feed extension for Sphinx")
artix("python-tlsh", "4.12.0-2", "53193cffcfc2fd2a7edc452bef2ed6ab67f7d25b40c90be73b29380b9f2f6493",
    needs = ["python", "glibc", "gcc-libs"],
    description = "Fuzzy matching library that generates a hash value which can be used for similarity comparisons")
artix("python-wayfire", "3.1-1", "8513a4588d1f59e9dc79e632396c80a2bf22fbdf784bbbd97ddf978d213a7c1e", arch = "any",
    description = "wayfire compositor library")
artix("python-xapp", "3.0.6-1", "4194802afeccf0926aa659f68f50d86c08c4e32cbdf3af65c53500287ea03500", arch = "any",
    needs = ["glib2", "gtk3", "pango", "python", "python-gobject", "python-psutil", "xapp"],
    description = "Python Xapp Library")
artix("python2", "2.7.18-12", "182b0f989235af7ad3d5eb1acf8c8a11720acd527d1656110348fa9c40bf82fe",
    needs = ["bzip2", "expat", "gdbm", "libffi", "libnsl", "libxcrypt", "openssl-1.1", "sqlite", "zlib"],
    description = "A high-level scripting language")
artix("python2-cairo", "1.19.1-2", "4159b367361c3b1404a7250d2fe67aa6e8591991546e48da6098221c423092c5",
    needs = ["cairo", "python2"],
    description = "Python bindings for the cairo graphics library")
artix("python2-gobject2", "2.28.7-7.1", "7a460cf71e808a024baf2386a059e26c0d5b0c1b61076f2cc63e232a2f3b8c64",
    needs = ["glib2", "libffi", "python2"],
    description = "Legacy Python 2 bindings for GObject")
artix("python2-numpy", "1.16.6-3", "fc5c67a2bf96197ab75fd461ae7e61cbb098ab67f9ec567d67570f176af6df92",
    needs = ["cblas", "lapack", "python2"],
    description = "Scientific tools for Python 2")
artix("python2-setuptools", "2:44.1.1-2", "dba586f208014bd0f2721e50520f03a1a53cf4585a52866f4c7b2917e4315380", arch = "any",
    needs = ["python2"],
    description = "Easily download, build, install, upgrade, and uninstall Python packages")
artix("qbittorrent", "5.3.1-1", "97d6da3aa613612b38234f487451b45ad88058f65f805e3ee6257a8030d5d430",
    needs = ["glibc", "libgcc", "libstdc++", "libtorrent-rasterbar", "openssl", "qt6-base", "zlib", "qt6-svg", "hicolor-icon-theme"],
    description = "An advanced BitTorrent client programmed in C++, based on Qt toolkit and libtorrent-rasterbar")
artix("qbittorrent-nox", "5.3.1-1", "bd4ac6e83935bff28a34eb6b3e8b89cef8c50953b7ee37ee25f47b2fffa8333d",
    needs = ["glibc", "libgcc", "libstdc++", "libtorrent-rasterbar", "openssl", "qt6-base", "zlib"],
    description = "An advanced BitTorrent client programmed in C++, based on Qt toolkit and libtorrent-rasterbar, w/o gui")
artix("qbittorrent-openrc", "20261204-2", "0a1f7811b836d69ef46fa5bded5e7d7b54c1cd4f6a1e7bd2d27049f9e26c7b65", arch = "any",
    needs = ["qbittorrent-nox"],
    description = "OpenRC qBittorrent client")
artix("qdirstat", "2.0.1-1", "bdb57c9b077ab9b75c0cdcb32c6d40662d9eece527f73498315f69edf116dc43",
    needs = ["qt6-base", "qt6-5compat", "glibc", "gcc-libs", "zlib", "hicolor-icon-theme"],
    description = "Qt-based directory statistics (KDirStat/K4DirStat without any KDE - from the original KDirStat author)")
artix("qgis", "4.4.0-3", "3b644e4cac9f67b67cc1f20bee9b09b62700121f0c04e6ef6ed7db46a2264ea7",
    needs = ["abseil-cpp", "draco", "exiv2", "expat", "libgcc", "libstdc++", "gdal", "geos", "glibc", "gsl", "hdf5", "hicolor-icon-theme", "libspatialite", "libxml2", "libzip", "netcdf", "ocl-icd", "pdal", "postgresql-libs", "proj", "protobuf", "python", "python-gdal", "python-jinja", "python-numpy", "python-owslib", "python-packaging", "python-psycopg2", "python-pyqt6", "python-qscintilla-qt6", "python-yaml", "qca-qt6", "qscintilla-qt6", "qt6-3d", "qt6-5compat", "qt6-base", "qt6-declarative", "qt6-imageformats", "qt6-multimedia", "qt6-positioning", "qt6-serialport", "qt6-svg", "qt6-tools", "qt6-webengine", "qtkeychain-qt6", "qwt", "sqlite", "zlib", "zstd"],
    description = "Geographic Information System (GIS) that supports vector, raster & database formats")
artix("qgit", "2.13-1", "4de6b8db5d4556f2c831ba1bd133a7f57bbd1c4ec04362ab75d9616d6955b43d",
    needs = ["git", "hicolor-icon-theme", "qt6-5compat", "qt6-base", "qt6-svg"],
    description = "A GIT GUI viewer built on Qt/C++")
artix("qhexedit2-gui", "0.8.9-1", "365ca9476a61ecbb6c44cdbfb86753692123f559919cb0fd0dea6c24b3262d44",
    needs = ["qt5-base", "qhexedit2"],
    description = "Simple hex editor showcasing the qhexedit2 widget")
artix("qjackctl", "1.0.6-1", "f6c4211045459fc9e7a9ce941bdfcec4b8b0e8f7d4821a143bc00860f8c002c9",
    needs = ["glibc", "hicolor-icon-theme", "libgcc", "libstdc++", "qt6-base", "qt6-svg", "alsa-lib", "jack2", "portaudio"],
    description = "A Qt front-end for the JACK low-latency audio server")
artix("qmmp", "2.4.2-1", "addefeebf971dcfdec6edc887fe37ecc5d67081079a13d946ccbfc7acd779a02",
    needs = ["alsa-lib", "curl", "desktop-file-utils", "hicolor-icon-theme", "libmad", "libvorbis", "libogg", "taglib", "xdg-utils", "qt6-base", "qt6-multimedia"],
    description = "Qt based audio-player")
artix("qogir-icon-theme", "2023.06.05-1", "1a99eed5041dd19a4a0dc548e1d57d269c05770b99b6c3342140d6ecb9712a71", arch = "any",
    needs = ["hicolor-icon-theme", "gtk-update-icon-cache"],
    description = "A colorful design icon theme for linux desktops")
artix("qownnotes", "26.7.7-1", "e3db000f31ae1c0e3e5ab20dc92331ea88523e5648f9983048a1d46581cfdbcd",
    needs = ["qt6-base", "qt6-svg", "qt6-declarative", "qt6-websockets", "aspell", "botan", "libgit2", "libsecret"],
    description = "Plain-text file markdown note taking with Nextcloud/ownCloud integration")
artix("qpdfview", "0.5.0-3", "6a914d116fdf61a57c9bd3ffbb17a1c5c987f056e7d7796704745912236d1123",
    needs = ["libcups", "libsynctex", "poppler-qt6", "qt6-svg"],
    description = "A tabbed PDF viewer using the poppler library")
artix("qps", "2.14.0-1", "6bc1814b866773b6d860389ce19a19b3128d0d3ce8453fa8e08bc360cd9ab8cd",
    needs = ["hicolor-icon-theme", "liblxqt", "qt6-base"],
    description = "Qt process viewer and manager")
artix("qrupdate", "1.3.1-1", "4361c4e4ade5459ccd1b7adf5f77e389f048b967a15cb126f25ec403f94fd8c2",
    needs = ["blas", "glibc", "lapack", "libgcc", "libgfortran"],
    description = "Fortran library for fast updates of QR and Cholesky decompositions")
artix("qt-sudo", "2.4.1-1", "efee302517fd4f757946a78a5183fdd3e624b9c712c1954a1009e692fc22d300",
    needs = ["libgcc", "libstdc++", "glibc", "qt6-base", "sudo"],
    description = "A clone of LXQt sudo tool, without LXQt libs")
artix("qt5-location", "5.15.19+kde+r7-1", "82fdd90047e47aba7e1f9d7d0fb00d2096a0861423a4123d5cfe69f75600aece",
    needs = ["qt5-declarative"],
    description = "Provides access to position, satellite and area monitoring classes")
artix("qt5-sensors", "5.15.19-1", "27016d60ed4017e511162c5a84976e44941ffed7aef863e8f64fe03b50e42fbe",
    needs = ["qt5-base"],
    description = "Provides access to sensor hardware and motion gesture recognition")
artix("qt5-styleplugins", "5.0.0.20170311-51", "ab5c5f173ba7df66dcf70494135f8f1fdb63fbf14908c418d626678b11d3a52b",
    needs = ["qt5-base", "gtk2"],
    description = "Additional style plugins for Qt5")
artix("qt5-webchannel", "5.15.19-1", "2387b1f2f139ca5b4b6a85dadf0d28d75ebfc102e25ee16b1e28ccfd365a18c1",
    needs = ["qt5-declarative"],
    description = "Provides access to QObject or QML objects from HTML clients for seamless integration of Qt applications with HTML/JavaScript clients")
artix("qt5-webengine", "5.15.19-4.2", "e2e19f8b1c257d4c410be62bb36c2dcfd1439a08b7356b9941d305d01b297f5d",
    needs = ["qt5-webchannel", "qt5-location", "libxcomposite", "libxrandr", "pciutils", "libxdamage", "libevent", "snappy", "nss", "libxslt", "minizip", "libvpx", "libxtst", "qt5-base", "qt5-tools", "qt5-declarative", "gcc-libs", "glib2", "glibc", "alsa-lib", "dbus", "expat", "fontconfig", "freetype2", "harfbuzz", "icu", "lcms2", "libglvnd", "libjpeg-turbo", "libpng", "libwebp", "libx11", "libxcb", "libxext", "libxfixes", "libxkbcommon", "libxml2", "libxrender", "nspr", "opus", "zlib"],
    description = "Provides support for web applications using the Chromium browser project")
artix("qt5ct", "1.9-2", "157277a919f96eb78234bf904bbbfe4aa1133ead5bfaba16926c5d52984a8e76",
    needs = ["glibc", "libgcc", "libstdc++", "qt5-base", "qt5-svg"],
    description = "Qt5 Configuration Utility")
artix("qt5pas", "1:1.2.16-3", "16efe22e7d107db67eaa92891107a864289e96f2bd1a6271b1f196abc6aea3cb",
    needs = ["qt5-base", "qt5-x11extras"],
    description = "Free Pascal Qt5 binding library updated by lazarus IDE")
artix("qt6gtk2", "0.7-1.7", "62542911cd83b7851094c3911e760a862b7a4121aed061709f7a9163526a15ad",
    needs = ["qt6-base", "gtk2", "libx11"],
    description = "GTK+2.0 integration plugins for Qt6")
artix("qt6pas", "6.2.10-4", "5565f64e332c8cb1a2db721d8ce8e335e3852a4bf64efe7442ec77843d15256e",
    needs = ["qt6-base"],
    description = "Free Pascal Qt6 binding library updated by lazarus IDE")
artix("qterminal", "2.5.0-1", "556a6e9b11fd2dbd4ddd9ca3ba4b97e100a227b8cf9ad827a259ad9f6d43a977",
    needs = ["hicolor-icon-theme", "qtermwidget", "libcanberra", "layer-shell-qt"],
    description = "A lightweight Qt-based terminal emulator")
artix("qtermwidget", "2.5.0-1", "8d3eead6961b5ee7522c02bdd77879d407e0309c0fd59fde6acd699e8d3f2b9d",
    needs = ["qt6-base"],
    description = "A terminal widget for Qt, used by QTerminal")
artix("qtxdg-tools", "4.5.0-1", "620fc84a06086acebea8882d1e919076fe5b4ac4af676e7f7926e8fa86a46aea",
    needs = ["qt6-base", "libqtxdg"],
    description = "libqtxdg user tools")
artix("quassel-client", "0.14.0-4", "dd47af417cb1534ea4bf839240ef86a1d5fdf004fe66176336b97f995fa063aa",
    needs = ["quassel-common", "qt5-base", "qt5-multimedia", "knotifyconfig5"],
    description = "Next-generation distributed IRC client - client only, KDE version")
artix("quassel-client-qt", "0.14.0-4", "941d02bb27f0745acbd7234df4729dd38bc022d8336899896278ac6a7787c425",
    needs = ["quassel-common", "qt5-base", "qt5-svg", "sonnet5"],
    description = "Next-generation distributed IRC client - client only, Qt version with reduced deps")
artix("quassel-common", "0.14.0-4", "e6c79d3fc13f45862faba337f8f40170ed7000c25ae8ee31d92668b581930d76",
    needs = ["hicolor-icon-theme"],
    description = "Common files for Quassel")
artix("quassel-core", "0.14.0-4", "216547e2fa63514e10b751872203ed7b21584c47580ae4df5498f6ad5f4f72d7",
    needs = ["icu", "qca-qt5", "libldap"],
    description = "Next-generation distributed IRC client - core only")
artix("quassel-monolithic", "0.14.0-4", "c58bd21381e1a9b2a017c336b6846514bda3da2c8f017e277d1c6aa6c95d5f99",
    needs = ["quassel-common", "qt5-base", "qt5-multimedia", "qca-qt5", "knotifyconfig5", "libldap"],
    description = "Next-generation distributed IRC client - monolithic, KDE version")
artix("quassel-monolithic-qt", "0.14.0-4", "affd61af6d5ff267ca8168c3fdb0b6e088c3d16ab964995cae8474cbeb94317c",
    needs = ["quassel-common", "qca-qt5", "qt5-base", "qt5-svg", "sonnet5"],
    description = "Next-generation distributed IRC client - monolithic, Qt version with reduced deps")
artix("quickjs-ng", "0.18.0-1", "231a095846710fd6f100a55013ad5fd31352676af7f0d91ba86322bfeaadaf09",
    needs = ["glibc"],
    description = "A mighty JavaScript engine")
artix("quickshell", "0.3.2-1", "24ed34fc6b7c2e558e038f16f2c9975ce03505cbaa8fd3b3a653c1a8a8d8731a",
    needs = ["cpptrace", "glibc", "hicolor-icon-theme", "jemalloc", "libdrm", "libgcc", "libglvnd", "libpipewire", "libstdc++", "libxcb", "mesa", "pam", "polkit", "qt6-base", "qt6-declarative", "qt6-svg", "qt6-wayland", "wayland"],
    description = "Flexible toolkit for making desktop shells with QtQuick")
artix("r-linux", "6.3.191269-1", "db7ded093f91c788c29169bebbf24089a6909a81024f247b86f4f9a8bd563632",
    needs = ["xorg-xhost"],
    description = "File recovery utility for the ext2/ext3/ext4 file system")
artix("radicale", "3.9.0-1", "47412debab1f465f93c1cb3bc430475770cf420a224870f019724361ffd443e5", arch = "any",
    needs = ["python", "python-bcrypt", "python-defusedxml", "python-passlib", "python-pika", "python-vobject"],
    description = "Simple calendar (CalDAV) and contact (CardDAV) server")
artix("radicale-dinit", "20211102-4", "1c6dd21952a5ce8feda07efe3793bc627a63696a707daf512f0046f870fb0bc5", arch = "any",
    needs = ["radicale"],
    description = "dinit service scripts for radicale")
artix("radicale-openrc", "20261208-1", "d3052f90846a173baaa3e3ed05556eae30a75a7e33b77547dbda486483cd514e", arch = "any",
    needs = ["radicale"],
    description = "radicale OpenRC init")
artix("radicale-runit", "20200704-2", "f72a71fd53b5c729df1e018c121668e656da76f29b4f97f12f46f992f970e519", arch = "any",
    needs = ["radicale"],
    description = "runit service scripts for radicale")
artix("radicale-s6", "20261202-1", "f6eba569166c6b4bff440e236479ed0f9c64d6d78616e1bf73347d610374a51b", arch = "any",
    needs = ["radicale", "s6-base"],
    description = "s6-rc service scripts for radicale")
artix("radicle", "1.10.3-1", "3676cd47ad156a2744b02d073ddd9caf8e5253f17e0f2f0cf9a0f01dcfb66164",
    needs = ["glibc", "libgcc", "libgit2"],
    description = "open source, peer-to-peer code collaboration stack built on Git")
artix("radicle-artifact", "0.23.3-1", "0f2e21e6c22bfbcbfc9e162e06b6bd599f20ada3df03aacb68157ceaa57d2421",
    needs = ["glibc", "libgcc"],
    description = "Secure artifact distribution for Radicle")
artix("radicle-desktop", "0.20.0-1", "7f06a162d616410d4c6fddd57a7d51f0dabc3179d7558c5c3907a0708a39dde1",
    needs = ["cairo", "dbus", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "libgcc", "libsoup3", "radicle", "webkit2gtk-4.1", "zlib"],
    description = "Radicle desktop app")
artix("radicle-explorer", "0.29.0-1", "a3c2694f238eb0667961be144df8b05d2fdbe89fd9b23e2f85afca8da11cdfcf",
    description = "open source, peer-to-peer code collaboration stack built on Git - explorer (frontend)")
artix("radicle-httpd", "0.29.0-1", "1facb9b6e9bb7229f542848aa7a321a4ed5fa123cf6ac3e322e6f256a8e9f590",
    needs = ["glibc", "libgcc", "libgit2", "zlib", "radicle"],
    description = "open source, peer-to-peer code collaboration stack built on Git - explorer (backend)")
artix("rage", "0.4.0-2", "e63386e5fbe0c9b7e6cacc1d8954cc5d9f8e0af0f4f745d46dc8a9cd0c65657f",
    needs = ["efl"],
    description = "Video Player based on EFL")
artix("rapydscript-ng", "0.8.7-1", "1132413e6255ded3ab3c11fcccf88bccf68aac733097288a625320fdf4895fb7", arch = "any",
    needs = ["nodejs"],
    description = "Pythonic JavaScript that doesn't suck")
artix("rate-mirrors", "0.33.0-2", "ada6b7fca20404a0c205c1c0afc941e8d5c802a9654d13db81c830d77438a570",
    needs = ["glibc", "libgcc", "openssl"],
    description = "Everyday-use client-side map-aware mirror ranking tool")
artix("ratpoison", "1.4.9-6", "5d7846005a5016e535fe290399e684086f2d408029275e46713065fa42041512",
    needs = ["libxinerama", "readline", "bash", "perl", "libxtst", "libxft", "texinfo", "libxrandr", "gnu-free-fonts"],
    description = "A simple keystroke-driven window manager")
artix("raw-thumbnailer", "0.2.1-7", "3b767e5b644c19dbe2fd55547a342de7cd15dd9e12fc977aa8b54d003f56ab65",
    needs = ["libopenraw"],
    description = "A lightweight and fast raw image thumbnailer that can be used by file managers.")
artix("rdiff-backup", "2.2.6-3.1", "c58a78a80da306fa42488bebb0518960bda7e75c0ec680910fefadbd01dd5605",
    needs = ["python", "python-setuptools", "python-yaml", "python-psutil", "librsync"],
    description = "Reverse differential backup tool")
artix("read-edid", "3.0.2-5", "b55ed5aa9f9062f6c34a7c49132cc1ef875085b55e90f26e950e2c6fb52dd0d3",
    needs = ["libx86"],
    description = "Program that can get information from a PNP monitor")
artix("realtime-privileges", "5-1", "3b310b0f10fc38403348b34356d7f4750b9d919f64008db415f5cf02a5291cd4", arch = "any",
    description = "Realtime privileges for users")
artix("reapack", "1.2.6-4", "1cec630afebf9a7f1c00868a4417cc2fcbdd6dd37caacdc19c1bf5b7a78a1694",
    needs = ["glibc", "libgcc", "libstdc++", "openssl", "zlib", "reaper", "libxml2", "curl", "sqlite"],
    description = "Package manager for the Reaper DAW")
artix("reaper", "7.86-1", "b1ac7834cb34f2c61ff2598fd3fcec33c4de4694d9dc9a0ec0427b2940e84f61",
    needs = ["alsa-lib", "fontconfig", "libgcc", "libstdc++", "glibc", "hicolor-icon-theme", "libglvnd", "libx11", "libxi"],
    description = "A complete digital audio production application for computers")
artix("reaver", "1.6.6-2", "1eabd752974c427bb558572eb58a290515925478f9616931604a7719e0473e04",
    needs = ["glibc", "libpcap"],
    description = "Brute force attack against Wifi Protected Setup")
artix("rebuild-detector", "4.4.5-1", "6bc4ffedf396f5549a26f25b09950e66c28a400722a56cbd0c2843d4bad8e6be", arch = "any",
    needs = ["binutils", "parallel", "pacutils", "pacman-contrib"],
    description = "Detects which packages need to be rebuilt")
artix("refine", "0.9.0-2", "e6fb882e35fe1f35db3e3a364885e5dddc51a4bd469fd284e76ccfb263652bfa", arch = "any",
    needs = ["dconf", "glib2", "gtk4", "hicolor-icon-theme", "libadwaita", "libportal", "pango", "python", "python-gobject"],
    description = "Tweak various aspects of GNOME")
artix("reflector", "2023-5.1", "31c2485184a21b5179fa719c23f5b0384dfafc0e67fc31680fb86c7397d98ab9", arch = "any",
    needs = ["python"],
    description = "A Python 3 module and script to retrieve and filter the latest Pacman mirror list.")
artix("restic", "0.20.0-1", "ab40fc82767da8e77d3f12f447dbf4d2bbbed246bc5d1ee10d5b5fc8072ad9f8",
    needs = ["glibc"],
    description = "Fast, secure, efficient backup program")
artix("retroarch", "1.22.2-6", "5292565199e2188d431fe258fad415c2bce3a277c249253d4424ff526f964cf1",
    needs = ["alsa-lib", "dbus", "ffmpeg", "fontconfig", "fribidi", "glibc", "libass", "libdrm", "freetype2", "libgcc", "libglvnd", "libpipewire", "libpulse", "libstdc++", "libudev", "libusb", "libx11", "libxcb", "libxext", "libxinerama", "libxkbcommon", "libxrandr", "libxxf86vm", "libxv", "mesa", "openssl", "qt6-base", "sdl2-compat", "v4l-utils", "wayland", "zlib", "xz"],
    description = "Reference frontend for the libretro API")
artix("retroarch-assets-glui", "1:20261001.174016.gd9f969054dc7-1", "fe8a426bb5d4eaec8f57fb264cb16911643931a59fc9280a60d22cb6c556ec03", arch = "any",
    needs = ["retroarch", "retroarch-assets-xmb"],
    description = "GLUI UI/UX assets for RetroArch")
artix("retroarch-assets-ozone", "1:20261001.174016.gd9f969054dc7-1", "c05b3c2320aaeedc469e4315a7e56ca08a79bc16036c7247dae895c00488906d", arch = "any",
    needs = ["retroarch", "retroarch-assets-xmb"],
    description = "Ozone UI/UX assets for RetroArch")
artix("retroarch-assets-xmb", "1:20261001.174016.gd9f969054dc7-1", "9cb76b7ff6ba7030be9bfe844f2957d8491fdfd0f6ebd0e5086e839a57473cea", arch = "any",
    needs = ["retroarch"],
    description = "XMB UI/UX assets for RetroArch")
artix("rgbds", "1.0.4-1", "6fbd95e61be52dbe8e8432649eb09be90a7177b3ddaf83ee794fbb21b64f3e6f",
    needs = ["glibc", "libpng", "libstdc++"],
    description = "Rednex GameBoy Development System")
artix("ricoh-r5u87x-webcam-drivers", "0.2.2-4", "2c661410d8d2369b5d332f6aff61ff24760eb4c201abe5c4c895a457b66cd633",
    needs = ["glib2", "libusb-compat", "lib32-libusb-compat"],
    description = "Userspace modules for Ricoh R5U870 OEM cameras, improved packages and compatibility")
artix("rio", "0.5.32-1", "a2535c95b1bc56cea77681f334f9599706e9104a36949f8411f2d263b8736c7b",
    needs = ["hicolor-icon-theme", "alsa-lib", "fontconfig", "freetype2", "libgcc", "libstdc++", "oniguruma", "vulkan-intel"],
    description = "A hardware-accelerated GPU terminal emulator powered by WebGPU")
artix("riscv64-linux-gnu-gdb", "17.2-1", "ffbd5ec41e30e89a834d5e639fe7017fc71226bb93a0e8d0071e2e3013abd1bf",
    needs = ["xz", "ncurses", "expat", "python", "guile", "gdb-common", "mpfr", "libelf", "source-highlight"],
    description = "The GNU Debugger for the 32bit and 64bit RISC-V target")
artix("ristretto", "0.14.0-1", "f10053e853c3acc1b9839b01dc78254d681325d7f225a39f1c3d55805daf1396",
    needs = ["exo", "libxfce4ui", "xfconf", "tumbler", "libexif", "file"],
    description = "A fast and lightweight picture viewer for Xfce")
artix("river", "0.5.2-1", "bea57cc0a7ea5f26c1a1100304a3638e7b1834ce2e107dbf4aabc5e1bc5595e1",
    needs = ["glibc", "libevdev", "libinput", "libxkbcommon", "pixman", "wayland", "wlroots0.20", "xorg-xwayland"],
    description = "a non-monolithic Wayland compositor")
artix("river-classic", "0.3.18-1", "ed973c32a2ff9e307c89e09e5de9d861b7c50418f9567de64219756b6b095bf0",
    needs = ["glibc", "libevdev", "libinput", "libxkbcommon", "mesa", "pixman", "bash", "wayland", "wlroots0.20", "xorg-xwayland"],
    description = "A dynamic tiling wayland compositor")
artix("rkhunter", "1.4.6-4", "c8cdf0c3d2ead36e29707bfc77ea9a79e924a706b85c394ef26ccb3940c8720f", arch = "any",
    needs = ["bash", "perl", "wget"],
    description = "Checks machines for the presence of rootkits and other unwanted tools.")
artix("rlottie", "0.2-4.1", "77c1f81df682c387b40bb364252cd22339b3231664bf07980fbb263e0c61c864",
    needs = ["gcc-libs"],
    description = "A platform independent standalone library that plays Lottie Animation - for Moksha")
artix("rmpc", "0.12.0-1", "90b2d8443c9ef2d92324d02dcccf9840551e47be48831752f7ff4ca02170ad3d",
    needs = ["libgcc"],
    description = "A beautiful and configurable TUI client for MPD")
artix("rofimoji", "6.8.0-1", "b3316ec4106d414d1d6e6b55af615520bc973c33461e09a068f79b11c711cdfe", arch = "any",
    needs = ["python-configargparse"],
    description = "Emoji, unicode and general character picker for rofi and rofi-likes")
artix("rpi-imager", "2.0.12-1", "faefdc7467b5591bb4c56e0d00af00ef48d5a4b1bd61a823384bc6895d20958e",
    needs = ["curl", "glibc", "gnutls", "hicolor-icon-theme", "libarchive", "libgcc", "libstdc++", "liburing", "libusb", "polkit", "qt6-base", "qt6-declarative", "xz", "zstd"],
    description = "Raspberry Pi Imaging Utility")
artix("rspamd", "4.2.3-2", "e0d66824a6feab7b0ee6d6bb772db0fdd5b88008b3c4e7f2829f45f56e057044",
    needs = ["glib2", "glibc", "hyperscan", "icu", "jemalloc", "libarchive", "libelf", "libgcc", "libsodium", "libstdc++", "luajit", "openblas", "openssl", "pcre2", "sqlite", "xxhash", "zlib", "zstd"],
    description = "Fast, free and open-source spam filtering system")
artix("rspamd-dinit", "20211102-4", "c1a80eb50d6c89693c310d14c52f99bc1599941601345621a9455a222ebf3b4a", arch = "any",
    needs = ["rspamd"],
    description = "dinit service scripts for rspamd")
artix("rspamd-openrc", "20261208-1", "6889f1338f4dda98cd21545b630fbf0bc0e7d4a868ffb37faa89b141254d27b4", arch = "any",
    needs = ["rspamd"],
    description = "OpenRC rspamd init script")
artix("rspamd-runit", "20210407-2", "ce5f5d5efa5b028806a9a62ada2240ea15757aa1b1c516833cc2214acc5a1a36", arch = "any",
    needs = ["rspamd"],
    description = "Runit service script for rspamd")
artix("rspamd-s6", "20261202-1", "e743810fbb06d19c0a9cd40de9e19c82a2479be8129820e353d9407e6df413a6", arch = "any",
    needs = ["rspamd", "s6-base"],
    description = "s6-rc service scripts for rspamd")
artix("rtfm", "0.1.0.r8.g08c2d9b-1", "2ac3f963e08fea3ab4c140e91c399630cd42bc445ad0cff9af518acdd51a5e44",
    needs = ["gcc-libs"],
    description = "Open the Arch Wiki search page for a string from the command line")
artix("rust-script", "0.36.0-2", "a696c11a17d0174a9f21e889cb63c3918c0c4b4f6102708b5ce2f4ee97f22fa0",
    needs = ["glibc", "libgcc"],
    description = "Run Rust files and expressions as scripts without any setup or compilation")
artix("rustdesk", "1.4.5-1", "eab775a35ad46f0a482c883530ce13481d85ed57fe4d657fe1256be4306a3fda",
    needs = ["gtk3", "xdotool", "libxcb", "libxfixes", "alsa-lib", "libva", "libappindicator-gtk3", "pam", "gst-plugins-base", "gst-plugin-pipewire", "pulse-native-provider", "gst-plugins-base-libs", "hicolor-icon-theme", "xdg-utils", "xdg-user-dirs", "glibc", "gcc-libs", "glib2", "libxtst", "libepoxy", "gdk-pixbuf2", "cairo", "at-spi2-core", "dbus", "gstreamer", "pango", "libx11", "fontconfig", "libxkbcommon", "libpulse", "zlib", "libdrm"],
    description = "Yet another remote desktop software, written in Rust. Works out of the box, no configuration required. Great alternative to TeamViewer and AnyDesk!")
artix("rustdesk-openrc", "20260219-1", "0ee6dc5271bdab127fb1e972a82a4beea72a493320d8f1d193e21ea00bae804d", arch = "any",
    needs = ["rustdesk"],
    description = "OpenRC rustdesk init script")
artix("s6-bash-completion", "20260827-1", "682e84b7b4d40411529481dd04f53c05c6541ab488839029fae432f87be57883", arch = "any",
    needs = ["s6-frontend", "bash"],
    description = "Shell completion for s6 frontend and s6-rc (bash)")
artix("s6-fish-completion", "20260731-2", "23424b0c443b540fd8f7b8ea4099e26f4f70dae5e3ad42af1f93c81dff744cfa", arch = "any",
    needs = ["s6-frontend", "fish"],
    description = "Shell completion for s6 frontend and s6-rc (fish)")
artix("s6-frontend-man-pages", "0.2.0.0.1-1", "5994ff3dc12f5c28c57173d569ba46b10086f8dc267e705b8733a4d9649d7657", arch = "any",
    description = "Manual pages for s6-frontend")
artix("s6-man-pages", "2.15.1.1.1-1", "0a34fdef3a7b6c22549d757d53995531f4333f844c0673b392b99c885d609111", arch = "any",
    description = "Manual pages for s6")
artix("s6-networking-man-pages", "2.8.0.1.1-1", "3e8805964969076a5e782541dc7ca543306498d2ebf39a779d075f03a138f2a3", arch = "any",
    description = "Manual pages for s6-networking")
artix("s6-portable-utils-man-pages", "2.3.1.2.1-1", "ffe73dc5af5096f855d1fedda12f21cb9d14fc23bf661668f5eb889c2fe2b725", arch = "any",
    description = "Manual pages for s6-portable-utils")
artix("s6-rc-man-pages", "0.7.0.0.1-1", "a6f6dba5da126e4f8896a94ee2f1cc5d89b9ab7bfd3990ce67c971a0f26d8b14", arch = "any",
    description = "Manual pages for s6-rc")
artix("s6-zsh-completion", "20260827-1", "7047f476999c88a6717f023f625cd532d1b1efaf0592adb8bca2e423618275d5", arch = "any",
    needs = ["s6-frontend", "zsh"],
    description = "Shell completion for s6 frontend and s6-rc (zsh)")
artix("safeint", "3.0.28-1", "11e9189fb2600f6103ff986799054e6d173a69dc142f45f53f589f10a9568830", arch = "any",
    description = "class library for C++ that manages integer overflows")
artix("sakura", "3.8.9-1.1", "acab0fa586da09755a9612984212a5eac374745cee63bec134382d67d434bb58",
    needs = ["glib2", "gtk3", "vte3", "libx11"],
    description = "A terminal emulator based on GTK and VTE")
artix("salt", "3007.1-1", "256c61485584acecf287de14457df1b588cba78570f04c96b2d6547c342d409e", arch = "any",
    needs = ["python-jinja", "python-jmespath", "python-msgpack", "python-yaml", "python-markupsafe", "python-requests", "python-distro", "python-psutil", "python-packaging", "python-pyzmq", "python-importlib-metadata", "python-pycryptodomex"],
    description = "Central system and configuration manager")
artix("salt-dinit", "20211102-4", "b96c71eb2408e677255598d274993d7fd523f34979b682245a9db3a057dc81b2", arch = "any",
    needs = ["salt"],
    description = "dinit service scripts for salt")
artix("salt-openrc", "20210505-1", "70fa6608f4079c3bfc5a68ca679110d030c8c58270c6a5f4460704e5682fc199", arch = "any",
    needs = ["salt"],
    description = "OpenRC salt init scripts")
artix("salt-runit", "20180314-4", "b21277512513111645322dfc4976dcbffa62b3ad6fed09768cdcbb2c1f50a1dc", arch = "any",
    needs = ["salt"],
    description = "Runit service script for salt")
artix("satty", "0.23.0-1", "5fa84be102967f83be8c53f9341075d9ac8b33b6cad9dc3dc5f88e88b5274c17",
    needs = ["fontconfig", "gdk-pixbuf2", "glib2", "glibc", "gtk4", "hicolor-icon-theme", "libadwaita", "libgcc", "pango"],
    description = "Modern screenshot annotation tool, inspired by Swappy and Flameshot")
artix("scrcpy", "5.0.1-1", "8301c41729871d0e834dd808bb541e9f04ffe65da3ea1d39fa5a28c9c97828c6",
    needs = ["android-tools", "ffmpeg", "sdl3", "glibc", "libusb"],
    description = "Display and control your Android device")
artix("screengrab", "3.3.0-2", "677bf66103b5415c99173652ff69f7417c58df3a577d71b80159baae29228b33",
    needs = ["qt6-base", "kwindowsystem", "libqtxdg", "libx11", "libxcb", "layer-shell-qt"],
    description = "Crossplatform tool for grabbing screenshots of your desktop.")
artix("scribus", "1.6.7-3", "0830b54f84673358142d28ebd2486dbe888cda7482e2f55ad896a81d351a98d4",
    needs = ["cairo", "fontconfig", "freetype2", "glibc", "harfbuzz", "harfbuzz-icu", "hunspell", "icu", "lcms2", "libcdr", "libcups", "libfreehand", "libgcc", "libjpeg-turbo", "libmspub", "libpagemaker", "libpng", "libqxp", "librevenge", "libstdc++", "libtiff", "libvisio", "libxml2", "libzmf", "openscenegraph", "openssl", "podofo", "poppler", "python", "qt5-base", "zlib"],
    description = "Desktop publishing software")
artix("scummvm", "2026.4.0-2", "8510fc0c5cf1bc192cc3fe67e1fb3992e08d26ab8dbe86affba86937aba38140",
    needs = ["libpng", "libtheora", "sdl2-compat", "sdl2_net", "fluidsynth", "flac", "faad2", "libvorbis", "libmad", "freetype2", "libglvnd", "glu", "libjpeg-turbo", "libmpeg2", "curl", "a52dec", "giflib", "glew", "libspeechd", "gtk3", "sndio", "glib2", "libstdc++", "zlib", "hicolor-icon-theme"],
    description = "A 'virtual machine' for several classic graphical point-and-click adventure games.")
artix("sdcv", "0.5.5-2.1", "f9691076f72bfde0d768c93ee4b472645dfd36c45037b22dd17a3060bcaa8b2f",
    needs = ["glib2", "readline", "zlib"],
    description = "StarDict Console Version")
artix("seahorse-caja", "1.18.5-1", "7f4b4dd4730aeba6ee7916d6272a5acd17a643e7aec849b4c7cfc41ff9b218f2",
    needs = ["caja", "dbus-glib", "gcr", "gnupg", "gpgme", "gtk3", "intltool", "libcryptui", "libnotify"],
    description = "An extension for caja which allows encryption and decryption of OpenPGP files using GnuPG.")
artix("shader-slang", "2026.18.2-2", "9a5223a524432952961cfe4bf6051297580ca033296118e33adf93c5e8bf34b9",
    needs = ["glslang", "libx11", "llvm", "lz4", "miniz", "spirv-tools"],
    description = "Making it easier to work with shaders")
artix("shairplay", "20180824.096b61a-5", "37cea63db76f0de13a5c3d1aa1aed41e1eadf046eadf56a9a54783102d9b87c4",
    needs = ["libao", "avahi"],
    description = "Apple airplay and raop protocol server")
artix("shairplay-dinit", "20211102-4", "bd61159df60906e6f53b4f16eb74560d07596fdc27d0a81db30a357a51671489", arch = "any",
    needs = ["shairplay"],
    description = "dinit service scripts for shairplay")
artix("shairplay-openrc", "20210505-1", "f923c15453d43fc632146f268350e03a74441dd9b218b978bcb70dd977f4fbed", arch = "any",
    needs = ["shairplay"],
    description = "shairplay OpenRC init")
artix("shairplay-runit", "20210407-5", "fc4cc94a23faf1f84a6d4c1a887f51ddb7d12310265546465d74696f6eebd11a", arch = "any",
    needs = ["shairplay"],
    description = "Runit service script for shairplay")
artix("shairplay-s6", "20261202-1", "35f34e47157cb73e0bc49a3a5f42ddbba2f78fb74102a3ad370e32efca298f53", arch = "any",
    needs = ["shairplay", "s6-base"],
    description = "s6-rc service scripts for shairplay")
artix("shairport-sync", "5.0.4-4", "6f0887d261b1912ff4beea12166d0674675bd09aa5e85f4b8355aedbc8840d60",
    needs = ["openssl", "avahi", "libsoxr", "popt", "alsa-lib", "libconfig", "libpipewire", "libpulse", "jack2", "mosquitto", "ffmpeg", "nqptp", "libplist"],
    description = "AirPlay and AirPlay 2 audio player")
artix("shairport-sync-dinit", "20211102-4", "8bbe79f6c6f657c72d4e7ec2ac36da27171c6883ebd0cfba9cc2c44368917530", arch = "any",
    needs = ["shairport-sync"],
    description = "dinit service scripts for shairport-sync")
artix("shairport-sync-openrc", "20261208-1", "bf1c34a01374b8e72ba4598d039cc27654bd1f24359efde0b4f2ab97c9398ae5", arch = "any",
    needs = ["shairport-sync"],
    description = "OpenRC script for shairport-sync")
artix("shairport-sync-runit", "20210407-2", "9a3c0f3f4ef6878b5d9c4231a032f5743af0203caabf3053c06cabfe434c4525", arch = "any",
    needs = ["shairport-sync"],
    description = "Runit service script for shairport-sync")
artix("shairport-sync-s6", "20261202-1", "cf18d5c813fd8de89be8ef0b777bea10c142da4ab6848f757cb0e0767810dc0b", arch = "any",
    needs = ["shairport-sync", "s6-base"],
    description = "s6-rc service scripts for shairport-sync")
artix("shfmt", "3.14.1-1", "254668d8dee23364b32fca929672ff43cd4fe13dec2d23d89dc25248a943c7b4",
    needs = ["glibc"],
    description = "Format shell programs")
artix("shortwave", "5.1.0-3", "4ffed6cb24713bb00ee26be652affbe5c8c1a36de2dc0df9b9ed8317d8c7af52",
    needs = ["dconf", "glib2", "glibc", "glycin", "glycin-gtk4", "graphene", "gst-plugins-bad", "gst-plugins-base", "gst-plugins-base-libs", "gst-plugins-good", "gstreamer", "gtk4", "hicolor-icon-theme", "libadwaita", "libgcc", "libshumate", "openssl", "pango", "sqlite"],
    description = "Internet radio player")
artix("shotcut", "26.11.15-1", "0cfe73b8501862958b6eabcb77b049560144a65c30c793f45767869bc9e9cb84",
    needs = ["qt6-base", "qt6-declarative", "qt6-imageformats", "qt6-multimedia", "qt6-translations", "mlt", "movit", "ffmpeg", "x264", "libvpx", "lame", "frei0r-plugins", "ladspa", "qt6-charts", "qt6-websockets", "qt6-5compat"],
    description = "Cross-platform Qt based Video Editor")
artix("signal-desktop", "8.38.0-1", "74ff5313a56b6fd21cb0f4f388225ed87076478e05a76ec92a9bf973e3429cab",
    needs = ["alsa-lib", "at-spi2-core", "cairo", "dbus", "expat", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "libcups", "libdrm", "libgcc", "libnotify", "libpulse", "libstdc++", "libx11", "libxcb", "libxcomposite", "libxdamage", "libxext", "libxfixes", "libxkbcommon", "libxrandr", "mesa", "nspr", "nss", "pango", "libudev"],
    description = "Signal Private Messenger for Linux")
artix("simplescreenrecorder", "0.4.4-3", "6a4c613f47109a4ed57ac83009c52e76e9a9a09d8a296ee92c447a4562b1fd93",
    needs = ["qt5-base", "qt5-x11extras", "ffmpeg4.4", "alsa-lib", "libpulse", "jack2", "libglvnd", "glu", "libx11", "libxext", "libxfixes", "libxi", "libxinerama", "desktop-file-utils", "gtk-update-icon-cache"],
    description = "A feature-rich screen recorder that supports X11 and OpenGL.")
artix("sl", "5.05-6", "56afa8b53b032c0267866fb06b318aef54a517fb89c963b663b45709ae856d2a",
    needs = ["ncurses"],
    description = "Steam Locomotive runs across your terminal when you type \"sl\" as you meant to type \"ls\"")
artix("sl-artixinstall-git", "0.5.0.56-1", "5efbbe352562f7a2ac555d8144f7f38ff9552c13df2b528732660dd04c1967ed", arch = "any",
    needs = ["python", "python-textual"],
    description = "Multi-init Artix edition of Arch Linux Installer TUI")
artix("smokeping", "2.9.0-1.1", "5af8f67d711188e02912b2c6125e66162d7a731efa55a1d89194b4357aaa01d2", arch = "any",
    needs = ["perl-config-grammar", "perl-digest-hmac", "perl-libwww", "rrdtool", "perl-fcgi", "perl-cgi-fast", "perl-io-tty", "perl-net-dns", "perl-net-snmp", "perl-net-telnet", "perl-ldap", "perl-net-openssh"],
    description = "A tool to keep track of your network latency")
artix("snap-pac", "3.0.1-3.1", "9e878314c982713f9948e23cd07d976b35af7ad95ea95729f7cd2daed72fbea3", arch = "any",
    needs = ["snapper", "pacman", "btrfs-progs", "python"],
    description = "Pacman hooks that use snapper to create pre/post btrfs snapshots like openSUSE's YaST")
artix("sneedacity", "3.0.2.r344.1-4", "3c88b03012fae07d8a2208aac026599f1619ebd06590c16339c1150e856be8da",
    needs = ["alsa-lib", "libx11", "gtk3", "expat", "libid3tag", "libogg", "libsndfile", "jack2", "ffmpeg", "libvorbis", "lilv", "lv2", "portsmf", "suil", "libmad", "twolame", "vamp-plugin-sdk", "libsoxr", "soundtouch"],
    description = "Feed and seed digital audio waveforms, without telemetry (formely Audacity)")
artix("snes9x", "1.63-2", "f7b295e02eb87919781b5475f797ea1cd662f7a8add5d27652dad9fd9c35384e",
    needs = ["alsa-lib", "libpng", "libx11", "libxext", "libxinerama", "libxv", "minizip", "zlib"],
    description = "Portable Super Nintendo Entertainment System (TM) emulator")
artix("snes9x-gtk", "1.63-2", "dd202eea030d919af9a813e8f8bdf715ebb4ccb443fdd003ccb187d0423e2b18",
    needs = ["alsa-lib", "cairo", "gdk-pixbuf2", "glib2", "gtk3", "gtkmm3", "hicolor-icon-theme", "libepoxy", "libpng", "libpulse", "libx11", "libxext", "libxml2", "libxrandr", "libxv", "minizip", "portaudio", "sdl2-compat", "zlib"],
    description = "Portable Super Nintendo Entertainment System (TM) emulator")
artix("snooze", "0.6-1", "9aeb321d2d4edb5d36f6ac2a13830f1e20c5cc9b090a0fe536d4f247e8e110d3",
    needs = ["glibc"],
    description = "Run a command at a particular time")
artix("snorenotify", "0.7.0-5", "489227dea1b83c639e7d6b26f36a579b71b73eac58a0cd3129bfeda933995d5f",
    needs = ["qt5-base", "hicolor-icon-theme"],
    description = "Multi-platform Qt5 notification framework")
artix("socklog", "2.1.0-5.1", "32e81456b4e9095b7dd926827c4bd3d2357e0c4b5e8082c8334cbecd684e517c",
    needs = ["glibc"],
    description = "Small and secure syslogd replacement for use with Runit")
artix("solaar", "1.1.20-2", "eed9f9eade5bc6a61ba05bfff5b1c96985b152ac18b949d7342f9fa4a6000ecb", arch = "any",
    needs = ["gdk-pixbuf2", "glib2", "gtk3", "hicolor-icon-theme", "libnotify", "python", "python-cairo", "python-dbus", "python-evdev", "python-gobject", "python-psutil", "python-pyudev", "python-typing_extensions", "python-xlib", "python-yaml"],
    description = "Linux device manager for a wide range of Logitech devices")
artix("soqt", "1.6.4-2", "2c8f4be5dbe42018fe8c5dcca290f546a19e778f474ba173fdcaa6dbc6df4cb6",
    needs = ["glibc", "libgcc", "libstdc++", "libglvnd", "libx11", "coin", "qt6-base"],
    description = "The glue between Coin and Qt")
artix("speedtest-cli", "2.1.3-10.1", "5ba6c7464d605f4ccf232287c259917e538de8d9fe527e3fb81e70b0be66dc5b", arch = "any",
    needs = ["python"],
    description = "Command line interface for testing internet bandwidth using speedtest.net")
artix("spice-vdagent", "0.23.0-1", "0a6fd27a9e5f23a37aa69ad16baea4799dc14ec70082e6fe7482064f540f3c1d",
    needs = ["alsa-lib", "dbus", "glib2", "glibc", "gtk3", "libdrm", "libpciaccess", "libx11", "libxinerama", "libxrandr"],
    description = "Spice agent for Linux guests")
artix("spice-vdagent-dinit", "20230907-2", "e7c7cf1d721579872c380e5696e01681b45929cbbe3b805f97e3afca47f6b516", arch = "any",
    needs = ["spice-vdagent"],
    description = "dinit service scripts for spice-vdagent")
artix("spice-vdagent-openrc", "20261208-1", "cb3773366af222c9bda7c542fc9fffb4981669ef23e638d44f99accf18a3b771", arch = "any",
    needs = ["spice-vdagent"],
    description = "spice-vdagent OpenRC init")
artix("spice-vdagent-runit", "20200712-2", "a4821b3fc07329818c5f9b60ed36272e39976833c6867fa4e0d36c6b10cf9ea4", arch = "any",
    needs = ["spice-vdagent"],
    description = "Runit service script for spice-vdagent")
artix("spice-vdagent-s6", "20261202-1", "1179b16363ecf8bbdf6cbc5684a99b3714e70c1da2fb9ea2bc1c45bb68d247df", arch = "any",
    needs = ["spice-vdagent", "s6-base"],
    description = "s6-rc service scripts for spice-vdagent")
artix("spotify-launcher", "0.6.7-1", "805c200777d2b2f9f61a403703521e9dd7d6ed8b9ccab5798b23ceb4742c9707",
    needs = ["alsa-lib", "at-spi2-core", "ayatana-ido", "glibc", "gtk3", "hicolor-icon-theme", "libayatana-appindicator", "libayatana-indicator", "libcurl-gnutls", "libgcc", "libsm", "libxss", "nss", "sequoia-sqv", "xz", "zenity"],
    description = "Client for spotify's apt repository in Rust for Arch Linux")
artix("spotifyd", "0.4.2-2", "cd2a7c74d3756e036f63819ea6171c9d0fe8fe4bc9868a835b7c488cb1a6d23c",
    needs = ["alsa-lib", "dbus", "libogg", "libpulse"],
    description = "Lightweight spotify streaming daemon with spotify connect support")
artix("spotifyd-dinit", "20211102-4", "c35349d5d5719af20138a736ad8eb397f697ee40bf888a5c346f1f983fe65d1f", arch = "any",
    needs = ["spotifyd"],
    description = "dinit service scripts for spotifyd")
artix("spotifyd-openrc", "20261208-1", "d6b254d8df49d398fe5ee421b9648937c14f4f05a4d101fdee1188942f8e1026", arch = "any",
    needs = ["spotifyd"],
    description = "OpenRC script for spotifyd")
artix("spotifyd-runit", "20210407-2", "6b8f8a1e644be73b40c61e4fe149d94c86ce9f1f9dee50c340c0fc56bc7a2c6b", arch = "any",
    needs = ["spotifyd"],
    description = "Runit service script for spotifyd")
artix("spotifyd-s6", "20261202-1", "8943430a94d1127a9a5dd003a003d799853a688082b3a815014be76c0c2bca5e", arch = "any",
    needs = ["spotifyd", "s6-base"],
    description = "s6-rc service scripts for spotifyd")
artix("sqlitebrowser", "3.13.1-3", "4b31d09ff3ef2e33dd3036e1b869aeb8a37c435bb551f1b3d74a1e82826b120a",
    needs = ["glibc", "libgcc", "libstdc++", "qt5-base", "qt5-svg", "hicolor-icon-theme", "sqlcipher", "qcustomplot", "qhexedit2", "qscintilla-qt5"],
    description = "A light GUI editor for SQLite databases, built on top of Qt")
artix("srm", "1.2.15-2", "c6366888cc6095c17ae97c0b5658f2919144ada55c8778fee56c7a6a33ae04d6",
    needs = ["glibc"],
    description = "A secure replacement for rm(1) that overwrites data before unlinking")
artix("ssh-tools", "1.10-1", "4ca5b053a031fe7440c5fec2664e1d2e68fb7b16cc1ebf7c8a0a6c0c19219a72",
    needs = ["glibc", "openssh", "bash", "perl"],
    description = "A collection of tools making SSH more convenient")
artix("sshguard", "2.5.1-1", "e8c3b560a4e9172ee67c6165d0abe383a6a9364b8326bca665aba0f97133bcd0",
    description = "Brute force detector for SSH, Exim, VSFTPD and more. Blocks by ip with iptables")
artix("sshguard-dinit", "20211102-3", "ef547e0c9ee4ec38261af2041af2c900aaeb4bf6f8abb9bf97370dec240319eb", arch = "any",
    needs = ["sshguard"],
    description = "dinit service scripts for sshguard")
artix("sshguard-openrc", "20261208-1", "0260741fd3d80bb7ec6ef29424a35716555bf6d149e7508161f3f0c8108e5d32", arch = "any",
    needs = ["sshguard"],
    description = "OpenRC SSHGuard init script")
artix("sshguard-runit", "20210504-1", "4d0ab7185ebbc2b2f0cb8ac9a793221b6df02911abaaec6cbd8e0581367804f6", arch = "any",
    needs = ["sshguard", "socklog"],
    description = "Runit service script for sshguard (using socklog)")
artix("sshguard-s6", "20261202-1", "c0503f645a2cfbd55264ddac9bb83d4907853a2e6ae5e7059cee64df10745324", arch = "any",
    needs = ["sshguard", "s6-base"],
    description = "s6-rc service scripts for sshguard")
artix("sslh", "2.3.1-1", "7cfa373789a366f2b168efa47a70d52d535a2572b5f2aaf476db6e36e3f6ad2a",
    needs = ["glibc", "libcap", "libconfig", "pcre2", "libev", "libbsd"],
    description = "SSL/SSH/OpenVPN/XMPP/tinc port multiplexer")
artix("sslh-dinit", "20211103-4", "9369b610377edc6055249f2bb5feeff2f02f3870b1884cdb65da93906d19bce4", arch = "any",
    needs = ["sslh"],
    description = "dinit service scripts for sslh")
artix("sslh-openrc", "20261208-1", "9deb6701036f0ad90f7e84d4f0b3481554a80682170f603834a5859b99c19ce6", arch = "any",
    needs = ["sslh"],
    description = "OpenRC sslh init script")
artix("sslh-runit", "20200814-2", "4b475b217c8f3581dfc9d04a0a549961a44667797d0a36262cb071403d453971", arch = "any",
    needs = ["sslh"],
    description = "Runit service script for sslh")
artix("sslh-s6", "20261202-1", "1682bb9df5f328f871e60f8c5453d7a1d0a12a40ef84fb4724512b6985a3dff8", arch = "any",
    needs = ["sslh", "s6-base"],
    description = "s6-rc service scripts for sslh")
artix("stalonetray", "1.5.0-1", "e4b846aaf31047f00b2221356e15a8c0bb8efeb33dcc881c3bd787fe91b0f713",
    needs = ["libx11", "libxpm", "libxinerama", "libxrandr"],
    description = "STAnd-aLONE sysTRAY. It has minimal build and run-time dependencies: the Xlib only.")
artix("starship", "1.28.0-1", "c354ed839444ca3bbaef691d9c30b587915786453289f38c01b0229efa4c588b",
    needs = ["glibc", "libgcc"],
    description = "The cross-shell prompt for astronauts")
artix("stress-ng", "0.22.03-1", "a7d632944818ffc77d246f6c8ed1cd589ed2744bee24b0c4b69168c99284f7cb",
    needs = ["acl", "apparmor", "gmp", "judy", "kmod", "libbsd", "libjpeg-turbo", "lksctp-tools", "mpfr", "xxhash"],
    description = "Software to stress test a computer system in various selectable ways")
artix("strongswan", "6.2.0-1", "7fd6b5da473ca708f77a718b9a3f2a9b92ac56bf2b9c3c897db4aa4be015b310",
    needs = ["curl", "gmp", "iproute2", "openssl", "sqlite", "libcap", "pam"],
    description = "Open source IPsec implementation")
artix("strongswan-dinit", "20211103-4", "e316d399b722347489dee676ff95c041cf935233d602b72eaf2fe5669d51279c", arch = "any",
    needs = ["strongswan"],
    description = "dinit service scripts for strongswan")
artix("strongswan-openrc", "20261208-1", "b7b09943f99920318165f5473dbd8839b554deca467ab2c6510294850aefd534", arch = "any",
    needs = ["strongswan"],
    description = "strongswan/ OpenRC init")
artix("strongswan-runit", "20200425-4", "7c08b7b060ea3cecb44c119774061224d6d1b83ebdc78e5db6521813950bedae", arch = "any",
    needs = ["strongswan"],
    description = "Runit service script for strongswan")
artix("strongswan-s6", "20261202-1", "35b8c9a50db86b8a51454acf04dc95e209f9e03b41b8b1528c62e2d7f32ffdee", arch = "any",
    needs = ["strongswan", "s6-base"],
    description = "s6-rc service scripts for strongswan")
artix("stubby", "0.4.3-2", "810e93fac53f7c8ac85242edf3385851687a659e14d053d053b721400810bda8",
    needs = ["getdns", "libyaml"],
    description = "DNS Privacy stub resolver")
artix("stubby-dinit", "20211103-4", "a628384475e3e4c1c39bc970f8f434a8bacd8fc95123eed3e591c145cf3c2a4b", arch = "any",
    needs = ["stubby"],
    description = "dinit service scripts for stubby")
artix("stubby-openrc", "20261208-1", "bc5718d6eff20340cd194f3e8b1acb09691b4f14dfe0dbcf55adc23209ef4323", arch = "any",
    needs = ["stubby"],
    description = "OpenRC Stubby init script")
artix("stubby-runit", "20180706-5", "4ccd8342373712f049adc808f4a39844aad5ea4fda94b70e405bc9715a1395bf", arch = "any",
    needs = ["stubby"],
    description = "Runit service script for stubby")
artix("stubby-s6", "20261202-1", "d4b25e85f1c55334cb8ec45371ff4eb13b4f40118c46c24a6ae3521d6381f750", arch = "any",
    needs = ["stubby", "s6-base"],
    description = "s6-rc service scripts for stubby")
artix("subtitleeditor", "0.54.0-5", "fcb899d58aab5e34b036078dd2b3862344fdee20acfe38b1d9abb041341e560a",
    needs = ["desktop-file-utils", "enchant", "gst-plugins-base", "gstreamermm", "gst-libav", "gtkmm3", "hicolor-icon-theme", "libsigc++", "libxml++2.6", "xdg-utils"],
    description = "A GTK+3 tool to edit subtitles for GNU/Linux/*BSD")
artix("sundials", "7.9.0-1", "5d4e843b909d3ccf94e0faf2c2129843692112b345cee785bd3b485316b01d2e",
    needs = ["glibc", "lapack", "libgomp", "openmpi", "suitesparse"],
    description = "Suite of nonlinear differential/algebraic equation solvers")
artix("superfile", "1.6.1-1", "bb512637a1cacd58f1ce3c45eca7cfa6dc23707fa8007ef912dc67ea3741fae8",
    needs = ["glibc"],
    description = "Pretty fancy and modern terminal file manager")
artix("sv-helper", "2.0.2-3", "c880780ff078d41b87340aba72648348b7f675b090d499d349d21eff93063892", arch = "any",
    description = "Utilities to help administer a runit-as-pid1-system")
artix("svgo", "4.1.0-1", "b7f8f6172aa6c6d81b78c73b8ee6dcaabf54c9a1eec1e25f25e6abdffb1da983", arch = "any",
    needs = ["nodejs"],
    description = "Tool for optimizing SVG files")
artix("sway-contrib", "1.12-1", "9b0952a86efc5ac20849c982a4e9772dcbbe4056e265eccb85f896c8491189eb", arch = "any",
    needs = ["grim", "jq", "libnotify", "python", "python-i3ipc", "slurp", "sway", "wl-clipboard"],
    description = "A collection of user-contributed scripts for sway")
artix("swaync", "0.12.7-1", "7f73de8fa7f89a9c83d483701f9b2ffcdf7c74b3ed72fde55354f6838099895c",
    needs = ["gtk4", "gtk4-layer-shell", "libadwaita", "glib2", "libgee", "json-glib", "libpulse", "cairo", "gdk-pixbuf2", "glibc", "graphene", "pango", "wayland"],
    description = "A simple GTK based notification daemon for Sway")
artix("switch-amd-nvidia", "1.0.0-1", "f4dbf2ea664f35184a0d9824158b489e733f17abfff056bb6ecfbe05798032c4", arch = "any",
    needs = ["nvidia-open"],
    description = "Switches the video cards, between amdgpu and nvidia proprietary")
artix("syncthing", "2.1.7-1", "5ef0d7fce8932eb4f3a8d2a28d9ca6ed5b807d42db9ad16d41f147a00b1b33fd",
    needs = ["glibc", "sqlite"],
    description = "Open Source Continuous Replication / Cluster Synchronization Thing")
artix("syncthing-dinit", "20250816-2", "3226f06a143a64c82584936b9c838f87d8997e232c98a339d8fa9c4f551d5474", arch = "any",
    needs = ["syncthing"],
    description = "dinit service scripts for syncthing")
artix("syncthing-discosrv", "2.1.7-1", "de41de3b18176820f10db9a73855a3caee7fc52a603c5990dd306b34e249701e",
    needs = ["glibc"],
    description = "Discovery server for Syncthing")
artix("syncthing-openrc", "20261208-1", "7028061f246af9c576b3d9cdc80a8464c9104491a1b070cd0aa6e275885dafef", arch = "any",
    needs = ["syncthing"],
    description = "OpenRC syncthing init script")
artix("syncthing-relaysrv", "2.1.7-1", "e6322cf8548656e3eb19a5d42934d4919fdda50d9f9bcf47ebf24b2a7589aa49",
    needs = ["glibc"],
    description = "Relay server for Syncthing")
artix("syncthing-runit", "20260413-2", "98ae65fee7ada262a93910f5fd2f697c8e11def9aa3e4eec69e088bb4807968c", arch = "any",
    needs = ["syncthing", "util-linux"],
    description = "Runit service script for syncthing")
artix("syncthing-s6", "20261202-1", "84a6938ed9a59fa1fc31d4239f1776739ab0f731daaa43985d6380b1b9aaf957", arch = "any",
    needs = ["syncthing", "s6-base"],
    description = "s6-rc service scripts for syncthing")
artix("sysbench", "1.0.20-3", "467874f3e86bfda54f6ade510bec5bf7be3e2e1d512f588449b580205b589693",
    needs = ["glibc", "libgcc", "luajit", "mariadb-libs", "postgresql-libs"],
    description = "Scriptable multi-threaded benchmark tool for databases and systems")
artix("sysinfo", "0.0.1-1", "7e684ed0583afa97682b9e5940fb1652e50b69352b8ffe7b72155d68376b60b6",
    needs = ["moksha", "yad"],
    description = "A simple yad based System Info application")
artix("t1lib", "5.1.2-8.1", "2145069d2df506f647336fabcf00ca56a7408024c4dac5e3b1346906cbc1af1b",
    needs = ["libxaw"],
    description = "Library for generating character- and string-glyphs from Adobe Type 1 fonts")
artix("tcpdump", "4.99.7-2", "f58bc4647d843416c56e3bfcbf92ec309caa31099037c49870b7392044596c4e",
    needs = ["glibc", "libpcap", "libcap-ng", "openssl"],
    description = "Powerful command-line packet analyzer")
artix("tealdeer", "1.9.1-1", "413b67c98fe1ecd97089ddaef26dfc7a49872201864f64c3b8c661b3fef7cc88",
    needs = ["glibc", "libgcc"],
    description = "A fast tldr client in Rust")
artix("telegram-desktop", "7.5.2-2", "0bda98ec33c44ab5e2307cb6c1a5b42d2b44e5b4815bb9230a0e7164c167ce59",
    needs = ["abseil-cpp", "cairo", "ffmpeg", "fontconfig", "glib2", "glibc", "hicolor-icon-theme", "hunspell", "kcoreaddons", "libavif", "libdispatch", "libdrm", "libfido2", "libgcc", "libheif", "libjpeg-turbo", "libjxl", "libpipewire", "libsrtp", "libstdc++", "libvpx", "libx11", "libxcb", "libxcomposite", "libxdamage", "libxext", "libxfixes", "libxkbcommon", "libxrandr", "libxtst", "lz4", "minizip", "openal", "openh264", "openssl", "opus", "pango", "pipewire", "qrcodegencpp-cmake", "qt6-base", "qt6-declarative", "qt6-imageformats", "qt6-svg", "qt6-wayland", "rnnoise", "ttf-opensans", "xxhash", "zlib"],
    description = "Official Telegram Desktop client")
artix("tenacity", "1.3.5-3", "cff41bb1750aceadb282cf5141950307e43015cb3294ce4daea8ed8eeca0a788",
    needs = ["flac", "gtk3", "jack2", "libebml", "libid3tag", "libmad", "libmatroska", "libsoxr", "lilv", "lv2", "portaudio", "portmidi", "portsmf", "soundtouch", "suil", "twolame", "vamp-plugin-sdk", "wxwidgets-common", "wxwidgets-gtk3"],
    description = "An easy-to-use multi-track audio editor and recorder, forked from Audacity")
artix("terminology", "1.14.2-1.1", "af2d3f46f50314b86da9937a5878b548c124ad427e3a39343504343922d8b961",
    needs = ["efl", "libsndfile", "libpulse"],
    description = "EFL based terminal emulator")
artix("terminus-font", "4.49.1-8", "da511385aca51b8f012dc93ffaca03e5d31f2c6f873805a0cacd50b5623571cb", arch = "any",
    description = "Monospace bitmap font (for X11 and console)")
artix("termshark", "2.4.0-2.1", "b58a339a6fc73a64f0522b9c886f1b9c827f0caa581045504863438e17cdfc18",
    needs = ["glibc", "wireshark-cli"],
    description = "Terminal UI for tshark, inspired by Wireshark")
artix("thunar", "4.20.11-1", "e736ef7ee4f2099843eb68041241e82162cbd645936c794a69a326a46da56f19",
    needs = ["desktop-file-utils", "libexif", "hicolor-icon-theme", "libnotify", "pcre2", "libgudev", "exo", "libxfce4util", "libxfce4ui"],
    description = "Modern, fast and easy-to-use file manager for Xfce")
artix("thunar-archive-plugin", "0.6.0-1", "51b77c5f5b5dc09bc4721bce21f30d01f65f178a7163a5f39f3a8e19dbaa724e",
    needs = ["thunar", "hicolor-icon-theme"],
    description = "Adds archive operations to the Thunar file context menus")
artix("thunar-media-tags-plugin", "0.6.0-1", "2cae828d0a88c9c737d3c4b39ec163e5e004ec4cc3ec6b73e13e0e1f163f1246",
    needs = ["taglib", "thunar"],
    description = "Adds special features for media files to the Thunar File Manager")
artix("thunar-volman", "4.20.0-2", "cda6c08d785bfba1fe82564ebb8af1f988c3c21eb73005d05c089fa11d025a2c",
    needs = ["thunar", "libxfce4ui", "hicolor-icon-theme"],
    description = "Automatic management of removable drives and media for Thunar")
artix("thunderbird", "162.0-1", "59a4e64d6da2479d2ab64be9eefccfb258be15f7bb3bbac797254982e9048644",
    needs = ["glibc", "gtk3", "mailcap", "dbus", "dbus-glib", "alsa-lib", "nss", "hunspell", "sqlite", "gnu-free-fonts", "libvpx", "zlib", "bzip2", "botan", "libwebp", "libevent", "libjpeg-turbo", "libffi", "nspr", "libgcc", "libstdc++", "libx11", "libxrender", "libxfixes", "libxext", "libxcomposite", "libxdamage", "pango", "cairo", "gdk-pixbuf2", "freetype2", "fontconfig", "glib2", "pixman", "gnupg", "json-c", "libcanberra", "ffmpeg"],
    description = "Standalone mail and news reader from mozilla.org")
artix("thunderbird-i18n-af", "162.0-1", "382ad16b0fa09e9f3c6b68a830f407bee089bf9b5f4f68b2cd35d136d2ce45f9",
    needs = ["thunderbird"],
    description = "Afrikaans language pack for Thunderbird")
artix("thunderbird-i18n-ar", "162.0-1", "000558bbb2caec49486e8b9a0d05db8e90a0f3410b0bb9b2d8f287be36104a0d",
    needs = ["thunderbird"],
    description = "Arabic language pack for Thunderbird")
artix("thunderbird-i18n-ast", "162.0-1", "85a03e206c9271a4c525d062df98d61569c03d13e30a59acf865e092445b2b48",
    needs = ["thunderbird"],
    description = "Asturian language pack for Thunderbird")
artix("thunderbird-i18n-be", "162.0-1", "d7f01567ed156d0804aaf3c0f6c299229f11e18e1bcd2b5c28279337307d995a",
    needs = ["thunderbird"],
    description = "Belarusian language pack for Thunderbird")
artix("thunderbird-i18n-bg", "162.0-1", "f88cb4b9d46af2d7fe35b752c080e829b1e5d5abafb2025c0849918b65237919",
    needs = ["thunderbird"],
    description = "Bulgarian language pack for Thunderbird")
artix("thunderbird-i18n-br", "162.0-1", "111bbd1feae13d154d66952cf9f70500db4799122f200c77e40797d22829a7b3",
    needs = ["thunderbird"],
    description = "Breton language pack for Thunderbird")
artix("thunderbird-i18n-ca", "162.0-1", "ffee858e62b9fb72703bd1a04b4187118a09e347c386e8bd576a8be144c70cda",
    needs = ["thunderbird"],
    description = "Catalan language pack for Thunderbird")
artix("thunderbird-i18n-cak", "162.0-1", "7ce2e05aa8315d8ecda489323bcedb2a83f659dd9a42d55ce49a04c850d19bd2",
    needs = ["thunderbird"],
    description = "Kaqchikel language pack for Thunderbird")
artix("thunderbird-i18n-cs", "162.0-1", "f651eb76ee2e9710374530e27417d1e6ed55ae2a8571688f60c4f8bbbda91a18",
    needs = ["thunderbird"],
    description = "Czech language pack for Thunderbird")
artix("thunderbird-i18n-cy", "162.0-1", "271a53c2946d47b867ed8a1b6b5c49354da164d9bdd6faec59be3a7ef804c350",
    needs = ["thunderbird"],
    description = "Welsh language pack for Thunderbird")
artix("thunderbird-i18n-da", "162.0-1", "a05de1ecd6bd148c3d0a4b1374561998eafed5887022099813f37fbb3d83ff2d",
    needs = ["thunderbird"],
    description = "Danish language pack for Thunderbird")
artix("thunderbird-i18n-de", "162.0-1", "f0fb9ac7bda382cf216cc6827672e4038ba27d8584447fc79eb6f1be8e4f11fa",
    needs = ["thunderbird"],
    description = "German language pack for Thunderbird")
artix("thunderbird-i18n-dsb", "162.0-1", "f4a3f1608b6c9b2c664f8569c778167960bb3a63baa6eef65b4e4fee89821470",
    needs = ["thunderbird"],
    description = "Lower Sorbian language pack for Thunderbird")
artix("thunderbird-i18n-el", "162.0-1", "33e671b182652e5d5968db869ed4db48c5ccd916ac89e77d784d563a0a06d181",
    needs = ["thunderbird"],
    description = "Greek language pack for Thunderbird")
artix("thunderbird-i18n-en-gb", "162.0-1", "378aad3d800ca220640b52855a001532dcdfce2b663a3fc2f8b9c0e2c6eb030d",
    needs = ["thunderbird"],
    description = "English (British) language pack for Thunderbird")
artix("thunderbird-i18n-en-us", "162.0-1", "898b700251610dab6f58674e6f93575d380044efcad478a241529ea497680bea",
    needs = ["thunderbird"],
    description = "English (US) language pack for Thunderbird")
artix("thunderbird-i18n-es-ar", "162.0-1", "c917eb45a640df5556e3b4d9a57c33c2e5e0a41ac2b4f1a1d3e5ae1987a66bee",
    needs = ["thunderbird"],
    description = "Spanish (Argentina) language pack for Thunderbird")
artix("thunderbird-i18n-es-es", "162.0-1", "e7f945da9d3b8ac088d587db865ce2866667809c855becc7ab0265379c363384",
    needs = ["thunderbird"],
    description = "Spanish (Spain) language pack for Thunderbird")
artix("thunderbird-i18n-et", "162.0-1", "57fc72152b6c93fbd5022ddd6f1407cfb6a30e18431f127511f3e447288656c6",
    needs = ["thunderbird"],
    description = "Estonian language pack for Thunderbird")
artix("thunderbird-i18n-eu", "162.0-1", "5f9a5fd4a455208840554d5cda6cdf6934c1067bcba62755fd28b2d2390a7db9",
    needs = ["thunderbird"],
    description = "Basque language pack for Thunderbird")
artix("thunderbird-i18n-fi", "162.0-1", "08239bbac7e61ec570c7fae7ef6323786fc6ff72e505dfac4ef592fab4140b9b",
    needs = ["thunderbird"],
    description = "Finnish language pack for Thunderbird")
artix("thunderbird-i18n-fr", "162.0-1", "e9b93f2131547798f56e83536b403c59866e881eaab0fade80b3289c1fe85b5b",
    needs = ["thunderbird"],
    description = "French language pack for Thunderbird")
artix("thunderbird-i18n-fy-nl", "162.0-1", "c2a6e97dc8fd1dd856c0a6c956e7fcf87a6e781b1d395b0d26bc3db8914b364e",
    needs = ["thunderbird"],
    description = "Frisian language pack for Thunderbird")
artix("thunderbird-i18n-ga-ie", "162.0-1", "6dfbed9acb8ab11c34ef9200a65085f327832a73b26220c78d1080c602a4a454",
    needs = ["thunderbird"],
    description = "Irish language pack for Thunderbird")
artix("thunderbird-i18n-gd", "162.0-1", "b5d48571293b003356c64fed6874926809200fe1478790270a1564b9e4fd1a34",
    needs = ["thunderbird"],
    description = "Gaelic (Scotland) language pack for Thunderbird")
artix("thunderbird-i18n-gl", "162.0-1", "c3cd53facd87f73408d0f8a85ec48f4427a8b30c9596dd42b9aed1c640385cbc",
    needs = ["thunderbird"],
    description = "Galician language pack for Thunderbird")
artix("thunderbird-i18n-he", "162.0-1", "256b4a7f5213302db49113a7cb600d738a43077cce4994fce47922dac05c64e8",
    needs = ["thunderbird"],
    description = "Hebrew language pack for Thunderbird")
artix("thunderbird-i18n-hr", "162.0-1", "90265e0fe8b63236ef2fc658469938501e5a19005565610a6ec4289f51bad30a",
    needs = ["thunderbird"],
    description = "Croatian language pack for Thunderbird")
artix("thunderbird-i18n-hsb", "162.0-1", "429d99f6de0d23578b828011ea018bc4ac4fb572a622944307856330c5d491bc",
    needs = ["thunderbird"],
    description = "Upper Sorbian language pack for Thunderbird")
artix("thunderbird-i18n-hu", "162.0-1", "b24b26dc1f823ec4bd481f66b960b6c960f9304116fd349f3aa90d8a6a77804f",
    needs = ["thunderbird"],
    description = "Hungarian language pack for Thunderbird")
artix("thunderbird-i18n-hy-am", "162.0-1", "266a86f6f294b059a590907588d462e55c19048cf40733a1bd670c039f33bfc6",
    needs = ["thunderbird"],
    description = "Armenian language pack for Thunderbird")
artix("thunderbird-i18n-id", "162.0-1", "604f82b75fb94d2b100f6af15c46640ca46d8a29b2d221b92019ed63631ced54",
    needs = ["thunderbird"],
    description = "Indonesian language pack for Thunderbird")
artix("thunderbird-i18n-is", "162.0-1", "b3653d536d0e08b621d3a36ed13ea929f53e522481dd63b38f1d8335855856c6",
    needs = ["thunderbird"],
    description = "Icelandic language pack for Thunderbird")
artix("thunderbird-i18n-it", "162.0-1", "13dbfd4166eab83d9be363e3d0f46f1b8b19e792cf3936258632a8043dec6234",
    needs = ["thunderbird"],
    description = "Italian language pack for Thunderbird")
artix("thunderbird-i18n-ja", "162.0-1", "e1030b85a664d7fec6f146c532502841a3f9d30dc5ec230dbd3d1f3ce08b2654",
    needs = ["thunderbird"],
    description = "Japanese language pack for Thunderbird")
artix("thunderbird-i18n-ka", "162.0-1", "dd5bcf7b3637251e3bd107e41f282a3f660e9cbb5470c131d966bc73f0cf092a",
    needs = ["thunderbird"],
    description = "Georgian language pack for Thunderbird")
artix("thunderbird-i18n-kab", "162.0-1", "5b4623953e0c893698cc475f9d27d97f055936d72a39abc0c33171c38d4db3e1",
    needs = ["thunderbird"],
    description = "Kabyle language pack for Thunderbird")
artix("thunderbird-i18n-kk", "162.0-1", "38937616bc9abfdea6f1405881fa0d43a6617b86a22b009673c6427bd984a2b1",
    needs = ["thunderbird"],
    description = "Kazakh language pack for Thunderbird")
artix("thunderbird-i18n-ko", "162.0-1", "8b223b97e77e18ceff05bd577930356d98359116ba6b4b905246829e175c3a61",
    needs = ["thunderbird"],
    description = "Korean language pack for Thunderbird")
artix("thunderbird-i18n-lt", "162.0-1", "26abc1d464ce452730656d4334fec27c443599294f303edee31c3a797d9bbbe0",
    needs = ["thunderbird"],
    description = "Lithuanian language pack for Thunderbird")
artix("thunderbird-i18n-ms", "162.0-1", "c25867ae18b4184651448243a6f26bcb0b4c2687e8248b660ac1f9a69d754d91",
    needs = ["thunderbird"],
    description = "Malay language pack for Thunderbird")
artix("thunderbird-i18n-nb-no", "162.0-1", "023edfb5774a9b90bafcc0c4f6bc706e483fb9b37a276f90f342bc9c8612952a",
    needs = ["thunderbird"],
    description = "Norwegian (Bokmål) language pack for Thunderbird")
artix("thunderbird-i18n-nl", "162.0-1", "68b3284bdd88c37a72217e54a3c18a04c124e74ae2ef98526b3c6e9e48556c5d",
    needs = ["thunderbird"],
    description = "Dutch language pack for Thunderbird")
artix("thunderbird-i18n-nn-no", "162.0-1", "fb528104d1f49b1999caca96c123d4bb35203ee2f4403e38eadc97a9237d8f04",
    needs = ["thunderbird"],
    description = "Norwegian (Nynorsk) language pack for Thunderbird")
artix("thunderbird-i18n-pa-in", "162.0-1", "816061b8332f86efa0753d5aa5dd24cfb75f47c86aaec0350ee4d41ca50d06cc",
    needs = ["thunderbird"],
    description = "Punjabi (India) language pack for Thunderbird")
artix("thunderbird-i18n-pl", "162.0-1", "a497a315fdd6b7cf5e580d3594a836cc275e11bcd5c212d878c95a09b5dc5ebe",
    needs = ["thunderbird"],
    description = "Polish language pack for Thunderbird")
artix("thunderbird-i18n-pt-br", "162.0-1", "4389eabd653b04a580a21f6f6f2e6fe881ea7a75eb1881f40b839a4c8c8fe0af",
    needs = ["thunderbird"],
    description = "Portuguese (Brazilian) language pack for Thunderbird")
artix("thunderbird-i18n-pt-pt", "162.0-1", "82b86ec1b086ae5375411cb5e1a64d9ce5850e7e6c4380960f746e9acd4d65e2",
    needs = ["thunderbird"],
    description = "Portuguese (Portugal) language pack for Thunderbird")
artix("thunderbird-i18n-rm", "162.0-1", "aac51b23de366de4ed5f6bbdb98e508877ac1b99904c662c19acaa08faef52fe",
    needs = ["thunderbird"],
    description = "Romansh language pack for Thunderbird")
artix("thunderbird-i18n-ro", "162.0-1", "1791a3f99d1c65851d99f361b5346f783ebcdc2ff8bcad0bd0b098bdb64bc368",
    needs = ["thunderbird"],
    description = "Romanian language pack for Thunderbird")
artix("thunderbird-i18n-ru", "162.0-1", "4e0ee45a6d24e5d83cf537ff124eed75804050a753d80bebe5900fe9d4d9c9b7",
    needs = ["thunderbird"],
    description = "Russian language pack for Thunderbird")
artix("thunderbird-i18n-sk", "162.0-1", "d0acc9b43377764df2843df25af206404b54748643c708377c9a4b6107322d1f",
    needs = ["thunderbird"],
    description = "Slovak language pack for Thunderbird")
artix("thunderbird-i18n-sl", "162.0-1", "db9018c6847113bda57e8f9dcb1a04467aba7a35f691ece66c8352971921b026",
    needs = ["thunderbird"],
    description = "Slovenian language pack for Thunderbird")
artix("thunderbird-i18n-sq", "162.0-1", "e66da5a068c65bcdf761fe17aea56370e1da9fcc91bf2c2e6b7ec4c69589517b",
    needs = ["thunderbird"],
    description = "Albanian language pack for Thunderbird")
artix("thunderbird-i18n-sr", "162.0-1", "0ef13321ff51b07a571605ecd29e6836ffcfa5826b858084b9dac799528cebfb",
    needs = ["thunderbird"],
    description = "Serbian language pack for Thunderbird")
artix("thunderbird-i18n-sv-se", "162.0-1", "15cffbcf557e6d65f3084cc96328ff94d5e08a1075fe1dbed38efcf9bb4ceff2",
    needs = ["thunderbird"],
    description = "Swedish language pack for Thunderbird")
artix("thunderbird-i18n-th", "162.0-1", "4217d0f7f2fb84f3580358fad27785eff3fce050ed67fc56be2694877b35a9ee",
    needs = ["thunderbird"],
    description = "Thai language pack for Thunderbird")
artix("thunderbird-i18n-tr", "162.0-1", "6137055654295dd29bde22bcf273ab5ac6c35f4b1901a3c20736c395453034d1",
    needs = ["thunderbird"],
    description = "Turkish language pack for Thunderbird")
artix("thunderbird-i18n-uk", "162.0-1", "3cfb68af835c436eca7ddbdc17e2b0aab252ea7ad063e8d29472afc593ba46d7",
    needs = ["thunderbird"],
    description = "Ukrainian language pack for Thunderbird")
artix("thunderbird-i18n-uz", "162.0-1", "9d9309a9198136f42baf1bdee49a44bbe2fd5b5b21cd8e17b3b98ec46196b129",
    needs = ["thunderbird"],
    description = "Uzbek language pack for Thunderbird")
artix("thunderbird-i18n-vi", "162.0-1", "cb809722b327fd81916ed6160a5d003c5bbc8fd09552b8535f142bf2228b77e1",
    needs = ["thunderbird"],
    description = "Vietnamese language pack for Thunderbird")
artix("thunderbird-i18n-zh-cn", "162.0-1", "b5f4fee35b68bf489a08864f29868a16ccacec0c9bf6d60cfdb27dad10d0342f",
    needs = ["thunderbird"],
    description = "Chinese (Simplified) language pack for Thunderbird")
artix("thunderbird-i18n-zh-tw", "162.0-1", "71a7254b5cea9da2b5194c476fbb653e4e041999b40a815cd40f322c54543d12",
    needs = ["thunderbird"],
    description = "Chinese (Traditional) language pack for Thunderbird")
artix("thunderbird-ublock-origin", "1.77.4-1", "dc6b02dbd1569acac5431c82f47b5e6c09ca0dba2a4ed4af358f9561a00d6df0", arch = "any",
    description = "Efficient blocker add-on for various browsers. Fast, potent, and lean")
artix("tigervnc", "1.16.2-6", "c5975be72c8f1a6e68e8d5e36a59ada381bc7fa78f2ea377825859b3bff68e85",
    needs = ["bash", "ffmpeg", "fltk1.3", "gmp", "gnutls", "hicolor-icon-theme", "libglvnd", "libjpeg-turbo", "libpipewire", "libunwind", "libx11", "libxau", "libxcvt", "libxdamage", "libxdmcp", "libxext", "libxfixes", "libxfont2", "libxi", "libxkbcommon", "libxrender", "libxshmfence", "libxtst", "mesa", "nettle", "pam", "perl", "pixman", "libudev", "xkeyboard-config", "xorg-xauth", "xorg-xinit", "xorg-xkbcomp", "xorg-xsetroot", "zlib"],
    description = "Suite of VNC servers and clients based on the VNC 4 branch of TightVNC")
artix("tigervnc-openrc", "20261207-2", "fd84ad0cb62e8b6642d46a9a49e542a4847e36f3d2ec0c313c1e63e21e4557e4", arch = "any",
    needs = ["tigervnc"],
    description = "OpenRC tigervnc init script")
artix("tigervnc-s6", "20261202-1", "049a82651e939597be57e4d61844d36adcb8ad5b523553f4e149a80270100904", arch = "any",
    needs = ["tigervnc", "s6-base"],
    description = "s6-rc service scripts for tigervnc")
artix("timeshift", "26.11.3-1", "e6566de69a46bba1f3f62bc93dbb7c64375cdd4b384a7e5fbdc906a53015122c",
    needs = ["libgee", "json-glib", "gtk3", "vte3", "rsync", "xapp", "cronie"],
    description = "A system restore utility for Linux")
artix("tinydns", "0.3.2-1", "d6bd4c20f9b6e4c86ba7f997a7fd5594711d4e2e654a08b84b4a4c02ff27ce61",
    description = "Tiny cache DNS server")
artix("tinydns-dinit", "20211103-2", "b18fb692b4576a4b93c7890a347155a58621c58d2a18c59a5578eda28d028bb4", arch = "any",
    needs = ["tinydns"],
    description = "dinit service scripts for tinydns")
artix("tinydns-openrc", "20210505-1", "7bb3a54def9890b7e1ea2e33379d4ba18d91fb4e4ec39826ff394a3c35acbc96", arch = "any",
    needs = ["tinydns"],
    description = "tinydns OpenRC init")
artix("tinydns-runit", "20201010-2", "690e270eb0ad46eb87594c7c7ebc00776bf7222302384e039085487f2d8e1f81", arch = "any",
    needs = ["tinydns"],
    description = "Runit service script for tinydns")
artix("tinydns-s6", "20261202-1", "5068411905e39544b227c7db11fa9755b542405d9eee3fc3ef6746e1074be9b8", arch = "any",
    needs = ["tinydns", "s6-base"],
    description = "s6-rc service scripts for tinydns")
artix("tkg-gui", "r39-1", "e0249f63d2f0161a38075e008eb176a817aa7310aee05482bb8d8b772572be51",
    needs = ["gcc-libs", "glibc", "libxkbcommon", "libxcb", "wayland", "mesa", "openssl"],
    description = "Graphical interface for building custom Linux kernels using the linux-tkg build system")
artix("tkg-gui-git", "r39-1", "cf6547314285e5f57eb87c72e78f3c35d794ba68a164a5f7ad10296c6eefe527",
    needs = ["gcc-libs", "glibc", "libxkbcommon", "libxcb", "wayland", "mesa", "openssl"],
    description = "Graphical interface for building custom Linux kernels using the linux-tkg build system")
artix("tlottie", "1.0.7-1", "065aeba9629d62a472e90baea28bc45c912b7bc358c483ba66aa8bf076650e0b",
    needs = ["glibc", "libgcc"],
    description = "Rust library for drawing Lottie animations")
artix("tlsh", "4.12.0-2", "b2f43059559b77a87bb4a1893313e67cddb6be2b48e5ba862336f6505e77de9c",
    needs = ["glibc", "gcc-libs"],
    description = "Fuzzy matching library that generates a hash value which can be used for similarity comparisons")
artix("torbrowser-launcher", "0.3.9-1", "55d7addbce882e45acfb2f72a269c174f24f30499ee27562effb64205ad875e8", arch = "any",
    needs = ["dbus-glib", "gnupg", "hicolor-icon-theme", "pyside6", "python", "python-gpgme", "python-packaging", "python-pysocks", "python-requests", "tor"],
    description = "Securely and easily download, verify, install, and launch Tor Browser in Linux")
artix("toxcore", "1:0.2.23-1", "6ef005e016dab78dd6cac1611871538a99d6ca04a010142bba74f3e4d468cfad",
    needs = ["glibc", "libconfig", "libsodium", "libvpx", "opus"],
    description = "Secure, configuration-free, P2P Skype replacement backend")
artix("toxcore-dinit", "20211103-4", "bece6c791fd2f75223da42d1397850ba3750cee9f50072c2ef07def46d5ecad3", arch = "any",
    needs = ["toxcore"],
    description = "dinit service scripts for toxcore")
artix("toxcore-openrc", "20261208-1", "6063c789191882f20ba9a30428bd59a50f203a6624681422d89484aaeaa0f3d3", arch = "any",
    needs = ["toxcore"],
    description = "OpenRC tox init script")
artix("toxcore-runit", "20190504-3", "ebfcd37ed3edfa887769438168dca01df4ffa12d5ca71889910f4955da398669", arch = "any",
    needs = ["toxcore"],
    description = "Runit service script for toxcore")
artix("toxcore-s6", "20261202-1", "e6f80bb6fde44ec249d83b2d077e5ac5fed6063b35eff66daa0539187b160bd7", arch = "any",
    needs = ["toxcore", "s6-base"],
    description = "s6-rc service scripts for toxcore")
artix("toxic", "0.16.3-1", "d12fe6cb7accaa1803be0a364a1f92721c9ca202f685d2d945fc0ac27f036f55",
    needs = ["curl", "freealut", "glibc", "libconfig", "libnotify", "libpng", "libvpx", "libx11", "ncurses", "openal", "qrencode", "toxcore"],
    description = "CLI Tox client")
artix("trizen", "1.68-1.1", "817e34e666b39bb55df022390eea982988ca837ddaf1e2eb07ab4f33714856b4", arch = "any",
    needs = ["git", "pacutils", "perl", "perl-libwww", "perl-term-ui", "pacman", "perl-json", "perl-data-dump", "perl-lwp-protocol-https", "perl-term-readline-gnu"],
    description = "Trizen AUR Package Manager: lightweight pacman wrapper and AUR helper.")
artix("trojan", "1.16.0-19", "0fb7beca485f37252815bd0da627b8d8027b8ee522b55707fafc2af147f71c6c",
    needs = ["boost-libs", "openssl", "mariadb-libs"],
    description = "An unidentifiable mechanism that helps you bypass GFW")
artix("trojan-dinit", "20211103-4", "83cbc4680dfce3b6f1ddf686360119b3f87a636137867527c73ca19f60455550", arch = "any",
    needs = ["trojan"],
    description = "dinit service scripts for trojan")
artix("trojan-openrc", "20261208-1", "6f05f200235dac7093702b8787a5d047d2af7401259a310a2a5d74eca6a8f8e4", arch = "any",
    needs = ["trojan"],
    description = "OpenRC script for trojan")
artix("trojan-runit", "20210407-2", "8b5be544b2be7c806a1547fedb9d7328e49fbfce21a9c0917eff053d90b98891", arch = "any",
    needs = ["trojan"],
    description = "Runit service script for trojan")
artix("trojan-s6", "20261202-1", "efbe8663a058c9c5fae3a37bb6e0eedbb00ac1e7a0951962871dd7fb90628792", arch = "any",
    needs = ["trojan", "s6-base"],
    description = "s6-rc service scripts for trojan")
artix("ttf-0xproto-nerd", "3.5.1-2", "66e6144d50714a0020d330e36fb8f3c125c3fa2c0f181311d3bd5f379b7c91b4", arch = "any",
    description = "Patched font 0xProto from nerd fonts library")
artix("ttf-3270-nerd", "3.5.1-2", "8d35e8efd482b091e80a9414fbeae3d5517bce67f7b0beaff3688359667701ff", arch = "any",
    description = "Patched font IBM 3270 from nerd fonts library")
artix("ttf-adwaitamono-nerd", "3.5.1-2", "e26d48b18643341c023a0be7f2f222b4410484a2b830f26e476c855f4a2e7f2f", arch = "any",
    description = "Patched font Adwaita Mono from nerd fonts library")
artix("ttf-agave-nerd", "3.5.1-2", "6bf760031ac57a42fa76bc5431e5f4d457b89088d7c2a0971af95ee3fc6bcae6", arch = "any",
    description = "Patched font Agave from nerd fonts library")
artix("ttf-annotationmono-nerd", "3.5.1-2", "918d71886774145cbac15776bfbd732a3bc20c76eee67d46a96680ea59a1b115", arch = "any",
    description = "Patched font Annotation Mono from nerd fonts library")
artix("ttf-anonymouspro-nerd", "3.5.1-2", "0b4efb3374ca0d2008716a2527ee04a5783e2b9fcadf701a6119c2e17a28ad35", arch = "any",
    description = "Patched font Anonymous Pro (Anonymice) from nerd fonts library")
artix("ttf-arimo-nerd", "3.5.1-2", "2c5b06f11ef40135575aada9f1164db721cab90702a677e2611e4671f375a6f1", arch = "any",
    description = "Patched font Arimo from nerd fonts library")
artix("ttf-bigblueterminal-nerd", "3.5.1-2", "2097ce18aae99739e15c78b1d33b8f64c85f494fa13ca46cc305a24bc29c4631", arch = "any",
    description = "Patched font Big Blue Terminal from nerd fonts library")
artix("ttf-bitstream-vera-mono-nerd", "3.5.1-2", "87a7c193fb99ee85728269272b8b62b2d5ad2806dc7f6d12c55e559a432191c0", arch = "any",
    description = "Patched font Bitstream Vera Mono from nerd fonts library")
artix("ttf-cascadia-code-nerd", "3.5.1-2", "73951058a07f6b411bde04e919065cb81052f04863dd20ce8876eb6cadb873ad", arch = "any",
    description = "Patched font Cascadia Code (Caskaydia) from nerd fonts library")
artix("ttf-cascadia-mono-nerd", "3.5.1-2", "b68b831127bb4b76c1923d441b18997f23f7edfdddd31ed6801b81384e1b8941", arch = "any",
    description = "Patched font Cascadia Mono (Caskaydia) from nerd fonts library")
artix("ttf-cousine-nerd", "3.5.1-2", "27a5153b7b21e6bf3079ac68d44862f05981c34d2f32c7b03a637c7e65c5f244", arch = "any",
    description = "Patched font Cousine from nerd fonts library")
artix("ttf-d2coding-nerd", "3.5.1-2", "e2bd348f07acbdae9bce2df6b32313077acb0d4bf4fb7f7869c4db0c9d16c303", arch = "any",
    description = "Patched font D2Coding from nerd fonts library")
artix("ttf-daddytime-mono-nerd", "3.5.1-2", "f4a840e9b658235bb37001c1e51e7914e1143b01bd324899a2f7c71c7370e448", arch = "any",
    description = "Patched font Daddy Time Mono from nerd fonts library")
artix("ttf-dejavu-nerd", "3.5.1-2", "692d1876b77f7d352f3c494c35e5c7f308e359090d8932cbd7f6a76d9890d6be", arch = "any",
    description = "Patched font Dejavu Sans Mono from nerd fonts library")
artix("ttf-envycoder-nerd", "3.5.1-2", "f2f3c5d937640fa8ec028fce5684089867eddc06eeadb0e67c44c6053b23904d", arch = "any",
    description = "Patched font Envy Code R from nerd fonts library")
artix("ttf-fantasque-nerd", "3.5.1-2", "665f169cd1649682bb13da584e540c22b5bcddd717f1d4acd7adfbad11e59eb0", arch = "any",
    description = "Patched font Fantasque Sans Mono from nerd fonts library")
artix("ttf-firacode-nerd", "3.5.1-2", "381c1f92485924c43bc45fac17c4354409fa9b5032a9018097b19d6c106ede89", arch = "any",
    description = "Patched font Fira (Fura) Code from nerd fonts library")
artix("ttf-go-nerd", "3.5.1-2", "7a0ffbc517f04550e5ba8f40751daa4d6cbf417fdf1c2de573635a89c2ea0874", arch = "any",
    description = "Patched font Go Mono from nerd fonts library")
artix("ttf-gohu-nerd", "3.5.1-2", "317cc89ec68dd59049fea05c617265148432d23c415c5fe5a133d838d6508c2f", arch = "any",
    description = "Patched font Gohufont from nerd fonts library")
artix("ttf-googlesanscode-nerd", "3.5.1-2", "45cead1e391090010d17a8af9a13de9884cbf95884427302559decca9eefd4fd", arch = "any",
    description = "Patched font Google Sans Code from nerd fonts library")
artix("ttf-hack-nerd", "3.5.1-2", "d7e1209b16cef97a8874ebf96c9c2129cc5d373ae44ad01cd8fbbf6dd8723a1b", arch = "any",
    description = "Patched font Hack from nerd fonts library")
artix("ttf-heavydata-nerd", "3.5.1-2", "7c0a9dfb9aa21b22078bb5176dd79889f7ab0ba80721752883556da068a25237", arch = "any",
    description = "Patched font Heavy Data from nerd fonts library")
artix("ttf-iawriter-nerd", "3.5.1-2", "9b1fcebe10e30faa498a34327a021ba39356c82aeb8269674148461adab85f30", arch = "any",
    description = "Patched font iA Writer (iM Writing) from nerd fonts library")
artix("ttf-ibmplex-mono-nerd", "3.5.1-2", "8591f42d319f64486323643d729a76bd0c642e6697c646fed74b5f2e50336f08", arch = "any",
    description = "Patched font IBM Plex Mono (Blex) from nerd fonts library")
artix("ttf-inconsolata-go-nerd", "3.5.1-2", "8f864d66700c7ae238f31c255dbf1908bc84321cf3be6343937c7ea9f07f63c8", arch = "any",
    description = "Patched font Inconsolata Go from nerd fonts library")
artix("ttf-inconsolata-lgc-nerd", "3.5.1-2", "5de2a40b88e18c4625c03cf524fad8514816d02583e6af776a32c1243ae023ef", arch = "any",
    description = "Patched font Inconsolata LGC from nerd fonts library")
artix("ttf-inconsolata-nerd", "3.5.1-2", "48a85d9fb4b826779e235a6f836d18f0192bfc70b66083cc7ae19cd814660eb2", arch = "any",
    description = "Patched font Inconsolata from nerd fonts library")
artix("ttf-input-nerd", "3.5.1-1", "c440433fb37dcaeaf94ac9a75035e9dbefda8405fff8d5439497a23dc17bd042", arch = "any",
    description = "Patched font Input containing nerd font symbols")
artix("ttf-intone-nerd", "3.5.1-2", "4e27edfe0c4b19c6008993c7f7f04a85d5616436583a127bb36d2aad72c4d8b7", arch = "any",
    description = "Patched font Intone (Intel One) from nerd fonts library")
artix("ttf-iosevka-nerd", "3.5.1-2", "c766663ad48f920f237fa0a6c8b0243592be2e4b2292f0b8f7bfa266fa14d618", arch = "any",
    description = "Patched font Iosevka from nerd fonts library")
artix("ttf-iosevkaterm-nerd", "3.5.1-2", "a76594b5e89407996264f8da004a131a32ede06eca472a5bfb0596e49d39be13", arch = "any",
    description = "Patched font Iosevka Term from nerd fonts library")
artix("ttf-iosevkatermslab-nerd", "3.5.1-2", "000e3796d6aad6e77a88cf1e7fe25128a7179f3a83d62f38b27bcec4213af60b", arch = "any",
    description = "Patched font Iosevka Term Slab from nerd fonts library")
artix("ttf-jetbrains-mono", "2.304-2", "49f8d2235affa35a4dd28f0a8f8a581267860e76415fe7067d66e3cae7335c47", arch = "any",
    description = "Typeface for developers, by JetBrains")
artix("ttf-jetbrains-mono-nerd", "3.5.1-2", "0b78da01e384d132decce0b741985ab9085b8fd1062a06242ec74363013249ff", arch = "any",
    description = "Patched font JetBrains Mono from nerd fonts library")
artix("ttf-lekton-nerd", "3.5.1-2", "084c0552c60d33ac47a33c585f0b23dabe3fb7ab2f7cd5c5c3c05bf2a3c8972f", arch = "any",
    description = "Patched font Lekton from nerd fonts library")
artix("ttf-liberation-mono-nerd", "3.5.1-2", "725548cff7d843dd143ca7dde262b590e6811b10a1e3fe2dde7482e9b3a2ed1c", arch = "any",
    description = "Patched font Liberation Mono from nerd fonts library")
artix("ttf-lilex-nerd", "3.5.1-2", "d7dd868d86a5f1436f67100934b664c260cca1f0efd4ae4ad5b4b43283a2228e", arch = "any",
    description = "Patched font Lilex from nerd fonts library")
artix("ttf-martian-mono-nerd", "3.5.1-2", "85e9b1d8c02489645f36e126f0415ce320f33ccd8207d22a79652902c9843f78", arch = "any",
    description = "Patched font Martian Mono from nerd fonts library")
artix("ttf-meslo-nerd", "3.5.1-2", "a32c95989230f0e2b4f7463022947e3a14a6ccf3107b2a8f8eb8176674c28cd5", arch = "any",
    description = "Patched font Meslo LG from nerd fonts library")
artix("ttf-monofur-nerd", "3.5.1-2", "ba90935a2e0250a6ef0f8a5371175b5d9be7d4bc7f1b57d64669cfdd34e0b662", arch = "any",
    description = "Patched font Monofur from nerd fonts library")
artix("ttf-monoid-nerd", "3.5.1-2", "72ff33c401fbcb2afa212d234af2f636cf6c78d55376e530c94f0bdfc64009b1", arch = "any",
    description = "Patched font Monoid from nerd fonts library")
artix("ttf-mononoki-nerd", "3.5.1-2", "8dfbd325848ef645bbaf71ace15b4317e091e889548076c359433da021bda8fe", arch = "any",
    description = "Patched font Mononoki from nerd fonts library")
artix("ttf-mplus-nerd", "3.5.1-2", "1fea1efe6318a5091a7917d6645d3fb115332838f68c01f0e3e28ebfe9248039", arch = "any",
    description = "Patched font MPlus from nerd fonts library")
artix("ttf-noto-nerd", "3.5.1-2", "122356fcd26f485f916ce947c0c2734793e99882e6f613f9e7bb66ad4c87e825", arch = "any",
    description = "Patched font Noto from nerd fonts library")
artix("ttf-profont-nerd", "3.5.1-2", "2770ea12e2a0aef60ce434aea8b71300187233e25150609c5b21774024d2679d", arch = "any",
    description = "Patched font ProFont from nerd fonts library")
artix("ttf-proggyclean-nerd", "3.5.1-2", "96a8c56e28ef2e6c90546d89172ed292d05f04fc1041af31cc9adbcf419f1c17", arch = "any",
    description = "Patched font ProggyClean from nerd fonts library")
artix("ttf-recursive-nerd", "3.5.1-2", "27faa2497b0119dffd3ef5dd92087d899b53325a5b66d31a40e639b80accf706", arch = "any",
    description = "Patched font Recursive Mono (Rec Mono) from nerd fonts library")
artix("ttf-roboto-mono-nerd", "3.5.1-2", "deadc93f88ff036c0997aee88426401ac49e75103aa3a3edf030112064e1ef05", arch = "any",
    description = "Patched font Roboto Mono from nerd fonts library")
artix("ttf-sarasa-gothic", "1.0.44-1", "81331280f31a5671eb20734dbb54e47d3eef7ee7acb87d446fc70d05ec0a3162", arch = "any",
    description = "A CJK programming font based on Iosevka and Source Han Sans. (TTC)")
artix("ttf-sharetech-mono-nerd", "3.5.1-2", "1c36256942420ad844c8fa0a5dc16d886802581ab0e5794bf67781885a19d96d", arch = "any",
    description = "Patched font Share Tech Mono (Shure Tech Mono) from nerd fonts library")
artix("ttf-sourcecodepro-nerd", "3.5.1-2", "83f24943fe0544b5639fee52ba2e0a6694611af59ac85dc95d1b2e916983e1e0", arch = "any",
    description = "Patched font Source Code Pro from nerd fonts library")
artix("ttf-space-mono-nerd", "3.5.1-2", "7759c231ed5c893d51a8eb8359f99de6311e1ac195a2f6d669a317cd2b19f58d", arch = "any",
    description = "Patched font Space Mono from nerd fonts library")
artix("ttf-terminus-nerd", "3.5.1-2", "eab48d9e204350f5297c625cf2d855b3f0dcecab6bd26f8eef858a389e502ce7", arch = "any",
    description = "Patched font Terminus (Terminess) from nerd fonts library")
artix("ttf-tinos-nerd", "3.5.1-2", "c20732ac588fce00dca3b2c9f580a30ff9124a0dfd47a68d8fbd635dbd89c5ad", arch = "any",
    description = "Patched font Tinos from nerd fonts library")
artix("ttf-ubuntu-mono-nerd", "3.5.1-2", "0e8d2238e1edcff607de529d5c36661bdcdc00acb29ebbc11ff4b241442de6fb", arch = "any",
    description = "Patched font Ubuntu Mono from nerd fonts library")
artix("ttf-ubuntu-nerd", "3.5.1-2", "67cb126eb990bac4641349a45b2ac3754a490d45d0ee608c09c925b978f86c14", arch = "any",
    description = "Patched font Ubuntu from nerd fonts library")
artix("ttf-unifont", "16.0.02-1", "7568a84715f2e4f26e7c07b744e70d4dbf55e8fe66228d9a285bb2002333f662", arch = "any",
    description = "TrueType version of the GNU Unifont")
artix("ttf-victor-mono-nerd", "3.5.1-2", "775c756d0ad3880e57289a47cec48cd22a641cbda0a729369e98b59a76c72bac", arch = "any",
    description = "Patched font Victor Mono from nerd fonts library")
artix("ttf-zed-mono-nerd", "3.5.1-2", "fc8d43c4979072283ea8a9824db1044ff216fdd94937ad618ec70ade25c31db5", arch = "any",
    description = "Patched font Zed Mono from nerd fonts library")
artix("tumbler", "4.20.2-3", "74da5cf0d1cb583b46c6a77697a8c6540d2cb12784ccf14b2f2843545d092cf5",
    needs = ["libxfce4util", "gdk-pixbuf2", "hicolor-icon-theme"],
    description = "Thumbnail service implementing the thumbnail management D-Bus specification")
artix("tuned", "2.29.0-1", "3f1afa94264c54836f954039ef102dd155e9ab5533f574b536baef8f0eb4f776", arch = "any",
    needs = ["ethtool", "gawk", "hdparm", "polkit", "perf", "python-configobj", "python-dbus", "python-gobject", "python-linux-procfs", "python-pyudev"],
    description = "Daemon that performs monitoring and adaptive configuration of devices in the system")
artix("tuned-dinit", "20260619-1", "a5d616c787ce64d066d47dda76ae2c3d446832b0d62ed2fe4b5c81cebd35bbdd", arch = "any",
    needs = ["tuned"],
    description = "dinit service scripts for tuned")
artix("tuned-openrc", "20260619-1", "f61be130b48258f63026ade7f1a8e5a29f22e971984be7668797b629b45d21e5", arch = "any",
    needs = ["tuned"],
    description = "openrc service script for tuned")
artix("tuned-ppd", "2.29.0-1", "2c164080c7e9037efe2db00ed2b118b3f4a0268f428872e503a00609f495965e", arch = "any",
    needs = ["tuned", "python-pyinotify"],
    description = "Daemon that allows applications to easily transition to TuneD from power-profiles-daemon (PPD)")
artix("turnstile", "0.1.11-1", "71d7376bb455c09c5890a04c2ffe09a63ed491d0acdd031807e90650cb417dc9",
    needs = ["pam", "dinit-base"],
    description = "Work-in-progress session/login tracker as a logind alternative")
artix("turnstile-dinit", "0.1.11-1", "e32706a699e58f1e666538b75cc2369727c43eebfc485efa5f736d0962e02911",
    needs = ["turnstile"],
    description = "dinit service scripts for turnstile")
artix("turnstile-openrc", "20231002-2", "47636aa545c4d5f849e639568b8ef68928ff0eb139fece434bb29bd7bd5dfeaa", arch = "any",
    needs = ["turnstile"],
    description = "OpenRC turnstile init script")
artix("typst", "1:0.15.1-3", "926bd643a69c533c81f847309befb08cbc850387865fdb4134457b8c1d948d01",
    needs = ["glibc", "libgcc", "openssl"],
    description = "A markup-based typesetting system for the sciences")
artix("ublock-origin", "1.77.4-1", "bb65c40a4529a8bfb5385b9fec507539f5b7961e083236d0993a3e6985418429", arch = "any",
    description = "Efficient blocker add-on for various browsers. Fast, potent, and lean (unpacked webextension)")
artix("udpxy", "1.0.25.1-2", "4977854b6c4f1f1c006bc508c8ecc4db01699af2f3586a5bbc25fa63cd2acec6",
    description = "small-footprint UNIX/Linux daemon to relay multicast UDP traffic to client's TCP (HTTP) connection.")
artix("udpxy-dinit", "20211103-4", "c5996d1b70839f4e596c63fa92c935e7fb6699c382cef1d4e79e746d8ddb8aaf", arch = "any",
    needs = ["udpxy"],
    description = "dinit service scripts for udpxy")
artix("udpxy-openrc", "20261208-1", "fdab9edab0e863b03fc63c2f6ceebc855eedb54214e2f54bd5db68492f335f5c", arch = "any",
    needs = ["udpxy"],
    description = "udpxy OpenRC init")
artix("udpxy-runit", "20210407-2", "5078053e0fccc3a1499654decd4588e93fe0cff5a63848be58baa7779c533760", arch = "any",
    needs = ["udpxy"],
    description = "Runit service script for udpxy")
artix("udpxy-s6", "20261202-1", "d01370a8e00bf501174ea392a39caf7e38e6b13504f1cf1f96e744c630852d9f", arch = "any",
    needs = ["udpxy"],
    description = "s6-rc service scripts for udpxy")
artix("ueberzug", "18.3.2-1", "2f7e9550940c906dcce22a96cd50786912bca264891e10b1c68cfd6c51b154a4",
    needs = ["libxext", "libxres", "python-attrs", "python-docopt", "python-pillow"],
    description = "Command line util which allows to display images in combination with X11")
artix("ueberzugpp", "2.9.10-3", "b7b889ea3719d05fa073b3eb82f5b8a5cdb8ed5733e44cdd599d85a36d083c4b",
    needs = ["opencv", "libvips", "glib2", "libxcb", "xcb-util-image", "libsixel", "openssl", "spdlog", "libglvnd", "fmt", "chafa", "wayland", "onetbb", "glibc", "libgcc", "libstdc++", "xcb-util-errors"],
    description = "Command line utility which allows to display images in the terminal, written in C++")
artix("ufw-icon-bar", "1.2-0", "63d2ec2a0d499f14eeba10e78523c4681c75c35dfa5f9cdc4978549665539682", arch = "any",
    needs = ["yad", "gufw"],
    description = "System tray icon for gufw")
artix("uncrustify", "0.83.0-1", "615ca2e39cd847226b4d5187ff470308940fd06243f9e3fd1a20ac7259519066",
    needs = ["glibc", "libgcc", "libstdc++"],
    description = "A source code beautifier")
artix("ungoogled-chromium", "159.0.8154.58-1", "c15b37d91bcbaf573ecbc4e040621f93ebaa3c504de1ad47139afac4a4580641",
    needs = ["alsa-lib", "at-spi2-core", "cairo", "dbus", "expat", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "libcups", "libffi", "libgcc", "libgcrypt", "libpulse", "libstdc++", "libva", "libx11", "libxcb", "libxcomposite", "libxdamage", "libxext", "libxfixes", "libxkbcommon", "libxrandr", "libxss", "mesa", "nspr", "nss", "pango", "pciutils", "udev", "libudev", "ttf-liberation", "xdg-utils", "zlib", "fontconfig", "brotli", "libjpeg-turbo", "openh264", "simdutf", "highway", "dav1d", "flac", "libdrm", "libxml2", "zstd", "libwebp", "minizip", "opus", "double-conversion", "libxslt", "harfbuzz", "freetype2"],
    description = "A lightweight approach to removing Google web service dependency")
artix("unlzx", "1.1-2", "3a408bb89d6f555bbfc3e22578641da48c8c48ace83e3e2b88ca88c8fcbcc115",
    description = "Decompress Amiga lzx archives")
artix("unordered_dense", "5.4.0-1", "5c9fcf5c1e81d71f59f83b6cdbf4b57b203d3cec9059178e8def4db880f0e4b0", arch = "any",
    description = "A fast and densely stored hashmap and hashset")
artix("unrealircd", "6.2.8-1", "92335a9cc10fc0d0d87c90fd3eb1a1786fde7890b72f721e57f3a71ead8655fd",
    needs = ["openssl", "curl", "c-ares", "tre", "pcre2", "libnsl", "argon2", "libsodium", "jansson"],
    description = "Open Source IRC Server")
artix("unrealircd-dinit", "20211103-4", "d81d5608b2028b7a8eb1c9e189f41845946b0a1eccad41893af7febff75c9070", arch = "any",
    needs = ["unrealircd"],
    description = "dinit service scripts for unrealircd")
artix("unrealircd-openrc", "20261208-1", "a136701fb86960395e396f7a458693e2d96e638a7368bc62860c7dbe1aca2ac0", arch = "any",
    needs = ["unrealircd"],
    description = "unrealircd OpenRC init")
artix("unrealircd-runit", "20200425-3", "2a40dcfcc20b1794d1c072b3b826b82955f121938bc090ff41436e49dda4f736", arch = "any",
    needs = ["unrealircd"],
    description = "Runit service script for unrealircd")
artix("unrealircd-s6", "20261202-1", "d222989c6d3fbca9501839a25da8db675a805bf8531bc22e648f14999b9cf975", arch = "any",
    needs = ["unrealircd", "s6-base"],
    description = "s6-rc service scripts for unrealircd")
artix("utox", "0.18.1-8", "25f211507bfc4392f808790f867a33ec49ec57ea87a8c430bc521587b080b320",
    needs = ["dbus", "fontconfig", "freetype2", "glibc", "hicolor-icon-theme", "libfilteraudio", "libvpx", "libx11", "libxext", "libxrender", "openal", "toxcore", "v4l-utils"],
    description = "Lightweight Tox client")
artix("v2ray", "5.53.0-1", "a773d0a0001d4bd6f3cf5bc8e640bfe0d5acca223dd6ce8a197ba9dc91d30f03",
    needs = ["glibc", "v2ray-domain-list-community", "v2ray-geoip"],
    description = "A platform for building proxies to bypass network restrictions")
artix("v2ray-dinit", "20211103-4", "b4917b907ee56b7138c6ad3475c4e91c9aa42131faf0ddcbaf17a9096d186733", arch = "any",
    needs = ["v2ray"],
    description = "dinit service scripts for v2ray")
artix("v2ray-domain-list-community", "20261216124411-1", "d403cc8ba420b3aa4f3456b264e1a02014253d1e2d39428cb6f207e448b4cadb", arch = "any",
    description = "A list of domains to be used as geosites for routing purpose in Project V")
artix("v2ray-geoip", "202612050636-1", "8b129f8d4117cd30f76d242c933f345801ff9cdb3b707d637af8abc201dbfd2f", arch = "any",
    description = "GeoIP List for V2Ray")
artix("v2ray-openrc", "20261208-1", "cf24d8e7e4f759b7c962a66bb30602d2747c1f21023163a2dfde56ee93aee9ca", arch = "any",
    needs = ["v2ray"],
    description = "OpenRC v2ray init script")
artix("v2ray-runit", "20230501-1", "b56c046aee4103028704b2eb1e307503bb27f33457734b37932f7dd62a0417a3", arch = "any",
    needs = ["v2ray"],
    description = "Runit service script for v2ray")
artix("v2ray-s6", "20261202-1", "f427af152f70d9f275d9fef4f07d67945db4df5ae984b0352f4596838802d91b", arch = "any",
    needs = ["v2ray", "s6-base"],
    description = "s6-rc service scripts for v2ray")
artix("vagrant", "2.4.3-1", "b5297d43f7b8adf5533eadac5afce332ff290b225a65b8401bdcc98763dfcf36",
    needs = ["curl", "libarchive", "libssh2", "libxml2", "libxslt", "rsync", "ruby", "xz", "perl"],
    description = "Build and distribute virtualized development environments")
artix("vali", "0.1.1-2", "2c0554fb9c15af4ac72962dc1c33116df975533160e5ff1691bd899460f137ca",
    needs = ["aml", "glibc", "json-c"],
    description = "A C library and code generator for Varlink")
artix("vdirsyncer", "0.21.0-1", "a9312f485102fc11ca81b44f831e09a13cb9df62664bb7b4995193e562b49766", arch = "any",
    needs = ["python", "python-aiohttp", "python-aiostream", "python-click", "python-click-log", "python-requests", "python-tenacity"],
    description = "Synchronize CalDAV and CardDAV")
artix("vertex-themes", "20170128-1", "c06b61c5274e4094c663844c6592bef17b0e88a0a8fd50be9620a161f27eb9c5", arch = "any",
    needs = ["gtk-engine-murrine"],
    description = "Vertex Gtk2, Gtk3, Metacity, Xfwm, Cinnamon, MATE and GNOME Shell themes (GNOME 3.22 version)")
artix("vhba-module", "20260313-65", "68cdb8e01abdfcc26a2745848cb060fefca5a609e5932507da0674e73e48b227",
    needs = ["linux"],
    description = "Virtual SCSI adapter - Linux modules")
artix("vhba-module-dkms", "20260313-1", "67221134224909aa916a0988be84958a8b3aa5c9f15f2af80df463a73eeeca3b",
    needs = ["dkms"],
    description = "Virtual SCSI adapter - module sources")
artix("vicious", "2.7.1-1", "fb26b7b0dcb526f75b4061a944270c982ed8d5f604686f3b8bb00b33cec6b4eb", arch = "any",
    needs = ["lua53"],
    description = "Widgets for the Awesome window manager")
artix("vis", "0.9.r538.gbfef30aa-1", "166b7fd5a0abdf59696b58e7e91ae879c32970a4d9f78cc232d84d5e9dded2a0",
    needs = ["acl", "bash", "file", "glibc", "lua", "ncurses", "tre", "lua-lpeg"],
    description = "modern, legacy free, simple yet efficient vim-like editor")
artix("vis-lexers", "0.9.r538.gbfef30aa-1", "851f2a7b50c4ba1ca68c1a3c967e60e96cb41a249e5105ff5904fec52f156197",
    needs = ["vis", "lua-lpeg"],
    description = "syntax highlighting for vis editor")
artix("vis-syntax-highlighting", "0.9.r420.g6efb844b-1", "51fe48f91cd345e99708d44c0e6f5e42f8229898a57d67820a5d8542a09234b1",
    needs = ["vis", "lua-lpeg"],
    description = "syntax highlighting for vis editor")
artix("vnstat", "2.14-1", "9dd15146b1ab54d2b018a32d53513c871fd84bac2e98d14e154455ab70de6057",
    needs = ["bash", "sqlite"],
    description = "A console-based network traffic monitor")
artix("vnstat-dinit", "20211103-4", "c0f3fbb69ad5be520601818b5c46ed1f8e3919715ed8b4ae84fc99c057fcaf19", arch = "any",
    needs = ["vnstat"],
    description = "dinit service scripts for vnstat")
artix("vnstat-openrc", "20261208-1", "dfe9c4d07e6c3e7ebe54549fc42be962da5e83d4907db4af74f3dca76b9b591c", arch = "any",
    needs = ["vnstat"],
    description = "OpenRC vnstat init script")
artix("vnstat-runit", "20180314-5", "b8fd8f95084f04ff90525c47757e6eba5122fb8212b87c45978ad3ddf6bc62c1", arch = "any",
    needs = ["vnstat"],
    description = "Runit service script for vnstat")
artix("vnstat-s6", "20261202-1", "219511190dc88169f951aa1fd2cdf9b07a4a6efbdd227087ae09b1df9708a7b8", arch = "any",
    needs = ["vnstat", "s6-base"],
    description = "s6-rc service scripts for vnstat")
artix("voa", "0.7.6-1", "d6f9e0a88c23579203e2d3013408897b3538e22e8dd610c9dfbdb38a89da440a",
    needs = ["glibc", "libgcc"],
    description = "CLI for interacting with the File Hierarchy for the Verification of OS Artifacts (VOA)")
artix("voa-verifiers-arch", "20261204-1", "62e5401448bea8e54c14e788e43db5cbce2abaf6b055d3a8eeff56d10231c741", arch = "any",
    description = "Arch Linux verifiers for the Hierarchy for the Verification of OS Artifacts (VOA)")
artix("vpl-gpu-rt", "26.3.5-1", "be3b4d42883fffde55f43cb02a0d476e335951061456262cde476484690e4a09",
    needs = ["glibc", "intel-media-driver", "libdrm", "libgcc", "libstdc++", "libva"],
    description = "Intel VPL runtime implementation for Intel GPUs (Tiger Lake and newer)")
artix("vte-legacy", "0.28.2-2", "f023bde424b4b56f6a1f7a53386614e07ae9cee6255f0dfc6b69b1e5b14f9e50",
    needs = ["gtk2", "vte-common", "glib2-devel"],
    description = "Virtual Terminal Emulator widget for use with GTK2")
artix("warpinator", "2.0.9-1", "304cc6938cb51666a581b2c9852311887750411a03d8d317116b434b9c485356", arch = "any",
    needs = ["bash", "dconf", "gdk-pixbuf2", "glib2", "gtk3", "hicolor-icon-theme", "polkit", "python", "python-cairo", "python-cryptography", "python-gobject", "python-grpcio", "python-netifaces", "python-protobuf", "python-pynacl", "python-qrcode", "python-setproctitle", "python-xapp", "python-zeroconf", "xapp"],
    description = "LAN file sender, send and receive files across the network")
artix("waterfox-bin", "6.7.10-1", "da1711670883e9ceaeae3a40e75d9f98342a71b818684c5e410ed6d905075009",
    needs = ["gtk3", "libxt", "startup-notification", "mailcap", "dbus-glib", "ffmpeg", "gnu-free-fonts", "hicolor-icon-theme"],
    description = "Current/modern generation of customizable privacy-conscious web browser.")
artix("wayfire", "0.11.0-1", "22299ca3512d107188ae6d4626aa4d9508081f6cb34c2632624a679cf6fa6d03",
    needs = ["cairo", "glib2", "glibc", "libevdev", "libgcc", "libglvnd", "libgomp", "libinput", "libjpeg-turbo", "libpng", "libstdc++", "libxcb", "libxkbcommon", "pango", "pixman", "python", "artix-archlinux-support", "wayland", "wf-config", "wlroots0.20", "yyjson"],
    description = "3D Wayland compositor, inspired by Compiz and based on wlroots")
artix("wayfire-plugins-extra", "0.9.0-1", "42dd6f595be9c640aef899e1c68d99dcd40bfff24b5425d949da74aae295bde0",
    needs = ["wayfire", "cairo", "glibmm", "iio-sensor-proxy", "librsvg"],
    description = "Additional plugins for Wayfire")
artix("waylandpp", "1.0.1-1", "10da5c20204336b30d2dacff8b859a646e30d191ef8313d56aba2293d97e46c2",
    needs = ["wayland", "pugixml"],
    description = "Wayland C++ bindings")
artix("waylock", "1.6.0-1.1", "31c59f31c64d6a84d319570afa0cf00164ec686814233ab608e9af61cbe5e21b",
    needs = ["glibc", "libxkbcommon", "pam", "wayland"],
    description = "A simple screenlocker for wayland compositors")
artix("waypipe", "0.11.3-1", "10431d6c14378ba339415cbb4496bb552abd5cbb86bb404bc2073e3ec5ffda58",
    needs = ["lz4", "zstd", "vulkan-icd-loader", "mesa", "ffmpeg"],
    description = "A proxy for Wayland protocol applications; like ssh -X")
artix("wayvnc", "0.10.2-1", "41735a3bdb7432afa9ed55d2d19d23060cac54ee8b8c178b3680596968ba809e",
    needs = ["glibc", "jansson", "aml", "libdrm", "neatvnc", "pixman", "libxkbcommon", "mesa", "wayland"],
    description = "VNC server for wlroots-based Wayland compositors")
artix("wcm", "0.11.0-1", "89b87542f0090b8bdda257d09f14b1a9d3f1859dc10e6579f29f4751f3c291e5",
    needs = ["atkmm", "fmt", "glib2", "glibc", "glibmm", "gtk3", "gtkmm3", "hicolor-icon-theme", "libevdev", "libgcc", "libsigc++", "libstdc++", "libxkbcommon", "libxml2", "wayland", "wf-config"],
    description = "GTK application to configure Wayfire")
artix("wdisplays", "1.3.0-1", "4f1451e39088139d72c38d84caf7d13fd868e4d239d071f8ffb07bed4af98de7",
    needs = ["cairo", "glibc", "glib2", "gtk3", "hicolor-icon-theme", "libepoxy", "pango", "wayland"],
    description = "Graphical application for configuring Wayland displays")
artix("webappcontainer", "1.4.2-1", "bfcc59e0fc12aa9ae44408cbf9fbfa431ae5b789e0f9d9a2557bb8da79007943",
    needs = ["qt6-base", "qt6-svg", "qt6-webengine"],
    description = "Open any web app in this single, light weight, portable application with a tray icon.")
artix("webhook", "2.8.3-1", "726c28ed5fa0ae76bbf556f1e03de3610aebf10bda1f905def80f10d7705a8a8",
    needs = ["glibc"],
    description = "A lightweight incoming webhook server to run shell commands")
artix("webhook-dinit", "20211103-4", "ffd03aced2ea044576685adf2f1d7ee51cc78be6131c41696deaba6cafda6fa4", arch = "any",
    needs = ["webhook"],
    description = "dinit service scripts for webhook")
artix("webhook-openrc", "20261208-1", "c7ac488f9a7b2440cf92608d200600db78ed8a5d4199a025463084d86e0eaea4", arch = "any",
    needs = ["webhook"],
    description = "webhook OpenRC init")
artix("webhook-runit", "20210407-2", "f27bbe9c67983abe1fb3aff3c875e6f0f5ae7a50429a633c0dab4f83e3179d40", arch = "any",
    needs = ["webhook"],
    description = "Runit service script for webhook")
artix("webhook-s6", "20261202-1", "0018e571cd6b3dc14e40febb3fdce652674c8b736f653a94a40354c594f36526", arch = "any",
    needs = ["webhook", "s6-base"],
    description = "s6-rc service scripts for webhook")
artix("webmin-openrc", "20210122-1", "f08569383ee51270539de8902696d39d223a260d2e807cfe9f9664ef26a40b24", arch = "any",
    description = "Webmin OpenRC init script")
artix("webmin-s6", "20210122-2", "ccbb49d1510ce87b91df325f5cad52c23575eb7722bf941e411385211da0cb26", arch = "any",
    description = "Webmin s6 init script")
artix("wev", "1.1.0-1", "b0b59814e34972d3c89b6e3f0e3c67e14e5408f4a9dd8b827de18f554c70db2c",
    needs = ["wayland", "libxkbcommon"],
    description = "A tool for debugging wayland events on a Wayland window, analagous to the X11 tool xev")
artix("wezterm", "20240922.151228.2b76c63b-1", "e0155775b4e4f989479d7a214d06a8fed5e06fa9b5bf7ee3340471499423f3e0",
    needs = ["dbus", "fontconfig", "hicolor-icon-theme", "libx11", "libxkbcommon-x11", "wayland", "xcb-util-image", "xcb-util-keysyms", "xcb-util-wm"],
    description = "A terminal emulator implemented in Rust, using OpenGL ES 2 for rendering.")
artix("wf-shell", "0.11.0-2", "6196abd20e9921dce62b095c15790409b38b5a42eaeaa3f5a84dbb5db67b6efa",
    needs = ["alsa-lib", "cairomm-1.16", "ddcutil", "glib2", "glibc", "glibmm-2.68", "gtk4", "gtk4-layer-shell", "gtkmm-4.0", "hicolor-icon-theme", "libdbusmenu-glib", "libdrm", "libepoxy", "libgcc", "libpulse", "libsigc++-3.0", "libstdc++", "libwireplumber", "libxkbcommon", "mesa", "openssl", "pam", "wayfire", "wayland", "wf-config", "yyjson"],
    description = "GTK-based panel for Wayfire")
artix("wlogout", "1.2.2-0.1", "292a0724dcc3bfaf521ce4d62f06f961a61c46e2ca87f11aa84b17a28253504f",
    needs = ["gtk3", "gobject-introspection", "gtk-layer-shell"],
    description = "Logout menu for wayland")
artix("wlopm", "1.0.0-3", "40fa38e46232cc17e3f2a05c73b4ac26d67ea0d5668415e9d41e3951ee016803",
    needs = ["wayland", "wayland-protocols"],
    description = "Wayland output power management.")
artix("wlr-randr", "0.5.0-1", "5aa8a78cde6ecc3114ef9548f3e8893f371553984672b58e4038f4445c01ecd7",
    needs = ["wayland", "glibc"],
    description = "Utility to manage outputs of a Wayland compositor")
artix("wlrctl", "0.2.2-2", "4fd17be4749b4a2f378629dfd35773c400caf65783d1d06039647409a7d6551f",
    needs = ["wayland", "libxkbcommon"],
    description = "Utility for miscellaneous wlroots extensions")
artix("wlsunset", "0.4.0-1", "136f93bf101c9e9c664c2c6d3b517ff96c37a82f7dae239a06168cd8022e96c6",
    needs = ["wayland"],
    description = "Day/night gamma adjustments for Wayland compositors")
artix("wob", "0.16-2", "5a5d3012726504e327411caf45c2505f61b45f876aee87dbf7c4982687cc0701",
    needs = ["glibc", "libinih", "libseccomp", "wayland"],
    description = "A lightweight overlay volume/backlight/progress/anything bar for Wayland")
artix("woff2-font-awesome", "7.3.1-1", "53a6ce92e2ecb4dba480cefada17474be46a80ae4e19717b2d2714cf4c0c57cb", arch = "any",
    description = "Iconic font designed for Bootstrap - woff2 format")
artix("wofi", "1.5.3-1", "eec503bc846186134f883295ec0927cadd13de89c8cc663d71812fb5ab599023",
    needs = ["glibc", "cairo", "gdk-pixbuf2", "glib2", "gtk3", "pango", "wayland"],
    description = "launcher for wlroots-based wayland compositors")
artix("wxsvg", "1.5.25-7", "83452bd1f48fe0683bff1efefc3e15fbbbb5c35469cfb70baa9afa8e4b8d98b2",
    needs = ["cairo", "expat", "ffmpeg", "glib2", "glibc", "libexif", "libgcc", "libstdc++", "pango", "wxwidgets-common", "wxwidgets-gtk3"],
    description = "C++ library to create, manipulate and render SVG files")
artix("xapp", "3.4.4-1", "ba13a8eed3cef41d38f2049766071b69fc2ca4edc67635e0cc2f6497947dc51a",
    needs = ["bash", "cairo", "dconf", "gdk-pixbuf2", "glib2", "glibc", "gtk-layer-shell", "gtk3", "hicolor-icon-theme", "libdbusmenu-gtk3", "libgcc", "libgnomekbd", "libx11", "pango", "python", "python-gobject", "python-setproctitle", "wayland", "xapp-symbolic-icons"],
    description = "Common library for X-Apps project")
artix("xapp-symbolic-icons", "1.1.0-1", "3c86f3b788fd7163a15268476970d1b4ed89fe1d2f6332e0efb8bea349c54d3e", arch = "any",
    needs = ["hicolor-icon-theme"],
    description = "A set of symbolic icons for GTK applications and projects")
artix("xarchiver-gtk2", "0.5.4.26-1", "0fbc3c90c8689bb7dcfc571ef3d3932eef743e47997898194e196c99415b3da0",
    needs = ["gtk2"],
    description = "GTK2 frontend to various command line archivers")
artix("xautolock", "2.2-8", "50f0ba21bd37eb3c2c2edb29dd4b1cdfdafedaee58c6f451cc916cc23c8704d3",
    needs = ["libxss"],
    description = "An automatic X screen-locker/screen-saver")
artix("xbindkeys", "1.8.7-5", "42e4b21f3d8295f35c4790f322c5232d1b97caefdac2b8cc7a128cf6eafa999e",
    needs = ["libx11", "guile2.2"],
    description = "Launch shell commands with your keyboard or your mouse under X")
artix("xchpst", "0.8.6-1", "d58800a1c53430a60b452b4576a4adb400208b428a36581ec7fd18758b8638f3",
    needs = ["glibc", "libcap"],
    description = "A backwards-compatible chpst implementation with new hardening options using namespaces and capabilities")
artix("xchpst-compat", "0.8.6-1", "ab8164e4f3e0d55aa4fc03b94658d7fc08c55c2d588b315f87c371fa7ac0f8f1", arch = "any",
    needs = ["xchpst"],
    description = "A backwards-compatible chpst implementation with new hardening options using namespaces and capabilities (compat symlinks)")
artix("xcur2png", "0.7.1-9", "427cee22b6aa0482e6d4578558a4cb0d3a99234ae1042bb6e6903c23ee75c28d",
    needs = ["libpng", "libxcursor"],
    description = "Convert X cursors to PNG images")
artix("xcursor-breeze", "1:5.19.1-1", "6c20bf776d517f19893a56ad40ceaf488017e29e7e3bd6c4a0a86299d915e6e8", arch = "any",
    needs = ["libxcursor"],
    description = "Breeze cursor theme (KDE Plasma 5). This package is for usage in non-KDE Plasma desktops.")
artix("xcursor-premium", "0.3-10", "3699ea2c10ff43b1522bd59f6926395cbcf8ce4e87e77515267f3a83c1bc95f2", arch = "any",
    description = "Premium X Cursor Theme")
artix("xcursor-vanilla-dmz", "0.4.5.3-1", "14cf4335955ccb567c758f8364c88f7d4a1d9394322c6b833157adf420c01aef", arch = "any",
    description = "Vanilla DMZ cursor theme")
artix("xcursor-vanilla-dmz-aa", "0.4.5.3-1", "d05f4f8d7794a10acd07af9d7ff6147f0cc9944de87cb556d37e5b01c022a916", arch = "any",
    description = "Vanilla DMZ AA cursor theme")
artix("xdg-desktop-portal-cosmic", "1:1.12.0-1", "3d695fe9608b3c49cc64b2cde8aefdc8680693ec9be1acc8b6ce6c79bb66f370",
    needs = ["cosmic-icon-theme", "libgcc", "glibc", "libpipewire", "libxkbcommon", "mesa", "wayland", "xdg-desktop-portal"],
    description = "A backend implementation for xdg-desktop-portal for the COSMIC desktop environment")
artix("xdg-desktop-portal-lxqt", "1.5.0-1", "c9ea34ccfc8a137a44789241fd934fb17df9ead91ba56aa4e1aad6f2ac3f8e88",
    needs = ["qt6-base", "kwindowsystem", "xdg-desktop-portal", "libfm-qt"],
    description = "A backend implementation for xdg-desktop-portal using Qt/KDE Frameworks/libfm-qt")
artix("xdg-desktop-portal-xapp", "1.1.3-2", "74777ee64e1e2f0a44345bda5cfa905c25a755288af717af41792613c49b08f0",
    needs = ["gcc-libs", "glib2", "glibc", "gtk3", "xapp", "xapp-symbolic-icons", "xdg-desktop-portal", "xdg-desktop-portal-gtk"],
    description = "A backend implementation for xdg-desktop-portal using GTK and various pieces of Cinnamon/MATE/Xfce4 infrastructure")
artix("xdialog", "2.3.1-10", "f417a92f3196a30c1a2cd5c5e7013a17fec5b09cdcba9f55f1e9b9384171f530",
    needs = ["gtk2"],
    description = "A drop-in replacement for the 'dialog' or 'cdialog' programs")
artix("xed", "3.9.4-1", "6ad01cf58116f3f113962a7ba10bc28931323cb797f96feca6a3d696c39b856c",
    needs = ["at-spi2-core", "cairo", "dconf", "gdk-pixbuf2", "glib2", "glibc", "gspell", "gtk3", "gtksourceview4", "libpeas", "libx11", "libxml2", "pango", "python", "python-gobject", "xapp"],
    description = "A small and lightweight text editor")
artix("xenity", "3.44.6-1", "a3a7fb1aacc5aec9f4ac768054230412fda292bc230ad16da7cfa591518c2840",
    needs = ["gdk-pixbuf2", "glib2", "glibc", "gtk3", "libx11", "pango"],
    description = "Display graphical dialog boxes from shell scripts")
artix("xfburn", "0.8.0-1", "4f0c12860f77228b26905012061284775c0ecdeee3273a13967626ecb678a6a0",
    needs = ["libburn", "libisofs", "gtk3", "libxfce4ui", "exo", "gst-plugins-base-libs", "libgudev", "desktop-file-utils"],
    description = "A simple CD/DVD burning tool based on libburnia libraries")
artix("xfce4-appfinder", "4.20.0-2", "231b6e7f375441c575b8f504d5a4160dd2b5fbae6a8f5feef2cb01f99bd80efe",
    needs = ["libxfce4ui", "garcon", "xfconf", "hicolor-icon-theme"],
    description = "Application launcher and finder")
artix("xfce4-artwork", "0.1.1a_git20110420-7", "f393c497b5eef26ae11e07d41a79cac95a802516a352859491eaf8d77152b1e8", arch = "any",
    description = "Backdrops for the Xfce4 desktop")
artix("xfce4-battery-plugin", "1.2.0-1", "baff48c4279967fac1ac8991edeb9f08769d1d2c77565c7cbb791afb2adc5597",
    needs = ["xfce4-panel"],
    description = "A battery monitor plugin for the Xfce panel")
artix("xfce4-clipman-plugin", "1.7.0-1", "bd431499260b9cffea09c6cae72945583a690424d6ff4eea9e20e29fc3975e1b",
    needs = ["xfce4-panel", "libxtst", "qrencode"],
    description = "A clipboard plugin for the Xfce4 panel")
artix("xfce4-cpufreq-plugin", "1.3.0-1", "c2f34a0292db824c8ed3a24459e0747c1204237d4fee15668bf59e31657ac47a",
    needs = ["xfce4-panel"],
    description = "CPU frequency and governor plugin for the Xfce4 panel")
artix("xfce4-cpugraph-plugin", "1.3.0-1", "99c60b96209d72cbc3448cb87da3f2eeccacd6ffa5577fb271a7571c8d9053ae",
    needs = ["xfce4-panel", "xfconf"],
    description = "Graphical representation of the CPU load")
artix("xfce4-datetime-plugin", "0.8.3-2", "cfa1d8b857fa38405b3a2c0017ab2178abe817392fc61a60782cd0e444ee93f4",
    needs = ["xfce4-panel"],
    description = "A date and time display plugin for the Xfce panel")
artix("xfce4-dev-tools", "4.20.0-2", "8b0a6bce39512d4d83a1a6cde765af9d2a9256af170e716d6b4c5800ba80e878",
    needs = ["glib2", "gtk-doc"],
    description = "Xfce developer tools")
artix("xfce4-dict", "0.8.10-1", "c58cf899353cc63f80b050ec8870ddc91ea781110e072bf3ed26c1898fc93309",
    needs = ["xfce4-panel", "librsvg", "hicolor-icon-theme"],
    description = "A dictionary plugin for the Xfce panel")
artix("xfce4-diskperf-plugin", "2.8.0-2", "de9efbee9ff72ad9ab807aa4e3f42fb070754183a3361103995c707a29e73283",
    needs = ["xfce4-panel"],
    description = "Displays instant disk/partition performance in the Xfce4 panel")
artix("xfce4-docklike-plugin", "0.5.1-1", "5e8307750e4e2351f38360886d52e9c2acb933bd2c1e679e7ff451e34de230c1",
    needs = ["xfce4-panel", "libxfce4windowing", "libxfce4ui", "gtk3", "cairo", "glib2", "exo"],
    description = "A modern, docklike, minimalist taskbar for XFCE")
artix("xfce4-eyes-plugin", "4.7.0-1", "2f500c836ea0a4e5745f61647398ba08811929ae543f42969a27246580b82bb3",
    needs = ["xfce4-panel", "hicolor-icon-theme"],
    description = "A rolling eyes (following mouse pointer) plugin for the Xfce panel")
artix("xfce4-fsguard-plugin", "1.2.0-1", "049fd7f001ec144a0884a090411ebd19b8afb99b4159501941eb70b83ee02abd",
    needs = ["xfce4-panel"],
    description = "File system usage monitor plugin for the Xfce4 panel")
artix("xfce4-generic-slider", "1.1.0-1", "1b19fd66675477dee755b1c25d1067b1f9595eb012f56fb1e078afeb3a5d3fe4",
    needs = ["xfce4-panel"],
    description = "Xfce panel plugin for adjusting the value passed to a command")
artix("xfce4-genmon-plugin", "4.3.0-1", "7e898ce1158ce8e19647095ba6cbf7af75b82d89d34edf332d543c14b06e4a5d",
    needs = ["xfce4-panel", "hicolor-icon-theme"],
    description = "plugin that monitors customizable programs stdout for the Xfce4 panel")
artix("xfce4-kbdleds-plugin", "0.3.0-1", "c042ebc470374a845851dd70e86e677880b6d02f67f98c0e1de05e5b70c9b70b",
    needs = ["xfce4-panel"],
    description = "Xfce keyboard LEDs panel plugin")
artix("xfce4-mailwatch-plugin", "1.4.0-1", "0f90c225649676366efc4dc807db24fc1a6092600f1b1a406705b2b7d2251e3c",
    needs = ["xfce4-panel", "gnutls"],
    description = "Multi-protocol, multi-mailbox mail watcher for the Xfce4 panel")
artix("xfce4-mixer", "4.20.0-2", "ab28e44ae786a8922167c6a4bb9f9dd747a7e2ad41fc3308b8a11aa9706da8f4",
    needs = ["xfce4-panel", "alsa-utils", "gstreamer", "libkeybinder3", "libpulse", "sndio"],
    description = "A volume control application based on GStreamer")
artix("xfce4-mount-plugin", "1.2.0-1", "9edda1026d132a7e570cd0d3ded8c7e8a6a4c80a0b28afd771030355a1384e2f",
    needs = ["xfce4-panel"],
    description = "Mount/umount utility for the Xfce4 panel")
artix("xfce4-mpc-plugin", "0.6.0-1", "cf88d535fc039c411a78bc6774b4b8d371b880b1c7be515f57b6f15d5e9c844e",
    needs = ["xfce4-panel", "libmpd"],
    description = "Control the Music Player Daemon from the Xfce4 panel")
artix("xfce4-netload-plugin", "1.5.0-1", "edd51e49702d2a6f922b5543bab1e76f3cadf205cc24d7977223427483b34050",
    needs = ["xfce4-panel"],
    description = "A netload plugin for the Xfce panel")
artix("xfce4-notes-plugin", "1.12.0-1", "5cb7ec16eb2ea8aa9ace912ecf3e5ee0e366cecb8d7c1826b8e50213d251dd00",
    needs = ["xfce4-panel", "gtksourceview4", "hicolor-icon-theme"],
    description = "Notes plugin for the Xfce panel")
artix("xfce4-notifyd", "0.9.7-3", "da416c5ffff48dfa07932c792d89686773c45bf97d861db74667bf3b25f6ce74",
    needs = ["libxfce4ui", "libxfce4util", "libnotify", "xfconf", "sqlite", "libcanberra", "gtk-layer-shell", "hicolor-icon-theme"],
    description = "Notification daemon for the Xfce desktop")
artix("xfce4-panel", "4.20.8-1", "a9759cddc1fffbed33fbf562a92f36bac9bbffcad523053c19ace1432c31eedd",
    needs = ["exo", "garcon", "gtk-layer-shell", "libxfce4ui", "xfconf", "libwnck3", "libdbusmenu-gtk3", "libxfce4windowing", "hicolor-icon-theme", "desktop-file-utils"],
    description = "Panel for the Xfce desktop environment")
artix("xfce4-panel-profiles", "1.1.1-1", "86900cb5308d47eb035c09417b97f495f2382db4667d24ac60e151fa9bc9d552", arch = "any",
    needs = ["xfce4-panel", "python", "python-gobject", "python-psutil"],
    description = "Simple application to manage Xfce panel layouts")
artix("xfce4-places-plugin", "1.9.0-1", "2dcaf6d8a2d977c2c98780a675d2a12a5854554529f44399689321ad2369f0d5",
    needs = ["libnotify", "xfce4-panel"],
    description = "A menu with quick access to folders, documents, and removable media")
artix("xfce4-power-manager", "4.20.1-1", "dd051ad76d961132bd45659cfca5283e692592eae2e5028f0f58a50f2d672aa0",
    needs = ["libxfce4ui", "upower", "libnotify", "hicolor-icon-theme"],
    description = "Power Manager for Xfce")
artix("xfce4-pulseaudio-plugin", "0.5.1-1", "25954e14ac507dd78c8ef5c0122af4b8532e03b4a12e0c50cc7c77bff8862a96",
    needs = ["xfce4-panel", "libpulse", "libkeybinder3", "libnotify", "libcanberra"],
    description = "Pulseaudio plugin for the Xfce4 panel")
artix("xfce4-screensaver", "4.20.2-1", "d9c25c565bfe639be78093f403f16845813971114010749ae0494c0e7bb92ffa",
    needs = ["libxss", "libxklavier", "libwnck3", "garcon", "dbus-glib", "python", "python-gobject"],
    description = "Xfce Screensaver")
artix("xfce4-screenshooter", "1.11.4-1", "bffaf51d28cfcfb1897e6d24a96189673634aeb64467766453b5d6b21045c73e",
    needs = ["xfce4-panel", "hicolor-icon-theme"],
    description = "An application to take screenshots")
artix("xfce4-sensors-plugin", "1.5.0-2", "a8a85333dc83030319ef17fbaa4150b95dcbe7125f2f021ed56f14664fcb0012",
    needs = ["xfce4-panel", "lm_sensors", "libnotify", "libxnvctrl", "hicolor-icon-theme"],
    description = "Sensors plugin for the Xfce panel")
artix("xfce4-session", "4.20.4-1", "15ae41cba27f42bfd83bf6ca0d385b780e6e2463ecebf9047c2bca56127c3750",
    needs = ["libxfce4ui", "libwnck3", "libxfce4windowing", "xfconf", "libsm", "polkit", "gtk-layer-shell", "xorg-iceauth", "xorg-xinit", "xorg-xrdb", "polkit-gnome", "hicolor-icon-theme"],
    description = "Xfce's session manager")
artix("xfce4-settings", "4.20.5-1", "282cf783d4f31bbf9d223768f3a2e1acbb0cb1fc727d91ba6b9d43a3f64377bd",
    needs = ["exo", "garcon", "libxfce4ui", "xfconf", "libnotify", "libcanberra", "colord", "libxklavier", "elementary-icon-theme", "gnome-themes-extra"],
    description = "Xfce's Configuration System")
artix("xfce4-smartbookmark-plugin", "0.6.0-2", "e1efc867ec98cfdcb78532ff7777212d2c058f57d76dbc6e71a0fcca84dfbdcb",
    needs = ["xfce4-panel"],
    description = "Allows you to send requests directly to your browser and perform a custom search")
artix("xfce4-systemload-plugin", "1.4.0-1", "37882116e18e5c0581e95e9419094574da7d9e1b54c741b11ef2958c592e3f74",
    needs = ["xfce4-panel", "libgtop", "upower"],
    description = "System load plugin for the Xfce panel")
artix("xfce4-taskmanager", "1.6.0-1", "7e1f6ed8031d73f07ec6eb66c00e2ca5deb865ae1a662f340c534f857119b2b0",
    needs = ["libxfce4ui", "xfconf", "libxmu", "libwnck3"],
    description = "Easy to use task manager")
artix("xfce4-terminal", "1.2.0-1", "7a89e14b6b8acef54dbd7d37120ec75cd37f314a3d5c5a09c5018a00ca6900b8",
    needs = ["libutempter", "libxfce4ui", "vte3", "gtk-layer-shell", "hicolor-icon-theme"],
    description = "A modern terminal emulator primarily for the Xfce desktop environment")
artix("xfce4-time-out-plugin", "1.2.0-1", "b7d634ed2eea8bae815b3dc23f0f86897aa20b5bbf000b2049f268b419517123",
    needs = ["xfce4-panel"],
    description = "Take a break from your computer with this plugin for Xfce4")
artix("xfce4-timer-plugin", "1.8.0-1", "6f43a2dd3a72fea8b2972dd9f69c22131bc3718a721bf6fbaf8b072d8ca5d0b5",
    needs = ["xfce4-panel"],
    description = "Plugin to track time for the Xfce4 panel")
artix("xfce4-verve-plugin", "2.1.0-1", "43d60b085981690c55381637cb4e0b65e019163d74137b4afc55230566e5d923",
    needs = ["xfce4-panel"],
    description = "Command line plugin for the Xfce panel")
artix("xfce4-wavelan-plugin", "0.7.0-2", "1aa7ba75dcf3d8934f51a0dd5de3be4d7d61fedfaff83ab5cf03a16d3e54cede",
    needs = ["xfce4-panel"],
    description = "Plugin to monitor wifi connectivity for the Xfce4 panel")
artix("xfce4-weather-plugin", "0.12.0-2", "dfd166cba62a448de24975720835cf88386164452d8a062493fb73474afeae8e",
    needs = ["xfce4-panel", "libxml2", "libsoup3", "hicolor-icon-theme", "upower"],
    description = "A weather plugin for the Xfce4 panel")
artix("xfce4-whiskermenu-plugin", "2.10.1-2", "8b8ecd5f7a1ba9b4763d47823d7d13f45cc1efa2258969a9b4e49bdd1a5b8c1d",
    needs = ["accountsservice", "garcon", "gtk3", "gtk-layer-shell", "xfce4-panel"],
    description = "Menu for Xfce4")
artix("xfce4-xkb-plugin", "0.9.0-1", "598fc9c66afb8d0312446b0ac5e86c1221c622d838fa7c9348cca7b6580b7f92",
    needs = ["xfce4-panel", "libxklavier", "librsvg", "libwnck3", "libnotify"],
    description = "Plugin to switch keyboard layouts for the Xfce4 panel")
artix("xfconf", "4.20.0-2.1", "aff2b87166363d47bbe8555311c724e5cbc358cb87d0d84d0eca9dfccacde63c",
    needs = ["libxfce4util"],
    description = "D-Bus-based configuration storage system")
artix("xfdesktop", "4.20.2-1", "dac29903cd3cabdee4ab7df9c8d2a0ff6aecaf30487eefbdfc81f6579c8fb26c",
    needs = ["libxfce4ui", "libxfce4windowing", "libyaml", "gtk-layer-shell", "exo", "thunar", "garcon", "hicolor-icon-theme"],
    description = "Xfce's desktop manager")
artix("xfmpc", "0.4.0-1", "a3b917e9a3894ea4a375809052b747e457d57d5c5b9a619414e6dd98c552aed7",
    needs = ["libxfce4ui", "libmpd"],
    description = "A graphical GTK+ MPD client focusing on low footprint")
artix("xfwm4", "4.20.0-2", "47f0bae6b50e72501718e09aa35c1b80f927badb7afc6190a7e906144d5a585c",
    needs = ["libxfce4ui", "xfconf", "libwnck3", "libepoxy", "libxpresent", "hicolor-icon-theme"],
    description = "Xfce's window manager")
artix("xfwm4-themes", "4.10.0-6", "cfdb0d0ab000cb94e887cde58781adabcd8d60d2a01a5134449fc7d322d2b956", arch = "any",
    needs = ["xfwm4"],
    description = "A set of additional themes for the Xfce window manager")
artix("xl2tpd", "1.3.21-1", "0d5a41643aee91f0ad4c11ce5813de43dcb8ba2ee8554c5049ee5f918e5394b4",
    needs = ["ppp"],
    description = "an open source implementation of the L2TP maintained by Xelerance Corporation")
artix("xl2tpd-dinit", "20211103-4", "a81cd9bacbb1098e5f663efdec05b1f96f5cf6a32f337551896ca0bc685f6340", arch = "any",
    needs = ["xl2tpd"],
    description = "dinit service scripts for xl2tpd")
artix("xl2tpd-openrc", "20261208-1", "916f331d691a52609e1c9e4c391ffbf8e12df2b8b506fa18720da194fd34ca3a", arch = "any",
    needs = ["xl2tpd"],
    description = "openrc script for xl2tpd")
artix("xl2tpd-runit", "20190309-3", "7c3bf1d54bb58b5fb9e511818c692b0b475aabc9ca7408e722007f97c8d7c497", arch = "any",
    needs = ["xl2tpd"],
    description = "Runit service script for xl2tpd")
artix("xl2tpd-s6", "20261202-1", "0ee08bc1a389b8e8574137f8c909e272f3e525fcd29ccad77b48579b73985cf4", arch = "any",
    needs = ["xl2tpd", "s6-base"],
    description = "s6-rc service scripts for xl2tpd")
artix("xonotic", "0.8.6-3", "c149fafa1efcba8a0cb04083149a776a7029d6ef3141e4f662f3582033449e56",
    needs = ["alsa-lib", "curl", "libjpeg-turbo", "libmodplug", "libvorbis", "libxpm", "libxxf86vm", "sdl2-compat", "libpng", "xonotic-data", "hicolor-icon-theme", "gtk-update-icon-cache", "desktop-file-utils"],
    description = "A free, fast-paced cross-platform first person shooter")
artix("xonotic-data", "0.8.6-3", "596c1e17388e4d08d0a45bca7f1de42ee84e1991480e87b1b994d51ded2e74b0", arch = "any",
    needs = ["bash", "perl"],
    description = "A free, fast-paced cross-platform first person shooter (data files)")
artix("xorg-xfontsel", "1.1.2-1", "eab9b5911edfc1e102e02742b6e55561575e190e553b326cbe04641431efc5ba",
    needs = ["libxaw", "libxmu", "libxt", "libx11", "glibc"],
    description = "Point and click selection of X11 font names")
artix("xreader", "4.6.12-1", "9b8a53f5d2b7bed5ce989c239d25b9ce4db23e3a42c2149084a6b5102fcc7aed",
    needs = ["at-spi2-core", "cairo", "dconf", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "libarchive", "libgcc", "libice", "libsm", "libtiff", "libxml2", "pango", "poppler-glib", "xapp", "zlib"],
    description = "Document viewer for files like PDF and Postscript")
artix("xsane", "0.999-9", "3ee46639b3723f6086a4bb0118a3b038c60aa3d0d4187b8cd472a36fa16902dd",
    needs = ["gtk2", "lcms2", "sane", "zlib", "libjpeg-turbo"],
    description = "A GTK-based X11 frontend for SANE and plugin for GIMP.")
artix("xsane-gimp", "0.999-9", "af142edab9c79f7bd4b4010a57e75c2250c838cf8ff028e5300ee6218710460e",
    needs = ["xsane", "gimp"],
    description = "XSane GIMP plugin.")
artix("xviewer", "3.4.20-1", "b1205e104d385a9a59c7c1a341466fb9588669a79f6dfbcdc2c64f9fd53c1b64",
    needs = ["at-spi2-core", "cairo", "cinnamon-desktop", "dconf", "exempi", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "hicolor-icon-theme", "lcms2", "libexif", "libjpeg-turbo", "libpeas", "librsvg", "libx11", "xapp", "zlib"],
    description = "Simple image viewer")
artix("xviewer-plugins", "3.4.5-1", "2a07efb79b73edc46611ced39ef76334cc6fdf1ac1aae0223e8c3621788979fd",
    needs = ["cairo", "dconf", "gdk-pixbuf2", "glib2", "glibc", "gtk3", "libexif", "libpeas", "osm-gps-map", "pango", "python", "python-gobject", "xviewer"],
    description = "Plugins for Xviewer")
artix("xwayland-satellite", "0.8.3-1", "046bea6e2b220594ace1e8f3b8884a295f135bd2160e790ef14805a42b45fe22",
    needs = ["glibc", "libgcc", "libxcb", "xcb-util-cursor", "xorg-xwayland"],
    description = "Xwayland outside your Wayland")
artix("yaourtix", "1.9.r4-2.1", "0fe47b4b85f529e1e4d099ae56b6f7f3669b1a60337a449b14cd04a9c7ed55ca", arch = "any",
    needs = ["package-query", "pacman"],
    description = "Yaourt (= a pacman wrapper with extended features and AUR support) patched with user definable repo-support for building from source, and other customizepkg-enhancements. Artix support included.")
artix("yyjson", "0.13.0-1", "41bd386e72499db62b27cb2e097ddaa476f19b31cc38fcab60413c6186c53544",
    needs = ["glibc"],
    description = "A high performance JSON library written in ANSI C")
artix("zathura", "2026.10.23-2", "c5cbefc39ed365cb2678c9c184b6da86f8d30b095cdd0f236458efc881ae236b",
    needs = ["girara", "sqlite", "desktop-file-utils", "file", "libsynctex", "libseccomp", "gtk4", "glib2", "json-glib", "xxhash"],
    description = "Minimalistic document viewer")
artix("zathura-cb", "2026.07.18-3", "2501d230aaa3afcf21b855e65ff86c4f2ca58c1693140081904d2e0e30bb14aa",
    needs = ["zathura", "libarchive"],
    description = "Adds comic book support to zathura")
artix("zathura-djvu", "2026.07.18-3", "77ddec48afc7bec3238f52db4cc297912845a7ea57547974461d2b4449d9c671",
    needs = ["djvulibre", "zathura"],
    description = "DjVu support for Zathura")
artix("zathura-pdf-mupdf", "2026.07.18-9", "a081ae15014116fca09425585b3fe92996ed070613a9da12363729706a22eba3",
    needs = ["cairo", "gumbo-parser", "jbig2dec", "libjpeg-turbo", "libmupdf", "openjpeg2", "openssl", "zathura"],
    description = "PDF support for Zathura (MuPDF backend) (Supports PDF, ePub, and OpenXPS)")
artix("zathura-pdf-poppler", "2026.07.18-3", "2a1aec57570b31a2cf36ef377767e4a42c02cb4132dc0623d7a2d8dd2e64b7a1",
    needs = ["poppler-glib", "zathura"],
    description = "Adds pdf support to zathura by using the poppler engine")
artix("zathura-ps", "2026.07.18-3", "aa6ff84eebd3935b13d2ac18a164ff5d301c44e471d6bb3c96d7517e12a35820",
    needs = ["libspectre", "zathura"],
    description = "Adds ps support to zathura by using the libspectre library")
artix("zed", "1.32.0-1", "8fe618d565d4634352bd6c5113158a66b426ac4b284b02cfae2e5965e1a4bfa2",
    needs = ["alsa-lib", "curl", "fontconfig", "git", "glib2", "glibc", "libgcc", "libstdc++", "libxcb", "libx11", "libxkbcommon", "libxkbcommon-x11", "nodejs", "npm", "sqlite", "vulkan-intel", "vulkan-icd-loader", "vulkan-tools", "wayland", "zstd"],
    description = "A high-performance, multiplayer code editor from the creators of Atom and Tree-sitter")
artix("zellij", "0.46.1-1", "67cb796d3396d5eb556be87f900728ebe97b0bf79b3ce858957be293bf57bb78",
    needs = ["curl", "glibc", "libgcc", "zlib"],
    description = "A terminal multiplexer")
artix("zig0.14", "0.14.1-2", "1001a8455cd56bbbda129f4ab9950e25ee37b4cf45b972ce8ddd1de6d0d5ca5e",
    description = "a general-purpose programming language and toolchain for maintaining robust, optimal, and reusable software")
artix("zim", "0.77.2-2", "2ea3df68cb1be8ac92db8287f7561681d88a3b098692b4b53ec07e51c9db4380", arch = "any",
    needs = ["gtk3", "python", "python-gobject", "python-pyxdg", "gnu-free-fonts"],
    description = "A WYSIWYG text editor that aims at bringing the concept of a wiki to the desktop")
artix("zita-convolver", "4.0.3-6", "6f7e2bb13b02bc31cbb9d915cbcf575e233a9e3da1a8766112b3d1c8b2c3b6e6",
    needs = ["fftw", "glibc", "libgcc", "libstdc++"],
    description = "A fast, partitioned convolution engine library.")
artix("znc", "1.10.3-3", "eccc7379e305ad479b3572a1314fce529804efe4efc24892c8a87635aa4b74fb",
    needs = ["libsasl", "icu", "boost-libs", "argon2"],
    description = "An IRC bouncer with modules & scripts support")
artix("znc-dinit", "20211103-4", "7f44e19fdc4b6fedbba4b7663e2d14f0212515d35f6b958ac5ccffe852908465", arch = "any",
    needs = ["znc"],
    description = "dinit service scripts for znc")
artix("znc-openrc", "20261208-1", "d3bd14847e1c21d34d24fb294d3438557692a6d19109d26ffd83c27ec44a6247", arch = "any",
    needs = ["znc"],
    description = "OpenRC ZNC init script")
artix("znc-runit", "20200614-2", "2ae359e8287c6fd9fc39b0b731819e2fd6578a1049c8ae727a572a7d5bcbdaa3", arch = "any",
    needs = ["znc"],
    description = "Runit service script for znc")
artix("znc-s6", "20261202-1", "6528e3fcf97c53f37361cc57f2c03e6a036f611a7857c47a4d7b6779c9cb7ad3", arch = "any",
    needs = ["znc", "s6-base"],
    description = "s6-rc service scripts for znc")
artix("zramen", "1.0.1-1", "3654b308b3e3f68cfb94a80c6fe2b3f1c5994d42c9bb884e7681188c10bfa96b", arch = "any",
    needs = ["bash"],
    description = "Manage zram swap space")
artix("zramen-dinit", "20260512-1", "0254a4c3d373abd7cfa6a9603c8efff0b0eaa82914efebae242c85b8e0649a51", arch = "any",
    needs = ["zramen"],
    description = "dinit service scripts for zramen")
artix("zramen-openrc", "20260429-1", "4902a9f060462131abe10c5344236a4a1a21b8704b2c194cca81c1f17a6c56d8", arch = "any",
    needs = ["zramen"],
    description = "OpenRC script for zramen")
artix("zramen-runit", "1.0.1-1", "b6c80798dce4c42fe48ccf8a92628d4c03c6f59ec20523061658c8927c521fc7", arch = "any",
    needs = ["bash", "zramen"],
    description = "Manage zram swap space")
artix("zramen-s6", "20210118-1", "5f364bad9e564f2a772401734b351c86955c1b7d8b7222e0d5e9358464650f81", arch = "any",
    needs = ["zramen"],
    description = "S6 script for zramen")
artix("zutty", "0.16-1", "f379c3eb838821ddbec5bb687ae1e28852be985c281fb680d415e7ad525cf473",
    needs = ["freetype2", "libglvnd", "libxmu", "xorg-fonts-misc"],
    description = "Terminal emulator")
