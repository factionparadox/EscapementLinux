package install

import (
	"bytes"
	"fmt"
	"io"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
)

// Runner carries out a plan one step at a time.
type Runner struct {
	DryRun bool
	Log    io.Writer // gets every command and its output; never a passphrase
}

// Do runs a single step and returns its combined output.
func (r Runner) Do(s Step) (string, error) {
	r.logf("» %s\n  %s\n", s.Title, s.Command())
	if r.DryRun {
		return "", nil
	}
	if s.File != "" {
		path := s.File
		if !s.Abs {
			path = filepath.Join(Root, s.File)
		}
		if err := os.MkdirAll(filepath.Dir(path), 0o755); err != nil {
			return "", err
		}
		mode := os.FileMode(s.Mode)
		if mode == 0 {
			mode = 0o644
		}
		if err := os.WriteFile(path, []byte(s.Contents), mode); err != nil {
			return "", err
		}
		return "", nil
	}
	cmd := exec.Command(s.Args[0], s.Args[1:]...)
	if s.Stdin != "" {
		cmd.Stdin = strings.NewReader(s.Stdin)
	}
	var out bytes.Buffer
	cmd.Stdout = &out
	cmd.Stderr = &out
	err := cmd.Run()
	text := strings.TrimSpace(out.String())
	if text != "" {
		r.logf("%s\n", indent(text))
	}
	if err != nil {
		return text, fmt.Errorf("%s: %w", s.Title, err)
	}
	return text, nil
}

func (r Runner) logf(format string, a ...any) {
	if r.Log != nil {
		fmt.Fprintf(r.Log, format, a...)
	}
}

func indent(s string) string {
	return "  " + strings.ReplaceAll(s, "\n", "\n  ")
}
