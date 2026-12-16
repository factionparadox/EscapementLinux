# gvfs, translated from Platinum Linux's ports/desktop/gvfs/Pkgfile.

package(
    name = "gvfs",
    version = "1.60.2",
    description = "GVfs, built for the Trash (and opening zip and tar files as folders) in Thunar; started over D-Bus when asked",
    homepage = "https://wiki.gnome.org/Projects/gvfs",
    sources = [
        fetch(
            "https://download.gnome.org/sources/gvfs/1.60/gvfs-1.60.2.tar.xz",
            sha256 = "a8d7744615a488a559302fe0cc8f418d5b44aba3c2ba2163e5a9e6f607c1be9a",
        ),
    ],
    deps = ["glib", "gsettings-desktop-schemas", "libxml2", "libgudev"],
    build = pkgfile(r"""
build() {
	cd gvfs-$version
	mkdir build && cd build
	# the trash lives in gvfsd itself; every network, phone, camera, disc,
	# password and systemd part is off
	meson setup .. --prefix=/usr --buildtype=release \
		-D systemduserunitdir=no -D tmpfilesdir=no \
		-D admin=false -D afc=false -D afp=false -D archive=true -D burn=false \
		-D cdda=false -D dnssd=false -D goa=false -D google=false -D gphoto2=false \
		-D http=false -D mtp=false -D nfs=false -D onedrive=false -D sftp=false \
		-D smb=false -D udisks2=false -D wsdd=false -D bluray=false -D fuse=false \
		-D gcr=false -D gcrypt=false -D gudev=true -D keyring=false -D logind=false \
		-D libusb=false -D man=false
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
