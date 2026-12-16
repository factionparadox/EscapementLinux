# kmod, translated from Platinum Linux's ports/core/kmod/Pkgfile.

package(
    name = "kmod",
    version = "34.2",
    description = "Loads kernel modules (modprobe, lsmod)",
    homepage = "https://github.com/kmod-project/kmod",
    sources = [
        fetch(
            "https://www.kernel.org/pub/linux/utils/kernel/kmod/kmod-34.2.tar.xz",
            sha256 = "5a5d5073070cc7e0c7a7a3c6ec2a0e1780850c8b47b3e3892226b93ffcb9cb54",
        ),
    ],
    flags = ["zstd"],
    build = pkgfile(r"""
build() {
	cd kmod-$version
	mkdir -p build && cd build
	meson setup --prefix=/usr .. --buildtype=release -D manpages=false $(meson_use zstd)
	ninja
	DESTDIR=$PKG ninja install
}
"""),
)
