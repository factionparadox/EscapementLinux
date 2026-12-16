# grub, translated from Platinum Linux's ports/desktop/grub/Pkgfile.

package(
    name = "grub",
    version = "2.14",
    description = "Boot loader (only for the live USB's menu; installed systems boot straight from the firmware)",
    homepage = "https://www.gnu.org/software/grub/",
    sources = [
        fetch(
            "https://ftpmirror.gnu.org/grub/grub-2.14.tar.xz",
            sha256 = "bc8d3c73535b8838d8c8e2654d73edc4e6ae8c8acdb45d5df5dc9a1547446d43",
        ),
    ],
    deps = ["freetype"],
    build = pkgfile(r"""
build() {
	cd grub-$version
	unset CFLAGS CPPFLAGS CXXFLAGS LDFLAGS
	sed 's/--image-base/--nonexist-linker-option/' -i configure
	./configure --prefix=/usr --sysconfdir=/etc --target=x86_64 --with-platform=efi \
		--disable-efiemu --disable-werror --enable-grub-mkfont
	make
	make DESTDIR=$PKG install
}
"""),
)
