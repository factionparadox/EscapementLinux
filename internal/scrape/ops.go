package scrape

import (
	"context"
	"errors"
	"fmt"
	"io"
	"io/fs"
	"net/url"
	"os"
	"path/filepath"
	"strings"
	"syscall"
	"time"
)

// What Scrape does to eggs: carry them (copy), move them, rename them,
// make nests, and put them in Shells (the bin) and back. Long jobs run
// off the window's thread and report as they go (Progress); a context
// stops them between files.

// Progress is how far a job has got.
type Progress struct {
	Done, Total int64  // bytes
	Current     string // the egg being carried now
}

// Unique is a name for something new in dir that clashes with nothing
// there: name itself, else "name (2).ext", "name (3).ext"…
func Unique(dir, name string) string {
	if _, err := os.Lstat(filepath.Join(dir, name)); errors.Is(err, fs.ErrNotExist) {
		return name
	}
	ext := filepath.Ext(name)
	stem := strings.TrimSuffix(name, ext)
	if ext == name { // ".bashrc": all extension, no stem
		stem, ext = name, ""
	}
	for i := 2; ; i++ {
		n := fmt.Sprintf("%s (%d)%s", stem, i, ext)
		if _, err := os.Lstat(filepath.Join(dir, n)); errors.Is(err, fs.ErrNotExist) {
			return n
		}
	}
}

// NewNest makes a nest in dir, called name (or name (2)… if that's
// taken), and returns its path.
func NewNest(dir, name string) (string, error) {
	if err := checkName(name); err != nil {
		return "", err
	}
	p := filepath.Join(dir, Unique(dir, name))
	return p, os.Mkdir(p, 0o755)
}

// Rename gives an egg a new name in the same nest. It won't replace
// anything already called that.
func Rename(path, name string) (string, error) {
	if err := checkName(name); err != nil {
		return "", err
	}
	to := filepath.Join(filepath.Dir(path), name)
	if to == path {
		return path, nil
	}
	if _, err := os.Lstat(to); err == nil && !strings.EqualFold(to, path) {
		return "", fmt.Errorf("there's already something called %s here", name)
	}
	return to, os.Rename(path, to)
}

// checkName refuses names no file can have.
func checkName(name string) error {
	switch {
	case strings.TrimSpace(name) == "":
		return errors.New("a name can't be empty")
	case name == "." || name == "..":
		return fmt.Errorf("%q can't be a name", name)
	case strings.ContainsRune(name, '/'):
		return errors.New("a name can't have / in it")
	case strings.ContainsRune(name, 0):
		return errors.New("a name can't have a null character in it")
	}
	return nil
}

// Size is how many bytes a job over these paths will carry: files'
// sizes, nests walked through.
func Size(paths []string) int64 {
	var n int64
	for _, p := range paths {
		filepath.WalkDir(p, func(_ string, d fs.DirEntry, err error) error {
			if err == nil && d.Type().IsRegular() {
				if info, err := d.Info(); err == nil {
					n += info.Size()
				}
			}
			return nil
		})
	}
	return n
}

// Carry copies eggs and nests into dir, each under a name that clashes
// with nothing there. Links are copied as links; permissions and times are
// kept. It reports progress as it goes, and stops between files if ctx is
// cancelled. It returns where each one went.
func Carry(ctx context.Context, paths []string, dir string, report func(Progress)) ([]string, error) {
	p := Progress{Total: Size(paths)}
	var out []string
	for _, src := range paths {
		if isWithin(dir, src) {
			return out, fmt.Errorf("%s can't go inside itself", filepath.Base(src))
		}
		dst := filepath.Join(dir, Unique(dir, filepath.Base(src)))
		if err := copyTree(ctx, src, dst, &p, report); err != nil {
			return out, err
		}
		out = append(out, dst)
	}
	return out, nil
}

// Move moves eggs and nests into dir: renamed in place when they're on the
// same disk (instant), carried and then removed when they're not.
func Move(ctx context.Context, paths []string, dir string, report func(Progress)) ([]string, error) {
	var out []string
	for _, src := range paths {
		if filepath.Dir(src) == filepath.Clean(dir) {
			out = append(out, src) // already here
			continue
		}
		if isWithin(dir, src) {
			return out, fmt.Errorf("%s can't go inside itself", filepath.Base(src))
		}
		dst := filepath.Join(dir, Unique(dir, filepath.Base(src)))
		err := os.Rename(src, dst)
		if errors.Is(err, syscall.EXDEV) { // another disk
			p := Progress{Total: Size([]string{src})}
			if err = copyTree(ctx, src, dst, &p, report); err == nil {
				err = os.RemoveAll(src)
			}
		}
		if err != nil {
			return out, err
		}
		out = append(out, dst)
	}
	return out, nil
}

// isWithin reports whether dir is src or inside it.
func isWithin(dir, src string) bool {
	rel, err := filepath.Rel(src, dir)
	return err == nil && (rel == "." || !strings.HasPrefix(rel, ".."))
}

// copyTree copies one file, link or whole nest.
func copyTree(ctx context.Context, src, dst string, p *Progress, report func(Progress)) error {
	return filepath.WalkDir(src, func(path string, d fs.DirEntry, err error) error {
		if err != nil {
			return err
		}
		if ctx.Err() != nil {
			return errors.New("stopped")
		}
		rel, _ := filepath.Rel(src, path)
		to := filepath.Join(dst, rel)
		info, err := d.Info()
		if err != nil {
			return err
		}
		switch {
		case d.Type()&fs.ModeSymlink != 0:
			target, err := os.Readlink(path)
			if err != nil {
				return err
			}
			return os.Symlink(target, to)
		case d.IsDir():
			if err := os.Mkdir(to, info.Mode().Perm()|0o700); err != nil {
				return err
			}
			return nil
		case d.Type().IsRegular():
			p.Current = d.Name()
			if err := copyFile(ctx, path, to, info, p, report); err != nil {
				return err
			}
			return os.Chtimes(to, info.ModTime(), info.ModTime())
		}
		return nil // sockets, devices: not carried
	})
}

// copyFile copies one file's contents, reporting every megabyte or so.
func copyFile(ctx context.Context, from, to string, info fs.FileInfo, p *Progress, report func(Progress)) error {
	in, err := os.Open(from)
	if err != nil {
		return err
	}
	defer in.Close()
	out, err := os.OpenFile(to, os.O_WRONLY|os.O_CREATE|os.O_EXCL, info.Mode().Perm())
	if err != nil {
		return err
	}
	buf := make([]byte, 1<<20)
	for {
		if ctx.Err() != nil {
			out.Close()
			os.Remove(to)
			return errors.New("stopped")
		}
		n, rerr := in.Read(buf)
		if n > 0 {
			if _, err := out.Write(buf[:n]); err != nil {
				out.Close()
				return err
			}
			p.Done += int64(n)
			if report != nil {
				report(*p)
			}
		}
		if rerr == io.EOF {
			break
		}
		if rerr != nil {
			out.Close()
			return rerr
		}
	}
	return out.Close()
}

// ── Shells (the bin) ───────────────────────────────────────────────────
//
// Shells is the freedesktop.org trash, so every program sees the same
// bin: ~/.local/share/Trash, with what was thrown away in files/ and, in
// info/, a note of where each came from and when.

// ShellsDir is the bin's folder.
func ShellsDir() string {
	data := os.Getenv("XDG_DATA_HOME")
	if data == "" {
		home, _ := os.UserHomeDir()
		data = filepath.Join(home, ".local/share")
	}
	return filepath.Join(data, "Trash")
}

// Throw puts eggs and nests in Shells, noting where each came from so it
// can be put back.
func Throw(ctx context.Context, paths []string, report func(Progress)) error {
	files, info := filepath.Join(ShellsDir(), "files"), filepath.Join(ShellsDir(), "info")
	for _, d := range []string{files, info} {
		if err := os.MkdirAll(d, 0o700); err != nil {
			return err
		}
	}
	for _, src := range paths {
		abs, _ := filepath.Abs(src)
		name := Unique(files, filepath.Base(src))
		// The note first, as the spec asks, so a crash never leaves a
		// thrown egg with no note of where it came from.
		note := "[Trash Info]\nPath=" + escapePath(abs) + "\nDeletionDate=" + time.Now().Format("2006-01-02T15:04:05") + "\n"
		notePath := filepath.Join(info, name+".trashinfo")
		if err := os.WriteFile(notePath, []byte(note), 0o600); err != nil {
			return err
		}
		if _, err := Move(ctx, []string{src}, files, report); err != nil {
			os.Remove(notePath)
			return err
		}
		// Move kept the name, as nothing in files/ is called that.
	}
	return nil
}

// escapePath writes a path as the trash spec's Path= wants it: each part
// URL-escaped, the slashes kept.
func escapePath(p string) string {
	parts := strings.Split(p, "/")
	for i, s := range parts {
		parts[i] = url.PathEscape(s)
	}
	return strings.Join(parts, "/")
}

// Shell is one thing in Shells: what it is now, and where it came from.
type Shell struct {
	Egg
	From   string    // where it was thrown from
	Thrown time.Time // when
}

// Shells lists what's in the bin, most recently thrown first.
func Shells() []Shell {
	files := filepath.Join(ShellsDir(), "files")
	eggs, _ := Read(files, true)
	out := make([]Shell, 0, len(eggs))
	for _, e := range eggs {
		s := Shell{Egg: e}
		if b, err := os.ReadFile(filepath.Join(ShellsDir(), "info", e.Name+".trashinfo")); err == nil {
			for _, line := range strings.Split(string(b), "\n") {
				if v, ok := strings.CutPrefix(line, "Path="); ok {
					s.From, _ = url.PathUnescape(v)
				}
				if v, ok := strings.CutPrefix(line, "DeletionDate="); ok {
					s.Thrown, _ = time.ParseInLocation("2006-01-02T15:04:05", v, time.Local)
				}
			}
		}
		out = append(out, s)
	}
	sortShells(out)
	return out
}

func sortShells(s []Shell) {
	for i := 1; i < len(s); i++ {
		for j := i; j > 0 && s[j].Thrown.After(s[j-1].Thrown); j-- {
			s[j], s[j-1] = s[j-1], s[j]
		}
	}
}

// PutBack returns a shell to where it was thrown from (under a new name if
// something's taken its place there), and returns where it went.
func PutBack(ctx context.Context, s Shell, report func(Progress)) (string, error) {
	if s.From == "" {
		return "", fmt.Errorf("there's no note of where %s came from", s.Name)
	}
	dir := filepath.Dir(s.From)
	if err := os.MkdirAll(dir, 0o755); err != nil {
		return "", err
	}
	// Moved under its original name, if that's free.
	tmp := filepath.Join(filepath.Dir(s.Path), filepath.Base(s.From))
	path := s.Path
	if tmp != s.Path {
		if _, err := os.Lstat(tmp); errors.Is(err, fs.ErrNotExist) {
			if err := os.Rename(s.Path, tmp); err == nil {
				path = tmp
			}
		}
	}
	got, err := Move(ctx, []string{path}, dir, report)
	if err != nil {
		return "", err
	}
	os.Remove(filepath.Join(ShellsDir(), "info", s.Name+".trashinfo"))
	return got[0], nil
}

// EmptyShells deletes everything in the bin, for good.
func EmptyShells() error {
	for _, sub := range []string{"files", "info"} {
		dir := filepath.Join(ShellsDir(), sub)
		entries, _ := os.ReadDir(dir)
		for _, e := range entries {
			if err := os.RemoveAll(filepath.Join(dir, e.Name())); err != nil {
				return err
			}
		}
	}
	return nil
}

// Destroy deletes eggs and nests for good, without Shells.
func Destroy(paths []string) error {
	for _, p := range paths {
		if err := os.RemoveAll(p); err != nil {
			return err
		}
	}
	return nil
}
