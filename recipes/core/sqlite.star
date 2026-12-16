# sqlite, translated from Platinum Linux's ports/core/sqlite/Pkgfile.

package(
    name = "sqlite",
    version = "3530400",
    description = "SQL database engine",
    homepage = "https://sqlite.org",
    sources = [
        fetch(
            "https://sqlite.org/2026/sqlite-autoconf-3530400.tar.gz",
            sha256 = "0e9483900e92cd5de8fd48d16bf9200145a61f7fd5be542a5ac81d8a9516eb9c",
        ),
    ],
    build = pkgfile(r"""
build() {
	cd sqlite-autoconf-$version
	./configure --prefix=/usr --disable-static --enable-fts4 --enable-fts5 \
		CPPFLAGS="-D SQLITE_ENABLE_COLUMN_METADATA=1 -D SQLITE_ENABLE_UNLOCK_NOTIFY=1 -D SQLITE_ENABLE_DBSTAT_VTAB=1 -D SQLITE_SECURE_DELETE=1"
	make LDFLAGS.rpath=""
	make DESTDIR=$PKG install
}
"""),
)
