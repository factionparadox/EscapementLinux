# steam, translated from Platinum Linux's ports/lib32/steam/Pkgfile.
# PENDING: depends on lib32-mesa, which isn't translated

package(
    name = "steam",
    version = "1.0.0.87",
    description = "Valve's game store and launcher",
    homepage = "https://store.steampowered.com",
    sources = [
        fetch(
            "https://repo.steampowered.com/steam/archive/stable/steam_1.0.0.87.tar.gz",
            sha256 = "649375d2f9377f8009aaf3e2ff09978041eb9114897d9c5a3886f1d82e27ba1f",
        ),
    ],
    deps = ["lib32-mesa", "lib32-gcc", "curl"],
    build = pkgfile(r"""
# Steam itself is Valve's closed program: this recipe installs its
# launcher, which downloads the rest into ~/.local/share/Steam the first
# time it runs, and the 32-bit libraries it needs (the lib32 tier).

build() {
	cd steam-launcher
	make DESTDIR=$PKG PREFIX=/usr install-bin install-docs install-icons \
		install-bootstrap install-desktop install-appdata
	# steamdeps installs packages with apt: not here
	rm -f $PKG/usr/bin/steamdeps $PKG/usr/lib/steam/bin_steamdeps.py

	# controllers: Platinum has no logind to hand devices to whoever's
	# sitting at the machine, so they go to the input group (you're in it)
	install -d $PKG/usr/lib/udev/rules.d $PKG/etc/modules-load.d
	for r in 60-steam-input.rules 60-steam-vr.rules; do
		sed 's/TAG+="uaccess"/GROUP="input"/' subprojects/steam-devices/$r > $PKG/usr/lib/udev/rules.d/$r
	done
	echo uinput > $PKG/etc/modules-load.d/steam.conf
}
"""),
)
