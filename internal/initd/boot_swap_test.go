package initd

import (
	"fmt"
	"os"
	"path/filepath"
	"testing"
)

// Swap is found by its new name first, then by the name earlier installs
// gave it, so both kinds of install keep their swap.
func TestSwapPartition(t *testing.T) {
	dir := t.TempDir()
	newName, oldName := filepath.Join(dir, "escapement-swap"), filepath.Join(dir, "swap")
	defer func(saved []string) { swapPartitions = saved }(swapPartitions)
	swapPartitions = []string{newName, oldName}

	if got := swapPartition(); got != newName {
		t.Errorf("with neither, got %s; want the new name for swapon's error", got)
	}
	os.WriteFile(oldName, nil, 0o644)
	if got := swapPartition(); got != oldName {
		t.Errorf("an earlier install's swap: got %s", got)
	}
	os.WriteFile(newName, nil, 0o644)
	if got := swapPartition(); got != newName {
		t.Errorf("got %s, want the new name first", got)
	}
}

// Everyone with a login gets a private runtime folder; system accounts
// don't.
func TestMakeRuntimeDirs(t *testing.T) {
	dir := t.TempDir()
	passwd := filepath.Join(dir, "passwd")
	me := os.Getuid()
	os.WriteFile(passwd, []byte("root:x:0:0:root:/root:/bin/bash\nada:x:1000:"+itoa(os.Getgid())+"::/home/ada:/bin/bash\n"), 0o644)
	base := filepath.Join(dir, "user")
	if err := makeRuntimeDirs(passwd, base); err != nil && me == 0 {
		t.Fatal(err)
	}
	fi, err := os.Stat(filepath.Join(base, "1000"))
	if err != nil || fi.Mode().Perm() != 0o700 {
		t.Errorf("ada's runtime folder: %v %v", fi, err)
	}
	if _, err := os.Stat(filepath.Join(base, "0")); err == nil {
		t.Error("root got a runtime folder")
	}
}

func itoa(n int) string { return fmt.Sprint(n) }
