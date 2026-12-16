# mupdf, translated from Platinum Linux's ports/desktop/mupdf/Pkgfile.
# PENDING: depends on mesa, which isn't translated

package(
    name = "mupdf",
    version = "1.26.12",
    description = "MuPDF, a fast viewer for PDF, EPUB, XPS and comic books",
    homepage = "https://mupdf.com",
    sources = [
        fetch(
            "https://www.mupdf.com/downloads/archive/mupdf-1.26.12-source.tar.gz",
            sha256 = "6baf910928f404167ba49be6340195dec340795724722b331f5a2143f5aa0d01",
        ),
    ],
    deps = [
        "glu",
        "freetype",
        "harfbuzz",
        "libjpeg-turbo",
        "curl",
        "mesa",
        "libx11",
        "libxext",
        "libxrandr",
        "libxi",
        "libxxf86vm",
    ],
    build = pkgfile(r"""
build() {
	cd mupdf-$version-source
	# the system's copies where Platinum has them, MuPDF's own for the rest
	# (brotli, freeglut, OpenJPEG, gumbo, jbig2dec, lcms2mt, mujs)
	cat > user.make <<-EOF
	USE_SYSTEM_FREETYPE := yes
	USE_SYSTEM_HARFBUZZ := yes
	USE_SYSTEM_LIBJPEG := yes
	USE_SYSTEM_ZLIB := yes
	USE_SYSTEM_CURL := yes
	USE_SYSTEM_BROTLI := no
	USE_SYSTEM_GLUT := no
	USE_SYSTEM_OPENJPEG := no
	USE_SYSTEM_GUMBO := no
	USE_SYSTEM_JBIG2DEC := no
	USE_SYSTEM_LCMS2 := no
	USE_SYSTEM_MUJS := no
	EOF
	XCFLAGS=-fPIC make build=release shared=yes
	make build=release shared=yes prefix=/usr DESTDIR=$PKG install
	so=$(cd $PKG/usr/lib && ls libmupdf.so.*.* | head -n1)
	ln -sf $so $PKG/usr/lib/${so%.*}
	ln -sf ${so%.*} $PKG/usr/lib/libmupdf.so
	chmod 755 $PKG/usr/lib/$so
	# the OpenGL viewer: smooth scrolling, an outline and search
	ln -sf mupdf-gl $PKG/usr/bin/mupdf
	install -Dm644 /dev/stdin $PKG/usr/share/applications/mupdf.desktop <<-EOF
	[Desktop Entry]
	Type=Application
	Name=MuPDF
	GenericName=Document Viewer
	Comment=Read PDF, EPUB, XPS and comic book files
	Exec=mupdf-gl %f
	Icon=x-office-document
	Terminal=false
	Categories=Office;Viewer;
	MimeType=application/pdf;application/epub+zip;application/oxps;application/vnd.ms-xpsdocument;application/x-cbz;
	EOF
}
"""),
)
