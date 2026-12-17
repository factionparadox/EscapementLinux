package tui

import (
	"fmt"
	"strings"

	"github.com/charmbracelet/bubbles/textinput"
	tea "github.com/charmbracelet/bubbletea"
	"github.com/charmbracelet/lipgloss"

	"github.com/factionparadox/EscapementLinux/internal/install"
)

// picker is a list to choose one item from, with a search field: typing
// narrows the list to rows whose label or value contains what's typed,
// ↑↓ move, enter chooses. Used for language, time zone and keyboard, whose
// lists run to hundreds of rows.
type picker struct {
	title  string
	opts   []install.Option
	filter textinput.Model
	shown  []int // indices into opts that match the filter, in order
	cur    int   // highlighted row, an index into shown
	chosen int   // index into opts of the confirmed choice; -1 for none
	// codes shows each option's value at the end of its row ("gb",
	// "fr_FR.UTF-8"), for lists where the value tells you something the
	// label doesn't.
	codes bool
}

// newPicker makes a picker with value preselected (highlighted and
// chosen) if it's one of the options.
func newPicker(title string, opts []install.Option, value string) picker {
	f := textinput.New()
	f.Prompt = ""
	f.Placeholder = "type to search"
	f.CharLimit = 40
	f.Width = 30
	p := picker{title: title, opts: opts, filter: f, chosen: -1}
	p.refilter()
	for i, o := range opts {
		if o.Value == value {
			p.chosen = i
			p.highlight(i)
		}
	}
	return p
}

// refilter recomputes the rows matching the search, case-insensitively,
// keeping the highlight on the same option if it still matches.
func (p *picker) refilter() {
	q := strings.ToLower(strings.TrimSpace(p.filter.Value()))
	keep := -1
	if p.cur < len(p.shown) {
		keep = p.shown[p.cur]
	}
	p.shown = p.shown[:0]
	for i, o := range p.opts {
		if q == "" || strings.Contains(strings.ToLower(o.Label), q) || strings.Contains(strings.ToLower(o.Value), q) {
			p.shown = append(p.shown, i)
		}
	}
	p.cur = 0
	p.highlight(keep)
}

// highlight moves the highlight to option i, if it's showing.
func (p *picker) highlight(i int) {
	for j, k := range p.shown {
		if k == i {
			p.cur = j
		}
	}
}

// value is the chosen option's value, or "" if nothing is chosen.
func (p picker) value() string {
	if p.chosen < 0 {
		return ""
	}
	return p.opts[p.chosen].Value
}

// label is the chosen option's label, or "" if nothing is chosen.
func (p picker) label() string {
	if p.chosen < 0 {
		return ""
	}
	return p.opts[p.chosen].Label
}

// focus gives the search field the keyboard.
func (p *picker) focus() tea.Cmd { return p.filter.Focus() }

// blur takes it away.
func (p *picker) blur() { p.filter.Blur() }

// key handles a keypress. It reports done when enter chose a row.
func (p *picker) key(k tea.KeyMsg) (cmd tea.Cmd, done bool) {
	switch k.String() {
	case "up":
		if p.cur > 0 {
			p.cur--
		}
		return nil, false
	case "down":
		if p.cur < len(p.shown)-1 {
			p.cur++
		}
		return nil, false
	case "pgup":
		p.cur = max(0, p.cur-8)
		return nil, false
	case "pgdown":
		p.cur = max(0, min(len(p.shown)-1, p.cur+8))
		return nil, false
	case "enter":
		if len(p.shown) == 0 {
			return nil, false
		}
		p.chosen = p.shown[p.cur]
		return nil, true
	}
	// Anything else is typing into the search field.
	p.filter, cmd = p.filter.Update(k)
	p.refilter()
	return cmd, false
}

// view draws the picker w columns wide. Folded, it is one line: the title
// and the chosen value. Open, it adds the search field and a window of
// rows around the highlight.
func (p picker) view(w, rows int, open bool) string {
	chosen := p.label()
	if chosen == "" {
		chosen = "not chosen"
	}
	if !open {
		return sMuted.Width(16).Render(p.title) + sText.Render(chosen)
	}
	lines := []string{
		sHeading.Width(16).Render(p.title) + sText.Render(chosen),
		sMuted.Width(16).Render("search") + p.filter.View(),
		sRule.Render(strings.Repeat("─", min(60, w))),
	}
	if len(p.shown) == 0 {
		lines = append(lines, sMuted.Render("  nothing matches"))
		return strings.Join(lines, "\n")
	}
	start := max(0, min(p.cur-rows/2, len(p.shown)-rows))
	end := min(len(p.shown), start+rows)
	for j := start; j < end; j++ {
		o := p.opts[p.shown[j]]
		row := fmt.Sprintf(" %-2s %s", " ", trunc(o.Label, w-24))
		if j == p.cur {
			row = fmt.Sprintf(" %-2s %s", "›", trunc(o.Label, w-24))
		}
		code := ""
		if p.codes {
			code = o.Value
		}
		pad := max(1, w-2-lipgloss.Width(row)-lipgloss.Width(code))
		row += strings.Repeat(" ", pad) + code
		if j == p.cur {
			lines = append(lines, sSelected.Width(w).Render(row))
		} else {
			lines = append(lines, sText.Render(row))
		}
	}
	lines = append(lines, sMuted.Render(fmt.Sprintf("%d of %d", p.cur+1, len(p.shown))))
	return strings.Join(lines, "\n")
}
