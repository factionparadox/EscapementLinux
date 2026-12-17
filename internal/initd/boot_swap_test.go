package initd

import (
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
