# sof-bin, translated from Platinum Linux's ports/desktop/sof-bin/Pkgfile.

package(
    name = "sof-bin",
    version = "2026.09",
    description = "Firmware for the Intel audio DSP (Sound Open Firmware): without it a Core Ultra laptop has no sound",
    homepage = "https://github.com/thesofproject/sof-bin",
    sources = [
        fetch(
            "https://github.com/thesofproject/sof-bin/releases/download/v2026.09/sof-bin-2026.09.tar.gz",
            sha256 = "fa36605af8f0e78c8cf39ede079306815fa6f29d47c2b7026753dcb2b14649d5",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd sof-bin-$version
	install -d $PKG/lib/firmware/intel
	for d in sof sof-tplg sof-ipc4 sof-ipc4-tplg sof-ipc4-lib sof-ace-tplg; do
		[ -d $d ] && cp -a $d $PKG/lib/firmware/intel/
	done
	# the release tree marks versions with links; keep them as they are
	chown -R root:root $PKG/lib/firmware
}
"""),
)
