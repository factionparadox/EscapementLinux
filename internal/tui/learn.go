package tui

import (
	"fmt"
	"regexp"
	"strings"

	"github.com/charmbracelet/bubbles/textinput"
	tea "github.com/charmbracelet/bubbletea"
	"github.com/charmbracelet/lipgloss"
	"go.starlark.net/syntax"

	"github.com/factionparadox/EscapementLinux/internal/config"
)

// learn.go is two pages that come after the questions and before the
// summary, so nobody starts Escapement for the first time not knowing how
// to change it:
//
//   - "Your config.star" shows the person the file their answers have
//     made, part by part, in plain words: what each part is, and the two
//     commands that change it;
//   - "Have a go" gives them a real line of it to change themselves,
//     checked by the same code that checks config.star when the system
//     switches, so a mistake here is explained exactly as wind would
//     explain it, kindly, and fixing it is part of the lesson. What they
//     write goes into their config.

// goStart is the line the "Have a go" page starts with: the look, from
// the desktop(…) the installer would write.
const goStart = `desktop(look = look(mode = "light"))`

// newGoInput makes the "Have a go" field.
func newGoInput() textinput.Model {
	t := textinput.New()
	t.Prompt = ""
	t.CharLimit = 200
	t.SetValue(goStart)
	return t
}

// goState is what the "Have a go" page knows about the line.
type goState struct {
	input   textinput.Model
	checked string // the line as it was last checked and found right
	result  string // what the check said: praise, or what's wrong
	ok      bool
}

// configKey handles the "Your config.star" page: Enter to have a go.
func (m Model) configKey(k tea.KeyMsg) (tea.Model, tea.Cmd) {
	if k.String() == "enter" {
		m.screen = scHaveAGo
		return m, m.goTry.input.Focus()
	}
	return m, nil
}

// haveAGoKey handles the "Have a go" page. Enter checks the line; Enter on
// a line already checked and right goes on. Ctrl+R puts the line back as
// it started.
func (m Model) haveAGoKey(k tea.KeyMsg) (tea.Model, tea.Cmd) {
	g := &m.goTry
	switch k.String() {
	case "enter":
		line := strings.TrimSpace(g.input.Value())
		if g.ok && line == g.checked {
			// Right, and seen to be right: keep it (only if it changed
			// anything) and go on.
			m.c.DesktopLine = ""
			if line != goStart {
				m.c.DesktopLine = line
			}
			g.input.Blur()
			m.screen = scSummary
			return m, nil
		}
		g.ok, g.result = checkDesktopLine(line)
		if g.ok {
			g.checked = line
		}
		return m, nil
	case "ctrl+r":
		g.input.SetValue(goStart)
		g.input.CursorEnd()
		g.ok, g.result, g.checked = false, "", ""
		return m, nil
	}
	var cmd tea.Cmd
	g.input, cmd = g.input.Update(k)
	return m, cmd
}

// checkDesktopLine checks a desktop(…) line as wind would check it in
// config.star, and says what it found, in the installer's voice.
func checkDesktopLine(line string) (ok bool, said string) {
	f, err := (&syntax.FileOptions{}).Parse("your line", []byte(line+"\n"), 0)
	if err != nil {
		return false, explain(err.Error())
	}
	if len(f.Stmts) != 1 || !isCall(f.Stmts[0], "desktop") {
		return false, "Keep to the one desktop(…) line on this page. The rest of config.star is yours to change once Escapement is installed."
	}
	// The line in a whole config, loaded and checked as config.star is.
	src := "system(hostname = \"x\", timezone = \"UTC\", keyboard = \"us\")\nuser(\"x\", password_hash = \"!\")\n" + line + "\n"
	c, err := config.LoadSource("your line", []byte(src))
	if err != nil {
		return false, explain(err.Error())
	}
	look := c.Desktop.Look
	switch {
	case line == goStart:
		return true, "That's right as it is. Press Enter to go on, or try changing \"light\" to \"dark\" first."
	case look.Mode == "dark":
		return true, "Yes, exactly that. Your desktop will start dark, and this line will be in your config.star. Press Enter to go on."
	default:
		return true, "Yes, that's right, and it'll be in your config.star just as you wrote it. Press Enter to go on."
	}
}

// isCall reports whether a statement is a call of fn.
func isCall(st syntax.Stmt, fn string) bool {
	e, ok := st.(*syntax.ExprStmt)
	if !ok {
		return false
	}
	c, ok := e.X.(*syntax.CallExpr)
	if !ok {
		return false
	}
	id, ok := c.Fn.(*syntax.Ident)
	return ok && id.Name == fn
}

// lineCol strips "your line:1:23: " from a message: there's only one line.
var lineCol = regexp.MustCompile(`^your line:\d+:\d+: `)

// explain turns a checker's message into the installer's voice: what was
// said, and a hint for the mistakes people make most.
func explain(msg string) string {
	msg = lineCol.ReplaceAllString(msg, "")
	hint := ""
	switch {
	case strings.Contains(msg, "unexpected EOF") || strings.Contains(msg, "unexpected newline") || strings.Contains(msg, "got newline"):
		hint = "Something's been opened and not closed: count the brackets ( ) and the quotes \" \", which come in pairs."
	case strings.Contains(msg, "undefined:"):
		hint = "Words in quotes are values (\"dark\"); words without them are names config.star knows (look, mode). A missing quote turns a value into a name."
	case strings.Contains(msg, "mode must be"):
		hint = "mode takes \"light\" or \"dark\", in quotes."
	case strings.Contains(msg, "unexpected keyword"):
		hint = "That setting name isn't one desktop(…) or look(…) has; manual 4 lists them all."
	}
	out := "Not quite. Escapement says: " + msg
	if hint != "" {
		out += "\n\n" + hint
	}
	return out + "\n\nNothing has changed. Have another go."
}

// viewConfig draws the "Your config.star" page: the person's own choices
// as the file will say them, each part with what it is.
func (m Model) viewConfig(w int) string {
	c := m.c
	q := func(s string) string { return fmt.Sprintf("%q", s) }
	type part struct{ code, note string }
	parts := []part{
		{fmt.Sprintf("system(hostname = %s, keyboard = %s, …)", q(c.Hostname), q(orDefault(c.Keyboard, "us"))), "the computer: its name, keyboard, language, time zone"},
		{fmt.Sprintf("user(%s, password_hash = \"…\", …)", q(c.Username)), "you (your password, scrambled so it can't be read back)"},
	}
	if len(c.Hardware.Packages) > 0 {
		var names []string
		for _, p := range c.Hardware.Packages {
			if !p.Later {
				names = append(names, q(p.Name))
			}
		}
		if len(names) > 0 {
			parts = append(parts, part{"packages(" + strings.Join(names, ", ") + ")", "programs: these for this computer's hardware, and yours"})
		}
	} else {
		parts = append(parts, part{"packages(…)", "your programs, by name: doas wind add vlc puts one here"})
	}
	parts = append(parts, part{goStart, "how the desktop looks"})
	if c.Companion {
		voice := "None"
		if c.CompanionModel != "" {
			voice = q(c.CompanionModel)
		}
		parts = append(parts, part{fmt.Sprintf("companion(enable = True, model = %s)", voice), "your companion, and its voice"})
	}

	lines := []string{
		sHeading.Render("Your config.star"),
		"",
		para(w, "Everything you've chosen goes into one plain text file, /etc/escapement/config.star. It's yours, and the whole system is built from it. In short, yours says:"),
		"",
	}
	code := lipgloss.NewStyle().Foreground(ink).Bold(true)
	for _, p := range parts {
		lines = append(lines, "  "+code.Render(trunc(p.code, w-2)), "  "+sMuted.Render("↳ "+p.note))
	}
	lines = append(lines, "")
	lines = append(lines,
		para(w, "To change it later: doas nano /etc/escapement/config.star, change a line, then doas wind switch. Nothing changes until you switch, and the boot menu can always take you back. Type manual 4 in Crystal for every line explained."),
	)
	return strings.Join(lines, "\n")
}

// viewHaveAGo draws the "Have a go" page.
func (m Model) viewHaveAGo(w int) string {
	g := m.goTry
	lines := []string{
		sHeading.Render("Have a go"),
		"",
		para(w, "Here's a real line from your config.star. Try changing \"light\" to \"dark\", or leave it be. Press Enter and it's checked just as Escapement checks your config when you switch. There's nothing to break: if it isn't right, you'll be told why."),
		"",
	}
	field := lipgloss.NewStyle().Border(lipgloss.NormalBorder(), false, false, true, false).BorderForeground(ink).Width(w - 2)
	lines = append(lines, field.Render(g.input.View()), "")
	switch {
	case g.result == "":
	case g.ok:
		lines = append(lines, sTitle.Render("✓ ")+para(w-2, g.result))
	default:
		lines = append(lines, sWarnBox.Width(w-2).Render(sText.Render(g.result)))
	}
	return strings.Join(lines, "\n")
}

// orDefault is s, or d when s is empty.
func orDefault(s, d string) string {
	if strings.TrimSpace(s) == "" {
		return d
	}
	return s
}
