package store

import (
	"os"
	"path/filepath"
	"testing"
)

// A build that copied links out of its build root (cp -a /usr/lib/…, as
// the kernel's did) ends up with the files; its own links are kept. And a
// store with a link to an entry that isn't there is found out.
func TestBorrowedAndBrokenLinks(t *testing.T) {
	root := t.TempDir()
	s, err := Open(root)
	if err != nil {
		t.Fatal(err)
	}
	s.Logical = "/store" // not where it is now, as when building an image
	put := func(p, body string) {
		os.MkdirAll(filepath.Dir(p), 0o755)
		if err := os.WriteFile(p, []byte(body), 0o644); err != nil {
			t.Fatal(err)
		}
	}
	link := func(target, p string) {
		os.MkdirAll(filepath.Dir(p), 0o755)
		if err := os.Symlink(target, p); err != nil {
			t.Fatal(err)
		}
	}
	put(filepath.Join(root, "aaa-kernel-build/usr/lib/fat.ko"), "a driver")
	link("fat.ko", filepath.Join(root, "aaa-kernel-build/usr/lib/alias.ko"))

	out := filepath.Join(root, "bbb-kernel")
	link("/store/aaa-kernel-build/usr/lib/fat.ko", filepath.Join(out, "usr/lib/fat.ko"))
	link("/store/aaa-kernel-build/usr/lib/alias.ko", filepath.Join(out, "usr/lib/alias.ko"))
	link("fat.ko", filepath.Join(out, "usr/lib/own.ko"))
	link("/etc/hosts", filepath.Join(out, "usr/lib/hosts"))
	n, err := s.copyBorrowed(out)
	if err != nil || n != 2 {
		t.Fatalf("%d replaced, %v", n, err)
	}
	for _, f := range []string{"fat.ko", "alias.ko"} {
		fi, err := os.Lstat(filepath.Join(out, "usr/lib", f))
		if err != nil || !fi.Mode().IsRegular() {
			t.Errorf("%s is still a link", f)
		}
	}
	for _, f := range []string{"own.ko", "hosts"} {
		if _, err := os.Readlink(filepath.Join(out, "usr/lib", f)); err != nil {
			t.Errorf("%s: the package's own link was lost", f)
		}
	}

	// A profile linking to both: whole, until kernel-build is taken away.
	link("/store/bbb-kernel/usr/lib/fat.ko", filepath.Join(root, "ccc-profile/usr/lib/fat.ko"))
	link("/store/aaa-kernel-build/usr/lib/fat.ko", filepath.Join(root, "ccc-profile/usr/lib/old.ko"))
	if b, err := BrokenLinks(root, "/store"); err != nil || len(b) != 0 {
		t.Errorf("a whole store: %q %v", b, err)
	}
	os.RemoveAll(filepath.Join(root, "aaa-kernel-build"))
	b, _ := BrokenLinks(root, "/store")
	if len(b) != 1 || b[0] != "ccc-profile/usr/lib/old.ko → /store/aaa-kernel-build/usr/lib/fat.ko" {
		t.Errorf("broken: %q", b)
	}
}
