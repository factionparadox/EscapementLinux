package store

import (
	"os"
	"path/filepath"
	"sync"
	"testing"
	"time"
)

// While a build runs, Progress hears how long it's been and the log's last
// line, every second; when it ends, once more with zero, to clear.
func TestWatchBuild(t *testing.T) {
	log := filepath.Join(t.TempDir(), "kernel.log")
	os.WriteFile(log, []byte("# kernel 7.3.9\n  CC      kernel/fork.o\n"), 0o644)
	var mu sync.Mutex
	var heard []string
	var cleared bool
	s := &Store{Progress: func(d time.Duration, last string) {
		mu.Lock()
		defer mu.Unlock()
		if d == 0 {
			cleared = true
			return
		}
		heard = append(heard, last)
	}}
	stop := s.watchBuild(log)
	time.Sleep(1200 * time.Millisecond)
	f, _ := os.OpenFile(log, os.O_APPEND|os.O_WRONLY, 0)
	f.WriteString("  LD [M]  drivers/gpu/drm/amd/amdgpu/amdgpu.ko\n\n")
	f.Close()
	time.Sleep(1100 * time.Millisecond)
	stop()
	mu.Lock()
	defer mu.Unlock()
	if len(heard) < 2 || heard[0] != "CC      kernel/fork.o" || heard[len(heard)-1] != "LD [M]  drivers/gpu/drm/amd/amdgpu/amdgpu.ko" || !cleared {
		t.Fatalf("heard %q, cleared %v", heard, cleared)
	}
}
