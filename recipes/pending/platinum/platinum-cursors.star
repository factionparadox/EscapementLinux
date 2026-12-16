# platinum-cursors, translated from Platinum Linux's ports/platinum/platinum-cursors/Pkgfile.
# PENDING: couldn't download https://github.com/zenwheel/classic-mac-cursors/archive/3abbd978abfbd0a97fbbdc33b906842f46ac0a2c.tar.gz (HTTP 403)

package(
    name = "platinum-cursors",
    version = "20190130",
    description = "The classic Mac OS cursors (arrow, wristwatch, counting hand, I-beam) as an X cursor theme, from classic-mac-cursors",
    homepage = "https://github.com/zenwheel/classic-mac-cursors",
    sources = [
        fetch(
            "https://github.com/zenwheel/classic-mac-cursors/archive/3abbd978abfbd0a97fbbdc33b906842f46ac0a2c.tar.gz",
            sha256 = "0000000000000000000000000000000000000000000000000000000000000000",
        ),
        file("platinum-cursors/render-curs.py"),
    ],
    deps = ["xcursorgen"],
    build = pkgfile(r"""
# The cursor pictures are Apple's, taken from the Mac OS 'CURS' resources
# by classic-mac-cursors. They're fetched when you build, for your own
# machine; this repository doesn't carry them.
_commit=3abbd978abfbd0a97fbbdc33b906842f46ac0a2c

build() {
	cd classic-mac-cursors-$_commit
	local t=$PKG/usr/share/icons/classic-mac-cursors
	install -d $t/cursors
	python3 -I $SRC/render-curs.py $PWD/out src/*.rez
	for c in out/*.config; do
		n=${c##*/}; n=${n%.config}
		xcursorgen -p out $c $t/cursors/$n
	done
	# the other names programs ask for, as upstream's build.sh links them
	while read -r from to; do
		[ -n "$from" ] && [ ! -e $t/cursors/$from ] && ln -s $to $t/cursors/$from
	done < aliases
	printf '[Icon Theme]\nName=Classic MacOS Cursors\nComment=Mac OS 9 cursors\n' > $t/cursor.theme
	cp $t/cursor.theme $t/index.theme
	# anything that doesn't read Platinum's settings still gets these
	install -d $PKG/usr/share/icons/default
	printf '[Icon Theme]\nInherits=classic-mac-cursors\n' > $PKG/usr/share/icons/default/index.theme
}
"""),
)
