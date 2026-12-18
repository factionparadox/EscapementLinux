package store

import (
	"archive/tar"
	"archive/zip"
	"compress/bzip2"
	"compress/gzip"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"strings"
	"syscall"
	"time"

	"github.com/klauspost/compress/zstd"
	"github.com/ulikunitz/xz"
	"github.com/ulikunitz/xz/lzma"
)

// The store unpacks every archive itself, in Go, rather than handing it to
// the machine's tar. Two reasons: the result can't depend on which tar
// (and which compressors) a machine has, and the rules below are kept
// whoever made the archive.
//
// The rules, for every entry:
//
//   - its path must stay inside the folder being unpacked into: absolute
//     paths and ".." are refused;
//   - nothing is ever written through a link: if any folder on the way to
//     an entry is a link (made by an earlier entry), the archive is
//     refused, so a link to /etc can't be used to write into /etc;
//   - links are made exactly as the archive has them, absolute ones
//     included (udevd → /usr/bin/udevadm). Inside the store a link is
//     never followed; it means something only once the package is part of
//     a generation, whose / it then points into;
//   - hard links may only point at a file already unpacked, inside;
//   - files keep their permissions, setuid and setgid included (passwd
//     and su need them), but not their owner: everything belongs to root,
//     who runs wind;
//   - device files, FIFOs and anything else are skipped: no package needs
//     them, and making them needs privileges a package shouldn't use.

// archiveKinds maps a file-name ending to how to open that kind of
// archive, from the most specific ending to the least.
var archiveKinds = []struct {
	ext  string
	open func(io.Reader) (io.Reader, error)
}{
	{".tar.zst", func(r io.Reader) (io.Reader, error) { return zstd.NewReader(r) }},
	{".tzst", func(r io.Reader) (io.Reader, error) { return zstd.NewReader(r) }},
	{".tar.gz", func(r io.Reader) (io.Reader, error) { return gzip.NewReader(r) }},
	{".tgz", func(r io.Reader) (io.Reader, error) { return gzip.NewReader(r) }},
	{".tar.xz", func(r io.Reader) (io.Reader, error) { return xz.NewReader(r) }},
	{".txz", func(r io.Reader) (io.Reader, error) { return xz.NewReader(r) }},
	{".tar.bz2", func(r io.Reader) (io.Reader, error) { return bzip2.NewReader(r), nil }},
	{".tbz2", func(r io.Reader) (io.Reader, error) { return bzip2.NewReader(r), nil }},
	{".tar.lzma", func(r io.Reader) (io.Reader, error) { return lzma.NewReader(r) }},
	{".tar", func(r io.Reader) (io.Reader, error) { return r, nil }},
}

// isArchive reports whether a file name is one unpackFile unpacks.
func isArchive(name string) bool {
	if strings.HasSuffix(name, ".zip") {
		return true
	}
	for _, k := range archiveKinds {
		if strings.HasSuffix(name, k.ext) {
			return true
		}
	}
	return false
}

// unpackFile unpacks the archive at path, whose name (for its kind) is
// name, into dir. A file that isn't an archive is copied in as name.
func unpackFile(path, name, dir string) error {
	if strings.HasSuffix(name, ".zip") {
		return unzip(path, dir)
	}
	for _, k := range archiveKinds {
		if !strings.HasSuffix(name, k.ext) {
			continue
		}
		f, err := os.Open(path)
		if err != nil {
			return err
		}
		defer f.Close()
		r, err := k.open(f)
		if err != nil {
			return fmt.Errorf("%s: %w", name, err)
		}
		if c, ok := r.(interface{ Close() }); ok {
			defer c.Close()
		}
		return untar(r, dir)
	}
	return copyFileTo(path, filepath.Join(dir, name), 0o644)
}

// untar unpacks a plain tar stream into dir, by the rules above.
func untar(r io.Reader, dir string) error {
	u := unpacker{dir: dir}
	tr := tar.NewReader(r)
	for {
		h, err := tr.Next()
		if err == io.EOF {
			return u.finish()
		}
		if err != nil {
			return err
		}
		dst, err := u.target(h.Name)
		if err != nil {
			return err
		}
		if dst == "" {
			continue // the archive's top folder itself ("./")
		}
		mode := os.FileMode(h.Mode).Perm()
		if h.Mode&04000 != 0 {
			mode |= os.ModeSetuid
		}
		if h.Mode&02000 != 0 {
			mode |= os.ModeSetgid
		}
		if h.Mode&01000 != 0 {
			mode |= os.ModeSticky
		}
		switch h.Typeflag {
		case tar.TypeDir:
			if err := u.mkdir(dst, mode); err != nil {
				return err
			}
		case tar.TypeReg: // (archive/tar reads old-style TypeRegA entries as this)
			if err := u.file(dst, tr, mode, h.ModTime); err != nil {
				return err
			}
		case tar.TypeSymlink:
			if err := u.symlink(h.Linkname, dst); err != nil {
				return err
			}
		case tar.TypeLink:
			src, err := u.target(h.Linkname)
			if err != nil || src == "" {
				return fmt.Errorf("archive has a hard link %q to %q, outside it", h.Name, h.Linkname)
			}
			if fi, err := os.Lstat(src); err != nil || !fi.Mode().IsRegular() {
				return fmt.Errorf("archive has a hard link %q to %q, which isn't a file unpacked before it", h.Name, h.Linkname)
			}
			os.Remove(dst)
			if err := os.Link(src, dst); err != nil {
				return err
			}
		default:
			// pax headers are handled by archive/tar itself; device
			// files, FIFOs and the like are skipped (see above).
		}
	}
}

// unpacker holds what untar and unzip share.
type unpacker struct {
	dir string
	// dirModes are folders' own permissions, set once everything is in
	// them: a read-only folder in the archive would otherwise stop its
	// own files being written.
	dirModes map[string]os.FileMode
}

// target turns an archive path into a path inside dir, refusing any that
// would end up outside it or be reached through a link. "" means the
// archive's top itself.
func (u *unpacker) target(name string) (string, error) {
	clean := filepath.Clean("/" + strings.TrimPrefix(name, "./"))
	if strings.Contains(name, "..") {
		// Clean has resolved any "..", but an archive that uses them at
		// all is refused: no honest package needs one.
		for _, part := range strings.Split(name, "/") {
			if part == ".." {
				return "", fmt.Errorf("archive has an unsafe path %q", name)
			}
		}
	}
	if clean == "/" {
		return "", nil
	}
	if filepath.IsAbs(name) {
		return "", fmt.Errorf("archive has an absolute path %q", name)
	}
	rel := strings.TrimPrefix(clean, "/")
	// Every folder on the way must be a real folder (or not exist yet).
	cur := u.dir
	parts := strings.Split(rel, "/")
	for _, p := range parts[:len(parts)-1] {
		cur = filepath.Join(cur, p)
		fi, err := os.Lstat(cur)
		if err == nil && !fi.IsDir() {
			return "", fmt.Errorf("archive has %q inside %q, which is a link or a file: refused", name, strings.TrimPrefix(cur, u.dir+"/"))
		}
	}
	return filepath.Join(u.dir, rel), nil
}

func (u *unpacker) mkdir(dst string, mode os.FileMode) error {
	if err := os.MkdirAll(dst, 0o755); err != nil {
		return err
	}
	if u.dirModes == nil {
		u.dirModes = map[string]os.FileMode{}
	}
	u.dirModes[dst] = mode
	return nil
}

func (u *unpacker) file(dst string, r io.Reader, mode os.FileMode, mtime time.Time) error {
	if err := os.MkdirAll(filepath.Dir(dst), 0o755); err != nil {
		return err
	}
	// An earlier entry of the same name (archives may repeat one) is
	// replaced, never written through.
	if fi, err := os.Lstat(dst); err == nil && !fi.Mode().IsRegular() {
		if err := os.Remove(dst); err != nil {
			return err
		}
	}
	f, err := os.OpenFile(dst, os.O_CREATE|os.O_WRONLY|os.O_TRUNC|syscallNoFollow, 0o600)
	if err != nil {
		return err
	}
	if _, err := io.Copy(f, r); err != nil {
		f.Close()
		return err
	}
	if err := f.Close(); err != nil {
		return err
	}
	// Writable by its owner until Commit makes the entry read-only.
	if err := os.Chmod(dst, mode|0o200); err != nil {
		return err
	}
	if !mtime.IsZero() {
		_ = os.Chtimes(dst, mtime, mtime)
	}
	return nil
}

func (u *unpacker) symlink(target, dst string) error {
	if err := os.MkdirAll(filepath.Dir(dst), 0o755); err != nil {
		return err
	}
	if fi, err := os.Lstat(dst); err == nil {
		if fi.IsDir() {
			return fmt.Errorf("archive has a link where a folder already is: %s", dst)
		}
		os.Remove(dst)
	}
	return os.Symlink(target, dst)
}

// finish sets folders' own permissions, deepest first.
func (u *unpacker) finish() error {
	for d, mode := range u.dirModes {
		if err := os.Chmod(d, mode|0o700); err != nil {
			return err
		}
	}
	return nil
}

// unzip unpacks a .zip by the same rules (zip files have no links).
func unzip(path, dir string) error {
	zr, err := zip.OpenReader(path)
	if err != nil {
		return err
	}
	defer zr.Close()
	u := unpacker{dir: dir}
	for _, f := range zr.File {
		dst, err := u.target(f.Name)
		if err != nil {
			return err
		}
		if dst == "" {
			continue
		}
		if f.FileInfo().IsDir() {
			if err := u.mkdir(dst, 0o755); err != nil {
				return err
			}
			continue
		}
		rc, err := f.Open()
		if err != nil {
			return err
		}
		mode := f.Mode().Perm()
		if mode == 0 {
			mode = 0o644
		}
		err = u.file(dst, rc, mode, f.Modified)
		rc.Close()
		if err != nil {
			return err
		}
	}
	return u.finish()
}

// copyFileTo copies a file.
func copyFileTo(src, dst string, mode os.FileMode) error {
	in, err := os.Open(src)
	if err != nil {
		return err
	}
	defer in.Close()
	out, err := os.OpenFile(dst, os.O_CREATE|os.O_WRONLY|os.O_TRUNC, mode)
	if err != nil {
		return err
	}
	if _, err := io.Copy(out, in); err != nil {
		out.Close()
		return err
	}
	return out.Close()
}

// syscallNoFollow makes opening a file fail if it is a link, the last
// guard against writing through one.
const syscallNoFollow = syscall.O_NOFOLLOW
