package initd

import (
	"os"
	"path/filepath"
	"strings"
	"testing"
)

// A big log is set aside and emptied, and the writer carries on into it;
// a small one is left alone.
func TestTrimLogs(t *testing.T) {
	dir := t.TempDir()
	big := filepath.Join(dir, "chatty.log")
	small := filepath.Join(dir, "quiet.log")
	os.WriteFile(small, []byte("hello\n"), 0o640)
	w, err := os.OpenFile(big, os.O_CREATE|os.O_WRONLY|os.O_APPEND, 0o640)
	if err != nil {
		t.Fatal(err)
	}
	defer w.Close()
	w.WriteString(strings.Repeat("x", 100) + "\n")

	TrimLogs(dir, 50)

	if b, _ := os.ReadFile(big + ".1"); len(b) != 101 {
		t.Fatalf("set aside %d bytes", len(b))
	}
	w.WriteString("after\n") // the service, still writing
	if b, _ := os.ReadFile(big); string(b) != "after\n" {
		t.Fatalf("log now %q", b)
	}
	if b, _ := os.ReadFile(small); string(b) != "hello\n" {
		t.Fatal("a small log was touched")
	}
	if _, err := os.Stat(small + ".1"); err == nil {
		t.Fatal("a small log was set aside")
	}
}
