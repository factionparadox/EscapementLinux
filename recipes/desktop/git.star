# git, translated from Platinum Linux's ports/desktop/git/Pkgfile.

package(
    name = "git",
    version = "2.55.0",
    description = "Version control (platinum update fetches Platinum's recipes with it)",
    homepage = "https://git-scm.com",
    sources = [
        fetch(
            "https://www.kernel.org/pub/software/scm/git/git-2.55.0.tar.xz",
            sha256 = "457fdb04dc8728e007d4688695e6912e6f680727920f2a40bf11eacc17505357",
        ),
    ],
    deps = ["curl"],
    build = pkgfile(r"""
build() {
	cd git-$version
	./configure --prefix=/usr --with-gitconfig=/etc/gitconfig --with-python=python3 --with-libpcre2
	make NO_TCLTK=1 NO_RUST=1
	make NO_TCLTK=1 NO_RUST=1 perllibdir=/usr/lib/perl5/5.44/site_perl DESTDIR=$PKG install
}
"""),
)
