# coreutils, translated from Platinum Linux's ports/core/coreutils/Pkgfile.

package(
    name = "coreutils",
    version = "9.11",
    description = "The basic file, shell and text programs",
    homepage = "https://www.gnu.org/software/coreutils/",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/coreutils/coreutils-9.11.tar.xz",
            sha256 = "394024eda0a5955217ceda9cd1201e65dc8fa3aa29c2951135a49521d57c3cc3",
        ),
        fetch(
            "https://www.linuxfromscratch.org/patches/lfs/13.1/coreutils-9.11-i18n-1.patch",
            sha256 = "7c2aecf9ae24b87b019595e382b9f41d2c96de7f95abe95ad8cacc7e2ce1bbcc",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd coreutils-$version
	patch -Np1 -i $SRC/coreutils-9.11-i18n-1.patch
	autoreconf -f
	automake -af
	FORCE_UNSAFE_CONFIGURE=1 ./configure --prefix=/usr
	make
	make DESTDIR=$PKG install
	mkdir -p $PKG/usr/sbin
	mv $PKG/usr/bin/chroot $PKG/usr/sbin/
	mkdir -p $PKG/usr/share/man/man8
	mv $PKG/usr/share/man/man1/chroot.1 $PKG/usr/share/man/man8/chroot.8
	sed -i 's/"1"/"8"/' $PKG/usr/share/man/man8/chroot.8
}
"""),
)
