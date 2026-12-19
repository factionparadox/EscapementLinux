package main

// term.go runs Jewel in a terminal, with Bubble Tea: keys and the mouse
// in, jewel.TermView out.

import (
	"os"
	"strings"

	tea "github.com/charmbracelet/bubbletea"

	"github.com/factionparadox/EscapementLinux/internal/jewel"
	"github.com/factionparadox/EscapementLinux/internal/titanium/portal"
)

// termModel is the Bubble Tea program around the editor.
type termModel struct {
	e    *jewel.Editor
	w, h int
}

// postMsg carries work from another goroutine (a language server's
// answer) onto the program's loop.
type postMsg struct{ f func(*jewel.Editor) }

func runTerminal(e *jewel.Editor) error {
	jewel.ChooseLook()
	m := &termModel{e: e, w: 80, h: 24}
	p := tea.NewProgram(m, tea.WithAltScreen(), tea.WithMouseCellMotion())
	e.Post = func(f func(*jewel.Editor)) { p.Send(postMsg{f}) }
	e.Clip = jewel.NewClipboard()
	e.Notice = jewel.DBusNotice()
	e.Start()
	// Follow the desktop between light and dark, when there is one.
	if os.Getenv("ESCAPEMENT_BACKGROUND") == "" && os.Getenv("TERM") != "linux" {
		_ = portal.Watch(func(l portal.Look) { p.Send(jewel.LookMsg{Dark: l.Mode == "dark"}) })
	}
	_, err := p.Run()
	return err
}

func (m *termModel) Init() tea.Cmd { return nil }

func (m *termModel) Update(msg tea.Msg) (tea.Model, tea.Cmd) {
	switch msg := msg.(type) {
	case tea.WindowSizeMsg:
		m.w, m.h = msg.Width, msg.Height
		m.e.Resize(m.w, max(3, m.h-2))
	case postMsg:
		msg.f(m.e)
	case jewel.LookMsg:
		jewel.SetDark(msg.Dark)
	case tea.MouseMsg:
		kind := jewel.Press
		switch {
		case msg.Button == tea.MouseButtonWheelUp:
			kind = jewel.WheelUp
		case msg.Button == tea.MouseButtonWheelDown:
			kind = jewel.WheelDown
		case msg.Action == tea.MouseActionMotion:
			kind = jewel.Drag
		case msg.Action == tea.MouseActionRelease:
			kind = jewel.Release
		case msg.Button != tea.MouseButtonLeft:
			return m, nil
		}
		m.e.Mouse(kind, msg.X, msg.Y-1)
	case tea.KeyMsg:
		if msg.Paste {
			m.e.Paste(string(msg.Runes))
			break
		}
		for _, k := range termKeys(msg) {
			m.e.Key(k)
		}
	}
	if m.e.Quit {
		return m, tea.Quit
	}
	return m, nil
}

func (m *termModel) View() string {
	if m.e.Quit {
		return ""
	}
	return jewel.TermView(m.e.Screen(), m.w, m.h)
}

// termKeys turns a Bubble Tea key into Jewel's names for keys.
func termKeys(k tea.KeyMsg) []string {
	switch k.Type {
	case tea.KeyRunes:
		if k.Alt {
			return nil
		}
		var out []string
		for _, r := range k.Runes {
			out = append(out, string(r))
		}
		return out
	case tea.KeySpace:
		return []string{" "}
	}
	names := map[string]string{
		"enter": "<CR>", "esc": "<Esc>", "backspace": "<BS>", "tab": "<Tab>", "shift+tab": "<S-Tab>",
		"delete": "<Del>", "insert": "<Insert>", "up": "<Up>", "down": "<Down>", "left": "<Left>", "right": "<Right>",
		"home": "<Home>", "end": "<End>", "pgup": "<PageUp>", "pgdown": "<PageDown>",
		"ctrl+left": "<C-Left>", "ctrl+right": "<C-Right>", "ctrl+home": "<C-Home>", "ctrl+end": "<C-End>",
		"ctrl+@": "<C-Space>", "ctrl+ ": "<C-Space>", "ctrl+h": "<BS>", "ctrl+[": "<Esc>",
		"shift+up": "<S-Up>", "shift+down": "<S-Down>", "shift+left": "<S-Left>", "shift+right": "<S-Right>",
	}
	s := k.String()
	if n, ok := names[s]; ok {
		return []string{n}
	}
	if c, ok := strings.CutPrefix(s, "ctrl+"); ok && len(c) == 1 {
		return []string{"<C-" + c + ">"}
	}
	if strings.HasPrefix(s, "f") && len(s) <= 3 {
		return []string{"<F" + s[1:] + ">"}
	}
	return nil
}
