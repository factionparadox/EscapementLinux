package jewel

// clipboard.go is the desktop's clipboard, through wl-clipboard (which
// Escapement always has): what Jewel copies pastes into other programs,
// and what they copy pastes into Jewel.

import (
	"context"
	"os"
	"os/exec"
	"strings"
	"time"
)

// WaylandClipboard uses wl-copy and wl-paste.
type WaylandClipboard struct{}

// NewClipboard is the desktop's clipboard, or nil outside a desktop.
func NewClipboard() Clipboard {
	if os.Getenv("WAYLAND_DISPLAY") == "" {
		return nil
	}
	if _, err := exec.LookPath("wl-copy"); err != nil {
		return nil
	}
	return WaylandClipboard{}
}

// Copy hands text to the clipboard. wl-copy stays running to serve it,
// so it's left to run on its own.
func (WaylandClipboard) Copy(text string) {
	cmd := exec.Command("wl-copy")
	cmd.Stdin = strings.NewReader(text)
	if cmd.Start() == nil {
		go cmd.Wait()
	}
}

// Paste reads the clipboard, waiting a moment at most.
func (WaylandClipboard) Paste() (string, bool) {
	ctx, cancel := context.WithTimeout(context.Background(), 700*time.Millisecond)
	defer cancel()
	out, err := exec.CommandContext(ctx, "wl-paste", "--no-newline", "--type", "text/plain;charset=utf-8").Output()
	if err != nil {
		out, err = exec.CommandContext(ctx, "wl-paste", "--no-newline").Output()
		if err != nil {
			return "", false
		}
	}
	return strings.ReplaceAll(string(out), "\r\n", "\n"), true
}

// RequestQuit is the window being closed: leave, asking first about
// anything unsaved.
func (e *Editor) RequestQuit() { e.leave(false) }

// YankSelection copies the Visual selection to the clipboard (the
// desktop's Ctrl+Shift+C).
func (e *Editor) YankSelection() {
	if e.Mode != Visual && e.Mode != VisualLine {
		return
	}
	a, z, kind := e.selection()
	e.leaveVisual()
	e.operate(cmd{op: "y", reg: '+'}, a, z, kind)
}
