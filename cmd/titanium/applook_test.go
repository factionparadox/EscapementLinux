package main

import (
	"os"
	"path/filepath"
	"strings"
	"testing"
)

// Titanium's own files are written and kept up to date; a person's own
// are left alone.
func TestOurs(t *testing.T) {
	dir := t.TempDir()
	p := filepath.Join(dir, "qt6ct", "qt6ct.conf")
	ours(p, "colors/Titanium-", qtConf("light"))
	if b, _ := os.ReadFile(p); !strings.Contains(string(b), "Titanium-light") {
		t.Fatalf("not written: %q", b)
	}
	ours(p, "colors/Titanium-", qtConf("dark"))
	if b, _ := os.ReadFile(p); !strings.Contains(string(b), "Titanium-dark") {
		t.Fatalf("not kept up to date: %q", b)
	}
	os.WriteFile(p, []byte("[Appearance]\ncolor_scheme_path=/home/me/mine.conf\n"), 0o644)
	ours(p, "colors/Titanium-", qtConf("light"))
	if b, _ := os.ReadFile(p); strings.Contains(string(b), "Titanium") {
		t.Fatalf("overwrote the person's own: %q", b)
	}
}
