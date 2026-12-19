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
			m.screen = scGoLesson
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
		para(w, "To change it later: doas jewel /etc/escapement/config.star, change a line, then doas wind switch. Nothing changes until you switch, and the boot menu can always take you back. Type manual 4 in Crystal for every line explained."),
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

// ── A little Go ──────────────────────────────────────────────────────────
//
// Two more pages: "A little Go" reads a real function from Titanium, the
// one that decides how far the screen dims, its comments explaining each
// line; "Go: have a go" lets the person change its working line, and runs
// it (gorun.go), showing what their version does beside Titanium's own.

// lessonShown is the function as the lesson page shows it, with comments.
var lessonShown = []string{
	"// dimTarget is given two whole numbers (int): how",
	"// bright the screen is, cur, and the most it can be, max.",
	"// It gives back two answers: how bright to make it, to,",
	"// and ok, true or false: whether that's any dimmer.",
	"func dimTarget(cur, max int) (to int, ok bool) {",
	"    to = cur / 3 // a third of now",
	"    // := makes a new name, floor: a twentieth of the most.",
	"    if floor := max / 20; to < floor {",
	"        to = floor // never dimmer than that",
	"    }",
	"    return to, to < cur",
	"}",
}

// viewGoLesson draws "A little Go".
func (m Model) viewGoLesson(w int) string {
	lines := []string{
		sHeading.Render("A little Go"),
		"",
		para(w, "Escapement's own programs, this installer too, are written in Go. Here's a real piece of Titanium: what it does when you leave the screen alone."),
		"",
	}
	code := lipgloss.NewStyle().Foreground(ink).Bold(true)
	for _, l := range lessonShown {
		body, comment, _ := strings.Cut(l, "//")
		s := "  " + code.Render(body)
		if strings.Contains(l, "//") {
			s += sMuted.Render("//" + comment)
		}
		lines = append(lines, s)
	}
	lines = append(lines, "",
		para(w, "Lines and ends of lines after // are comments: notes for people, which Go skips. Next, you'll change it and run it."))
	return strings.Join(lines, "\n")
}

// goLessonState is the "Go: have a go" page.
type goLessonState struct {
	input   textinput.Model
	ran     string     // the line as it was last run without a complaint
	results []goResult // what it gave
	problem string     // Go's complaint, or why the run stopped
}

func newGoLessonInput() textinput.Model {
	t := textinput.New()
	t.Prompt = ""
	t.CharLimit = 120
	t.SetValue(lessonLine)
	return t
}

// goLessonKey handles "Go: have a go": Enter checks and runs the line;
// Enter on a line already run goes on; ctrl+r puts it back.
func (m Model) goLessonKey(k tea.KeyMsg) (tea.Model, tea.Cmd) {
	g := &m.goLesson
	switch k.String() {
	case "enter":
		line := strings.TrimSpace(g.input.Value())
		if g.results != nil && line == g.ran {
			g.input.Blur()
			m.screen = scSummary
			return m, nil
		}
		g.results, g.problem, g.ran = nil, "", ""
		if msg := checkGo(line); msg != "" {
			g.problem = msg
			return m, nil
		}
		res, err := RunGo(line)
		if err != nil {
			g.problem = err.Error()
			return m, nil
		}
		g.results, g.ran = res, line
		return m, nil
	case "ctrl+r":
		g.input.SetValue(lessonLine)
		g.input.CursorEnd()
		g.results, g.problem, g.ran = nil, "", ""
		return m, nil
	}
	var cmd tea.Cmd
	g.input, cmd = g.input.Update(k)
	return m, cmd
}

// viewGoHaveAGo draws "Go: have a go".
func (m Model) viewGoHaveAGo(w int) string {
	g := m.goLesson
	lines := []string{
		sHeading.Render("Go: have a go"),
		"",
		para(w, "Change the middle line, which decides how far the screen dims: try cur / 2 for half. Press Enter, and Go checks it, then runs it."),
		"",
	}
	code := lipgloss.NewStyle().Foreground(ink).Bold(true)
	// The line to change, underlined in red, indented as the code is.
	field := lipgloss.NewStyle().Border(lipgloss.NormalBorder(), false, false, true, false).BorderForeground(red).Width(w - 12).MarginLeft(6)
	lines = append(lines,
		"  "+code.Render("func dimTarget(cur, max int) (to int, ok bool) {"),
		field.Render(g.input.View()),
		"  "+code.Render("    if floor := max / 20; to < floor {"),
		"  "+code.Render("        to = floor"),
		"  "+code.Render("    }"),
		"  "+code.Render("    return to, to < cur"),
		"  "+code.Render("}"),
		"",
	)
	switch {
	case g.problem != "":
		lines = append(lines, sWarnBox.Width(w-2).Render(sText.Render(goExplain(g.problem))))
	case g.results != nil:
		lines = append(lines, sTitle.Render("✓ It runs. Out of 100:"))
		for _, r := range g.results {
			said := fmt.Sprintf("dims to %d", r.To)
			if !r.OK {
				said = fmt.Sprintf("stays at %d (no dimmer)", r.Cur)
			}
			was := "Titanium's: stays"
			if to, ok := titaniumDim(r.Cur, 100); ok {
				was = fmt.Sprintf("Titanium's: %d", to)
			}
			lines = append(lines, fmt.Sprintf("  %s  %-24s %s", sText.Render(fmt.Sprintf("screen at %3d →", r.Cur)), sTitle.Render(said), sMuted.Render(was)))
		}
		lines = append(lines, "", sMuted.Render(trunc("That was your Go, run. Titanium keeps its own; manual 10 has more.", w)))
	}
	return strings.Join(lines, "\n")
}

// goExplain is Go's complaint, with a hint for the mistakes people make
// most, in the installer's voice.
func goExplain(msg string) string {
	first, _, _ := strings.Cut(msg, "\n")
	hint := ""
	switch {
	case strings.Contains(msg, "truncated to int"):
		hint = "to is an int, a whole number, so it can't hold a fraction. Try cur * 2 / 5 for two fifths."
	case strings.Contains(msg, "no new variables on left side of :="):
		hint = ":= makes a new name, and to already exists, so this line wants = ."
	case strings.Contains(msg, "undefined:"):
		hint = "Go doesn't know that name. The names here are cur, max, to and ok."
	case strings.Contains(msg, "cannot use"):
		hint = "Every name has one type, and to holds whole numbers only."
	case strings.Contains(msg, "declared and not used"):
		hint = "Go won't keep a name that's made and never used: use it, or take it out."
	case strings.Contains(msg, "division by zero"):
		hint = "Nothing can be divided by nothing, not even in Go."
	case strings.Contains(msg, "expected operand"):
		hint = "The line stops halfway: something's missing after the last sign."
	case strings.Contains(msg, "return values"):
		hint = "This function gives back two things, to and ok, so return needs both."
	case strings.Contains(msg, "import"):
		hint = "Imports go at the top of a file, and there's nothing to import here."
	}
	out := "Not quite. Go says: " + first
	if hint != "" {
		out += "\n\n" + hint
	}
	return out + " Have another go."
}
