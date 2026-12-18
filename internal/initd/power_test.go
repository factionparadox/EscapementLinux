package initd

import (
	"bytes"
	"os"
	"path/filepath"
	"strings"
	"testing"
)

// The power socket only sleeps and hibernates, and only into states the
// kernel offers.
func TestHandlePower(t *testing.T) {
	dir := t.TempDir()
	powerStateFile = filepath.Join(dir, "state")
	defer func() { powerStateFile = "/sys/power/state" }()
	os.WriteFile(powerStateFile, []byte("freeze mem\n"), 0o644)
	in := New(&bytes.Buffer{}, dir)

	var w bytes.Buffer
	in.HandlePower("sleep", &w)
	if b, _ := os.ReadFile(powerStateFile); string(b) != "mem" || !strings.Contains(w.String(), "Going to sleep") {
		t.Errorf("sleep: wrote %q, said %q", b, w.String())
	}
	os.WriteFile(powerStateFile, []byte("freeze mem\n"), 0o644)
	w.Reset()
	in.HandlePower("hibernate", &w)
	if !strings.Contains(w.String(), "can't hibernate") {
		t.Errorf("hibernate without disk: %q", w.String())
	}
	w.Reset()
	in.HandlePower("poweroff", &w)
	if !strings.HasPrefix(w.String(), "error") {
		t.Errorf("poweroff accepted: %q", w.String())
	}
}
