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

// Runner carries out a plan one step at a time. The TUI calls Do once per
// step, so it can show progress and stop at the first failure, rather than
// handing the whole plan over and waiting.
type Runner struct {
	// DryRun logs each step and returns without doing anything.
	DryRun bool
	// Log receives every step's title, its Command() line and its output.
	// It only ever sees Command(), never Stdin or a secret file's contents.
	Log io.Writer
}

// Do runs a single step and returns its combined stdout and stderr. On
// failure the error names the step in plain words, for the failure screen.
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
	// Commands run directly, never through a shell, so arguments are passed
	// exactly as written.
	cmd := exec.Command(s.Args[0], s.Args[1:]...)
	if s.Stdin != "" {
		cmd.Stdin = strings.NewReader(s.Stdin)
	}
	// One buffer for both streams keeps messages in the order the tool
	// printed them, which matters when reading a failure.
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
