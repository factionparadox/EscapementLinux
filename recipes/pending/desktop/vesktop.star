# vesktop, translated from Platinum Linux's ports/desktop/vesktop/Pkgfile.
# PENDING: depends on libcups, which isn't translated

package(
    name = "vesktop",
    version = "1.7.2",
    description = "Vesktop: Discord, with Vencord. Its developers' own build (Electron), as Firefox is Mozilla's: compiling Electron takes days and gains nothing",
    homepage = "https://vesktop.dev",
    sources = [
        fetch(
            "https://github.com/Vencord/Vesktop/releases/download/v1.7.2/vesktop-1.7.2.tar.gz",
            sha256 = "488373d9593602d991226b751c70379672f4411ae0142c7e04bbad3bd9a7d50e",
        ),
    ],
    deps = [
        "gtk3",
        "nss",
        "libcups",
        "libxkbcommon",
        "at-spi2-core",
        "alsa-lib",
        "mesa",
        "dbus",
        "expat",
        "udev",
        "libxcomposite",
        "libxdamage",
        "libxrandr",
        "libxcb",
    ],
    build = pkgfile(r"""
nostrip=1

build() {
	install -d $PKG/usr/lib $PKG/usr/bin $PKG/usr/share/applications
	cp -a vesktop-$version $PKG/usr/lib/vesktop
	ln -s ../lib/vesktop/vesktop $PKG/usr/bin/vesktop
	# Chromium's sandbox: user namespaces first, this as the fallback
	chown root:root $PKG/usr/lib/vesktop/chrome-sandbox
	chmod 4755 $PKG/usr/lib/vesktop/chrome-sandbox
	cat > $PKG/usr/share/applications/vesktop.desktop <<-EOF
	[Desktop Entry]
	Type=Application
	Name=Vesktop
	GenericName=Discord
	Comment=Discord, with Vencord
	Exec=vesktop %U
	Terminal=false
	Categories=Network;InstantMessaging;Chat;
	MimeType=x-scheme-handler/discord;
	StartupWMClass=vesktop
	EOF
}
"""),
)
