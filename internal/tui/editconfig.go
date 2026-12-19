package tui

// editconfig.go lets the person edit config.star on the summary page, before
// anything is installed: e opens it in an editor (Jewel, Escapement's own,
// unless $EDITOR says otherwise), and when the editor closes the file is checked, the Starlark
// and every package name, so a typo shows up here rather than halfway
// through an install on an erased disk. The edited file is what gets
// installed; r throws the edits away and starts again from the pages.

import (
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"strings"

	tea "github.com/charmbracelet/bubbletea"

	"github.com/factionparadox/EscapementLinux/internal/install"
)

// editedMsg arrives when the editor closes.
type editedMsg struct{ err error }

// configPath is where the config being edited is kept until the install
// writes it into the new system: /tmp, which is in RAM on the live image.
func configPath() string { return filepath.Join(os.TempDir(), "escapement-config.star") }

// editConfig writes the config out (the pages' version the first time,
// the person's own after that) and opens it in an editor, handing the
// terminal over until the editor closes.
func (m Model) editConfig() (tea.Model, tea.Cmd) {
	text := m.c.ConfigText
	if !m.configEdited {
		text = install.RenderConfig(m.c, m.opt.Now())
	}
	if err := os.WriteFile(configPath(), []byte(text), 0o600); err != nil {
		m.err = "couldn't write config.star to edit: " + err.Error()
		return m, nil
	}
	editor := os.Getenv("EDITOR")
	if editor == "" {
		editor = "jewel"
	}
	// $EDITOR may carry flags ("vim -n"), so split it into words.
	words := strings.Fields(editor)
	cmd := exec.Command(words[0], append(words[1:], configPath())...)
	return m, tea.ExecProcess(cmd, func(err error) tea.Msg { return editedMsg{err} })
}

// afterEdit reads the edited config back and checks it. A config that
// fails the check is kept (so pressing e again carries on fixing it) but
// can't be installed until it passes.
func (m Model) afterEdit(msg editedMsg) (tea.Model, tea.Cmd) {
	if msg.err != nil {
		m.err = "the editor didn't start: " + msg.err.Error()
		return m, nil
	}
	b, err := os.ReadFile(configPath())
	if err != nil {
		m.err = "couldn't read config.star back: " + err.Error()
		return m, nil
	}
	m.c.ConfigText = string(b)
	m.configEdited = true
	m.configBad = ""
	if m.opt.CheckConfig != nil {
		if err := m.opt.CheckConfig(configPath()); err != nil {
			m.configBad = err.Error()
		}
	}
	return m, nil
}

// freshConfig drops the edits: the config goes back to what the pages make.
func (m *Model) freshConfig() {
	m.c.ConfigText = ""
	m.configEdited = false
	m.configBad = ""
}

// configRow is the summary's line about config.star.
func (m Model) configRow() string {
	switch {
	case !m.configEdited:
		return "made from your answers above; press e to look at it or add to it"
	case m.configBad != "":
		return "edited by you, with a problem (below); e to fix it, r to start afresh"
	}
	s := "edited by you and checked; answers changed on earlier pages won't reach it (r starts it afresh)"
	if m.netVia == "" {
		s += ". Anything you added that isn't on the stick needs the network, so join one on page 3 first"
	}
	return s
}

// CheckConfigWith returns a CheckConfig that runs `wind check` on the file:
// it reads the config as wind will and finds every package in the stick's
// recipes. Its own words say what's wrong.
func CheckConfigWith(wind string) func(path string) error {
	return func(path string) error {
		out, err := exec.Command(wind, "check", "--config", path).CombinedOutput()
		if err == nil {
			return nil
		}
		msg := strings.TrimSpace(string(out))
		if msg == "" {
			msg = err.Error()
		}
		return fmt.Errorf("%s", strings.TrimPrefix(msg, "wind: "))
	}
}
